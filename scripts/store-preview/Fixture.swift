// Simulator-only stand-in for AppModel, used to capture App Store screenshots.
// The simulator cannot authorize Screen Time or create activity tokens, so this
// fixture supplies a sample routine and usage values, and draws category tiles
// in the selection editor in place of Apple's remotely rendered token labels.
import BlockingCore
import FamilyControls
import SwiftUI

var screen: String {
    let arguments = ProcessInfo.processInfo.arguments
    guard let index = arguments.firstIndex(of: "--screen"), index + 1 < arguments.count else { return "dashboard" }
    return arguments[index + 1]
}

@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var document = ProtectionDocument()
    @Published var authorized = true
    let working = false
    let hasLoaded = true
    let loadFailed = false
    let syncError: String? = nil
    @Published var accessIssue: String?
    @Published var error: String?

    init() {
        if ["setup", "rules", "denied", "failed-save"].contains(screen) {
            authorized = false
        } else {
            var state = ProtectionSnapshot()
            state.policy = BlockingPolicy(
                categories: MockSelection.tokens,
                windows: screen == "exhausted"
                    ? [BlockWindow(startMinute: 480, endMinute: 720)]
                    : [BlockWindow(startMinute: 360, endMinute: 480), BlockWindow(startMinute: 1260, endMinute: 0)],
                // Show a custom choice on the dashboard, distinct from the
                // first-run example and the editable default on the rules page.
                dailyLimitMinutes: ["dashboard", "apps", "allowance"].contains(screen) ? 45 : 30)
            state.advance(to: MockUsage.now, calendar: .autoupdatingCurrent)
            if screen == "exhausted" { state.reachedCycles.insert(state.cycles[0].id) }
            if screen == "revoked" || screen == "pending-without-rules" {
                state.pendingSelection = PendingSelection(selection: BlockingSelection(),
                                                          effectiveAfter: state.cycles[0].end)
                if screen == "revoked" {
                    authorized = false
                } else {
                    state.policy.dailyLimitMinutes = nil
                    state.policy.windows = []
                }
            }
            document.active = state
        }
    }

    var snapshot: ProtectionSnapshot { document.active }
    var selection: FamilyActivitySelection? { FamilyActivitySelection() }
    var editableSelection: SampleChoice? { SampleChoice(includeEntireCategory: true, items: snapshot.policy.selection) }
    var hasSelection: Bool { !snapshot.policy.selection.isEmpty }
    var hasRules: Bool { !snapshot.policy.windows.isEmpty || snapshot.policy.dailyLimitMinutes != nil }

    func authorize() async {
        if screen == "denied", accessIssue == nil {
            accessIssue = "Screen Time access is off. Check Settings → Screen Time, then try again."
        } else {
            accessIssue = nil
            authorized = true
        }
    }
    func refresh() async {}
    func save(_ edit: RuleEdit) async -> Bool {
        if screen == "failed-save", case .selection = edit {
            error = "Could not register the test selection."
            return false
        }
        do {
            try document.active.apply(edit, at: MockUsage.now, calendar: .autoupdatingCurrent)
            return true
        } catch { self.error = error.localizedDescription; return false }
    }
}

// Simulator-only choices exercise review and cancellation without fabricating
// Apple tokens or requesting Screen Time permissions on a physical device.
struct SampleChoice: Equatable {
    let includeEntireCategory: Bool
    var items = BlockingSelection()
    var isEmpty: Bool { items.isEmpty }
    var usesSharedLimit: Bool { items.usesSharedLimit }
    var summary: String {
        if isEmpty { return "Nothing selected" }
        let count = items.applications.count
        if count == 0 { return MockSelection.summary }
        return count == 1 ? "1 app" : "\(count) apps"
    }
}

extension ProtectionEnvironment {
    static func encodedSelection(_ selection: SampleChoice) throws -> BlockingSelection {
        selection.items
    }
}

struct SampleRows: View {
    let selection: SampleChoice
    var body: some View {
        if selection.items.applications.isEmpty {
            MockSelection.rows
        } else {
            ForEach(selection.items.applications.indices, id: \.self) { i in
                Text("Sample app \(i + 1)")
            }
        }
    }
}

extension View {
    func samplePicker(isPresented: Binding<Bool>, selection: Binding<SampleChoice>) -> some View {
        sheet(isPresented: isPresented) {
            ScrollView {
                VStack(spacing: 24) {
                    Text("Simulator choices").font(.title)
                    Button("Use sample categories") {
                        selection.wrappedValue.items = BlockingSelection(categories: MockSelection.tokens)
                        isPresented.wrappedValue = false
                    }
                    ForEach([1, 3], id: \.self) { count in
                        Button(count == 1 ? "Use one app" : "Use three apps") {
                            let apps = (1...count).map { Data("app-\($0)".utf8) }
                            selection.wrappedValue.items = BlockingSelection(applications: apps)
                            isPresented.wrappedValue = false
                        }
                    }
                    Button("Cancel") { isPresented.wrappedValue = false }
                }
                .padding()
            }
        }
    }
}

enum MockSelection {
    static let tokens = [Data([1]), Data([2]), Data([3])]
    static let summary = "3 categories"
    static let items: [(String, String, Color)] = [
        ("Social", "bubble.left.and.bubble.right.fill", .orange),
        ("Entertainment", "popcorn.fill", .pink),
        ("Games", "gamecontroller.fill", .purple),
    ]

    static func tile(_ symbol: String, _ color: Color, size: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: size * 0.24)
            .fill(color.gradient)
            .frame(width: size, height: size)
            .overlay(Image(systemName: symbol).font(.system(size: size * 0.48, weight: .semibold)).foregroundStyle(.white))
    }

    static var rows: some View {
        ForEach(items, id: \.0) { item in
            HStack(spacing: 14) {
                tile(item.1, item.2, size: 30)
                Text(item.0)
            }
        }
    }
}

@main
struct StorePreviewApp: App {
    @StateObject private var model = AppModel()
    var body: some Scene {
        WindowGroup {
            ContentView()
                .sheet(isPresented: .constant(screen == "apps" || screen == "allowance")) {
                    if screen == "apps" { ApplicationEditor() } else { LimitEditor() }
                }
                .environmentObject(model)
                .tint(Brand.ink)
        }
    }
}

// Screenshot-only values. These never read or represent a person's Screen Time.
enum MockUsage {
    // Match make-store-captures.sh's status bar and keep the routine deterministic.
    static let now = Calendar.autoupdatingCurrent.date(bySettingHour: 9, minute: 41, second: 0, of: .now)!
    static let selected = summary(today: (screen == "exhausted" ? 30 : screen == "setup" ? 8 : 18) * 60, average: 30 * 60)
    static let total = summary(today: 205 * 60, average: 164 * 60)

    private static func summary(today duration: TimeInterval, average: TimeInterval) -> UsageStatistics {
        let calendar = Calendar.autoupdatingCurrent
        let today = calendar.startOfDay(for: now)
        var durations = Dictionary(uniqueKeysWithValues: (1...7).map {
            (calendar.date(byAdding: .day, value: -$0, to: today)!, average)
        })
        durations[today] = duration
        return UsageStatistics(dailyDurations: durations, now: now, calendar: calendar)
    }
}
