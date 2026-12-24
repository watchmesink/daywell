import BlockingCore
import FamilyControls
import SwiftUI

struct ApplicationEditor: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var selection = FamilyActivitySelection(includeEntireCategory: true)
    @State private var pickerPresented = false
    @State private var validationError: String?
    @State private var loadedSelection = false
    @State private var confirmRemoval = false

    private var selectionPreview: ProtectionSnapshot? {
        guard let data = try? ProtectionEnvironment.encodedSelection(selection) else { return nil }
        return try? model.snapshot.preview(.selection(data))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Button { pickerPresented = true } label: {
                        Label("Choose apps & websites", systemImage: "app.badge.checkmark")
                    }
                    Text("Expand a category to pick individual apps and websites. Selecting a whole category includes everything in it.")
                        .font(.subheadline).foregroundStyle(DaywellText.detail)
                }
                Section {
                    if selection.isEmpty {
                        Text("Nothing selected").foregroundStyle(DaywellText.detail)
                    } else {
                        SelectionRows(selection: selection)
                    }
                } header: {
                    Text(selection.summary)
                } footer: {
                    Group {
                        if let pending = selectionPreview?.pendingSelection {
                            Text("Additions apply now. Removals take effect \(changeLabel(pending.effectiveAfter)).")
                        } else if model.hasRules {
                            Text("Your rules apply to the whole selection. Adding an app doesn’t reset time already used.")
                        } else {
                            Text("Nothing will be blocked until you add a rule.")
                        }
                    }
                    .foregroundStyle(DaywellText.detail)
                }
                Section("Your rules") {
                    ForEach(model.snapshot.policy.windows) { window in
                        LabeledContent("Every day", value: "\(timeLabel(window.startMinute)) – \(timeLabel(window.endMinute))")
                    }
                    if let minutes = model.snapshot.policy.dailyLimitMinutes {
                        LabeledContent(selection.usesSharedLimit ? "Shared daily limit" : "Daily limit", value: "\(minutes) min")
                    }
                    if !model.hasRules {
                        Text("No rules set").foregroundStyle(DaywellText.detail)
                    }
                }
                if let error = validationError ?? model.error { Section { ErrorMessage(message: error) } }
                if let removal = try? model.snapshot.preview(.selection(.init())).pendingSelection {
                    Section {
                        Button(role: .destructive) { confirmRemoval = true } label: {
                            Text("Remove everything").foregroundStyle(DaywellText.warning)
                        }
                        .disabled(model.working || !model.authorized)
                        .confirmationDialog("Remove everything from your selection?", isPresented: $confirmRemoval,
                                            titleVisibility: .visible) {
                            Button("Schedule removal", role: .destructive) {
                                Task { if await model.save(.selection(.init())) { dismiss() } }
                            }
                        } message: {
                            Text("Your selection will be cleared \(changeLabel(removal.effectiveAfter)). Your rules will be kept.")
                        }
                    } footer: {
                        Text("Removals wait until the daily reset and the end of any block that spans it.")
                            .foregroundStyle(DaywellText.detail)
                    }
                }
            }
            .navigationTitle("Your selection").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { Task { await saveSelection() } }
                        .disabled(model.working || selection.isEmpty || !model.authorized)
                }
            }
            .familyActivityPicker(isPresented: $pickerPresented, selection: $selection)
            .onAppear {
                guard !loadedSelection else { return }
                loadedSelection = true
                model.error = nil
                if let saved = model.editableSelection { selection = saved }
                else { validationError = "Saved selections could not be read. Choose your apps, categories and websites again." }
            }
            .onChange(of: selection) { _, _ in validationError = nil }
        }
        .interactiveDismissDisabled(model.working)
    }

    private func saveSelection() async {
        validationError = nil
        guard !selection.isEmpty else { return }
        do {
            let encoded = try ProtectionEnvironment.encodedSelection(selection)
            if await model.save(.selection(encoded)) { dismiss() }
        } catch { validationError = error.localizedDescription }
    }
}

