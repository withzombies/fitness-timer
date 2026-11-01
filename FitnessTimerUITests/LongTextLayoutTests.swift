import XCTest

/// Longer translations must not push controls off screen or squeeze button titles.
/// `-NSDoubleLocalizedStrings YES` doubles every localized string, like Xcode's double-length pseudolanguage,
/// so these checks cover languages that are longer than Spanish.
/// Shared helpers; each test is its own class so parallel workers can run them at the same time.
class LongTextLayoutTestCase: XCTestCase {
    fileprivate let modes = ["rest", "emom", "amrap", "intervals"]

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor fileprivate func exerciseScreens(_ app: XCUIApplication, presetName: String) {
        app.launch()
        for mode in modes {
            app.buttons["mode.\(mode)"].tap()
            let controls = ["mode.\(mode)", "presets.open", "help.open", "sound.toggle", "haptics.toggle",
                            "timer.start"]
            for identifier in controls {
                assertOnScreen(app.buttons[identifier], in: app)
            }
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

        start.tap()
        XCTAssertTrue(app.buttons["timer.pause"].waitForExistence(timeout: 3))
        for identifier in ["timer.pause", "timer.reset"] {
            assertOnScreen(app.buttons[identifier], in: app)
        }
        app.buttons["timer.pause"].tap()
        assertOnScreen(app.buttons["timer.resume"], in: app)
    }

    /// The control exists, can be tapped and lies fully inside the window, so nothing is clipped at an edge.
    @MainActor fileprivate func assertOnScreen(_ element: XCUIElement, in app: XCUIApplication,
                                               file: StaticString = #filePath, line: UInt = #line)
    {
        XCTAssertTrue(element.waitForExistence(timeout: 3), "\(element.identifier) missing", file: file, line: line)
        XCTAssertTrue(element.isHittable, "\(element.identifier) not hittable", file: file, line: line)
        let window = app.windows.firstMatch.frame
        XCTAssertTrue(window.contains(element.frame), "\(element.identifier): \(element.frame) outside \(window)",
                      file: file, line: line)
    }
}

final class DoubleLengthTextLayoutTests: LongTextLayoutTestCase {
    @MainActor func testDoubleLengthStringsKeepEveryControlOnScreen() {
        let app = XCUIApplication.withCleanStore()
        app.launchArguments += ["-NSDoubleLocalizedStrings", "YES", "-assumeHapticHardware"]
        exerciseScreens(app, presetName: "Leg day")
    }
}

final class SpanishLongPresetNameTests: LongTextLayoutTestCase {
    @MainActor func testSpanishWithTheLongestPresetNameKeepsEveryControlOnScreen() {
        let app = XCUIApplication.withCleanStore(language: "es", locale: "es_ES")
        app.launchArguments.append("-assumeHapticHardware")
        // Thirty characters is the longest name a preset accepts.
        exerciseScreens(app, presetName: "Intervalos de piernas pesadas")
    }
}

final class GermanLongPresetNameTests: LongTextLayoutTestCase {
    @MainActor func testGermanWithTheLongestPresetNameKeepsEveryControlOnScreen() {
        let app = XCUIApplication.withCleanStore(language: "de", locale: "de_DE")
        app.launchArguments.append("-assumeHapticHardware")
        exerciseScreens(app, presetName: "Oberschenkel-Intervalltraining")
    }
}

final class RussianLongPresetNameTests: LongTextLayoutTestCase {
    /// Cyrillic text has no Barlow glyphs and uses the system fallback font.
    @MainActor func testRussianWithTheLongestPresetNameKeepsEveryControlOnScreen() {
        let app = XCUIApplication.withCleanStore(language: "ru", locale: "ru_RU")
        app.launchArguments.append("-assumeHapticHardware")
        exerciseScreens(app, presetName: "Тяжёлые интервалы для ног, 2-й")
    }
}

final class JapaneseLongPresetNameTests: LongTextLayoutTestCase {
    /// Thirty full-width characters are about twice as wide as thirty Latin letters.
    @MainActor func testJapaneseWithTheLongestPresetNameKeepsEveryControlOnScreen() {
        let app = XCUIApplication.withCleanStore(language: "ja", locale: "ja_JP")
        app.launchArguments.append("-assumeHapticHardware")
        exerciseScreens(app, presetName: "脚の日・高重量スクワットとデッドリフトのインターバル練習中級")
    }
}
