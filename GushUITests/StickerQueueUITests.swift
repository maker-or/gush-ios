import XCTest

@MainActor
final class StickerQueueUITests: XCTestCase {
    func testPocketCountsDownWithoutReplacingTheDate() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "waiting"]
        app.launch()

        let pocket = app.buttons["pendingStickerQueue"]
        XCTAssertTrue(pocket.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["sheetDate"].exists)
        XCTAssertEqual(pocket.staticTexts["stickerQueueExtra"].label, "+1")
        let initialValue = pocket.value as? String
        XCTAssertNotNil(initialValue)
        let ticks = NSPredicate { _, _ in (pocket.value as? String) != initialValue }
        wait(for: [XCTNSPredicateExpectation(predicate: ticks, object: nil)], timeout: 5)
    }

    func testSwipePreviewsNextCountdownThenRestoresPrimary() {
        for screen in ["waiting", "queue"] {
            let app = XCUIApplication()
            app.launchArguments = ["-test-journal", "-screen", screen]
            app.launch()
            let pocket = app.buttons["pendingStickerQueue"]
            XCTAssertTrue(pocket.waitForExistence(timeout: 5))
            let pill = pocket.staticTexts["stickerQueueTime"]
            let original = pill.label
            let start = pill.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.9))
            start.press(forDuration: 0.05, thenDragTo: start.withOffset(CGVector(dx: 0, dy: -36)))
            XCTAssertFalse(app.staticTexts["sticker tray"].exists)
            XCTAssertGreaterThan(pill.label, "1:35")
            XCTAssertTrue(pill.label.contains(":"))
            XCTAssertNotEqual(pill.label, original)
            let restored = NSPredicate { _, _ in screen == "queue" ? pill.label == "Peel" : pill.label < "1:30" }
            wait(for: [XCTNSPredicateExpectation(predicate: restored, object: pill)], timeout: 5)
            app.terminate()
        }
    }

    func testShortPeelReturnsToPaperThenFullDragPlacesSticker() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-test-profile", UUID().uuidString, "-screen", "ready"]
        app.launch()
        // a sticker that's never been opened, so it can only reach the grid by being peeled
        let placed = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "candy:sun's out")).firstMatch
        let pocket = app.buttons["pendingStickerQueue"]
        XCTAssertTrue(pocket.waitForExistence(timeout: 5))
        XCTAssertFalse(placed.exists)
        pocket.tap()
        let ready = app.buttons["readyStickerRow"]
        XCTAssertTrue(ready.waitForExistence(timeout: 5))
        ready.tap()
        let back = app.descendants(matching: .any)["A new sticker, face down"]
        XCTAssertTrue(back.waitForExistence(timeout: 5))
        back.tap()
        let front = app.descendants(matching: .any)["Your sticker, on its backing paper"]
        XCTAssertTrue(front.waitForExistence(timeout: 5))
        let onPaper = NSPredicate(format: "value == %@", "ready to peel")
        let corner = front.coordinate(withNormalizedOffset: CGVector(dx: 0.78, dy: 0.78))
        let smallPull = front.coordinate(withNormalizedOffset: CGVector(dx: 0.73, dy: 0.73))
        corner.press(forDuration: 0.1, thenDragTo: smallPull, withVelocity: .slow, thenHoldForDuration: 0.3)
        // back on its paper, not carried on into the peel
        wait(for: [XCTNSPredicateExpectation(predicate: onPaper, object: front)], timeout: 3)
        XCTAssertFalse(placed.exists)
        let fullPull = front.coordinate(withNormalizedOffset: CGVector(dx: 0.15, dy: 0.15))
        corner.press(forDuration: 0.1, thenDragTo: fullPull, withVelocity: .slow, thenHoldForDuration: 0.3)
        XCTAssertTrue(placed.waitForExistence(timeout: 8))
        XCTAssertTrue(front.waitForNonExistence(timeout: 5))
    }

    func testRevealedStickerLandsFirstInTheGrid() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "ready"]
        app.launch()

        let stickers = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "daySticker-"))
        XCTAssertTrue(stickers.firstMatch.waitForExistence(timeout: 5))
        let before = stickers.count

        let pocket = app.buttons["pendingStickerQueue"]
        XCTAssertTrue(pocket.waitForExistence(timeout: 5))
        XCTAssertEqual(pocket.value as? String, "1 sticker, 1 ready to peel")
        XCTAssertFalse(pocket.staticTexts["stickerQueueExtra"].exists)
        pocket.tap()
        let ready = app.buttons["readyStickerRow"]
        XCTAssertTrue(ready.waitForExistence(timeout: 5))
        ready.tap()
        let back = app.descendants(matching: .any)["A new sticker, face down"]
        XCTAssertTrue(back.waitForExistence(timeout: 5))
        back.tap()

        let front = app.descendants(matching: .any)["Your sticker, on its backing paper"]
        XCTAssertTrue(front.waitForExistence(timeout: 5))
        front.tap()
        let landed = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "candy:sun's out")).firstMatch
        XCTAssertTrue(landed.waitForExistence(timeout: 8))
        XCTAssertEqual(stickers.count, before + 1)
        // newest first: the new sticker takes the top-left spot
        let topLeft = stickers.allElementsBoundByIndex.min { a, b in
            (a.frame.minY, a.frame.minX) < (b.frame.minY, b.frame.minX)
        }
        XCTAssertEqual(topLeft?.label, landed.label)
    }

    func testQueueShowsBothStatesAndOpensTheReadySticker() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "queue"]
        app.launch()

        let queue = app.buttons["pendingStickerQueue"]
        XCTAssertTrue(queue.waitForExistence(timeout: 5))
        XCTAssertEqual(queue.staticTexts["stickerQueueTime"].label, "Peel")
        XCTAssertEqual(queue.staticTexts["stickerQueueExtra"].label, "+1")
        XCTAssertTrue((queue.value as? String)?.contains("ready to peel") == true)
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
