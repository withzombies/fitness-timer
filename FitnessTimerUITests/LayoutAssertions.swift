import XCTest

/// The orientations the app supports on this device. iPhone apps do not rotate upside down
/// (`UISupportedInterfaceOrientations`), so a rotation there would change nothing; iPad adds it.
@MainActor var supportedRotations: [UIDeviceOrientation] {
    let rotations: [UIDeviceOrientation] = [.landscapeLeft, .landscapeRight, .portrait]
    return UIDevice.current.userInterfaceIdiom == .pad ? rotations + [.portraitUpsideDown] : rotations
}

/// The four timer modes, in the order the layout tests visit them.
let timerModes = ["rest", "emom", "amrap", "intervals"]

@MainActor
extension XCUIApplication {
    /// The scroll view that holds the element. A fold region shows two scroll views, so the first one can be the
    /// wrong viewport.
    func scrollView(containing element: XCUIElement) -> XCUIElement {
        scrollViews.containing(.any, identifier: element.identifier).firstMatch
    }
}

extension XCTestCase {
    /// Accessibility frames can differ by fractions of a point after layout settles.
    /// Check every component so scrolling and resizing still fail the assertion.
    func assertSameFrame(_ frame: CGRect, _ old: CGRect, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(frame.minX, old.minX, accuracy: 0.5, "Horizontal movement", file: file, line: line)
        XCTAssertEqual(frame.minY, old.minY, accuracy: 0.5, "Vertical movement", file: file, line: line)
        XCTAssertEqual(frame.width, old.width, accuracy: 0.5, "Width changed", file: file, line: line)
        XCTAssertEqual(frame.height, old.height, accuracy: 0.5, "Height changed", file: file, line: line)
    }

    /// The element is on screen, can be tapped and lies fully inside its scroll view, so no scrolling is needed.
    @MainActor func assertVisible(_ element: XCUIElement, in app: XCUIApplication,
                                  file: StaticString = #filePath, line: UInt = #line)
    {
        XCTAssertTrue(element.exists, "\(element.identifier) missing", file: file, line: line)
        XCTAssertTrue(element.isHittable, "\(element.identifier) not hittable", file: file, line: line)
        let viewport = app.scrollView(containing: element).frame
        XCTAssertTrue(viewport.contains(element.frame), "\(element.identifier): \(element.frame) outside \(viewport)",
                      file: file, line: line)
    }

    /// Long words must wrap, not run past the side of the window.
    @MainActor func assertInsideWindow(_ element: XCUIElement, in app: XCUIApplication,
                                       file: StaticString = #filePath, line: UInt = #line)
    {
        let window = app.windows.firstMatch.frame
        XCTAssertGreaterThanOrEqual(element.frame.minX, window.minX - 0.5, element.identifier, file: file, line: line)
        XCTAssertLessThanOrEqual(element.frame.maxX, window.maxX + 0.5, element.identifier, file: file, line: line)
    }

    /// Scrolls until the element can be tapped. Lazy List rows may not exist until scrolling reveals them, so do
    /// not wait for their frame before scrolling or ask for hittability before they have a real frame.
    @MainActor @discardableResult
    func reach(_ element: XCUIElement, in app: XCUIApplication,
               file: StaticString = #filePath, line: UInt = #line) -> XCUIElement
    {
        let canBeTapped = {
            element.exists && !element.frame.isEmpty && element.isHittable
        }
        for attempt in 0 ..< 12 {
            let frame = element.exists ? element.frame : .zero
            // Layout can move a control between reads. Choose again instead of continuing a one-way scan.
            if !frame.isEmpty {
                if element.isHittable {
                    break
                }
                if frame.midY > app.windows.firstMatch.frame.midY {
                    app.swipeUp()
                } else {
                    app.swipeDown()
                }
            } else if attempt < 4 {
                // A lazy row has no position yet; scan both ways until it materializes.
                app.swipeUp()
            } else {
                app.swipeDown()
            }
        }
        let settled = NSPredicate { object, _ in
            guard let element = object as? XCUIElement, element.exists else { return false }
            return !element.frame.isEmpty
        }
        expectation(for: settled, evaluatedWith: element)
        waitForExpectations(timeout: 15)
        XCTAssertTrue(canBeTapped(), "\(element.identifier) not reachable", file: file, line: line)
        return element
    }

    /// Observe the actual viewport settling before inspecting rotated controls. Settling waits allow 15 s because
    /// parallel simulators answer accessibility queries slowly; they return as soon as the layout is stable.
    @MainActor func rotateAndWaitForLayout(_ orientation: UIDeviceOrientation, in app: XCUIApplication) {
        XCUIDevice.shared.orientation = orientation
        var previousFrame = CGRect.null
        let predicate = NSPredicate { object, _ in
            guard let element = object as? XCUIElement else { return false }
            let frame = element.frame
            defer { previousFrame = frame }
            let stable = abs(frame.minX - previousFrame.minX) < 0.01
                && abs(frame.minY - previousFrame.minY) < 0.01
                && abs(frame.width - previousFrame.width) < 0.01
                && abs(frame.height - previousFrame.height) < 0.01
            return stable && frame.minX > -0.01 && frame.minY > -0.01
                && orientation.isLandscape == (frame.width > frame.height)
        }
        expectation(for: predicate, evaluatedWith: app.scrollViews.firstMatch)
        waitForExpectations(timeout: 15)
    }
}
