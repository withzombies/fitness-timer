import XCTest

/// Runs the iPhone app in one language per layout risk: German (long words), Spanish (long phrases),
/// Russian (Cyrillic, long) and Japanese (CJK). Barlow draws only Latin letters, so Russian and Japanese labels
/// use the system fallback font.
/// Every control must stay on screen and hittable, and the big button titles must stay on one line.
/// Shared helpers; each test is its own class so parallel workers can run them at the same time.
class LanguageLayoutTestCase: XCTestCase {
    fileprivate struct Language {
        let code: String
        let locale: String
        let start: String
        let work: String
    }

    fileprivate let german = Language(code: "de", locale: "de_DE", start: "START", work: "Belastung")
    fileprivate let spanish = Language(code: "es", locale: "es_ES", start: "EMPEZAR", work: "Trabajo")
    fileprivate let russian = Language(code: "ru", locale: "ru_RU", start: "СТАРТ", work: "Нагрузка")
    fileprivate let japanese = Language(code: "ja", locale: "ja_JP", start: "スタート", work: "運動")
    fileprivate let french = Language(code: "fr", locale: "fr_FR", start: "DÉMARRER", work: "Effort")
    fileprivate let modes = ["rest", "emom", "amrap", "intervals"]

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor fileprivate func exerciseModes(_ language: Language) {
        let app = XCUIApplication.withCleanStore(language: language.code, locale: language.locale, fastClock: false)
        // Lay out the haptics control that real iPhones show.
        app.launchArguments.append("-assumeHapticHardware")
        app.launch()
        XCTAssertTrue(app.buttons["timer.start"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.buttons["timer.start"].label, language.start)
        for mode in modes {
            app.buttons["mode.\(mode)"].tap()
            let controls = modes.map { "mode.\($0)" }
                + ["presets.open", "help.open", "haptics.toggle", "sound.toggle", "timer.start"]
            for id in controls {
                assertVisible(app.buttons[id], in: app)
            }
            assertVisible(app.staticTexts["setup.subtitle"], in: app)
            app.buttons["timer.start"].tap()
            // The lead-in's Cancel and Pause shrink to one line ("Отмени / ть" wrapped on a 375-point phone).
            XCTAssertTrue(app.buttons["timer.reset"].waitForExistence(timeout: 2))
            assertOneLine(app.buttons["timer.reset"], like: app.buttons["timer.pause"])
            expectation(for: NSPredicate(format: "value == %@", language.work),
                        evaluatedWith: app.staticTexts["timer.phase"])
            waitForExpectations(timeout: 8)
            assertVisible(app.staticTexts["timer.remaining"], in: app)
            assertVisible(app.buttons["timer.pause"], in: app)
            assertVisible(app.buttons["timer.reset"], in: app)
            if mode == "rest" {
                let startRest = app.buttons["timer.startRest"]
                assertVisible(startRest, in: app)
                assertOneLine(startRest, like: app.buttons["timer.pause"])
            }
            if mode == "amrap" {
                assertVisible(app.buttons["round.add"], in: app)
                assertVisible(app.buttons["round.remove"], in: app)
            }
            app.buttons["timer.pause"].tap()
            assertVisible(app.buttons["timer.resume"], in: app)
            assertOneLine(app.buttons["timer.resume"], like: app.buttons["timer.reset"])
            app.buttons["timer.reset"].tap()
        }
    }

    /// Equal segments shrank "INTERVALLES" and "ИНТЕРВАЛЫ" to fit the width of "EMOM", while EMOM had space to spare.
    /// A segment must be at least as wide as its label needs, so the longest label gets the widest segment.
    @MainActor fileprivate func exerciseModeLabelWidths(_ language: Language) {
        let app = XCUIApplication.withCleanStore(language: language.code, locale: language.locale)
        app.launchArguments.append("-assumeHapticHardware")
        app.launch()
        let emom = app.buttons["mode.emom"]
        let intervals = app.buttons["mode.intervals"]
        XCTAssertTrue(intervals.waitForExistence(timeout: 5))
        XCTAssertGreaterThan(intervals.frame.width, emom.frame.width + 8,
                             "\(intervals.label) has no more room than \(emom.label)")
        let controls = modes.map { "mode.\($0)" }
            + ["presets.open", "help.open", "haptics.toggle", "sound.toggle", "timer.start"]
        for id in controls {
            assertVisible(app.buttons[id], in: app)
        }
    }

    @MainActor fileprivate func exerciseAccessibilitySizes(_ language: Language) {
        let app = XCUIApplication.withCleanStore(language: language.code, locale: language.locale)
        app.launchArguments += ["-assumeHapticHardware",
                                "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        for mode in modes {
            reach(app.buttons["mode.\(mode)"], in: app).tap()
            let subtitle = reach(app.staticTexts["setup.subtitle"], in: app)
            assertInsideWindow(subtitle, in: app)
            XCTAssertGreaterThan(subtitle.frame.height, 20, subtitle.identifier)
            let start = reach(app.buttons["timer.start"], in: app)
            assertInsideWindow(start, in: app)
            start.tap()
            let pause = reach(app.buttons["timer.pause"], in: app)
            assertInsideWindow(pause, in: app)
            pause.tap()
            reach(app.buttons["timer.reset"], in: app).tap()
        }
    }

    /// A wrapped title ("Star / t") makes a workout button taller than its neighbor in the same style.
    @MainActor fileprivate func assertOneLine(_ button: XCUIElement, like reference: XCUIElement,
                                              file: StaticString = #filePath, line: UInt = #line)
    {
        XCTAssertEqual(button.frame.height, reference.frame.height, accuracy: 1,
                       "\(button.identifier) \"\(button.label)\" wraps", file: file, line: line)
    }

    /// Long words must wrap, not run past the side of the window.
    @MainActor fileprivate func assertInsideWindow(_ element: XCUIElement, in app: XCUIApplication) {
        let window = app.windows.firstMatch.frame
        XCTAssertGreaterThanOrEqual(element.frame.minX, window.minX - 0.5, element.identifier)
        XCTAssertLessThanOrEqual(element.frame.maxX, window.maxX + 0.5, element.identifier)
    }
}

final class GermanModeLayoutTests: LanguageLayoutTestCase {
    @MainActor func testGermanKeepsEveryModeOnScreen() {
        exerciseModes(german)
    }
}

final class SpanishModeLayoutTests: LanguageLayoutTestCase {
    @MainActor func testSpanishKeepsEveryModeOnScreen() {
        exerciseModes(spanish)
    }
}

final class RussianModeLayoutTests: LanguageLayoutTestCase {
    @MainActor func testRussianKeepsEveryModeOnScreen() {
        exerciseModes(russian)
    }
}

final class JapaneseModeLayoutTests: LanguageLayoutTestCase {
    @MainActor func testJapaneseKeepsEveryModeOnScreen() {
        exerciseModes(japanese)
    }
}

final class FrenchModeLabelWidthTests: LanguageLayoutTestCase {
    @MainActor func testFrenchIntervalsLabelGetsTheRoomItNeeds() {
        exerciseModeLabelWidths(french)
    }
}

final class RussianModeLabelWidthTests: LanguageLayoutTestCase {
    @MainActor func testRussianIntervalsLabelGetsTheRoomItNeeds() {
        exerciseModeLabelWidths(russian)
    }
}

final class GermanAccessibilityLayoutTests: LanguageLayoutTestCase {
    @MainActor func testGermanStaysReachableAtAccessibilityTextSizes() {
        exerciseAccessibilitySizes(german)
    }
}

final class SpanishAccessibilityLayoutTests: LanguageLayoutTestCase {
    @MainActor func testSpanishStaysReachableAtAccessibilityTextSizes() {
        exerciseAccessibilitySizes(spanish)
    }
}

final class RussianAccessibilityLayoutTests: LanguageLayoutTestCase {
    @MainActor func testRussianStaysReachableAtAccessibilityTextSizes() {
        exerciseAccessibilitySizes(russian)
    }
}

final class JapaneseAccessibilityLayoutTests: LanguageLayoutTestCase {
    @MainActor func testJapaneseStaysReachableAtAccessibilityTextSizes() {
        exerciseAccessibilitySizes(japanese)
    }
}
