import XCTest

/// Holding and dragging a sticker makes room for it in either the two- or four-column grid.
@MainActor
final class StickerMoveUITests: XCTestCase {
    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        // a fresh journal and fresh settings, so no order from an earlier run carries over
        app.launchArguments = ["-test-journal", "-test-profile", UUID().uuidString, "-screen", "home"]
        app.launch()
        return app
    }

    /** the grid's stickers, top left first, row by row */
    private func stickers(_ app: XCUIApplication) -> [XCUIElement] {
        let all = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "daySticker-")).allElementsBoundByIndex
        return all.filter { $0.frame.height > 0 }.sorted {
            abs($0.frame.minY - $1.frame.minY) > 10 ? $0.frame.minY < $1.frame.minY : $0.frame.minX < $1.frame.minX
        }
    }

    func testHoldAndReleaseLeavesTheStickerWhereItWas() {
        let app = launch()
        let first = app.buttons["daySticker-0"]
        XCTAssertTrue(first.waitForExistence(timeout: 5))
        let grid = stickers(app)
        guard grid.count >= 2 else { return XCTFail("Home needs two stickers, found \(grid.count)") }
        let sticker = grid[0]
        let before = sticker.frame
        sticker.press(forDuration: 0.6)
        XCTAssertFalse(app.buttons["Play"].waitForExistence(timeout: 1), "A hold isn't a tap: no moment opens")
        XCTAssertEqual(sticker.frame.midX, before.midX, accuracy: 3)
        XCTAssertEqual(sticker.frame.midY, before.midY, accuracy: 3)
    }

    func testDraggingTheFirstStickerOntoTheSecondSwapsThem() {
        let app = launch()
        XCTAssertTrue(app.buttons["daySticker-0"].waitForExistence(timeout: 5))
        let grid = stickers(app)
        guard grid.count >= 2 else { return XCTFail("Home needs two stickers, found \(grid.count)") }
        let first = grid[0], second = grid[1]
        let firstID = first.identifier, secondID = second.identifier
        let firstSpot = first.frame, secondSpot = second.frame

        let start = first.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let end = second.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        start.press(forDuration: 0.6, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.3)

        let moved = app.buttons[firstID], made = app.buttons[secondID]
        let swapped = NSPredicate { _, _ in
            abs(moved.frame.midX - secondSpot.midX) < 5 && abs(moved.frame.midY - secondSpot.midY) < 5
                && abs(made.frame.midX - firstSpot.midX) < 5 && abs(made.frame.midY - firstSpot.midY) < 5
        }
        let result = XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: swapped, object: nil)], timeout: 5)
        XCTAssertEqual(result, .completed, "Moved: \(moved.frame), other: \(made.frame)")
        XCTAssertFalse(app.buttons["Play"].exists, "Moving a sticker doesn't open its moment")
    }

    func testTappingAStickerStillOpensItsMoment() {
        let app = launch()
        let sticker = app.buttons["daySticker-0"]
        XCTAssertTrue(sticker.waitForExistence(timeout: 5))
        sticker.tap()
        XCTAssertTrue(app.buttons["Play"].waitForExistence(timeout: 5))
    }

    func testGridScrollsToLastStickerAndKeepsUpwardDropInView() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-test-profile", UUID().uuidString, "-screen", "stickers"]
        app.launch()

        let grid = app.scrollViews.firstMatch
        let talk = app.buttons["holdToTalk"]
        let status = app.descendants(matching: .any)["collectibleCount"]
        XCTAssertTrue(talk.waitForExistence(timeout: 5))
        XCTAssertTrue(status.exists)
        let talkFrame = talk.frame
        let statusTop = status.frame.minY
        let sheetTop = grid.frame.minY
        XCTAssertLessThanOrEqual(grid.frame.maxY, talkFrame.minY + 4, "The sheet stops above the talk button")

        let first = grid.buttons["daySticker-19"], last = grid.buttons["daySticker-10"]
        let firstTop = first.frame.minY
        let leftColumn = first.frame.midX
        grid.swipeUp(velocity: .slow)
        XCTAssertTrue(!first.exists || first.frame.minY < firstTop - 20, "A swipe starting on a sticker scrolls the grid")
        let start = grid.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
        let end = grid.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.2))
        for _ in 0..<5 {
            start.press(forDuration: 0.01, thenDragTo: end)
            XCTAssertEqual(status.frame.minY, statusTop, accuracy: 2)
            XCTAssertEqual(grid.frame.minY, sheetTop, accuracy: 2)
        }

        XCTAssertTrue(last.exists)
        XCTAssertLessThanOrEqual(last.frame.maxY, grid.frame.maxY + 2, "The last sticker scrolls fully into the sheet")
        XCTAssertGreaterThanOrEqual(last.frame.minY, grid.frame.minY - 2, "The last sticker isn't clipped at the top")
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "Grid scrolled to the end"
        shot.lifetime = .keepAlways
        add(shot)
        XCTAssertEqual(talk.frame.minY, talkFrame.minY, accuracy: 2)

        // Use the actual first column. The grid may have four columns or a side toolbar.
        let fade = min(96, last.frame.minY - sheetTop)
        let dragStart = last.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let above = grid.coordinate(withNormalizedOffset: .zero)
            .withOffset(CGVector(dx: leftColumn - grid.frame.minX, dy: -min(100, sheetTop - 8)))
        dragStart.press(forDuration: 0.6, thenDragTo: above, withVelocity: .slow, thenHoldForDuration: 0.3)

        let visible = NSPredicate { _, _ in
            last.exists && last.frame.minY >= sheetTop + fade - 1 && last.frame.maxY <= grid.frame.maxY + 2
                && abs(last.frame.midX - leftColumn) < 5
        }
        let moved = XCTNSPredicateExpectation(predicate: visible, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [moved], timeout: 5), .completed)
    }
}
