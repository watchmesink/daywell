import DeviceActivity
import SwiftUI

extension DeviceActivityReport.Context {
    static let daywellToday = Self("daywell.today")
    static let daywellTotalToday = Self("daywell.totalToday")
}

// The report is hosted separately. Give captions and status colors the
// same contrast against the grouped backgrounds in both processes.
enum DaywellText {
    static let detail = Color(uiColor: .label).opacity(0.72)
    static let warning = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 1, green: 0.55, blue: 0.51, alpha: 1)
            : UIColor(red: 0.68, green: 0.14, blue: 0.1, alpha: 1)
    })
    static let decrease = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.41, green: 0.85, blue: 0.64, alpha: 1)
            : UIColor(red: 0.06, green: 0.38, blue: 0.24, alpha: 1)
    })
}
