import BlockingCore
import Foundation
import XCTest

final class ReleaseRegressionTests: XCTestCase {
    private let afternoon = date("2026-10-08 14:00:00")
    private let night = date("2026-10-09 01:00:00")
    private let morning = date("2026-10-09 07:00:00")

    private func overnight() -> ProtectionSnapshot {
        var state = activeSnapshot(at: afternoon)
        state.policy.windows = [BlockWindow(startMinute: 1320, endMinute: 420)]
        return state
    }

    func testResavingUnchangedOvernightRemovalAfterMidnightKeepsPromisedTime() throws {
        var state = overnight()
        let edit = RuleEdit.selection(.init(applications: [anotherApp]))
        try state.apply(edit, at: afternoon, calendar: calendar())
        XCTAssertEqual(state.pendingSelection?.effectiveAfter, morning)
        try state.apply(edit, at: night, calendar: calendar())
        XCTAssertEqual(state.pendingSelection?.effectiveAfter, morning)
        state.advance(to: morning, calendar: calendar())
        XCTAssertEqual(state.policy.selection.applications, [anotherApp])
        XCTAssertNil(state.pendingSelection)
    }

    func testResavingQueuedScheduleAfterMidnightDoesNotAddAnExtraDay() throws {
        var state = overnight()
        let edit = RuleEdit.windows([])
        try state.apply(edit, at: afternoon, calendar: calendar())
        XCTAssertEqual(state.pendingWindows?.effectiveAfter, morning)
        try state.apply(edit, at: night, calendar: calendar())
        XCTAssertEqual(state.pendingWindows?.effectiveAfter, morning)
        state.advance(to: morning, calendar: calendar())
        XCTAssertTrue(state.policy.windows.isEmpty)
    }

    func testDifferentOvernightEditStillProtectsNewCommitments() throws {
        var state = overnight()
        try state.apply(.selection(.init(applications: [anotherApp])), at: afternoon, calendar: calendar())
        try state.apply(.selection(.init()), at: night, calendar: calendar())
        XCTAssertEqual(state.pendingSelection?.effectiveAfter, date("2026-10-10 07:00:00"))
        state.advance(to: morning, calendar: calendar())
        XCTAssertEqual(state.policy.selection.applications.count, 2)
    }

    func testFirstSelectionAfterTravelUsesLocalDayForPreviouslyUnprotectedDraft() throws {
        var draft = ProtectionSnapshot()
        let local = calendar("Asia/Tokyo")
        try draft.apply(.limit(15), at: afternoon, calendar: calendar())
        let arrived = afternoon.addingTimeInterval(6 * 3600)
        try draft.apply(.selection(.init(applications: [selectedApp])), at: arrived, calendar: local)
        let cycle = try XCTUnwrap(draft.currentCycle(at: arrived))
        XCTAssertEqual(cycle.timeZoneIdentifier, local.timeZone.identifier)
        XCTAssertEqual(cycle.start, local.startOfDay(for: arrived))
        XCTAssertEqual(cycle.end, date("2026-10-10 00:00:00", zone: "Asia/Tokyo"))
    }

    func testMidnightClockJumpDoesNotDelayResetOrOverlapBudgetMonitors() throws {
        // São Paulo skipped 00:00 to 00:59 on this date.
        let zone = "America/Sao_Paulo"
        let cal = calendar(zone)
        let now = date("2018-11-04 10:00:00", zone: zone)
        var state = ProtectionSnapshot()
        try state.apply(.selection(.init(applications: [selectedApp])), at: now, calendar: cal)
        XCTAssertEqual(state.cycles[0].start, date("2018-11-04 01:00:00", zone: zone))
        XCTAssertEqual(state.cycles[0].end, date("2018-11-05 00:00:00", zone: zone))
        XCTAssertEqual(state.cycles[0].end, state.cycles[1].start)
        XCTAssertEqual(state.cycles[0].end.timeIntervalSince(state.cycles[0].start), 23 * 3600)
    }

    func testSkippedMidnightDoesNotBreakSevenDayComparison() {
        let zone = "America/Sao_Paulo"
        let cal = calendar(zone)
        let now = date("2018-11-04 10:00:00", zone: zone)
        let durations = Dictionary(uniqueKeysWithValues: (1...7).map {
            (cal.startOfDay(for: cal.date(byAdding: .day, value: -$0, to: now)!), 3600.0)
        })
        let usage = UsageStatistics(dailyDurations: durations, now: now, calendar: cal)
        XCTAssertEqual(usage.previousSevenDaysAverage, 3600)
    }

    func testSkippedMidnightIsNotDescribedAsMidnight() {
        let zone = "America/Sao_Paulo"
        let cal = calendar(zone)
        let now = date("2018-11-03 14:00:00", zone: zone)
        let reset = date("2018-11-04 01:00:00", zone: zone)
        let message = ProtectionCopy.allowanceUsed(resetsAt: reset, now: now, calendar: cal,
                                                   locale: Locale(identifier: "en_US_POSIX"))
        XCTAssertFalse(message.contains("midnight"))
        XCTAssertTrue(message.contains("1:00"))
    }

