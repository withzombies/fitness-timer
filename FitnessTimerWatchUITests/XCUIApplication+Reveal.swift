import XCTest

@MainActor
extension XCUIApplication {
    /// Scrolls until the element exists and can be tapped. Watch lists create rows only near the screen, and a busy
    /// simulator can still be settling after launch or navigation, so each check waits briefly before scrolling.
    @discardableResult
    func reveal(_ element: XCUIElement, swipes: Int = 4,
                file: StaticString = #filePath, line: UInt = #line) -> XCUIElement
    {
        for _ in 0 ..< swipes where !(element.waitForExistence(timeout: 1) && element.isHittable) {
            swipeUp()
        }
        XCTAssertTrue(element.waitForExistence(timeout: 3) && element.isHittable,
                      "\(element) is not reachable", file: file, line: line)
        return element
    }

    /// Waits until the mode list can take taps. The list can exist while the launch animation still covers the
    /// screen; taps then do nothing.
    func waitForModeList(file: StaticString = #filePath, line: UInt = #line) {
        let ready = XCTNSPredicateExpectation(predicate: NSPredicate(format: "isHittable == true"),
                                              object: buttons["mode.emom"])
        XCTAssertEqual(XCTWaiter.wait(for: [ready], timeout: 10), .completed, "mode list not ready",
                       file: file, line: line)
    }

    /// Opens a mode from the list once the list can take taps, scrolling to a row below the screen.
    func openMode(_ mode: String, file: StaticString = #filePath, line: UInt = #line) {
        waitForModeList(file: file, line: line)
        reveal(buttons["mode.\(mode)"], file: file, line: line).tap()
    }
}
