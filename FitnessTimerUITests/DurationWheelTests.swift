import XCTest

final class DurationWheelTests: XCTestCase {
    @MainActor func testMinuteAndSecondWheelsSetTheDuration() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.setDuration("work", minutes: 1, seconds: 30)
        XCTAssertEqual(app.buttons["edit.work"].value as? String, "1 minute, 30 seconds")
        XCTAssertEqual(app.staticTexts["setup.summary"].label, "Every 1 minute, 30 seconds for 10 rounds")
    }

    /// Rest can be as short as 5 seconds. The second wheel offers nothing shorter, so turning 1:03 to minute 0 lands
    /// on 0:05 and the wheel shows exactly what the app stores.
    @MainActor func testRestStopsAtFiveSecondsAndTheWheelShowsIt() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.buttons["mode.rest"].tap()
        app.setDuration("rest", minutes: 1, seconds: 3)
        XCTAssertEqual(app.buttons["edit.rest"].value as? String, "1 minute, 3 seconds")
        app.buttons["edit.rest"].tap()
        let minutes = app.wheel("setup.rest.minutes")
        XCTAssertTrue(minutes.waitForExistence(timeout: 3))
        XCTAssertTrue(XCUIApplication.turn(minutes, to: "0"))
        XCTAssertEqual(XCUIApplication.restingValue(of: app.wheel("setup.rest.seconds")), "05")
        app.buttons["setup.done"].tap()
        XCTAssertEqual(app.buttons["edit.rest"].value as? String, "5 seconds")
        XCTAssertFalse(app.buttons["rest.decrease"].isEnabled)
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
        // A new minute rebuilds the second wheel with that minute's valid seconds; under parallel load XCUITest then
        // fails to read its values. Wait until the second wheel is ready. It offers only seconds inside the limits.
        let secondWheel = wheel("setup.\(field).seconds")
        XCTAssertTrue(Self.becomes(secondWheel, "exists == true AND hittable == true", timeout: 5))
        let target = String(format: "%02d", seconds)
        XCTAssertTrue(Self.turn(secondWheel, to: target), "second wheel did not reach \(target)")
        buttons["setup.done"].tap()
    }

    /// Under load XCUITest can leave a 60-row wheel coasting past the target and stop a row or two away, so it
    /// trusts only a resting value and tries again.
    fileprivate static func turn(_ wheel: XCUIElement, to target: String) -> Bool {
        for _ in 0 ..< 3 {
            wheel.adjust(toPickerWheelValue: target)
            if restingValue(of: wheel) == target {
                return true
            }
        }
        return false
    }

    /// The wheel's value once two reads in a row agree, so a wheel still moving past the target does not count.
    fileprivate static func restingValue(of wheel: XCUIElement) -> String? {
        var previous: String?
        let predicate = NSPredicate { object, _ in
            let value = (object as? XCUIElement)?.value as? String
            defer { previous = value }
            return value != nil && value == previous
        }
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: wheel)
        guard XCTWaiter.wait(for: [expectation], timeout: 5) == .completed else { return nil }
        return wheel.value as? String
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
