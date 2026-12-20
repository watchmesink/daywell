import XCTest

@MainActor
class DaywellUITestCase: XCTestCase {
    var app: XCUIApplication!

    func launch(_ scenario: String? = nil, largeText: Bool = false, maximumText: Bool = false) {
        continueAfterFailure = false
        app = XCUIApplication(bundleIdentifier: scenario == nil ? installedBundleID : "dev.glebmelnikov.daywell.storepreview")
        var arguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        if let scenario { arguments += ["--screen", scenario] }
        if maximumText || largeText {
            let size = maximumText ? "UICTContentSizeCategoryAccessibilityXXXL" : "UICTContentSizeCategoryAccessibilityXL"
            arguments += ["-UIPreferredContentSizeCategoryName", size]
        }
        app.launchArguments = arguments
        app.launch()
    }

    func capture(_ name: String) {
        // The app-only snapshot clips rotated simulator windows to portrait.
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    func reveal(_ element: XCUIElement, up: Bool = true, file: StaticString = #filePath, line: UInt = #line) {
        for _ in 0..<7 {
            if element.isHittable { return }
            if up { app.swipeUp() } else { app.swipeDown() }
        }
        XCTAssertTrue(element.isHittable, "Could not reach \(element)", file: file, line: line)
    }

    func tap(_ key: String, up: Bool = true, file: StaticString = #filePath, line: UInt = #line) {
        let button = app.buttons[key].firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: 10), "Missing \(key)", file: file, line: line)
        reveal(button, up: up, file: file, line: line)
        button.tap()
    }

    func text(_ part: String) -> XCUIElement {
        app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] %@", part)).firstMatch
    }

    func assertText(_ part: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(text(part).waitForExistence(timeout: 8), "Missing copy: \(part)", file: file, line: line)
    }

    func chooseTargets() {
        tap("setup-picker")
        tap("Use sample categories")
        assertText("Review your choices")
    }
}

final class SetupTests: DaywellUITestCase {
    // Runs against the actual signed app, including App Group persistence.
    func testRealAppDraftSurvivesRelaunchAndCancellation() {
        launch()
        assertText("Just one more reel")
        capture("01-example")
        tap("setup-start")
        assertText("Why Screen Time")
        capture("02-rules")
        tap("edit-limit")
        tap("limit-15")
        tap("Save")
        XCTAssertTrue(app.buttons["edit-limit"].waitForExistence(timeout: 10))
        XCTAssertEqual(app.buttons["edit-limit"].value as? String, "15 minutes per day")
        tap("add-schedule")
        assertText("Ends the next day")
        capture("03-bedtime")
        tap("Cancel")
        XCTAssertTrue(app.buttons["add-schedule"].waitForExistence(timeout: 5))
        app.terminate()
        app.launch()
        tap("setup-start")
        XCTAssertEqual(app.buttons["edit-limit"].value as? String, "15 minutes per day")
        tap("edit-limit")
        tap("limit-30")
        tap("Save")
        XCTAssertTrue(app.buttons["edit-limit"].waitForExistence(timeout: 10))
        XCTAssertEqual(app.buttons["edit-limit"].value as? String, "30 minutes per day")
    }

    func testRealAppOptionalProblemReport() {
        launch()
        tap("share-problem")
        assertText("Time since device restart")
        capture("04-diagnostics")
        tap("Done")
        XCTAssertTrue(app.buttons["setup-start"].waitForExistence(timeout: 10))
    }

