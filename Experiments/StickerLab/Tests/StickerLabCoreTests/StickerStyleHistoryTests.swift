import Foundation
import Testing
import StickerLabCore

struct StickerStyleHistoryTests {
    private func testDays() throws -> (Calendar, [Date]) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "America/Los_Angeles"))
        let first = try #require(calendar.date(from: DateComponents(year: 2026, month: 3, day: 7, hour: 12)))
        let days = try (0..<16).map { offset in
            try #require(calendar.date(byAdding: .day, value: offset, to: first))
        }
        return (calendar, days)
    }

    @Test func materialCanAppearOnceInAnySevenLocalDays() throws {
        let (calendar, days) = try testDays()
        var history = StickerStyleHistory()

        let first = history.record("glass", on: days[0], calendar: calendar)
        let repeatOnSameDay = history.record("glass", on: days[0].addingTimeInterval(3600), calendar: calendar)
        let nextDay = history.record("glass", on: days[1], calendar: calendar)
        let thirdDay = history.record("glass", on: days[2], calendar: calendar)
        let sixthDay = history.record("glass", on: days[6], calendar: calendar)
        let nextWeek = history.record("glass", on: days[7], calendar: calendar)
        #expect(first)
        #expect(!repeatOnSameDay)
        #expect(!nextDay)
        #expect(!thirdDay)
        #expect(!sixthDay)
        #expect(nextWeek)
    }

    @Test func restoredHistoryBlocksThirdConsecutiveDisplayUntilAnotherStyleAppears() throws {
        let (calendar, days) = try testDays()
        let material = try #require(Catalog.styles.first?.material)
        var history = StickerStyleHistory()
        let first = history.record(material, on: days[0], calendar: calendar)
        let second = history.record(material, on: days[7], calendar: calendar)
        #expect(first && second)
        var restored = try JSONDecoder().decode(StickerStyleHistory.self, from: JSONEncoder().encode(history))
        #expect(!restored.availableStyles(on: days[14], calendar: calendar).contains { $0.material == material })
        let other = try #require(Catalog.styles.first { $0.material != material }?.material)
        let intervening = restored.record(other, on: days[14], calendar: calendar)
        #expect(intervening)
        #expect(restored.availableStyles(on: days[14], calendar: calendar).contains { $0.material == material })
    }

    @Test func exhaustedCatalogSkipsTheModel() async throws {
        let (calendar, days) = try testDays()
        var history = StickerStyleHistory()
        for style in Catalog.styles {
            let first = history.record(style.material, on: days[0], calendar: calendar)
            #expect(first)
        }
        let available = history.availableStyles(on: days[2], calendar: calendar)
        #expect(available.isEmpty)
        let scenario = try #require(Scenarios.all.first)
        let result = await Runner.run(scenario, run: 1, availableStyles: available)
        #expect(result.pick == nil)
        #expect(result.availableStickerIDs == [])
        #expect(result.toolCalls.isEmpty)
        #expect(result.seconds == 0)
        #expect(result.problems == ["no eligible styles"])
    }
}
