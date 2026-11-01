import XCTest

/// Longer translations must not push controls off screen or squeeze button titles.
/// `-NSDoubleLocalizedStrings YES` doubles every localized string, like Xcode's double-length pseudolanguage,
/// so these checks cover languages that are longer than Spanish.
final class LongTextLayoutTests: XCTestCase {
    private let modes = ["rest", "emom", "amrap", "intervals"]

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor func testDoubleLengthStringsKeepEveryControlOnScreen() {
        let app = XCUIApplication.withCleanStore()
        app.launchArguments += ["-NSDoubleLocalizedStrings", "YES", "-assumeHapticHardware"]
        exerciseScreens(app, presetName: "Leg day", prefix: "double")
    }

    @MainActor func testSpanishWithTheLongestPresetNameKeepsEveryControlOnScreen() {
        let app = XCUIApplication.withCleanStore(language: "es", locale: "es_ES")
        app.launchArguments.append("-assumeHapticHardware")
        // Thirty characters is the longest name a preset accepts.
        exerciseScreens(app, presetName: "Intervalos de piernas pesadas", prefix: "es-long-name")
    }

    @MainActor func testGermanWithTheLongestPresetNameKeepsEveryControlOnScreen() {
        let app = XCUIApplication.withCleanStore(language: "de", locale: "de_DE")
        app.launchArguments.append("-assumeHapticHardware")
        exerciseScreens(app, presetName: "Oberschenkel-Intervalltraining", prefix: "de-long-name")
    }

    /// Cyrillic text has no Barlow glyphs and uses the system fallback font.
    @MainActor func testRussianWithTheLongestPresetNameKeepsEveryControlOnScreen() {
        let app = XCUIApplication.withCleanStore(language: "ru", locale: "ru_RU")
        app.launchArguments.append("-assumeHapticHardware")
        exerciseScreens(app, presetName: "Тяжёлые интервалы для ног, 2-й", prefix: "ru-long-name")
    }

    /// Thirty full-width characters are about twice as wide as thirty Latin letters.
    @MainActor func testJapaneseWithTheLongestPresetNameKeepsEveryControlOnScreen() {
        let app = XCUIApplication.withCleanStore(language: "ja", locale: "ja_JP")
        app.launchArguments.append("-assumeHapticHardware")
        exerciseScreens(app, presetName: "脚の日・高重量スクワットとデッドリフトのインターバル練習中級", prefix: "ja-long-name")
    }

    @MainActor private func exerciseScreens(_ app: XCUIApplication, presetName: String, prefix: String) {
        app.launch()
        for mode in modes {
            app.buttons["mode.\(mode)"].tap()
            let controls = ["mode.\(mode)", "presets.open", "help.open", "sound.toggle", "haptics.toggle",
                            "timer.start"]
            for identifier in controls {
                assertOnScreen(app.buttons[identifier], in: app)
            }
            // The AirPlay picker only moved the sound, and the Screen Mirroring hint crowded START.
            XCTAssertFalse(app.descendants(matching: .any)["airplay.picker"].exists)
            XCTAssertFalse(app.staticTexts["airplay.hint"].exists)
            capture(app, "\(prefix)-setup-\(mode)")
        }

        app.buttons["presets.open"].tap()
        XCTAssertTrue(app.buttons["presets.save"].waitForExistence(timeout: 3), app.debugDescription)
        app.buttons["presets.save"].tap()
        let field = app.textFields["preset.name"]
        XCTAssertTrue(field.waitForExistence(timeout: 3))
        app.buttons["preset.clearName"].tap()
        field.tap()
        field.typeText(presetName)
        XCTAssertEqual(field.value as? String, presetName)
        app.buttons["preset.saveName"].tap()
        let start = app.buttons["preset.start.\(presetName)"]
        XCTAssertTrue(start.waitForExistence(timeout: 3), app.debugDescription)
        let presetControls = [app.buttons["preset.load.\(presetName)"], start, app.buttons["preset.menu.\(presetName)"],
                              app.buttons["presets.save"], app.buttons["presets.done"]]
        for element in presetControls {
            assertOnScreen(element, in: app)
        }
        capture(app, "\(prefix)-presets")

        start.tap()
        XCTAssertTrue(app.buttons["timer.pause"].waitForExistence(timeout: 3))
        for identifier in ["timer.pause", "timer.reset"] {
            assertOnScreen(app.buttons[identifier], in: app)
        }
        capture(app, "\(prefix)-running")
        app.buttons["timer.pause"].tap()
        assertOnScreen(app.buttons["timer.resume"], in: app)
        capture(app, "\(prefix)-paused")
    }

    /// The control exists, can be tapped and lies fully inside the window, so nothing is clipped at an edge.
    @MainActor private func assertOnScreen(_ element: XCUIElement, in app: XCUIApplication,
                                           file: StaticString = #filePath, line: UInt = #line)
    {
        XCTAssertTrue(element.waitForExistence(timeout: 3), "\(element.identifier) missing", file: file, line: line)
        XCTAssertTrue(element.isHittable, "\(element.identifier) not hittable", file: file, line: line)
        let window = app.windows.firstMatch.frame
        XCTAssertTrue(window.contains(element.frame), "\(element.identifier): \(element.frame) outside \(window)",
                      file: file, line: line)
    }

    @MainActor private func capture(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
