import XCTest

final class StickerQueueUITests: XCTestCase {
    func testPocketCountsDownWithoutReplacingTheDate() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "waiting"]
        app.launch()

        let pocket = app.buttons["pendingStickerQueue"]
        XCTAssertTrue(pocket.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["sheetDate"].exists)
        let initialValue = pocket.value as? String
        XCTAssertNotNil(initialValue)
        let ticks = NSPredicate { _, _ in (pocket.value as? String) != initialValue }
        wait(for: [XCTNSPredicateExpectation(predicate: ticks, object: nil)], timeout: 5)
    }

    func testRevealRestacksASpreadHomeBeforePlacingSticker() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "ready"]
        app.launch()

        let topSticker = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "chrome:sunny|walk")).firstMatch
        XCTAssertTrue(topSticker.waitForExistence(timeout: 5))
        topSticker.tap()
        let stackButton = app.buttons["Stack the day back up"]
        XCTAssertTrue(stackButton.waitForExistence(timeout: 5))

        let pocket = app.buttons["pendingStickerQueue"]
        XCTAssertTrue(pocket.waitForExistence(timeout: 5))
        pocket.tap()
        app.buttons["readyStickerRow"].tap()
        let back = app.descendants(matching: .any)["A new sticker, face down"]
        XCTAssertTrue(back.waitForExistence(timeout: 5))
        XCTAssertFalse(stackButton.exists)
        back.tap()

        let front = app.descendants(matching: .any)["Your sticker, on its backing paper"]
        XCTAssertTrue(front.waitForExistence(timeout: 5))
        front.tap()
        let landed = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "candy:sun's out")).firstMatch
        XCTAssertTrue(landed.waitForExistence(timeout: 8))
        XCTAssertFalse(stackButton.exists)
    }

    func testQueueShowsBothStatesAndOpensTheReadySticker() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "queue"]
        app.launch()

        let queue = app.buttons["pendingStickerQueue"]
        XCTAssertTrue(queue.waitForExistence(timeout: 5))
        queue.tap()
        XCTAssertTrue(app.staticTexts["sticker tray"].waitForExistence(timeout: 5))
        let tray = XCTAttachment(screenshot: app.screenshot())
        tray.name = "Sticker tray"
        tray.lifetime = .keepAlways
        add(tray)
        XCTAssertTrue(app.descendants(matching: .any).matching(identifier: "waitingStickerRow").firstMatch.exists)

        let ready = app.buttons.matching(identifier: "readyStickerRow").firstMatch
        XCTAssertTrue(ready.exists)
        ready.tap()
        XCTAssertTrue(app.staticTexts["revealGestureHint"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Play it again"].exists)
    }
}
