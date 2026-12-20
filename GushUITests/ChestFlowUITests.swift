import XCTest

@MainActor
final class ChestFlowUITests: XCTestCase {
    func testDoneSealsRecordingAndShowsCountdown() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-test-profile", UUID().uuidString, "-screen", "talk"]
        app.launch()
        let done = app.buttons["Done"]
        XCTAssertTrue(done.waitForExistence(timeout: 8))
        done.tap()
        let next = app.buttons["Continue"]
        XCTAssertTrue(next.waitForExistence(timeout: 10))
        XCTAssertTrue(next.wait(for: \.isEnabled, toEqual: true, timeout: 10))
        XCTAssertTrue(next.isHittable)
        XCTAssertFalse(done.exists)
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "Recording sealed"
        shot.lifetime = .keepAlways
        add(shot)
    }

    func testSingleTapOpensChestEvenWithPendingStickers() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-test-profile", UUID().uuidString, "-screen", "queue"]
        app.launch()
        let dial = app.buttons["pendingStickerQueue"]
        XCTAssertTrue(dial.waitForExistence(timeout: 8))
        XCTAssertEqual(dial.value as? String, "2 stickers, 1 ready")
        XCTAssertFalse(app.buttons["openStickerTray"].exists)
        XCTAssertEqual(dial.label, "View chest")
        dial.tap()
        let flow = app.buttons["chestFlow"]
        XCTAssertTrue(flow.waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["sticker tray"].exists)
        XCTAssertTrue(flow.wait(for: \.label, toEqual: "Open chest", timeout: 5))
        Thread.sleep(forTimeInterval: 0.8)
        flow.tap()
        let card = app.descendants(matching: .any)["stickerCard"]
        XCTAssertTrue(card.waitForExistence(timeout: 5))
        XCTAssertEqual(card.value as? String, "ready to peel")
        let corner = card.coordinate(withNormalizedOffset: CGVector(dx: 0.78, dy: 0.78))
        let end = card.coordinate(withNormalizedOffset: CGVector(dx: 0.15, dy: 0.15))
        corner.press(forDuration: 0.1, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.3)
        let sticker = app.buttons["daySticker--100"]
        XCTAssertTrue(sticker.waitForExistence(timeout: 8))
        XCTAssertTrue(sticker.label.hasPrefix("crayon:sun's|out"))
        XCTAssertTrue((dial.value as? String)?.hasPrefix("1 sticker, ") == true)
        XCTAssertFalse(app.buttons["daySticker--101"].exists)
        XCTAssertFalse(app.buttons["openStickerTray"].exists)
        XCTAssertFalse(app.staticTexts["sticker tray"].exists)
    }

    func testCloseSealLabReturnsHome() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-test-profile", UUID().uuidString, "-screen", "seal-lab"]
        app.launch()
        let close = app.buttons["Close"]
        XCTAssertTrue(close.waitForExistence(timeout: 8))
        close.tap()
        XCTAssertTrue(app.buttons["pendingStickerQueue"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Replay"].exists)
    }

    func testTapPeelLandsOnHome() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-test-profile", UUID().uuidString, "-screen", "chest-flow"]
        app.launch()
        let flow = app.buttons["chestFlow"]
        XCTAssertTrue(flow.waitForExistence(timeout: 8))
        Thread.sleep(forTimeInterval: 0.8)
        flow.tap()
        let card = app.descendants(matching: .any)["stickerCard"]
        XCTAssertTrue(card.waitForExistence(timeout: 5))
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "Sticker on backing paper"
        shot.lifetime = .keepAlways
        add(shot)
        card.tap()
        let sticker = app.buttons["daySticker--100"]
        XCTAssertTrue(sticker.waitForExistence(timeout: 8))
        XCTAssertEqual(app.buttons["pendingStickerQueue"].value as? String, "empty")
        let next = app.buttons["daySticker-7"]
        XCTAssertEqual(sticker.frame.midX, next.frame.midX, accuracy: 2)
        XCTAssertLessThan(sticker.frame.maxY, next.frame.minY)
        let home = XCTAttachment(screenshot: app.screenshot())
        home.name = "Peeled sticker on Home"
        home.lifetime = .keepAlways
        add(home)
    }
}
