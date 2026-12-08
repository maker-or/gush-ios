import XCTest

final class StickerMoveUITests: XCTestCase {
    func testHoldAndReleaseKeepsHomeStackedAndDragLeavesStickerAtDestination() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "home"]
        app.launch()

        let sticker = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "chrome:sunny|walk")).firstMatch
        XCTAssertTrue(sticker.waitForExistence(timeout: 5))
        let before = sticker.frame
        sticker.press(forDuration: 0.55)
        XCTAssertFalse(app.buttons["Stack the day back up"].exists, "A hold and release isn't a tap to spread")
        XCTAssertEqual(sticker.frame.midX, before.midX, accuracy: 5)
        XCTAssertEqual(sticker.frame.midY, before.midY, accuracy: 5)

        let start = sticker.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let end = start.withOffset(CGVector(dx: 85, dy: -115))
        start.press(forDuration: 0.55, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.1)
        let moved = NSPredicate { _, _ in sticker.frame.midY < before.midY - 70 }
        let expectation = XCTNSPredicateExpectation(predicate: moved, object: nil)
        let result = XCTWaiter.wait(for: [expectation], timeout: 5)
        XCTAssertEqual(result, .completed, "Before: \(before), after: \(sticker.frame)")
        XCTAssertFalse(app.buttons["Stack the day back up"].exists)
    }

    func testDraggingASpreadStickerDoesNotStackTheDay() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "spread"]
        app.launch()

        let stack = app.buttons["Stack the day back up"]
        XCTAssertTrue(stack.waitForExistence(timeout: 5))
        let sticker = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "label:car cry|again")).firstMatch
        XCTAssertTrue(sticker.waitForExistence(timeout: 5))
        let before = sticker.frame
        let start = sticker.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let end = start.withOffset(CGVector(dx: 90, dy: -85))
        start.press(forDuration: 0.55, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.1)
        let moved = NSPredicate { _, _ in sticker.frame.midY < before.midY - 55 }
        let result = XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: moved, object: nil)], timeout: 5)
        XCTAssertEqual(result, .completed, "Before: \(before), after: \(sticker.frame)")
        XCTAssertTrue(stack.exists)
    }
}
