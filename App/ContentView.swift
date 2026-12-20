import BlockingCore
import DeviceActivity
import FamilyControls
import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.scenePhase) private var scenePhase
    @State private var sheet: EditorSheet?
    @State private var usageDay = Calendar.autoupdatingCurrent.startOfDay(for: .now)
    @State private var reportRefreshID = UUID()
    @State private var wasInBackground = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var selectedUsageHeight = 90
    @ScaledMetric(relativeTo: .subheadline) private var totalUsageHeight = 56

    var body: some View {
        NavigationStack {
            Group {
                if model.loadFailed {
                    ScrollView {
                        inset {
                            VStack(alignment: .leading, spacing: 18) {
                                Text("Your rules couldn’t load").font(.title.bold())
                                Text("Daywell has left your saved protection alone. Try again before changing your rules.")
                                if let error = model.syncError { ErrorMessage(message: error) }
                                Button("Try again") { Task { await model.refresh() } }.buttonStyle(PrimaryButton())
                                SupportButton { sheet = .problem }
                            }.padding(.top, 24)
                        }
                    }.background(Brand.background)
                } else if model.hasSelection {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 22) {
                            if let error = model.error ?? model.syncError { inset { ErrorMessage(message: error) } }
                            dashboard
                            if model.snapshot.hasPendingChanges { inset { pendingCard } }
                            inset { footer }
                        }
                        .padding(.vertical, 24)
                        .frame(maxWidth: .infinity)
                    }
                    .background(Brand.background)
                    .refreshable {
                        await model.refresh()
                        refreshUsageDay()
                        reportRefreshID = UUID()
                    }
                } else {
                    SetupView(sheet: $sheet)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .onChange(of: model.hasSelection) { _, selected in
                if !selected && sheet == .application { sheet = nil }
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .background { wasInBackground = true }
                if phase == .active {
                    refreshUsageDay()
                    // iOS can disconnect the remote report during suspension.
                    // Do not reload on every foreground poll or system prompt.
                    if wasInBackground { reportRefreshID = UUID(); wasInBackground = false }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
                refreshUsageDay()
            }
            .onChange(of: model.snapshot.cycles.first?.id) { _, _ in refreshUsageDay() }
            .sheet(item: $sheet) { editor in
                switch editor {
                case .application: ApplicationEditor()
                case .schedule: ScheduleEditor()
                case .limit: LimitEditor()
                case .problem: ShareProblemView()
                }
            }
        }
    }

    private func inset<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .frame(maxWidth: 640, alignment: .leading)
            .padding(.horizontal, 22)
            .frame(maxWidth: .infinity)
    }

    private var dashboard: some View {
        VStack(alignment: .leading, spacing: 22) {
            if !model.authorized {
                inset {
                    Card {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Protection needs access", systemImage: "exclamationmark.shield")
                                .font(.headline)
                            Text(model.accessIssue ?? "Your saved rules are here. Allow Screen Time access again so iOS can apply them.")
                                .font(.subheadline).foregroundStyle(DaywellText.detail)
                            Button("Continue") { Task { await model.authorize() } }
                                .buttonStyle(PrimaryButton()).disabled(model.working)
                        }
                    }
                }
            } else {
                statusCard
            }
            inset { appCard() }
            inset { RulesCard(sheet: $sheet) }
        }
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            OceanSunsetBackdrop()
            inset {
                VStack(alignment: .leading, spacing: 18) {
                    // Time updates affect the status copy, not remote reports or cards.
                    TimelineView(.periodic(from: .now, by: 15)) { context in
                        statusSummary(model.snapshot.decision(at: context.date, calendar: .autoupdatingCurrent), at: context.date)
                    }
                    if model.authorized, let selection = model.selection, !selection.isEmpty {
                        Divider().overlay(Color.primary.opacity(0.25))
                        usageReports(selection: selection)
                    }
                }
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.top, -24)
        }
        .accessibilityIdentifier("protection-status")
    }

    private func statusSummary(_ decision: ShieldDecision, at now: Date) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(decision.isBlocked ? "BLOCK ACTIVE" : model.hasRules ? "RULES ACTIVE" : "NO RULES SET",
                  systemImage: decision.isBlocked ? "lock.fill" : "checkmark.circle.fill")
                .font(.system(.caption, design: .rounded, weight: .bold)).tracking(1)
            Group {
                if decision.budgetExhausted {
                    Text("Daily limit reached")
                } else if let next = decision.nextScheduleTransition {
                    Text(decision.scheduled ? "Block ends at \(timeLabel(next))" : "Next block at \(timeLabel(next))")
                } else if decision.scheduled {
                    Text("Blocked all day")
                } else {
                    Text(model.hasRules ? "Daily limit active" : "Choose your first rule")
                }
            }
            .font(.system(.largeTitle, design: .rounded, weight: .semibold)).tracking(-1)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            if decision.budgetExhausted {
                Text(ProtectionCopy.resetTime(resetsAt: decision.budgetResetsAt, now: now)).font(.subheadline)
                if decision.scheduled {
                    if let end = decision.nextScheduleTransition {
                        Text("A scheduled block also runs until \(timeLabel(end)).").font(.subheadline)
                    } else {
                        Text("Your daily blocks cover the whole day.").font(.subheadline)
                    }
                }
            } else if !model.hasRules {
                Text("Nothing is blocked. Add a daily limit or a schedule below.").font(.subheadline)
            } else if let minutes = model.snapshot.policy.dailyLimitMinutes {
                Text(decision.selection.usesSharedLimit
                     ? "Your selection shares \(minutes) min a day."
                     : "Your daily limit is \(minutes) min.").font(.subheadline)
            }
        }
    }

    private func appCard() -> some View {
        Card(padding: 16) {
            Button { sheet = .application } label: {
                SummaryActionRow(action: "Change") {
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeading(title: "Your selection")
                        if let selection = model.selection {
                            Text(selection.summary).font(.subheadline)
                        } else {
                            Label("Selected activity unavailable", systemImage: "exclamationmark.triangle")
                        }
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .buttonStyle(.plain)
            .disabled(!model.authorized || model.working)
            .accessibilityIdentifier("edit-application")
        }
    }

    private func usageReports(selection: FamilyActivitySelection) -> some View {
        let calendar = Calendar.autoupdatingCurrent
        let today = usageDay
        let tomorrow = calendar.dateInterval(of: .day, for: today)!.end
        let interval = DateInterval(
            start: calendar.startOfDay(for: calendar.date(byAdding: .day, value: -7, to: today)!),
            end: tomorrow)

        return VStack(alignment: .leading, spacing: 4) {
            DeviceActivityReport(.daywellToday, filter: DeviceActivityFilter(
                segment: .daily(during: DateInterval(start: today, end: tomorrow)),
                applications: selection.applicationTokens, categories: selection.categoryTokens,
                webDomains: selection.webDomainTokens))
                .frame(height: selectedUsageHeight * (typeSize.isAccessibilitySize ? 1.65 : 1))
            DeviceActivityReport(.daywellTotalToday, filter: DeviceActivityFilter(
                segment: .daily(during: interval)))
                .frame(height: totalUsageHeight * (typeSize.isAccessibilitySize ? 2.4 : 1))
        }
        // Read-only extension hosts must not capture swipes from the dashboard.
        .allowsHitTesting(false)
        .id(model.snapshot.generation)
        .id(usageDay)
        .id(reportRefreshID)
    }

    private func refreshUsageDay() {
        let today = Calendar.autoupdatingCurrent.startOfDay(for: .now)
        if usageDay != today { usageDay = today }
    }

    private var pendingCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeading(title: "Upcoming changes")
                if let pending = model.snapshot.pendingLimit {
                    Text("Now: " + (model.snapshot.policy.dailyLimitMinutes.map { "\($0) minutes per day" } ?? "No daily limit"))
                        .font(.caption).foregroundStyle(DaywellText.detail)
                    Label(pending.minutes.map { "New limit: \($0) minutes per day" } ?? "Daily limit will be removed",
                          systemImage: "clock.arrow.circlepath")
                    Text("From \(changeLabel(pending.effectiveAfter))")
                        .font(.caption).foregroundStyle(DaywellText.detail)
                }
                if let pending = model.snapshot.pendingWindows {
                    Label("Daily blocks will change", systemImage: "calendar.badge.clock")
                    if pending.windows.isEmpty {
                        Text("Scheduled blocks will be removed.")
                    } else {
                        ForEach(pending.windows) { window in
                            Text("\(timeLabel(window.startMinute)) – \(timeLabel(window.endMinute))")
                                .monospacedDigit()
                        }
                    }
                    Text("From \(changeLabel(pending.effectiveAfter))")
                        .font(.caption).foregroundStyle(DaywellText.detail)
                }
                if let pending = model.snapshot.pendingSelection {
                    Label("Upcoming selection", systemImage: "app.badge")
                    if pending.selection.isEmpty {
                        Text("Your saved selection will be cleared.")
                    } else if let selection = ProtectionEnvironment.selection(from: pending.selection) {
                        Text(selection.summary).font(.caption).foregroundStyle(DaywellText.detail)
                        SelectionRows(selection: selection)
                    } else {
                        Text("Upcoming selection could not be read.")
                    }
                    Text("From \(changeLabel(pending.effectiveAfter))")
                        .font(.caption).foregroundStyle(DaywellText.detail)
                    Group {
                        if !model.authorized {
                            Text("Daywell can’t block anything while Screen Time access is off.")
                        } else if model.hasRules {
                            Text("Your rules still apply to the items you’re removing until then.")
                        } else {
                            Text("No rules are set, so nothing is blocked.")
                        }
                    }
                    .font(.caption).foregroundStyle(DaywellText.detail)
                }
                Button("Cancel all pending changes") { Task { _ = await model.save(.cancelPending) } }
                    .font(.subheadline).disabled(model.working || !model.authorized)
            }
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 8) {
            SupportButton { sheet = .problem }
            Label("No account required.", systemImage: "heart")
                .font(.caption).foregroundStyle(DaywellText.detail)
            Text("iOS lets you bypass protection by uninstalling Daywell or revoking its Screen Time access in Settings.")
                .font(.caption2).foregroundStyle(DaywellText.detail).lineSpacing(3)
        }.padding(.top, 4)
    }
}

enum EditorSheet: String, Identifiable {
    case application, schedule, limit, problem
    var id: String { rawValue }
}
