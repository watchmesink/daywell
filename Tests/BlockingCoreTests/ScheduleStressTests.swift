import BlockingCore
import Foundation
import XCTest

/// A minute-by-minute oracle independent of Calendar date matching. Run on a
/// regular UTC day. DST, zone changes and unusual midnights have separate tests.
final class ScheduleStressTests: XCTestCase {
    private struct Generator {
        var seed: UInt64 = 114
        mutating func next(_ upper: Int) -> Int {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return Int((seed >> 32) % UInt64(upper))
        }
        mutating func windows() -> [BlockWindow] {
            var result: [BlockWindow] = []
            for _ in 0..<next(8) {
                let start = next(1440)
                let end = (start + next(1425) + 15) % 1440
                result.append(BlockWindow(startMinute: start, endMinute: end))
            }
            return result
        }
    }

    private func blocked(_ minute: Int, by windows: [BlockWindow]) -> Bool {
        windows.contains { window in
            if window.startMinute < window.endMinute {
                return minute >= window.startMinute && minute < window.endMinute
            }
            return minute >= window.startMinute || minute < window.endMinute
        }
    }

    func testSchedulesMatchIndependentMinuteOracleAndMonotonicEdits() throws {
        let samples = Int(ProcessInfo.processInfo.environment["DAYWELL_SCHEDULE_SAMPLES"] ?? "") ?? 128
        let cal = calendar("UTC")
        let midnight = date("2026-10-08 00:00:00", zone: "UTC")
        var generator = Generator()
        for i in 0..<samples {
            let windows = generator.windows()
            let replacement = generator.windows()
            let minute = generator.next(1440)
            let now = midnight.addingTimeInterval(Double(minute * 60 + generator.next(60)))
            var state = ProtectionSnapshot()
            state.policy = BlockingPolicy(applications: [selectedApp], windows: windows)
            state.advance(to: now, calendar: cal)
            let policy = state.policy
            try policy.validate()
            let active = blocked(minute, by: windows)
            XCTAssertEqual(policy.scheduleIsActive(at: now, calendar: cal), active, "Sample \(i)")
            let change = (1...1440).first { blocked((minute + $0) % 1440, by: windows) != active }
            let expected = change.map { midnight.addingTimeInterval(Double((minute + $0) * 60)) }
            XCTAssertEqual(policy.nextScheduleTransition(after: now, calendar: cal), expected, "Sample \(i)")

            let spendsLessTimeBlocked = (0..<1440).contains {
                blocked($0, by: windows) && !blocked($0, by: replacement)
            }
            let edit = RuleEdit.windows(replacement)
            let preview = try state.preview(edit, at: now, calendar: cal)
            XCTAssertEqual(state.policy, policy)
            try state.apply(edit, at: now, calendar: cal)
            XCTAssertEqual(preview, state, "Sample \(i)")
            XCTAssertEqual(state.pendingWindows != nil, spendsLessTimeBlocked, "Sample \(i)")
            XCTAssertEqual(state.policy.windows, spendsLessTimeBlocked ? windows : replacement, "Sample \(i)")
            XCTAssertLessThanOrEqual(MonitorSpec.plan(for: state).count, 10)
            if let pending = state.pendingWindows {
                let justBefore = pending.effectiveAfter.addingTimeInterval(-1)
                state.advance(to: justBefore, calendar: cal)
                XCTAssertEqual(state.policy.windows, windows)
                state.advance(to: pending.effectiveAfter, calendar: cal)
                XCTAssertEqual(state.policy.windows, replacement)
                XCTAssertNil(state.pendingWindows)
            }
        }
        print("Verified \(samples) deterministic schedule and edit scenarios, seed 114")
    }

    func testAllTimeZonesThroughTheYearHaveContiguousLocalDays() {
        let zones = TimeZone.knownTimeZoneIdentifiers
        let dates = ["2026-01-01", "2026-03-08", "2026-03-29", "2026-04-05", "2026-09-06",
                     "2026-10-04", "2026-10-25", "2026-11-01"].map { date($0 + " 12:00:00", zone: "UTC") }
        for zone in zones {
            let cal = calendar(zone)
            for now in dates {
                let cycle = BudgetCycle(containing: now, calendar: cal)
                let next = BudgetCycle(containing: cycle.end, calendar: cal)
                XCTAssertLessThanOrEqual(cycle.start, now, zone)
                XCTAssertGreaterThan(cycle.end, now, zone)
                XCTAssertEqual(cycle.end, next.start, zone)
                XCTAssertFalse(cal.isDate(cycle.start, inSameDayAs: next.start), zone)
                XCTAssertTrue(cal.isDate(cycle.start, inSameDayAs: cycle.end.addingTimeInterval(-1)), zone)
            }
        }
        print("Verified \(zones.count * dates.count) local day boundaries in \(zones.count) time zones")
    }
}
