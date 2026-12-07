import XCTest

final class SheetDateUITests: XCTestCase {
    func testHomeDateShowsToday() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "firstday"]
        app.launch()

        let date = app.descendants(matching: .any)["sheetDate"]
        XCTAssertTrue(date.waitForExistence(timeout: 5))
        XCTAssertEqual(date.label, Date.now.formatted(date: .long, time: .omitted))
    }
}
