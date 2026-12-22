import XCTest

@MainActor
final class StickerQueueUITests: XCTestCase {
    func testCountdownTicksBesideTheGems() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "waiting"]
        app.launch()

        let pocket = app.buttons["pendingStickerQueue"]
        XCTAssertTrue(pocket.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["collectibleCount"].exists)
        let initialValue = pocket.value as? String
        XCTAssertNotNil(initialValue)
        let ticks = NSPredicate { _, _ in (pocket.value as? String) != initialValue }
        wait(for: [XCTNSPredicateExpectation(predicate: ticks, object: nil)], timeout: 5)
    }

    func testShortPeelReturnsToPaperThenFullDragPlacesSticker() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-test-profile", UUID().uuidString, "-screen", "ready", "-test-peel"]
        app.launch()
        // a sticker that's never been opened, so it can only reach the grid by being peeled
        let placed = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "crayon:sun's|out")).firstMatch
        let back = app.descendants(matching: .any)["A new sticker, face down"]
        XCTAssertTrue(back.waitForExistence(timeout: 5))
        XCTAssertFalse(placed.exists)
        XCTAssertFalse(app.buttons["Play it again"].exists)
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
        app.launchArguments = ["-test-journal", "-screen", "ready", "-test-peel"]
        app.launch()

        let stickers = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "daySticker-"))
        let back = app.descendants(matching: .any)["A new sticker, face down"]
        XCTAssertTrue(back.waitForExistence(timeout: 5))
        back.tap()

        let front = app.descendants(matching: .any)["Your sticker, on its backing paper"]
        XCTAssertTrue(front.waitForExistence(timeout: 5))
        front.tap()
        let landed = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "crayon:sun's|out")).firstMatch
        XCTAssertTrue(landed.waitForExistence(timeout: 8))
        // the samples are still there under it; the list only builds the rows near the screen
        XCTAssertTrue(app.buttons["daySticker-7"].exists)
        // newest first: the new sticker takes the first row
        let topSticker = stickers.allElementsBoundByIndex.min { a, b in
            (a.frame.minY, a.frame.minX) < (b.frame.minY, b.frame.minX)
        }
        XCTAssertEqual(topSticker?.label, landed.label)
    }
}
