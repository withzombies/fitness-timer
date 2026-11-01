import XCTest

final class HelpLinksTests: XCTestCase {
    @MainActor func testAboutFeedbackTVAndPrivacyAreReachableFromSetup() {
        continueAfterFailure = false
        let app = XCUIApplication.withCleanStore()
        app.launch()
        let help = app.buttons["help.open"]
        XCTAssertTrue(help.waitForExistence(timeout: 5))
        help.tap()
        for id in ["about", "version", "email", "tv"] {
            let element = app.descendants(matching: .any).matching(identifier: "help.\(id)").firstMatch
            XCTAssertTrue(element.waitForExistence(timeout: 3), "help.\(id) is missing")
        }
        let destinations = [("feedback", "ryan@aquilon.dev"),
                            ("support", "https://www.aquilon.dev/fittmr/"),
                            ("privacy", "https://www.aquilon.dev/fittmr/privacy/"),
                            ("terms", "https://www.aquilon.dev/fittmr/terms/")]
        for (id, address) in destinations {
            let link = app.descendants(matching: .any).matching(identifier: "help.\(id)").firstMatch
            XCTAssertTrue(link.waitForExistence(timeout: 3))
            if !link.isHittable {
                app.swipeUp()
            }
            XCTAssertTrue(link.isHittable, "help.\(id) is not hittable")
            XCTAssertEqual(link.value as? String, address)
        }
        capture(app, "help-en")
        app.buttons["help.done"].tap()
        XCTAssertTrue(app.buttons["timer.start"].waitForExistence(timeout: 3))
    }

    /// The TV steps name the controls as German iOS does, so people can find them in Control Center.
    @MainActor func testGermanHelpUsesTheSystemControlNames() {
        continueAfterFailure = false
        let app = XCUIApplication.withCleanStore(language: "de", locale: "de_DE")
        app.launch()
        let help = app.buttons["help.open"]
        XCTAssertTrue(help.waitForExistence(timeout: 5))
        XCTAssertEqual(help.label, "Hilfe und Datenschutz")
        help.tap()
        let about = app.staticTexts["help.about"]
        XCTAssertTrue(about.waitForExistence(timeout: 3))
        XCTAssertTrue(about.label.hasPrefix("FIT TMR ist ein schlichter Timer"), about.label)
        let television = app.staticTexts["help.tv"]
        XCTAssertTrue(television.waitForExistence(timeout: 3))
        XCTAssertTrue(television.label.contains("Kontrollzentrum"), television.label)
        XCTAssertTrue(television.label.contains("Bildschirmsynchronisierung"), television.label)
        XCTAssertEqual(app.descendants(matching: .any)["help.feedback"].label, "Feedback senden")
        capture(app, "help-de")
    }

    @MainActor func testPresetsNoLongerHoldTheHelpButton() {
        continueAfterFailure = false
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.buttons["presets.open"].tap()
        XCTAssertTrue(app.buttons["presets.done"].waitForExistence(timeout: 3))
        // The setup button stays in the tree under the sheet; the setup screen hides its navigation bar, so a Help
        // button in a navigation bar would be the old Presets one.
        XCTAssertTrue(app.navigationBars.buttons["presets.done"].exists)
        XCTAssertFalse(app.navigationBars.buttons["help.open"].exists)
    }

    @MainActor private func capture(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
