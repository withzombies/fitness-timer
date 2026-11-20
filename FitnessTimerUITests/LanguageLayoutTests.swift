import XCTest

/// Runs the iPhone app in one language per layout risk: German (long words), Spanish (long phrases),
/// Russian (Cyrillic, long) and Japanese (CJK). Barlow draws only Latin letters, so Russian and Japanese labels
/// use the system fallback font.
/// Every control must stay on screen and hittable, and the big button titles must stay on one line.
/// Shared helpers; each test is its own class so parallel workers can run them at the same time.
class LanguageLayoutTestCase: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    /// `start` is the START button's title in the language.
    @MainActor fileprivate func exerciseModes(_ language: StoreLanguage, start: String) {
        // Lay out the haptics control that real iPhones show.
        let app = XCUIApplication.withCleanStore(language: language.code, locale: language.locale, fastClock: false,
                                                 hapticHardware: true)
        app.launch()
        XCTAssertTrue(app.buttons["timer.start"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.buttons["timer.start"].label, start)
        for mode in timerModes {
            app.buttons["mode.\(mode)"].tap()
            let controls = timerModes.map { "mode.\($0)" }
                + ["presets.open", "help.open", "haptics.toggle", "sound.toggle", "timer.start"]
            for id in controls {
                assertVisible(app.buttons[id], in: app)
            }
            assertVisible(app.staticTexts["setup.subtitle"], in: app)
            app.buttons["timer.start"].tap()
            // The lead-in's Cancel and Pause shrink to one line ("Отмени / ть" wrapped on a 375-point phone).
            XCTAssertTrue(app.buttons["timer.reset"].waitForExistence(timeout: 2))
            assertOneLine(app.buttons["timer.reset"], like: app.buttons["timer.pause"])
            app.waitForPhase(language.work, timeout: 8)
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
    @MainActor fileprivate func exerciseModeLabelWidths(_ language: StoreLanguage) {
        let app = XCUIApplication.withCleanStore(language: language.code, locale: language.locale,
                                                 hapticHardware: true)
        app.launch()
        let emom = app.buttons["mode.emom"]
        let intervals = app.buttons["mode.intervals"]
        XCTAssertTrue(intervals.waitForExistence(timeout: 5))
        XCTAssertGreaterThan(intervals.frame.width, emom.frame.width + 8,
                             "\(intervals.label) has no more room than \(emom.label)")
        let controls = timerModes.map { "mode.\($0)" }
            + ["presets.open", "help.open", "haptics.toggle", "sound.toggle", "timer.start"]
        for id in controls {
            assertVisible(app.buttons[id], in: app)
        }
    }

    @MainActor fileprivate func exerciseAccessibilitySizes(_ language: StoreLanguage) {
        for mode in timerModes {
            // Layout checks must not race the workout clock. Each workout needs its own frozen clock.
            let app = XCUIApplication.withCleanStore(language: language.code, locale: language.locale,
                                                     hapticHardware: true, elapsed: 4)
            app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
            app.launch()
            reach(app.buttons["mode.\(mode)"], in: app).tap()
            let subtitle = reach(app.staticTexts["setup.subtitle"], in: app)
            assertInsideWindow(subtitle, in: app)
            XCTAssertGreaterThan(subtitle.frame.height, 20, subtitle.identifier)
            let start = reach(app.buttons["timer.start"], in: app)
            assertInsideWindow(start, in: app)
            start.tap()
            // Preparation also has Pause. Wait for the active layout before scrolling to its controls.
            app.waitForPhase(language.work, timeout: 8)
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
}

final class GermanModeLayoutTests: LanguageLayoutTestCase {
    @MainActor func testGermanKeepsEveryModeOnScreen() {
        exerciseModes(.named("de"), start: "START")
    }
}

final class SpanishModeLayoutTests: LanguageLayoutTestCase {
    @MainActor func testSpanishKeepsEveryModeOnScreen() {
        exerciseModes(.named("es"), start: "EMPEZAR")
    }
}

final class RussianModeLayoutTests: LanguageLayoutTestCase {
    @MainActor func testRussianKeepsEveryModeOnScreen() {
        exerciseModes(.named("ru"), start: "СТАРТ")
    }
}

final class JapaneseModeLayoutTests: LanguageLayoutTestCase {
    @MainActor func testJapaneseKeepsEveryModeOnScreen() {
        exerciseModes(.named("ja"), start: "スタート")
    }
}

final class FrenchModeLabelWidthTests: LanguageLayoutTestCase {
    @MainActor func testFrenchIntervalsLabelGetsTheRoomItNeeds() {
        exerciseModeLabelWidths(.named("fr"))
    }
}

final class RussianModeLabelWidthTests: LanguageLayoutTestCase {
    @MainActor func testRussianIntervalsLabelGetsTheRoomItNeeds() {
        exerciseModeLabelWidths(.named("ru"))
    }
}

final class GermanAccessibilityLayoutTests: LanguageLayoutTestCase {
    @MainActor func testGermanStaysReachableAtAccessibilityTextSizes() {
        exerciseAccessibilitySizes(.named("de"))
    }
}

final class SpanishAccessibilityLayoutTests: LanguageLayoutTestCase {
    @MainActor func testSpanishStaysReachableAtAccessibilityTextSizes() {
        exerciseAccessibilitySizes(.named("es"))
    }
}

final class RussianAccessibilityLayoutTests: LanguageLayoutTestCase {
    @MainActor func testRussianStaysReachableAtAccessibilityTextSizes() {
        exerciseAccessibilitySizes(.named("ru"))
    }
}

final class JapaneseAccessibilityLayoutTests: LanguageLayoutTestCase {
    @MainActor func testJapaneseStaysReachableAtAccessibilityTextSizes() {
        exerciseAccessibilitySizes(.named("ja"))
    }
}
