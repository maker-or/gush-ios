import XCTest

@MainActor
final class HomeStatusUITests: XCTestCase {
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
