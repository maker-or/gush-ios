import XCTest

final class MessagesStickerPublishUITests: XCTestCase {
    func testPlacedStickerIsExportedFromAnIsolatedJournal() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-test-messages-publish", "-screen", "firstday"]
        app.launch()

        let tray = app.buttons["pendingStickerQueue"]
        XCTAssertTrue(tray.waitForExistence(timeout: 5))
        tray.tap()
        app.buttons["readyStickerRow"].tap()
        let back = app.descendants(matching: .any)["A new sticker, face down"]
        XCTAssertTrue(back.waitForExistence(timeout: 5))
        back.tap()
        let front = app.descendants(matching: .any)["Your sticker, on its backing paper"]
        XCTAssertTrue(front.waitForExistence(timeout: 5))
        front.tap()
        XCTAssertTrue(app.buttons["daySticker-1000"].waitForExistence(timeout: 8))
        // The simulator smoke check inspects the separate MessagesStickerPublishTest App Group folder.
    }
}
