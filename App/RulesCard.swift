import BlockingCore
import SwiftUI

struct RulesCard: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var sheet: EditorSheet?
    // At review time the picker's draft has not been saved in the model yet.
    var reviewSharesLimit: Bool?
    private var reviewing: Bool { reviewSharesLimit != nil }

    var body: some View {
        let policy = model.snapshot.policy
        let shared = reviewSharesLimit ?? policy.selection.usesSharedLimit
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                if let minutes = policy.dailyLimitMinutes {
                    editButton(.limit, label: "Edit daily limit") {
                        VStack(alignment: .leading, spacing: 6) {
                            SectionHeading(title: shared ? "Shared daily limit" : "Daily limit")
                            Text("\(minutes) min / day")
                                .font(.system(.title2, design: .rounded, weight: .semibold)).monospacedDigit()
                        }
                    }
                    if let pending = model.snapshot.pendingLimit {
                        let amount = pending.minutes.map { "\($0) min / day" } ?? "No daily limit"
                        Text("\(amount) from \(changeLabel(pending.effectiveAfter))")
                            .font(.footnote).foregroundStyle(Brand.action)
                    }
                    if !reviewing {
                        let explanation = shared ? "Time adds up across your selection. " : ""
                        Text(model.hasSelection
                             ? "\(explanation)Increasing or removing the limit waits until the next reset."
                             : "Tap Edit to enter your own number of minutes or remove the limit. If you pick several apps, they share this time.")
                            .font(.subheadline).foregroundStyle(DaywellText.detail)
                    }
                } else {
                    addButton(.limit, title: "Add a daily limit")
                }
                Divider()
                if policy.windows.isEmpty {
                    addButton(.schedule, title: "Add daily blocks")
                } else {
                    editButton(.schedule, label: "Edit daily blocks") {
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeading(title: "Daily blocks")
                            ForEach(policy.windows) { window in
                                let start = timeLabel(window.startMinute)
                                let end = timeLabel(window.endMinute)
                                Group {
                                    if typeSize.isAccessibilitySize {
                                        Text("\(start)\nto \(end)")
                                    } else {
                                        Label("\(start) – \(end)",
                                              systemImage: window.startMinute < 720 ? "sun.max" : "moon")
                                    }
                                }
                                .font(.system(.body, design: .rounded, weight: .semibold)).monospacedDigit()
                            }
                        }
                    }
                    if let pending = model.snapshot.pendingWindows {
                        Text("Changes from \(changeLabel(pending.effectiveAfter))")
                            .font(.footnote).foregroundStyle(Brand.action)
                    }
                }
                if !model.hasRules && !reviewing {
                    Text("No rules yet. You can save a selection without blocking anything.")
                        .font(.subheadline).foregroundStyle(DaywellText.detail)
                }
            }
            .disabled((model.hasSelection && !model.authorized) || model.working)
        }
    }

    private func editButton<Content: View>(_ editor: EditorSheet, label: String,
                                           @ViewBuilder content: () -> Content) -> some View {
        Button { sheet = editor } label: {
            SummaryActionRow(action: "Edit") { content() }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityValue(editor == .limit
            ? "\(model.snapshot.policy.dailyLimitMinutes ?? 0) minutes per day"
            : model.snapshot.policy.windows.map { "\(timeLabel($0.startMinute)) to \(timeLabel($0.endMinute))" }.joined(separator: ", "))
        .accessibilityIdentifier("edit-\(editor.rawValue)")
    }

    private func addButton(_ editor: EditorSheet, title: String) -> some View {
        Button { sheet = editor } label: {
            Label(title, systemImage: "plus.circle").font(.body.weight(.medium))
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading).contentShape(Rectangle())
        }
        .foregroundStyle(Brand.action)
        .accessibilityIdentifier("add-\(editor.rawValue)")
    }
}
