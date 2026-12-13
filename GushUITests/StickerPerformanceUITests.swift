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
        let day = app.buttons.matching(NSPredicate(format: "label ENDSWITH %@", ", 6 moments")).firstMatch
        XCTAssertTrue(day.waitForExistence(timeout: 6))
        day.tap()
        let back = app.buttons["Back to your life"]
        XCTAssertTrue(back.waitForExistence(timeout: 5))
        let moments = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "12:00, "))
        XCTAssertEqual(moments.count, 6)
        back.tap()
        let today = app.buttons.matching(NSPredicate(format: "label ENDSWITH %@", ", 60 moments")).firstMatch
        XCTAssertTrue(app.buttons["Back to today"].waitForExistence(timeout: 5))
        // Late in the month, the lazy calendar hasn't created today's cell yet.
        for _ in 0..<4 where !today.exists { app.swipeUp(velocity: .slow) }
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
