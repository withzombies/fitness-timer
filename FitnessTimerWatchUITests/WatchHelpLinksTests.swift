import XCTest

final class WatchHelpLinksTests: XCTestCase {
    @MainActor func testSupportAndPrivacyAreReachableFromModeSelection() {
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
        let destinations = [("support", "https://www.aquilon.dev/fittmr/"),
                            ("privacy", "https://www.aquilon.dev/fittmr/privacy/"),
                            ("terms", "https://www.aquilon.dev/fittmr/terms/")]
        for (id, address) in destinations {
            let link = app.descendants(matching: .any).matching(identifier: "help.\(id)").firstMatch
            XCTAssertTrue(link.waitForExistence(timeout: 3))
            if !link.isHittable {
                app.swipeUp()
            }
            XCTAssertTrue(link.isHittable)
            XCTAssertEqual(link.value as? String, address)
        }
    }
}