    func testBlocksStartingOrEndingInSkippedMidnightUseFirstAvailableMinute() throws {
        let zone = "America/Sao_Paulo"
        let cal = calendar(zone)
        let yesterday = date("2018-11-03 22:30:00", zone: zone)
        let jump = date("2018-11-04 01:00:00", zone: zone)
        let end = date("2018-11-04 02:00:00", zone: zone)
        let untilMidnight = BlockWindow(startMinute: 1320, endMinute: 0)
        let fromMidnight = BlockWindow(startMinute: 0, endMinute: 120)
        XCTAssertEqual(untilMidnight.interval(startingOn: yesterday, calendar: cal)?.end, jump)
        XCTAssertEqual(fromMidnight.interval(startingOn: jump, calendar: cal), DateInterval(start: jump, end: end))
        let selection = BlockingPolicy(applications: [selectedApp], windows: [untilMidnight])
        XCTAssertFalse(selection.scheduleIsActive(at: jump, calendar: cal))
        XCTAssertEqual(selection.nextScheduleTransition(after: yesterday, calendar: cal), jump)
    }

    func testUnreadableStoreCannotBeReplacedByEditingDefaults() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let repository = try StateRepository(directory: directory)
        defer { try? FileManager.default.removeItem(at: directory) }
        let file = directory.appendingPathComponent("protection-v1.json")
        let bytes = Data("{\"schemaVersion\":3,\"active\":".utf8)
        try bytes.write(to: file)
        XCTAssertThrowsError(try repository.read())
        XCTAssertThrowsError(try repository.update { $0 = ProtectionDocument() })
        XCTAssertEqual(try Data(contentsOf: file), bytes)
    }
}

extension ReleaseRegressionTests {
    func testReportDistinguishesMissingZeroAndSubminuteWithoutRoundingUp() {
        let cal = calendar()
        func label(_ duration: Double?) -> String {
            let days = duration.map { [cal.startOfDay(for: afternoon): $0] } ?? [:]
            return UsageStatistics(dailyDurations: days, now: afternoon, calendar: cal).todayLabel
        }
        XCTAssertEqual(label(nil), "—")
        XCTAssertTrue(label(0).contains("0"))
        XCTAssertEqual(label(0.1), "<1 min")
        XCTAssertEqual(label(59.99), "<1 min")
        XCTAssertTrue(label(60).contains("1"))
        XCTAssertEqual(label(29 * 60 + 59.99), label(29 * 60))
        XCTAssertNotEqual(label(29 * 60 + 59.99), label(30 * 60))
        XCTAssertEqual(label(60 * 60 - 0.1), label(59 * 60))
    }

    func testEditorPreviewsDoNotAlterProtectionAndMatchSavedPolicy() throws {
        let cal = calendar()
        let edits: [RuleEdit] = [.limit(1), .limit(1440), .limit(nil), .selection(.init()),
            .selection(.init(categories: [selectedCategory])), .windows([]), .cancelPending]
        for edit in edits {
            var state = overnight()
            let saved = state
            let preview = try state.preview(edit, at: afternoon, calendar: cal)
            XCTAssertEqual(state, saved)
            try state.apply(edit, at: afternoon, calendar: cal)
            XCTAssertEqual(state, preview)
        }
        XCTAssertThrowsError(try overnight().preview(.limit(0), at: afternoon, calendar: cal))
        XCTAssertThrowsError(try overnight().preview(.limit(1441), at: afternoon, calendar: cal))
        XCTAssertThrowsError(try overnight().preview(.windows([BlockWindow(startMinute: 1430, endMinute: 4)]), at: afternoon, calendar: cal))
        XCTAssertNoThrow(try overnight().preview(.windows([BlockWindow(startMinute: 1430, endMinute: 5)]), at: afternoon, calendar: cal))
    }

    func testSetupWithNoRuleOnlySavesSelectionAndCanBeActivatedLater() throws {
        var state = ProtectionSnapshot()
        let cal = calendar()
        try state.apply(.limit(nil), at: afternoon, calendar: cal)
        try state.apply(.selection(.init(applications: [selectedApp, anotherApp])), at: afternoon, calendar: cal)
        XCTAssertTrue(MonitorSpec.plan(for: state).isEmpty)
        XCTAssertFalse(state.decision(at: afternoon, calendar: cal).isBlocked)
        try state.apply(.limit(15), at: afternoon, calendar: cal)
        XCTAssertEqual(state.policy.dailyLimitMinutes, 15)
        XCTAssertNil(state.pendingLimit)
        XCTAssertEqual(MonitorSpec.plan(for: state).count, 3)
    }
}
