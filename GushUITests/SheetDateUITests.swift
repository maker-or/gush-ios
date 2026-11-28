import XCTest

/**
 * The big date on home, driven with real touches: it should move exactly one day per step of drag,
 * including across the end of a month, and never skip one.
 */
final class SheetDateUITests: XCTestCase {
    private let step: CGFloat = 36 // points of drag per day (SheetDate.step)

    override func setUp() {
        continueAfterFailure = true
    }

    private func expected(_ days: Int) -> String {
        let date = Calendar.current.date(byAdding: .day, value: days, to: .now)!
        return date.formatted(date: .long, time: .omitted)
    }

    /** One day at a time, lifting the finger after each, for nine days forward then back. */
    func testStepsOneDayAtATime() {
        let app = XCUIApplication()
        app.launch()
        let date = app.descendants(matching: .any)["sheetDate"]
        XCTAssertTrue(date.waitForExistence(timeout: 5))
        XCTAssertEqual(date.label, expected(0))

        var at = 0
        for direction in [1, -1] {
            for _ in 0..<9 {
                let start = date.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
                let end = start.withOffset(CGVector(dx: 0, dy: -CGFloat(direction) * (step + 8)))
                start.press(forDuration: 0.05, thenDragTo: end, withVelocity: 120, thenHoldForDuration: 0.1)
                at += direction
                print("STEP \(at): \(date.label)")
                XCTAssertEqual(date.label, expected(at), "after step \(at)")
            }
        }
    }

    /**
     * One long swipe back across the end of the month, slow and then at thumb speed: first step
     * nine days ahead (into December), then drag down nine days in one go. Downwards, so the
     * finger has room (the date sits near the top of the screen).
     */
    func testLongSwipesAcrossTheMonth() {
        let app = XCUIApplication()
        app.launch()
        let date = app.descendants(matching: .any)["sheetDate"]
        XCTAssertTrue(date.waitForExistence(timeout: 5))
        for velocity: XCUIGestureVelocity in [60, 400] {
            for _ in 0..<9 {
                let start = date.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
                start.press(forDuration: 0.05, thenDragTo: start.withOffset(CGVector(dx: 0, dy: -(step + 8))), withVelocity: 200, thenHoldForDuration: 0.05)
            }
            XCTAssertEqual(date.label, expected(9))
            print("MARK swipe at \(velocity.rawValue) pt/s from \(date.label)")
            let start = date.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
            start.press(forDuration: 0.05, thenDragTo: start.withOffset(CGVector(dx: 0, dy: step * 9 + 10)), withVelocity: velocity, thenHoldForDuration: 0.6)
            print("SWIPE at \(velocity.rawValue) pt/s: \(date.label)")
            XCTAssertEqual(date.label, expected(0), "after a swipe at \(velocity.rawValue) pt/s")
        }
    }
}
