import XCTest

final class DurationWheelTests: XCTestCase {
    @MainActor func testMinuteAndSecondWheelsSetTheDuration() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.setDuration("work", minutes: 1, seconds: 30)
        XCTAssertEqual(app.buttons["edit.work"].value as? String, "1 minute, 30 seconds")
        XCTAssertEqual(app.staticTexts["setup.summary"].label, "Every 1 minute, 30 seconds for 10 rounds")
    }

    @MainActor func testWheelsSnapIntoTheFieldLimits() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        // EMOM cannot be shorter than 15 seconds, so 0:00 snaps back to 0:15 and START stays enabled.
        app.setDuration("work", minutes: 0, seconds: 0)
        XCTAssertEqual(app.buttons["edit.work"].value as? String, "15 seconds")
        XCTAssertTrue(app.buttons["timer.start"].isEnabled)
    }

    @MainActor func testTimeCapHasOnlyAMinuteWheel() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.buttons["mode.amrap"].tap()
        app.buttons["edit.work"].tap()
        XCTAssertTrue(app.wheel("setup.work.minutes").waitForExistence(timeout: 3))
        XCTAssertFalse(app.wheel("setup.work.seconds").exists)
        app.wheel("setup.work.minutes").adjust(toPickerWheelValue: "20")
        app.buttons["setup.done"].tap()
        XCTAssertEqual(app.buttons["edit.work"].value as? String, "20 minutes")
    }
}

@MainActor
extension XCUIApplication {
    /// Opens a setup field's editor, turns its wheels to `minutes:seconds`, and closes it.
    func setDuration(_ field: String, minutes: Int, seconds: Int? = nil) {
        buttons["edit.\(field)"].tap()
        let minuteWheel = wheel("setup.\(field).minutes")
        XCTAssertTrue(minuteWheel.waitForExistence(timeout: 3))
        minuteWheel.adjust(toPickerWheelValue: String(minutes))
        if let seconds {
            // A new minute can snap the value and redraw the second wheel; under parallel load XCUITest then fails
            // to read its values. Wait until the minute settles and the second wheel is ready.
            Self.waitUntil(minuteWheel, "value == %@", String(minutes))
            let secondWheel = wheel("setup.\(field).seconds")
            Self.waitUntil(secondWheel, "exists == true AND hittable == true")
            secondWheel.adjust(toPickerWheelValue: String(format: "%02d", seconds))
        }
        buttons["setup.done"].tap()
    }

    private static func waitUntil(_ element: XCUIElement, _ format: String, _ arguments: any CVarArg...) {
        let predicate = NSPredicate(format: format, argumentArray: arguments)
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: element)
        XCTAssertEqual(XCTWaiter.wait(for: [expectation], timeout: 5), .completed, "\(element) never matched \(format)")
    }

    /// SwiftUI puts the identifier on the picker; the adjustable wheel is its child.
    func wheel(_ identifier: String) -> XCUIElement {
        pickers[identifier].pickerWheels.firstMatch
    }
}
