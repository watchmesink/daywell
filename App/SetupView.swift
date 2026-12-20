import BlockingCore
import FamilyControls
import SwiftUI

/// The example never creates tokens. The only commit is an explicit action
/// after the user has reviewed the selection returned by Apple's picker.
struct SetupView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var sheet: EditorSheet?
    @State private var step: Step = .example
    @State private var started = false
    @State private var selection = FamilyActivitySelection(includeEntireCategory: true)
    @State private var showPicker = false
    @State private var validationError: String?
    @AccessibilityFocusState private var headingFocused: Bool

    private enum Step: Int {
        case example = 1, rules, selection
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                if step == .example {
                    OceanSunsetBackdrop()
                        .frame(maxWidth: 560)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, -32)
                }
                VStack(alignment: .leading, spacing: 16) {
                    progress
                    switch step {
                    case .example: example
                    case .rules: rules
                    case .selection: choose
                    }
                    #if targetEnvironment(simulator)
                    Label("Simulator preview · Blocking requires an iPhone.", systemImage: "iphone")
                        .font(.caption).foregroundStyle(DaywellText.detail)
                    #endif
                    SupportButton { sheet = .problem }
                }
                .frame(maxWidth: 560, alignment: .leading)
                .padding(.horizontal, 22)
                .frame(maxWidth: .infinity)
            }
            .padding(.top, step == .example ? 0 : 12)
            .padding(.bottom, 24)
        }
        .background(Brand.background)
        .id(step)
        .familyActivityPicker(isPresented: $showPicker, selection: $selection)
        .onChange(of: selection) { _, _ in
            validationError = nil
            model.error = nil
        }
        .onChange(of: model.authorized) { _, approved in
            if !approved {
                showPicker = false
                selection = FamilyActivitySelection(includeEntireCategory: true)
                if step == .selection { move(to: .rules) }
            }
        }
        .onAppear {
            guard !started else { return }
            started = true
            // Resume setup after an interruption or a scheduled removal of all
            // targets. Never send an existing selection through the tutorial.
            if model.authorized || model.accessIssue != nil { step = .rules }
        }
    }

    private var progress: some View {
        HStack(spacing: 12) {
            if step != .example {
                Button {
                    move(to: step == .selection ? .rules : .example)
                } label: {
                    Label("Back", systemImage: "chevron.left").font(.subheadline.weight(.medium))
                        .frame(minHeight: 44)
                }
                .accessibilityIdentifier("setup-back")
                .disabled(model.working)
                Spacer()
            }
            HStack(spacing: 5) {
                ForEach(1...3, id: \.self) { index in
                    Capsule().fill(index <= step.rawValue ? Brand.action : Color.secondary.opacity(0.22))
                        .frame(width: 19, height: 5)
                }
            }.accessibilityHidden(true)
            Text("Step \(step.rawValue) of 3")
                .font(.system(.caption, design: .rounded, weight: .semibold)).foregroundStyle(DaywellText.detail)
        }
    }

    private func move(to next: Step) {
        model.error = nil
        validationError = nil
        step = next
        headingFocused = true
    }

    private func title(_ text: String) -> some View {
        Text(text)
            .font(.system(.largeTitle, design: .rounded, weight: .bold)).tracking(-0.9)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            .accessibilityFocused($headingFocused)
    }

    @ViewBuilder private var example: some View {
        VStack(alignment: .leading, spacing: 10) {
            title("Just one more reel?")
            Text("You open Instagram to reply to a friend. Twenty minutes later, you’re still scrolling.")
                .lineSpacing(3)
        }
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeading(title: "Example")
                Text("30 minutes for two apps")
                    .font(.system(.title3, design: .rounded, weight: .semibold))
                GeometryReader { proxy in
                    HStack(spacing: 3) {
                        Capsule().fill(Brand.sunset).frame(width: (proxy.size.width - 3) * 2 / 3)
                        Capsule().fill(Brand.action)
                    }
                }
                .frame(height: 10).accessibilityHidden(true)
                VStack(spacing: 8) {
                    exampleRow("Instagram", "20 min used", Brand.sunset)
                    exampleRow("Either app", "10 min left", Brand.action)
                }
                Divider()
                Text("Switch to TikTok and the clock keeps running. At 30 minutes, Daywell blocks both apps until the daily reset.")
                    .font(.subheadline).foregroundStyle(DaywellText.detail).fixedSize(horizontal: false, vertical: true)
            }
        }
        Button("Set my rules") { move(to: .rules) }
            .buttonStyle(PrimaryButton()).accessibilityIdentifier("setup-start")
    }

    private func exampleRow(_ app: String, _ detail: String, _ color: Color) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Circle().fill(color).frame(width: 9, height: 9).accessibilityHidden(true)
            let stacked = typeSize.isAccessibilitySize
            let layout = stacked
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                : AnyLayout(HStackLayout(spacing: 8))
            layout {
                Text(app)
                if !stacked { Spacer(minLength: 0) }
                Text(detail).fontWeight(.semibold)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .font(.subheadline).monospacedDigit()
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var rules: some View {
        VStack(alignment: .leading, spacing: 10) {
            title("When do you want to stop?")
            Text("Pick a daily limit, block scrolling at bedtime, or use both. You’ll choose the apps next.")
                .lineSpacing(3)
        }
        RulesCard(sheet: $sheet)
        if let message = model.error ?? model.syncError { ErrorMessage(message: message) }
        if !model.authorized {
            VStack(alignment: .leading, spacing: 8) {
                Label("Why Screen Time?", systemImage: "hand.raised").font(.headline)
                Text("Continue opens Apple’s Screen Time request so you can pick apps and Daywell can apply your rules. Your choices stay on this iPhone. Nothing is blocked until you confirm.")
                    .font(.subheadline).foregroundStyle(DaywellText.detail).fixedSize(horizontal: false, vertical: true)
            }
            if let issue = model.accessIssue { ErrorMessage(message: issue) }
        }
        Button {
            Task {
                if !model.authorized { await model.authorize() }
                if model.authorized && !model.loadFailed { move(to: .selection) }
            }
        } label: {
            HStack {
                if model.working { ProgressView().tint(.white) }
                Text("Continue")
            }
        }
        .buttonStyle(PrimaryButton()).disabled(model.working).accessibilityIdentifier("setup-continue")
    }

    @ViewBuilder private var choose: some View {
        VStack(alignment: .leading, spacing: 10) {
            title(selection.isEmpty ? "Which app pulls you in?" : "Review your choices")
            if selection.isEmpty {
                Text("Try the app you open without thinking. In Apple’s picker, expand a category and select Instagram, TikTok or Threads.")
                    .lineSpacing(3)
                Text("Picking a whole category includes everything in it. You can also choose websites.")
                    .font(.subheadline).foregroundStyle(DaywellText.detail)
            }
        }
        if selection.isEmpty {
            Button("Choose apps & websites") { showPicker = true }
                .buttonStyle(PrimaryButton()).accessibilityIdentifier("setup-picker")
        } else {
            Card {
                VStack(alignment: .leading, spacing: 8) {
                    Button { showPicker = true } label: {
                        SummaryActionRow(action: "Change") {
                            Text(selection.summary).font(.headline)
                        }
                    }
                    .accessibilityIdentifier("setup-picker")
                    SelectionRows(selection: selection)
                }
            }
            RulesCard(sheet: $sheet, reviewing: true)
            if model.hasRules {
                VStack(alignment: .leading, spacing: 10) {
                    Label("Before you start", systemImage: "lock").font(.headline)
                    if let minutes = model.snapshot.policy.dailyLimitMinutes {
                        Text("Everything you picked shares \(minutes) min a day. Earlier use today may count, so blocking could start now. Raising or removing the limit waits until the next reset.")
                    }
                    if !model.snapshot.policy.windows.isEmpty {
                        Text("Daily blocks apply at the times you chose. If you’re in a block now, it starts as soon as you confirm.")
                    }
                    Text("There’s no skip button. Removals wait until the next reset and the end of any overnight block.")
                }
                .font(.subheadline).fixedSize(horizontal: false, vertical: true)
            } else {
                Text("Nothing will be blocked until you add a rule.").font(.subheadline)
            }
            if let message = validationError ?? model.error ?? model.syncError {
                ErrorMessage(message: message)
            }
            Button {
                Task {
                    do {
                        let encoded = try ProtectionEnvironment.encodedSelection(selection)
                        guard !encoded.isEmpty else { throw RuleError.invalidSelection }
                        _ = await model.save(.selection(encoded))
                    } catch { validationError = error.localizedDescription }
                }
            } label: {
                HStack {
                    if model.working { ProgressView().tint(.white) }
                    Text(model.hasRules ? "Activate protection" : "Save selection")
                }
            }
            .buttonStyle(PrimaryButton()).disabled(model.working || !model.authorized)
            .accessibilityIdentifier("setup-activate")
        }
    }
}
