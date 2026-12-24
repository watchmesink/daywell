import BlockingCore
import SwiftUI
import FamilyControls
import ManagedSettings

// Apple's token labels are rendered remotely; reserve room while they load.
struct SelectionRows: View {
    let selection: FamilyActivitySelection

    var body: some View {
        Group {
            ForEach(selection.orderedApplicationTokens, id: \.self) { token in Label(token) }
            ForEach(selection.orderedCategoryTokens, id: \.self) { token in Label(token) }
            ForEach(selection.orderedWebDomainTokens, id: \.self) { token in Label(token) }
        }
        .labelStyle(.titleAndIcon)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(minHeight: 44)
    }
}

extension BlockingSelection {
    var usesSharedLimit: Bool {
        !categories.isEmpty || applications.count + webDomains.count > 1
    }
}

extension FamilyActivitySelection {
    var usesSharedLimit: Bool {
        !categoryTokens.isEmpty || applicationTokens.count + webDomainTokens.count > 1
    }

    var orderedApplicationTokens: [ApplicationToken] { Self.ordered(applicationTokens) }
    var orderedCategoryTokens: [ActivityCategoryToken] { Self.ordered(categoryTokens) }
    var orderedWebDomainTokens: [WebDomainToken] { Self.ordered(webDomainTokens) }

    private static func ordered<Token: Encodable & Hashable>(_ tokens: Set<Token>) -> [Token] {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        do {
            // Decoding a selection creates fresh Sets with a new iteration order.
            // Sort by the opaque token's persisted bytes, encoding only once per token.
            return try tokens.map { (token: $0, key: try encoder.encode($0)) }
                .sorted { $0.key.lexicographicallyPrecedes($1.key) }
                .map(\.token)
        } catch {
            // Keep every selected item visible if a future token cannot be encoded.
            ProtectionEnvironment.logger.error("Cannot order selected tokens; displaying all selected items.")
            return Array(tokens)
        }
    }

    var summary: String {
        let counts = [(applicationTokens.count, "app", "apps"),
                      (categoryTokens.count, "category", "categories"),
                      (webDomainTokens.count, "website", "websites")]
        let parts = counts.compactMap { count, singular, plural -> String? in
            count == 0 ? nil : "\(count) \(count == 1 ? singular : plural)"
        }
        return parts.isEmpty ? "Nothing selected" : parts.joined(separator: " · ")
    }
}

enum Brand {
    static let oceanNight = Color(red: 11 / 255, green: 8 / 255, blue: 23 / 255)
    static let ink = Color.primary
    static let background = Color(uiColor: .systemGroupedBackground)
    static let card = Color(uiColor: .secondarySystemGroupedBackground)
    static let action = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.62, green: 0.73, blue: 1, alpha: 1)
            : UIColor(red: 0.21, green: 0.28, blue: 0.67, alpha: 1)
    })
    static let sunset = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 1, green: 0.67, blue: 0.45, alpha: 1)
            : UIColor(red: 0.84, green: 0.31, blue: 0.19, alpha: 1)
    })
}

/// Full scene with no side margins; only its top and bottom dissolve into the page.
struct OceanSunsetBackdrop: View {
    var animated = true
    var compact = false

    var body: some View {
        Group {
            if animated {
                OceanSunsetArtwork(contentMode: compact ? .scaleAspectFill : .scaleAspectFit)
                    .mask {
                        LinearGradient(stops: [
                            .init(color: .clear, location: 0),
                            .init(color: .white, location: 0.16),
                            .init(color: .white, location: 0.74),
                            .init(color: .clear, location: 1)
                        ], startPoint: .top, endPoint: .bottom)
                    }
            } else {
                // The launch stills already contain the same top/bottom fade.
                Image("LaunchArtwork").resizable().scaledToFit()
            }
        }
        .aspectRatio(compact ? 3.6 : 2, contentMode: .fit)
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }
}

struct DaywellLoadingView: View {
    var body: some View {
        ZStack {
            Color("LaunchBackground").ignoresSafeArea()
            VStack(spacing: 0) {
                OceanSunsetBackdrop(animated: false)
                VStack(spacing: 24) {
                    Text("App Blocker").font(.system(size: 28, weight: .semibold))
                    ProgressView().tint(Color(uiColor: .label)).accessibilityLabel("Loading your routine")
                }
                .padding(.top, -24)
            }
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity)
        }
        .ignoresSafeArea(.container, edges: .horizontal)
    }
}

struct Card<Content: View>: View {
    var padding: CGFloat = 20
    @ViewBuilder var content: Content
    var body: some View {
        content.padding(padding).frame(maxWidth: .infinity, alignment: .leading)
            .background(Brand.card, in: RoundedRectangle(cornerRadius: 24))
    }
}

struct PrimaryButton: ButtonStyle {
    @Environment(\.isEnabled) private var enabled
    @Environment(\.colorScheme) private var scheme
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.body, design: .rounded, weight: .semibold))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity).padding(.vertical, 17).padding(.horizontal, 12)
            .foregroundStyle(scheme == .dark ? Brand.oceanNight : .white)
            .background(Brand.action.opacity(enabled ? (configuration.isPressed ? 0.7 : 1) : 0.4),
                        in: RoundedRectangle(cornerRadius: 18))
            .contentShape(Rectangle())
            .opacity(enabled ? 1 : 0.6)
    }
}

struct SupportButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label("Share problem", systemImage: "square.and.arrow.up")
                .font(.subheadline).frame(minHeight: 44)
        }
        .accessibilityIdentifier("share-problem")
    }
}

struct SectionHeading: View {
    let title: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Text(typeSize.isAccessibilitySize ? title : title.uppercased())
            .font(.system(.caption, design: .rounded, weight: .bold))
            .tracking(typeSize.isAccessibilitySize ? 0 : 1.5)
            .foregroundStyle(DaywellText.detail)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Keep the action from squeezing a time or a selection into fragments.
struct SummaryActionRow<Content: View>: View {
    let action: String
    @ViewBuilder var content: Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let stacked = typeSize.isAccessibilitySize
        let layout = stacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
        layout {
            content.multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            if !stacked { Spacer(minLength: 0) }
            Text(action).font(.subheadline).foregroundStyle(Brand.action)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
    }
}

struct ErrorMessage: View {
    let message: String
    var body: some View {
        Label(message, systemImage: "exclamationmark.circle.fill")
            .font(.subheadline).foregroundStyle(DaywellText.warning)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16).background(Color.red.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
            .accessibilityIdentifier("protection-error")
    }
}

func timeLabel(_ minute: Int) -> String {
    // Fixed 24-hour labels make midnight and the requested AM/PM windows unambiguous.
    String(format: "%02d:%02d", minute / 60, minute % 60)
}

// Preformat dates so a missing SwiftUI date placeholder never hides a deadline.
// Use the same 24-hour clock throughout the app.
func timeLabel(_ date: Date) -> String {
    let parts = Calendar.autoupdatingCurrent.dateComponents([.hour, .minute], from: date)
    return timeLabel((parts.hour ?? 0) * 60 + (parts.minute ?? 0))
}

func changeLabel(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = .autoupdatingCurrent
    formatter.dateFormat = "EEE, MMM d 'at' HH:mm"
    return formatter.string(from: date)
}
