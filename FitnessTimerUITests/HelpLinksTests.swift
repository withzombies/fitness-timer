import XCTest

final class HelpLinksTests: XCTestCase {
    @MainActor func testSupportAndPrivacyAreReachableFromPresets() {
        continueAfterFailure = false
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.buttons["presets.open"].tap()
        let help = app.buttons["help.open"]
        XCTAssertTrue(help.waitForExistence(timeout: 3))
        help.tap()
        let destinations = [("support", "https://www.aquilon.dev/fittmr/"),
                            ("privacy", "https://www.aquilon.dev/fittmr/privacy/"),
                            ("terms", "https://www.aquilon.dev/fittmr/terms/")]
        for (id, address) in destinations {
            let link = app.descendants(matching: .any).matching(identifier: "help.\(id)").firstMatch
            XCTAssertTrue(link.waitForExistence(timeout: 3))
            XCTAssertTrue(link.isHittable)
            XCTAssertEqual(link.value as? String, address)
        }
    }
}
