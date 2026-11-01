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

    /// The wheels edit to the second; the ± buttons keep the mode's coarser step and return to its grid.
    @MainActor func testWheelsAreFinerThanThePlusAndMinusButtons() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.setDuration("work", minutes: 0, seconds: 23)
        XCTAssertEqual(app.buttons["edit.work"].value as? String, "23 seconds")
        app.buttons["work.increase"].tap()
        XCTAssertEqual(app.buttons["edit.work"].value as? String, "30 seconds")
    }

    @MainActor func testTimeCapSetsSecondsToo() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.buttons["mode.amrap"].tap()
        app.setDuration("work", minutes: 12, seconds: 34)
        XCTAssertEqual(app.buttons["edit.work"].value as? String, "12 minutes, 34 seconds")
    }
}

@MainActor
extension XCUIApplication {
    /// Opens a setup field's editor, turns its wheels to `minutes:seconds`, and closes it.
    func setDuration(_ field: String, minutes: Int, seconds: Int) {
        buttons["edit.\(field)"].tap()
        let minuteWheel = wheel("setup.\(field).minutes")
        XCTAssertTrue(minuteWheel.waitForExistence(timeout: 3))
        XCTAssertTrue(Self.turn(minuteWheel, to: String(minutes)), "minute wheel did not reach \(minutes)")
        // A new minute can snap the value and redraw the second wheel; under parallel load XCUITest then fails to
        // read its values. Wait until the second wheel is ready. A target outside the limits snaps back, so the
        // callers check the resulting value rather than the wheel.
        let secondWheel = wheel("setup.\(field).seconds")
        XCTAssertTrue(Self.becomes(secondWheel, "exists == true AND hittable == true", timeout: 5))
        Self.turn(secondWheel, to: String(format: "%02d", seconds))
        buttons["setup.done"].tap()
    }

    /// XCUITest can stop a 60-row wheel one row away from the target under load, so it tries again.
    @discardableResult
    private static func turn(_ wheel: XCUIElement, to target: String) -> Bool {
        for _ in 0 ..< 3 {
            wheel.adjust(toPickerWheelValue: target)
            if becomes(wheel, "value == %@", target, timeout: 2) {
                return true
            }
        }
        return false
    }

    private static func becomes(_ element: XCUIElement, _ format: String, _ arguments: any CVarArg...,
                                timeout: TimeInterval) -> Bool
    {
        let predicate = NSPredicate(format: format, argumentArray: arguments)
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: element)
        return XCTWaiter.wait(for: [expectation], timeout: timeout) == .completed
    }

    /// SwiftUI puts the identifier on the picker; the adjustable wheel is its child.
    func wheel(_ identifier: String) -> XCUIElement {
        pickers[identifier].pickerWheels.firstMatch
    }
}
