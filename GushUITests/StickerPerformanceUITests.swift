import XCTest

@MainActor
final class StickerPerformanceUITests: XCTestCase {
    private func launchJournal(ready: Bool = false) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-test-journal", "-test-profile", UUID().uuidString,
                               "-test-sticker-load", "-screen", "firstday", "-gushShowTestData", "NO"]
        if ready { app.launchArguments.append("-test-ready-sticker") }
        app.launch()
        return app
    }

    func testArchiveKeepsEveryMomentWhenThePileIsFull() {
        let app = launchJournal()
        let archive = app.buttons["Your life"]
        XCTAssertTrue(archive.waitForExistence(timeout: 10))
        archive.tap()
        let day = app.buttons.matching(NSPredicate(format: "label ENDSWITH %@", ", 8 moments")).firstMatch
        XCTAssertTrue(day.waitForExistence(timeout: 6))
        day.tap()
        let detail = app.scrollViews["archiveMoments"]
        XCTAssertTrue(detail.waitForExistence(timeout: 5))
        // Only the visible part of a long day is loaded. Visit every row in either layout.
        let moments = detail.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "12:00, "))
        var seen = Set(moments.allElementsBoundByIndex.map(\.identifier))
        for _ in 0..<5 where seen.count < 8 {
            detail.swipeUp(velocity: .slow)
            seen.formUnion(moments.allElementsBoundByIndex.map(\.identifier))
        }
        XCTAssertEqual(seen, Set((0..<8).map { "archiveMoment-\($0)" }))
        let calendar = app.scrollViews["archiveCalendar"]
        let back = app.buttons["Back to your life"]
        if back.exists { back.tap() }
        XCTAssertTrue(calendar.waitForExistence(timeout: 5))
        let today = app.buttons.matching(NSPredicate(format: "label ENDSWITH %@", ", 60 moments")).firstMatch
        XCTAssertTrue(app.buttons["Back to today"].waitForExistence(timeout: 5))
        // Late in the month, the lazy calendar hasn't created today's cell yet.
        for _ in 0..<5 where !today.exists { calendar.swipeUp(velocity: .slow) }
        XCTAssertTrue(today.waitForExistence(timeout: 3))
        today.tap()
        XCTAssertTrue(app.buttons["daySticker-1419"].waitForExistence(timeout: 5))
    }

    func testRevealOnLongStickerSheet() {
        let app = launchJournal(ready: true)
        let tray = app.buttons["pendingStickerQueue"]
        XCTAssertTrue(tray.waitForExistence(timeout: 10))
        tray.tap()
        app.buttons["readyStickerRow"].tap()
        let back = app.descendants(matching: .any)["A new sticker, face down"]
        XCTAssertTrue(back.waitForExistence(timeout: 5))
        back.tap()
        let front = app.descendants(matching: .any)["Your sticker, on its backing paper"]
        XCTAssertTrue(front.waitForExistence(timeout: 5))
        front.tap()
        let landed = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "candy:sun's out")).firstMatch
        XCTAssertTrue(landed.waitForExistence(timeout: 8))
        XCTAssertTrue(front.waitForNonExistence(timeout: 5))
    }

    func testScrollLongStickerSheet() {
        let app = launchJournal()
        let grid = app.scrollViews.firstMatch
        XCTAssertTrue(grid.buttons["daySticker-1419"].waitForExistence(timeout: 10))

        let options = XCTMeasureOptions()
        options.iterationCount = 3
        measure(metrics: [XCTHitchMetric(application: app), XCTCPUMetric(application: app),
                          XCTMemoryMetric(application: app)], options: options) {
            grid.swipeUp(velocity: .fast)
            grid.swipeUp(velocity: .fast)
            grid.swipeDown(velocity: .fast)
            grid.swipeDown(velocity: .fast)
        }
    }
}
