import XCTest

@MainActor
final class SheetDateUITests: XCTestCase {
    func testHomeDateShowsToday() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "firstday"]
        app.launch()

        let date = app.descendants(matching: .any)["sheetDate"]
        XCTAssertTrue(date.waitForExistence(timeout: 5))
        XCTAssertEqual(date.label, Date.now.formatted(date: .long, time: .omitted))
        XCTAssertEqual(date.value as? String, "No moment saved today")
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
