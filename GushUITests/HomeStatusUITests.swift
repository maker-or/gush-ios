import XCTest

@MainActor
final class HomeStatusUITests: XCTestCase {
    func testFirstDayShowsEmptyGems() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "firstday", "-dailyTalkGoal", "5"]
        app.launch()

        let gems = app.descendants(matching: .any)["todaysSpots"]
        XCTAssertTrue(gems.waitForExistence(timeout: 5))
        XCTAssertTrue(gems.label.hasSuffix("0 of 5 spots."), gems.label)
        XCTAssertEqual(gems.value as? String, "0 spots")
    }

    func testSampleStickersDoNotCountAsEarnedCollectibles() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "home"]
        app.launch()

        let collectibles = app.descendants(matching: .any)["collectibleCount"]
        XCTAssertTrue(collectibles.waitForExistence(timeout: 5))
        XCTAssertEqual(collectibles.value as? String, "0")
        XCTAssertTrue(app.buttons["daySticker-7"].exists)
    }
}