    func testRealAppManualMinuteRangeAndKeyboard() {
        launch()
        tap("setup-start")
        tap("edit-limit")
        let field = app.textFields["limit-minutes"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        // A center tap on this trailing-aligned field places the caret *before*
        // the first digit. Start at the end so deletes replace the full value.
        field.coordinate(withNormalizedOffset: CGVector(dx: 0.99, dy: 0.5)).tap()
        for (string, valid) in [("0", false), ("1", true), ("1440", true), ("1441", false)] {
            let count = (field.value as? String ?? "").count
            field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: count) + string)
            XCTAssertEqual(field.value as? String, string)
            XCTAssertEqual(app.navigationBars.buttons["Save"].isEnabled, valid, "Value \(string)")
            XCTAssertEqual(text("Enter a daily limit").exists, !valid, "Value \(string)")
        }
        capture("13-invalid-minutes")
        tap("Cancel")
        XCTAssertTrue(app.buttons["edit-limit"].waitForExistence(timeout: 10))
        XCTAssertEqual(app.buttons["edit-limit"].value as? String, "30 minutes per day")
    }

    func testRealAppAddRemoveWindowAndPreserveDraft() {
        launch()
        tap("setup-start")
        tap("add-schedule")
        tap("add-window")
        tap("Save")
        XCTAssertTrue(app.buttons["edit-schedule"].waitForExistence(timeout: 10))
        // Form virtualizes offscreen rows. Verify what was actually saved.
        XCTAssertEqual(app.buttons["edit-schedule"].value as? String, "22:00 to 07:00, 12:00 to 13:00")
        tap("edit-schedule")
        tap("Remove window")
        tap("Save")
        XCTAssertTrue(app.buttons["edit-schedule"].waitForExistence(timeout: 10))
        XCTAssertEqual(app.buttons["edit-schedule"].value as? String, "12:00 to 13:00")
        tap("edit-schedule")
        tap("Remove window")
        tap("Save")
        XCTAssertTrue(app.buttons["add-schedule"].waitForExistence(timeout: 10))
    }

    func testRealAppAccessibleSetupAndBack() {
        launch(largeText: true)
        assertText("Just one more reel")
        assertText("Step 1 of 3")
        for (name, time) in [("Instagram", "20 min used"), ("Either app", "10 min left")] {
            let pair = NSPredicate(format: "label CONTAINS[c] %@ AND label CONTAINS[c] %@", name, time)
            XCTAssertTrue(app.descendants(matching: .any).matching(pair).firstMatch.exists,
                          "The accessibility tree must associate \(name) with \(time)")
        }
        assertText("Switch to TikTok")
        capture("05-large-type")
        tap("setup-start")
        assertText("Why Screen Time")
        XCTAssertEqual(app.buttons["edit-limit"].label, "Edit daily limit")
        XCTAssertEqual(app.buttons["edit-limit"].value as? String, "30 minutes per day")
        reveal(app.buttons["setup-continue"])
        capture("06-large-type-permission")
        tap("setup-back", up: false)
        assertText("Just one more reel")
    }

    func testRealAppLandscapePreservesRuleStep() {
        launch()
        tap("setup-start")
        let device = XCUIDevice.shared
        defer { device.orientation = .portrait }
        device.orientation = .landscapeLeft
        assertText("Why Screen Time")
        reveal(app.buttons["setup-continue"])
        let window = app.windows.firstMatch.frame
        XCTAssertGreaterThan(window.width, window.height)
        XCTAssertTrue(window.contains(app.buttons["setup-continue"].frame))
        capture("16-landscape")
        device.orientation = .portrait
        XCTAssertTrue(app.buttons["edit-limit"].waitForExistence(timeout: 10))
        tap("setup-back", up: false)
        assertText("Just one more reel")
    }

    // The following tests use the separate simulator-only sample picker.
    func testExampleToActivationAndEdit() {
        launch("setup")
        tap("setup-start")
        tap("setup-continue")
        assertText("Which app pulls you in")
        capture("07-choose")
        XCTAssertFalse(app.buttons["setup-activate"].exists)
        tap("setup-picker")
        tap("Cancel")
        XCTAssertFalse(app.buttons["setup-activate"].exists)
        chooseTargets()
        assertText("Earlier use today may count")
        capture("08-review")
        tap("edit-limit")
        tap("limit-15")
        tap("Save")
        assertText("shares 15 min a day")
        tap("setup-activate")
        assertText("Daily limit active")
        XCTAssertFalse(app.buttons["setup-start"].exists)
        capture("09-dashboard")
        tap("edit-limit")
        tap("limit-60")
        assertText("15 min now")
        assertText("at 00:00")
        capture("14-delayed-edit")
        tap("Save")
        assertText("Upcoming changes")
        tap("Cancel all pending changes")
        XCTAssertFalse(text("Upcoming changes").exists)
    }

    func testDenialRetryAndDraftWithoutRules() {
        launch("denied")
        tap("setup-start")
        tap("setup-continue")
        assertText("Screen Time access is off")
        capture("10-denial")
        tap("edit-limit", up: false)
        tap("remove-limit")
        assertText("No rules yet")
        tap("setup-continue")
        chooseTargets()
        assertText("Nothing will be blocked until")
        XCTAssertEqual(app.buttons["setup-activate"].label, "Save selection")
        tap("setup-activate")
        assertText("Choose your first rule")
    }

    func testScheduleOnlyBeforeActivation() {
        launch("setup")
        tap("setup-start")
        tap("edit-limit")
        tap("remove-limit")
        tap("add-schedule")
        tap("Save")
        tap("setup-continue")
        chooseTargets()
        assertText("Daily blocks apply")
        XCTAssertFalse(text("Earlier use today may count").exists)
        tap("setup-activate")
        assertText("Next block at")
        XCTAssertTrue(app.buttons["add-limit"].exists)
    }

    func testRevokedAccessDoesNotShowAvailableOrBlockSummary() {
        launch("revoked")
        assertText("Protection needs access")
        XCTAssertFalse(text("Next block at").exists)
        XCTAssertFalse(text("rules active").exists)
        XCTAssertFalse(app.buttons["edit-limit"].isEnabled)
        assertText("Daywell can’t block anything while Screen Time access is off.")
        XCTAssertFalse(text("remain protected").exists)
        XCTAssertFalse(app.buttons["Cancel all pending changes"].isEnabled)
        tap("Continue")
        assertText("Next block at 21:00")
        assertText("Your rules still apply to the items you’re removing until then.")
        XCTAssertFalse(text("Daywell can’t block anything").exists)
        XCTAssertTrue(app.buttons["Cancel all pending changes"].isEnabled)
        capture("11-reconnected")
    }

    func testPendingSelectionWithNoRulesMakesNoProtectionClaim() {
        launch("pending-without-rules")
        assertText("Your saved selection will be cleared.")
        assertText("No rules are set, so nothing is blocked.")
        XCTAssertFalse(text("remain protected").exists)
        XCTAssertFalse(text("rules still apply").exists)
        tap("Cancel all pending changes")
        XCTAssertTrue(text("Upcoming selection").waitForNonExistence(timeout: 5))
    }

    func testExhaustionAndScheduleBothExplained() {
        launch("exhausted")
        assertText("Daily limit reached")
        assertText("resets at midnight")
        assertText("scheduled block also runs until 12:00")
        capture("12-both-blocks")
    }

    func testLargeTypeReviewWithBackAndNoAccidentalActivation() {
        launch("setup", largeText: true)
        tap("setup-start")
        tap("setup-continue")
        chooseTargets()
        reveal(app.buttons["setup-activate"])
        capture("15-large-type-review")
        tap("setup-back", up: false)
        XCTAssertFalse(app.buttons["setup-activate"].exists)
        tap("setup-continue")
        assertText("Review your choices")
        tap("setup-activate")
        assertText("Daily limit active")
    }

    func testFailedActivationKeepsChoicesAndShowsError() {
        launch("failed-save")
        tap("setup-start")
        tap("setup-continue")
        chooseTargets()
        tap("setup-activate")
        assertText("Could not register the test selection")
        XCTAssertTrue(app.buttons["setup-activate"].exists)
        XCTAssertTrue(app.buttons["setup-picker"].exists)
    }
}
