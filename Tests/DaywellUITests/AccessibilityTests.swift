#if DAYWELL_ACCESSIBILITY_AUDIT
import XCTest

// Run separately from the functional tests. Keep all findings, including
// system controls, in the result bundle for inspection alongside the captures.
final class AccessibilityTests: DaywellUITestCase {
    private func audit(_ name: String) throws {
        capture("AX-\(name)")
        print("DAYWELL-AX start \(name)")
        continueAfterFailure = true
        defer { continueAfterFailure = false }
        try app.performAccessibilityAudit(for: .all) { issue in
            let element = issue.element
            let label = element?.exists == true ? element?.label : nil
            print("DAYWELL-AX problem \(name) \(issue.auditType.rawValue): \(issue.compactDescription) [\(label ?? "unknown")] \(issue.detailedDescription)")
            return false
        }
        print("DAYWELL-AX finish \(name)")
    }

    func testAuditRealSetup() throws {
        launch()
        assertText("Just one more reel")
        try audit("intro")
        tap("setup-start")
        assertText("Why Screen Time")
        try audit("rules")
        tap("edit-limit")
        XCTAssertTrue(app.textFields["limit-minutes"].waitForExistence(timeout: 8))
        try audit("limit")
        tap("Cancel")
        tap("add-schedule")
        assertText("Ends the next day")
        try audit("blocks")
        tap("Cancel")
        reveal(app.buttons["setup-continue"])
        try audit("permission")
    }

    func testAuditSelectionAndDashboard() throws {
        launch("setup")
        tap("setup-start")
        tap("setup-continue")
        assertText("What do you open without thinking?")
        try audit("choose")
        chooseTargets()
        try audit("review")
        reveal(app.buttons["setup-activate"])
        try audit("confirmation")
        tap("setup-activate")
        assertText("Daily limit active")
        try audit("dashboard")
        reveal(app.buttons["share-problem"])
        try audit("dashboard-bottom")
    }

    private func readDown(_ name: String, maxPages: Int, stop: XCUIElement) {
        for step in 1...maxPages {
            capture("XXXL-\(name)-\(step)")
            if stop.isHittable && stop.frame.maxY <= app.frame.maxY - 5 { return }
            let start = app.coordinate(withNormalizedOffset: .init(dx: 0.6, dy: 0.83))
            let end = app.coordinate(withNormalizedOffset: .init(dx: 0.6, dy: 0.29))
            start.press(forDuration: 0.08, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.15)
        }
        XCTAssertTrue(stop.isHittable, "Could not reach \(stop) at maximum text size")
    }

    func testLargestType() {
        launch(maximumText: true)
        assertText("Just one more reel")
        readDown("intro", maxPages: 9, stop: app.buttons["setup-start"])
        tap("setup-start")
        assertText("Why Screen Time")
        readDown("rules", maxPages: 6, stop: app.buttons["edit-limit"])
        tap("edit-limit")
        XCTAssertTrue(app.textFields["limit-minutes"].waitForExistence(timeout: 8))
        readDown("editor", maxPages: 7, stop: app.buttons["remove-limit"])
        tap("Cancel")
        tap("add-schedule")
        XCTAssertTrue(app.navigationBars["Daily blocks"].waitForExistence(timeout: 8))
        readDown("schedule", maxPages: 7, stop: app.buttons["add-window"])
        tap("Cancel")
    }

    func testLargestTypeDashboard() {
        launch("dashboard", maximumText: true)
        assertText("Next block at")
        readDown("dashboard", maxPages: 14, stop: app.buttons["share-problem"])
        XCTAssertTrue(app.buttons["share-problem"].isHittable)
        XCTAssertEqual(app.buttons["edit-schedule"].value as? String, "06:00 to 08:00, 21:00 to 00:00")
    }
}
#endif
