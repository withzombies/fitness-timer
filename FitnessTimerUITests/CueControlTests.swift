import XCTest

final class CueControlTests: XCTestCase {
    @MainActor func testHapticsAndSoundToggleIndependently() {
        let app = XCUIApplication.withCleanStore()
        app.launchArguments.append("-assumeHapticHardware")
        app.launch()
        let haptics = app.buttons["haptics.toggle"]
        let sound = app.buttons["sound.toggle"]
        XCTAssertTrue(haptics.waitForExistence(timeout: 5))
        XCTAssertTrue(haptics.isHittable)
        XCTAssertEqual(haptics.label, "Haptics")
        XCTAssertEqual(haptics.value as? String, "On")
        haptics.tap()
        XCTAssertEqual(haptics.value as? String, "Off")
        XCTAssertEqual(sound.label, "Mute sound")
        sound.tap()
        XCTAssertEqual(sound.label, "Enable sound")
        XCTAssertEqual(haptics.value as? String, "Off")
        app.buttons["timer.start"].tap()
        expectation(for: NSPredicate(format: "value == %@", "Work"), evaluatedWith: app.staticTexts["timer.phase"])
        waitForExpectations(timeout: 8)
        XCTAssertTrue(haptics.isHittable)
        haptics.tap()
        XCTAssertEqual(haptics.value as? String, "On")
        XCTAssertEqual(sound.label, "Enable sound")
        app.buttons["timer.reset"].tap()
    }

    @MainActor func testCueControlsStayReachableAtAccessibilityTextSizes() {
        let app = XCUIApplication.withCleanStore()
        app.launchArguments += ["-assumeHapticHardware",
                                "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        let haptics = app.buttons["haptics.toggle"]
        XCTAssertTrue(haptics.waitForExistence(timeout: 5))
        XCTAssertTrue(haptics.isHittable)
        XCTAssertTrue(app.buttons["sound.toggle"].isHittable)
        haptics.tap()
        XCTAssertEqual(haptics.value as? String, "Off")
    }

    /// Simulators have no haptic hardware, so the real capability check hides the control.
    @MainActor func testHapticsControlIsHiddenWithoutHapticHardware() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        XCTAssertTrue(app.buttons["sound.toggle"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["haptics.toggle"].exists)
    }
}
