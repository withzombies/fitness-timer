import XCTest

/// The setup screen keeps START at the full content width, puts presets, haptics and sound in a row above the mode
/// picker, and fills the window height on every phone, including the 375-point iPhone 13 mini.
final class SetupLayoutTests: XCTestCase {
    private let modes = ["emom", "amrap", "rest", "intervals"]

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor func testStartSpansTheModePickerAndTheToolbarSitsAboveIt() {
        let app = XCUIApplication.withCleanStore()
        app.launchArguments.append("-assumeHapticHardware")
        app.launch()
        let start = app.buttons["timer.start"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        for mode in modes {
            app.buttons["mode.\(mode)"].tap()
            let first = app.buttons["mode.emom"].frame
            let last = app.buttons["mode.intervals"].frame
            XCTAssertLessThanOrEqual(start.frame.minX, first.minX, "START \(start.frame) is narrower than the picker")
            XCTAssertGreaterThanOrEqual(start.frame.maxX, last.maxX, "START \(start.frame) is narrower than the picker")
            for identifier in ["presets.open", "help.open", "haptics.toggle", "sound.toggle"] {
                let button = app.buttons[identifier]
                assertVisible(button, in: app)
                XCTAssertLessThanOrEqual(button.frame.maxY, first.minY, "\(identifier) is not above the mode picker")
            }
        }
    }

    @MainActor func testSetupFillsTheWindowHeight() {
        let app = XCUIApplication.withCleanStore()
        app.launchArguments.append("-assumeHapticHardware")
        app.launch()
        let start = app.buttons["timer.start"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        let viewport = app.scrollViews.firstMatch.frame
        for mode in modes {
            app.buttons["mode.\(mode)"].tap()
            // The scroll view spans the safe areas: allow the home indicator or status bar plus 16 points of padding.
            XCTAssertLessThanOrEqual(viewport.maxY - start.frame.maxY, 60,
                                     "START \(start.frame) floats above the bottom of \(viewport) in \(mode)")
            XCTAssertLessThanOrEqual(app.buttons["presets.open"].frame.minY - viewport.minY, 80,
                                     "The toolbar floats below the top of \(viewport) in \(mode)")
        }
    }
}
