import Foundation

/// Usage stays inside the Screen Time report extension. This value only calculates
/// a daily comparison from the durations that Screen Time actually returned.
public struct UsageStatistics: Equatable, Sendable {
    public let todayDuration: TimeInterval?
    public let previousSevenDaysAverage: TimeInterval?

    public var todayLabel: String {
        guard let duration = todayDuration, duration.isFinite, duration >= 0 else { return "—" }
        // 29:31 must not look like the 30-minute threshold. Distinguish a
        // short visit from zero use and both from a missing report.
        if duration > 0 && duration < 60 { return "<1 min" }
        let completeMinutes = (duration / 60).rounded(.down)
        return Duration.seconds(completeMinutes * 60).formatted(.units(allowed: [.hours, .minutes], width: .abbreviated))
    }

    public init(dailyDurations: [Date: TimeInterval], now: Date, calendar: Calendar) {
        let today = calendar.startOfDay(for: now)
        todayDuration = dailyDurations[today]

        let previousDays = (1...7).compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
            .map { calendar.startOfDay(for: $0) }
        let previousDurations = previousDays.compactMap { dailyDurations[$0] }
        // An absent daily segment is unknown, rather than a fabricated zero.
        previousSevenDaysAverage = previousDurations.count == 7
            ? previousDurations.reduce(0, +) / 7
            : nil
    }

    /// A zero baseline has no percentage change unless today is also zero.
    public var percentageChange: Double? {
        guard let todayDuration, let previousSevenDaysAverage else { return nil }
        guard previousSevenDaysAverage > 0 else { return todayDuration == 0 ? 0 : nil }
        return (todayDuration / previousSevenDaysAverage - 1) * 100
    }
}
