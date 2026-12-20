import Foundation

public enum ProtectionCopy {
    public static func allowanceUsed(resetsAt reset: Date?, now: Date = Date(),
                                     calendar: Calendar = .autoupdatingCurrent,
                                     locale: Locale = .autoupdatingCurrent) -> String {
        guard let reset, reset > now else { return "The daily allowance is used." }
        return "Daily limit reached. " + resetTime(resetsAt: reset, now: now, calendar: calendar, locale: locale)
    }

    public static func resetTime(resetsAt reset: Date?, now: Date = Date(),
                                 calendar: Calendar = .autoupdatingCurrent,
                                 locale: Locale = .autoupdatingCurrent) -> String {
        guard let reset, reset > now else { return "Waiting for the next daily reset." }
        if reset == calendar.dateInterval(of: .day, for: now)?.end,
           calendar.component(.hour, from: reset) == 0, calendar.component(.minute, from: reset) == 0 {
            return "Your limit resets at midnight."
        }
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return "Your limit resets on \(formatter.string(from: reset))."
    }
}