struct ScheduleEditor: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var windows: [BlockWindow] = []
    @State private var loaded = false

    private var preview: ProtectionSnapshot? { try? model.snapshot.preview(.windows(windows)) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("Blocks repeat every day. An end time before the start time means the block runs overnight.")
                    if let pending = preview?.pendingWindows {
                        Label("Your current blocks stay in place until \(changeLabel(pending.effectiveAfter)).", systemImage: "clock")
                    } else if model.hasSelection, preview != nil {
                        Label("Changes apply when you save.", systemImage: "bolt")
                    } else if !model.hasSelection {
                        Text("Nothing is blocked until you activate protection.").foregroundStyle(DaywellText.detail)
                    }
                }.font(.subheadline)
                ForEach($windows) { $window in
                    Section {
                        DatePicker("From", selection: dateBinding($window.startMinute), displayedComponents: .hourAndMinute)
                        DatePicker("Until", selection: dateBinding($window.endMinute), displayedComponents: .hourAndMinute)
                        if window.durationMinutes < BlockingPolicy.minimumWindowMinutes {
                            Label("Each block must last at least 15 minutes.", systemImage: "exclamationmark.circle")
                                .font(.subheadline).foregroundStyle(DaywellText.warning)
                        } else if window.endMinute < window.startMinute {
                            Text("Ends the next day").font(.caption).foregroundStyle(DaywellText.detail)
                        }
                        Button(role: .destructive) {
                            let id = window.id
                            windows.removeAll { $0.id == id }
                        } label: {
                            Text("Remove window").foregroundStyle(DaywellText.warning)
                        }
                    }
                    .environment(\.timeZone, Self.clock.timeZone)
                }
                Section {
                    Button {
                        let suggested = windows.isEmpty ? (1320, 420) : (720, 780)
                        windows.append(BlockWindow(startMinute: suggested.0, endMinute: suggested.1))
                    } label: {
                        Label("Add window", systemImage: "plus")
                    }
                    .disabled(windows.count >= BlockingPolicy.maximumWindows)
                    .accessibilityIdentifier("add-window")
                } footer: {
                    Text("Up to seven blocks per day. Each must last at least 15 minutes.")
                        .foregroundStyle(DaywellText.detail)
                }
                if windows.count > 1 {
                    Section {
                        Button(role: .destructive) { windows = [] } label: {
                            Text("Remove all blocks").foregroundStyle(DaywellText.warning)
                        }
                    }
                }
                if let error = model.error { Section { ErrorMessage(message: error) } }
            }
            .navigationTitle("Daily blocks").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { Task { if await model.save(.windows(windows)) { dismiss() } } }
                        .disabled(model.working || preview == nil)
                }
            }
            .onAppear {
                guard !loaded else { return }
                loaded = true
                windows = model.snapshot.pendingWindows?.windows ?? model.snapshot.policy.windows
                if windows.isEmpty && model.snapshot.pendingWindows == nil {
                    windows = [BlockWindow(startMinute: 1320, endMinute: 420)]
                }
                model.error = nil
            }
        }
        .interactiveDismissDisabled(model.working)
    }

    // These are recurring wall times. A picker anchored to today's date would
    // change 02:30 to 03:00 on a spring-forward day, including for future days.
    private static let clock: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }()

    private func dateBinding(_ minute: Binding<Int>) -> Binding<Date> {
        Binding {
            Date(timeIntervalSinceReferenceDate: TimeInterval(minute.wrappedValue * 60))
        } set: { date in
            let parts = Self.clock.dateComponents([.hour, .minute], from: date)
            minute.wrappedValue = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        }
    }
}

