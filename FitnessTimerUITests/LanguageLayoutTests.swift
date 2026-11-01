import XCTest

/// Runs the iPhone app in one language per layout risk: German (long words), Russian (Cyrillic, long) and
/// Japanese (CJK). Barlow draws only Latin letters, so Russian and Japanese labels use the system fallback font.
/// Every control must stay on screen and hittable, and the big button titles must stay on one line.
final class LanguageLayoutTests: XCTestCase {
    private struct Language {
        let code: String
        let locale: String
        let start: String
        let work: String
    }

    private let german = Language(code: "de", locale: "de_DE", start: "START", work: "Belastung")
    private let russian = Language(code: "ru", locale: "ru_RU", start: "СТАРТ", work: "Нагрузка")
    private let japanese = Language(code: "ja", locale: "ja_JP", start: "スタート", work: "運動")
    private let french = Language(code: "fr", locale: "fr_FR", start: "DÉMARRER", work: "Effort")
    private let modes = ["rest", "emom", "amrap", "intervals"]

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor func testGermanKeepsEveryModeOnScreen() {
        exerciseModes(german)
    }

    @MainActor func testRussianKeepsEveryModeOnScreen() {
        exerciseModes(russian)
    }

    @MainActor func testJapaneseKeepsEveryModeOnScreen() {
        exerciseModes(japanese)
    }

    @MainActor func testFrenchIntervalsLabelGetsTheRoomItNeeds() {
        exerciseModeLabelWidths(french)
    }

    @MainActor func testRussianIntervalsLabelGetsTheRoomItNeeds() {
        exerciseModeLabelWidths(russian)
    }

    @MainActor func testGermanStaysReachableAtAccessibilityTextSizes() {
        exerciseAccessibilitySizes(german)
    }

    @MainActor func testRussianStaysReachableAtAccessibilityTextSizes() {
        exerciseAccessibilitySizes(russian)
    }

    @MainActor func testJapaneseStaysReachableAtAccessibilityTextSizes() {
        exerciseAccessibilitySizes(japanese)
    }

    @MainActor private func exerciseModes(_ language: Language) {
        let app = XCUIApplication.withCleanStore(language: language.code, locale: language.locale)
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
            capture(app, "\(language.code)-\(mode)-setup")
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
            capture(app, "\(language.code)-\(mode)-running")
            app.buttons["timer.pause"].tap()
            assertVisible(app.buttons["timer.resume"], in: app)
            assertOneLine(app.buttons["timer.resume"], like: app.buttons["timer.reset"])
            app.buttons["timer.reset"].tap()
        }
    }

    /// Equal segments shrank "INTERVALLES" and "ИНТЕРВАЛЫ" to fit the width of "EMOM", while EMOM had space to spare.
    /// A segment must be at least as wide as its label needs, so the longest label gets the widest segment.
    @MainActor private func exerciseModeLabelWidths(_ language: Language) {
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
        capture(app, "\(language.code)-mode-picker")
    }

    @MainActor private func exerciseAccessibilitySizes(_ language: Language) {
        let app = XCUIApplication.withCleanStore(language: language.code, locale: language.locale)
        app.launchArguments += ["-assumeHapticHardware",
                                "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        for mode in modes {
            reach(app.buttons["mode.\(mode)"], in: app).tap()
            let subtitle = reach(app.staticTexts["setup.subtitle"], in: app)
            assertInsideWindow(subtitle, in: app)
            let start = reach(app.buttons["timer.start"], in: app)
            assertInsideWindow(start, in: app)
            start.tap()
            let pause = reach(app.buttons["timer.pause"], in: app)
            assertInsideWindow(pause, in: app)
            if mode == "intervals" {
                capture(app, "\(language.code)-accessibility-running")
            }
            pause.tap()
            reach(app.buttons["timer.reset"], in: app).tap()
        }
    }

    /// A wrapped title ("Star / t") makes a workout button taller than its neighbor in the same style.
    @MainActor private func assertOneLine(_ button: XCUIElement, like reference: XCUIElement,
                                          file: StaticString = #filePath, line: UInt = #line)
    {
        XCTAssertEqual(button.frame.height, reference.frame.height, accuracy: 1,
                       "\(button.identifier) \"\(button.label)\" wraps", file: file, line: line)
    }

    /// Scrolls until the element can be tapped. Accessibility text sizes may need a scroll; clipping may not.
    @MainActor @discardableResult
    private func reach(_ element: XCUIElement, in app: XCUIApplication) -> XCUIElement {
        XCTAssertTrue(element.waitForExistence(timeout: 5), app.debugDescription)
        for _ in 0 ..< 4 where !element.isHittable {
            app.swipeUp()
        }
        for _ in 0 ..< 8 where !element.isHittable {
            app.swipeDown()
        }
        XCTAssertTrue(element.isHittable, "\(element.identifier) not reachable")
        return element
    }

    /// Long words must wrap, not run past the side of the window.
    @MainActor private func assertInsideWindow(_ element: XCUIElement, in app: XCUIApplication) {
        let window = app.windows.firstMatch.frame
        XCTAssertGreaterThanOrEqual(element.frame.minX, window.minX - 0.5, element.identifier)
        XCTAssertLessThanOrEqual(element.frame.maxX, window.maxX + 0.5, element.identifier)
    }

    @MainActor private func capture(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
