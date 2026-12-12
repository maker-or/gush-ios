import XCTest

@MainActor
final class HomeMomentUITests: XCTestCase {
    func testOpeningTheArchivePausesTheSelectedHomeMoment() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "home"]
        app.launch()

        let sticker = app.buttons["daySticker-0"]
        XCTAssertTrue(sticker.waitForExistence(timeout: 5))
        sticker.tap()
        let play = app.buttons["Play"]
        XCTAssertTrue(play.waitForExistence(timeout: 5))
        play.tap()
        XCTAssertTrue(app.buttons["Pause"].exists)
        app.buttons["Your life"].tap()
        let back = app.buttons["Back to today"]
        XCTAssertTrue(back.waitForExistence(timeout: 5))
        back.tap()
        XCTAssertTrue(play.waitForExistence(timeout: 3), "Playback should stay paused on return")
    }
}
