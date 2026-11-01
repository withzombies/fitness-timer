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
}
