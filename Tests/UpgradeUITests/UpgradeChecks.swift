import XCTest

/// Run each half against its own installed binary via scripts/test-upgrade.sh.
@MainActor
final class UpgradeChecks: XCTestCase {
    private func launch() -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication(bundleIdentifier: installedBundleID)
        app.launchArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launch()
        return app
    }

    private func tap(_ name: String, in app: XCUIApplication) {
        let button = app.buttons[name].firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: 8), "Could not find \(name)")
        for _ in 0..<4 where !button.isHittable { app.swipeUp() }
        XCTAssertTrue(button.isHittable, "Could not reach \(name)")
        button.tap()
    }

    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testSaveDraftIn113() {
        let app = launch()
        tap("Edit", in: app)
        let field = app.textFields["Minutes per day"]
        XCTAssertTrue(field.waitForExistence(timeout: 8))
        XCTAssertEqual(field.value as? String, "30")
        field.coordinate(withNormalizedOffset: CGVector(dx: 0.99, dy: 0.5)).tap()
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 2) + "17")
        XCTAssertEqual(field.value as? String, "17")
        tap("Save", in: app)
        tap("Add daily blocks", in: app)
        tap("Add window", in: app)
        tap("Save", in: app)
        XCTAssertTrue(app.staticTexts["17"].waitForExistence(timeout: 8))
        XCTAssertTrue(app.staticTexts["12:00 – 13:00"].waitForExistence(timeout: 8))
        capture("Before upgrade")
        app.terminate()
    }

    func testSaveDraftIn114() {
        let app = launch()
        tap("setup-start", in: app)
        tap("edit-limit", in: app)
        let field = app.textFields["limit-minutes"]
        XCTAssertTrue(field.waitForExistence(timeout: 8))
        XCTAssertEqual(field.value as? String, "30")
        field.coordinate(withNormalizedOffset: CGVector(dx: 0.99, dy: 0.5)).tap()
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 2) + "17")
        tap("Save", in: app)
        tap("add-schedule", in: app)
        tap("Save", in: app)
        XCTAssertTrue(app.buttons["edit-schedule"].waitForExistence(timeout: 8))
        XCTAssertEqual(app.buttons["edit-limit"].value as? String, "17 minutes per day")
        XCTAssertEqual(app.buttons["edit-schedule"].value as? String, "22:00 to 07:00")
        capture("Before rename")
        app.terminate()
    }

    func testReadDraftAfterUpgrade() {
        let app = launch()
        for pass in 1...2 {
            if pass == 2 { app.launch() }
            tap("setup-start", in: app)
            let limit = app.buttons["edit-limit"]
            XCTAssertTrue(limit.waitForExistence(timeout: 8))
            XCTAssertEqual(limit.value as? String, "17 minutes per day")
            XCTAssertEqual(app.buttons["edit-schedule"].value as? String, expectedSchedule)
            capture("After upgrade, launch \(pass)")
            app.terminate()
        }
    }

    // The sample selection contains placeholders, never Apple's real tokens.
    func testExistingSelectionWithoutAccess() {
        let app = launch()
        let warning = app.staticTexts["Protection needs access"]
        XCTAssertTrue(warning.waitForExistence(timeout: 8))
        XCTAssertFalse(app.buttons["setup-start"].exists)
        XCTAssertFalse(app.staticTexts["RULES ACTIVE"].exists)
        XCTAssertFalse(app.staticTexts["Daily limit reached"].exists)
        XCTAssertTrue(app.buttons["Continue"].isEnabled)
        XCTAssertEqual(app.buttons["edit-limit"].value as? String, "17 minutes per day")
        XCTAssertEqual(app.buttons["edit-schedule"].value as? String, "22:00 to 07:00")
        for key in ["edit-application", "edit-limit", "edit-schedule", "Cancel all pending changes"] {
            XCTAssertTrue(app.buttons[key].exists, key)
            XCTAssertFalse(app.buttons[key].isEnabled, key)
        }
        capture("Saved selection without access")
        app.swipeUp()
        for message in ["New limit: 38 minutes per day", "Scheduled blocks will be removed.",
                        "Your saved selection will be cleared.",
                        "Nothing is blocked while Screen Time access is off."] {
            XCTAssertTrue(app.staticTexts[message].exists, message)
        }
        XCTAssertFalse(app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'remain protected'")).firstMatch.exists)
        capture("Pending changes without access")
        app.terminate()
    }
}