struct LimitEditor: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var minutes = ""
    @State private var loaded = false
    @FocusState private var editing: Bool

    private var value: Int? {
        guard let value = Int(minutes), BlockingPolicy.dailyLimitRange.contains(value) else { return nil }
        return value
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("Minutes per day") {
                        TextField("30", text: $minutes)
                            .keyboardType(.numberPad).multilineTextAlignment(.trailing)
                            .focused($editing)
                            .accessibilityLabel("Minutes per day").accessibilityIdentifier("limit-minutes")
                    }
                    if value == nil && loaded {
                        Label(RuleError.invalidLimit.localizedDescription, systemImage: "exclamationmark.circle")
                            .font(.subheadline).foregroundStyle(DaywellText.warning).accessibilityIdentifier("invalid-limit")
                    }
                    HStack(spacing: 10) {
                        ForEach([15, 30, 60], id: \.self) { amount in
                            Button {
                                minutes = String(amount)
                                editing = false
                            } label: {
                                Text("\(amount) min").font(.subheadline.weight(.medium))
                                    .frame(maxWidth: .infinity, minHeight: 44)
                                    .background(Brand.action.opacity(value == amount ? 0.18 : 0.06),
                                                in: RoundedRectangle(cornerRadius: 12))
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(value == amount ? .isSelected : [])
                            .accessibilityIdentifier("limit-\(amount)")
                        }
                    }
                } footer: {
                    Text("If you pick several apps or websites, they share this time. When it runs out, iOS blocks everything you picked until the next reset.")
                        .foregroundStyle(DaywellText.detail)
                }
                Section {
                    if let value, let preview = try? model.snapshot.preview(.limit(value)) {
                        if let pending = preview.pendingLimit, let active = preview.policy.dailyLimitMinutes {
                            Label("\(active) min now. \(value) min from \(changeLabel(pending.effectiveAfter)).",
                                  systemImage: "clock")
                        } else if !model.hasSelection {
                            Label("You can change this limit until you activate protection.", systemImage: "slider.horizontal.3")
                        } else if model.snapshot.policy.dailyLimitMinutes == value {
                            Label(model.snapshot.pendingLimit == nil
                                  ? "This is your current limit."
                                  : "Saving this value cancels the upcoming limit change.", systemImage: "clock")
                        } else {
                            Label("Applies now. Time used earlier today may count.", systemImage: "bolt")
                        }
                    }
                    if !model.snapshot.policy.windows.isEmpty {
                        Label("Daily blocks still apply.", systemImage: "moon")
                    }
                }.font(.subheadline)
                if let pending = model.snapshot.pendingLimit, pending.minutes == nil {
                    Section {
                        Text("Removal is scheduled for \(changeLabel(pending.effectiveAfter)).")
                    }
                } else if model.snapshot.policy.dailyLimitMinutes != nil {
                    Section {
                        Button(role: .destructive) {
                            Task { if await model.save(.limit(nil)) { dismiss() } }
                        } label: {
                            Text("Remove daily limit").foregroundStyle(DaywellText.warning)
                        }
                        .disabled(model.working).accessibilityIdentifier("remove-limit")
                    } footer: {
                        if let pending = try? model.snapshot.preview(.limit(nil)).pendingLimit {
                            Text("Removal takes effect \(changeLabel(pending.effectiveAfter)).")
                                .foregroundStyle(DaywellText.detail)
                        } else {
                            Text("You can use daily blocks on their own.")
                                .foregroundStyle(DaywellText.detail)
                        }
                    }
                }
                if let error = model.error { Section { ErrorMessage(message: error) } }
            }
            .navigationTitle("Daily limit").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard let value else { return }
                        Task { if await model.save(.limit(value)) { dismiss() } }
                    }.disabled(model.working || value == nil)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { editing = false }
                }
            }
            .onAppear {
                guard !loaded else { return }
                loaded = true
                minutes = String(model.snapshot.pendingLimit?.minutes ?? model.snapshot.policy.dailyLimitMinutes ?? BlockingPolicy.defaultDailyLimitMinutes)
                model.error = nil
            }
        }
        .interactiveDismissDisabled(model.working)
    }
}
