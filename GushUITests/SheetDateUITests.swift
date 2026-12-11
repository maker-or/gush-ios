import XCTest

@MainActor
final class SheetDateUITests: XCTestCase {
    func testHomeDateShowsToday() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "firstday", "-dailyTalkGoal", "5"]
        app.launch()

        let date = app.descendants(matching: .any)["sheetDate"]
        XCTAssertTrue(date.waitForExistence(timeout: 5))
        let today = Date.now
        let day = today.formatted(.dateTime.day())
        let month = today.formatted(.dateTime.month(.wide))
        XCTAssertEqual(date.label, "Ticket for \(day) \(month), 0 of 5 talks.")
    }

    func testSampleStickersDoNotCountAsEarnedCollectibles() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "home"]
        app.launch()

        let collectibles = app.descendants(matching: .any)["collectibleCount"]
        XCTAssertTrue(collectibles.waitForExistence(timeout: 5))
        XCTAssertEqual(collectibles.value as? String, "0")
        XCTAssertTrue(app.buttons["daySticker-7"].exists)
    }

    func testTicketDemoFillsThenClaims() {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-screen", "golden-ticket"]
        app.launch()

        let log = app.buttons["Log a talk"]
        let ticket = app.descendants(matching: .any)["goldenTicketDemoTicket"]
        XCTAssertTrue(log.waitForExistence(timeout: 5))
        XCTAssertTrue(ticket.label.hasSuffix("0 of 5 talks."))
        log.tap()
        let filling = NSPredicate(format: "label ENDSWITH %@", "1 of 5 talks.")
        XCTAssertTrue(XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: filling, object: ticket)], timeout: 3) == .completed)
        XCTAssertFalse(app.buttons["Reset ticket"].exists)

        for _ in 0..<4 { log.tap() }
        let reset = app.buttons["Reset ticket"]
        XCTAssertTrue(reset.waitForExistence(timeout: 6))
        XCTAssertTrue(ticket.label.hasPrefix("Golden Ticket for "))
        XCTAssertFalse(log.isEnabled)

        reset.tap()
        let empty = NSPredicate(format: "label ENDSWITH %@", "0 of 5 talks.")
        XCTAssertTrue(XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: empty, object: ticket)], timeout: 3) == .completed)
        XCTAssertTrue(log.isEnabled)
    }
}
