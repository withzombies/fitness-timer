import XCTest

final class WatchHelpLinksTests: XCTestCase {
    @MainActor func testAboutSupportAndPrivacyAreReachableFromModeSelection() {
        continueAfterFailure = false
        let app = XCUIApplication.withCleanStore()
        app.launch()
        XCTAssertTrue(app.buttons["mode.emom"].waitForExistence(timeout: 5))
        let help = app.buttons["help.open"]
        for _ in 0 ..< 3 where !help.exists || !help.isHittable {
            app.collectionViews.firstMatch.swipeUp()
        }
        XCTAssertTrue(help.waitForExistence(timeout: 3))
        XCTAssertTrue(help.isHittable)
        help.tap()
        XCTAssertTrue(app.descendants(matching: .any)["help.about"].waitForExistence(timeout: 3))
        // watchOS opens no mail: links, and a watch cannot mirror its screen.
        XCTAssertFalse(app.descendants(matching: .any)["help.feedback"].exists)
        XCTAssertFalse(app.descendants(matching: .any)["help.tv"].exists)
        let destinations = [("support", "https://www.aquilon.dev/fittmr/"),
                            ("privacy", "https://www.aquilon.dev/fittmr/privacy/"),
                            ("terms", "https://www.aquilon.dev/fittmr/terms/")]
        for (id, address) in destinations {
            let link = app.descendants(matching: .any).matching(identifier: "help.\(id)").firstMatch
            // The About text comes first, and the lazy list creates the links only as they scroll into view.
            for _ in 0 ..< 4 where !link.exists || !link.isHittable {
                app.swipeUp()
            }
            XCTAssertTrue(link.waitForExistence(timeout: 3))
            XCTAssertTrue(link.isHittable)
            XCTAssertEqual(link.value as? String, address)
        }
    }
}
