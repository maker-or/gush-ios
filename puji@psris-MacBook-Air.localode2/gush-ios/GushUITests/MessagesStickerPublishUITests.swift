import XCTest

@MainActor
final class MessagesStickerPublishUITests: XCTestCase {
    func testPlacedStickerIsExportedFromAnIsolatedJournal() {
        let app = XCUIApplication()
        let fixture = UUID().uuidString
        app.launchArguments = ["-test-journal", "-test-messages-publish", fixture, "-screen", "firstday"]
        app.launch()

        let tray = app.buttons["pendingStickerQueue"]
        XCTAssertTrue(tray.waitForExistence(timeout: 5))
        let exported = app.staticTexts["publishedMessagesFixture"]
        XCTAssertFalse(exported.exists, "Unopened stickers must not be exported")
        tray.tap()
        app.buttons["readyStickerRow"].tap()
        let back = app.descendants(matching: .any)["A new sticker, face down"]
        XCTAssertTrue(back.waitForExistence(timeout: 5))
        back.tap()
        let front = app.descendants(matching: .any)["Your sticker, on its backing paper"]
        XCTAssertTrue(front.waitForExistence(timeout: 5))
        front.tap()
        XCTAssertTrue(app.buttons["daySticker-1000"].waitForExistence(timeout: 8))
        XCTAssertTrue(exported.waitForExistence(timeout: 8), "Placement must produce a readable PNG in the App Group")
        XCTAssertEqual(exported.label, fixture)
    }
}
