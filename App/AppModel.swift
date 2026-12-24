import BlockingCore
import Combine
import FamilyControls
import Foundation
import ManagedSettings

@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var document = ProtectionDocument()
    @Published private(set) var authorized = false
    @Published private(set) var working = false
    @Published private(set) var hasLoaded = false
    @Published private(set) var loadFailed = false
    @Published private(set) var syncError: String?
    @Published private(set) var accessIssue: String?
    @Published var error: String?
    private var authorizationObservation: AnyCancellable?
    private var refreshing = false
    private var refreshTask: Task<(ProtectionDocument, String?), Error>?
    private var editRevision = 0

    init() {
        authorizationObservation = AuthorizationCenter.shared.$authorizationStatus.sink { [weak self] status in
            Task { @MainActor in
                guard let self else { return }
                ProtectionEnvironment.record("authorization.observed", details: ["status": String(describing: status)])
                self.observeAccess(status)
                await self.refresh()
            }
        }
    }

    var snapshot: ProtectionSnapshot { document.active }
    var selection: FamilyActivitySelection? { ProtectionEnvironment.selection(from: snapshot.policy.selection) }
    var editableSelection: FamilyActivitySelection? {
        ProtectionEnvironment.selection(from: snapshot.pendingSelection?.selection ?? snapshot.policy.selection)
    }
    var hasSelection: Bool { !snapshot.policy.selection.isEmpty }
    var hasRules: Bool { !snapshot.policy.windows.isEmpty || snapshot.policy.dailyLimitMinutes != nil }

    private func observeAccess(_ status: AuthorizationStatus) {
        var approved = status == .approved
        if #available(iOS 26.4, *), status == .approvedWithDataAccess { approved = true }
        if authorized != approved { authorized = approved }
        if approved, accessIssue != nil { accessIssue = nil }
        if status == .denied, accessIssue == nil {
            accessIssue = "Screen Time access is off. Check App Blocker under Settings → Screen Time → Apps with Screen Time Access, then return here."
        }
    }

    func authorize() async {
        guard !working else { return }
        working = true
        error = nil
        accessIssue = nil
        ProtectionEnvironment.record("authorization.requested")
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            observeAccess(AuthorizationCenter.shared.authorizationStatus)
        } catch {
            ProtectionEnvironment.record("authorization.failed", details: DiagnosticEvent.errorDetails(error))
            if (error as? FamilyControlsError) == .authorizationCanceled {
                accessIssue = "You closed the Screen Time request. Your rules are still here. Tap Continue to try again."
            } else {
                accessIssue = "Screen Time access is off. \(error.localizedDescription) Check Settings → Screen Time, then try again."
            }
        }
        working = false
        await refresh()
    }

    func refresh() async {
        guard !working, !refreshing else { return }
        refreshing = true
        let revision = editRevision
        defer {
            refreshing = false
            refreshTask = nil
            if !hasLoaded { hasLoaded = true }
        }
        observeAccess(AuthorizationCenter.shared.authorizationStatus)
        let mayReconcile = authorized
        do {
            let task = Task.detached(priority: .userInitiated) { () throws -> (ProtectionDocument, String?) in
                let repository = try ProtectionEnvironment.repository()
                // Loading saved selections must not depend on iOS accepting a monitor
                // refresh. Otherwise a refresh failure makes configured apps disappear.
                let saved = try repository.read()
                var refreshError: String?
                if mayReconcile {
                    do { try ProtectionEnvironment.coordinator().reconcile() }
                    catch RuleError.busy { /* Another process is committing a rule update. */ }
                    catch {
                        ProtectionEnvironment.record("app.reconcile_failed", details: DiagnosticEvent.errorDetails(error))
                        refreshError = error.localizedDescription
                    }
                }
                let latest: ProtectionDocument
                do { latest = try repository.read() }
                catch { return (saved, error.localizedDescription) }
                return (latest, refreshError ?? latest.lastError)
            }
            refreshTask = task
            let result = try await task.value
            // A background read must not overwrite a newer edit or disable its UI.
            guard revision == editRevision, !working else { return }
            // Polling unchanged storage must not invalidate the dashboard while
            // scrolling or rebuild its embedded Screen Time reports.
            if document != result.0 { document = result.0 }
            if loadFailed { loadFailed = false }
            // A periodic refresh must not erase a denied request or failed edit.
            if syncError != result.1 { syncError = result.1 }
        } catch {
            if revision == editRevision, !working {
                ProtectionEnvironment.record("app.refresh_failed", details: DiagnosticEvent.errorDetails(error))
                if !loadFailed { loadFailed = true }
                if syncError != error.localizedDescription { syncError = error.localizedDescription }
            }
        }
    }

    func save(_ edit: RuleEdit) async -> Bool {
        guard !working else { error = RuleError.busy.localizedDescription; return false }
        guard hasLoaded, !loadFailed else { error = "Reopen your saved rules before making changes."; return false }
        let editingDraft: Bool
        switch edit {
        case .windows, .limit: editingDraft = !hasSelection
        default: editingDraft = false
        }
        guard authorized || editingDraft else { error = "Enable Screen Time access before changing protection."; return false }
        working = true
        editRevision += 1
        error = nil
        // Let an in-flight foreground reconciliation release the operation lock.
        // Its result is discarded by the revision check above.
        _ = await refreshTask?.result
        do {
            document = try await Task.detached(priority: .userInitiated) {
                try ProtectionEnvironment.coordinator().execute(edit)
                return try ProtectionEnvironment.repository().read()
            }.value
            syncError = document.lastError
            working = false
            return true
        } catch {
            ProtectionEnvironment.record("app.edit_failed", details: DiagnosticEvent.errorDetails(error))
            self.error = error.localizedDescription
            working = false
            return false
        }
    }
}
