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

        let first = history.record(.crayon, on: days[0], calendar: calendar)
        let repeatOnSameDay = history.record(.crayon, on: days[0].addingTimeInterval(3600), calendar: calendar)
        let nextDay = history.record(.crayon, on: days[1], calendar: calendar)
        let thirdDay = history.record(.crayon, on: days[2], calendar: calendar)
        let sixthDay = history.record(.crayon, on: days[6], calendar: calendar)
        let nextWeek = history.record(.crayon, on: days[7], calendar: calendar)
        #expect(first)
        #expect(!repeatOnSameDay)
        #expect(!nextDay)
        #expect(!thirdDay)
        #expect(!sixthDay)
        #expect(nextWeek)
    }

    /** A history written when materials were plain strings: object-shaped `daysByMaterial`, string array for recents. */
    @Test func legacyHistoryDecodesInObjectShape() throws {
        let (calendar, days) = try testDays()
        let legacy = #"{"daysByMaterial":{"crayon":[{"era":1,"year":2026,"month":3,"day":7}]},"recentMaterials":["crayon","knit"]}"#
        let history = try JSONDecoder().decode(StickerStyleHistory.self, from: Data(legacy.utf8))
        #expect(!history.canShow(.crayon, on: days[0], calendar: calendar))
        #expect(history.canShow(.knit, on: days[0], calendar: calendar))

        let encoded = try JSONEncoder().encode(history)
        #expect(String(data: encoded, encoding: .utf8)?.contains(#""crayon":"#) == true)
    }

    /** A retired material ("glass") in saved history is dropped; current materials keep their days. */
    @Test func historyWithUnknownMaterialStillDecodes() throws {
        let (calendar, days) = try testDays()
        let legacy = #"{"daysByMaterial":{"glass":[{"era":1,"year":2026,"month":3,"day":7}],"crayon":[{"era":1,"year":2026,"month":3,"day":7}]},"recentMaterials":["glass","crayon"]}"#
        let history = try JSONDecoder().decode(StickerStyleHistory.self, from: Data(legacy.utf8))
        #expect(!history.canShow(.crayon, on: days[0], calendar: calendar))
        #expect(history.canShow(.knit, on: days[0], calendar: calendar))
    }

    /** 2023-02-20 and 2023-03-22 (Gregorian) are both lunar month 2, day 1; March is the leap month. */
    @Test func leapMonthDoesNotCollideWithSameNumberedMonth() throws {
        var calendar = Calendar(identifier: .chinese)
        calendar.timeZone = try #require(TimeZone(secondsFromGMT: 0))
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        let recorded = try #require(gregorian.date(from: DateComponents(year: 2023, month: 2, day: 20, hour: 12)))
        let leap = try #require(gregorian.date(from: DateComponents(year: 2023, month: 3, day: 22, hour: 12)))

        var history = StickerStyleHistory()
        let recordedOk = history.record(.crayon, on: recorded, calendar: calendar)
        #expect(recordedOk)
        #expect(history.canShow(.crayon, on: leap, calendar: calendar))

        let restored = try JSONDecoder().decode(StickerStyleHistory.self, from: JSONEncoder().encode(history))
        #expect(restored.canShow(.crayon, on: leap, calendar: calendar))
        #expect(!restored.canShow(.crayon, on: recorded, calendar: calendar))

        // a legacy save with no isLeapMonth flag counts as the ordinary month
        let legacy = #"{"daysByMaterial":{"crayon":[{"era":78,"year":40,"month":2,"day":1}]}}"#
        let legacyHistory = try JSONDecoder().decode(StickerStyleHistory.self, from: Data(legacy.utf8))
        #expect(!legacyHistory.canShow(.crayon, on: recorded, calendar: calendar))
        #expect(legacyHistory.canShow(.crayon, on: leap, calendar: calendar))
    }

    /** An unknown material between two candies breaks the streak instead of merging them into one. */
    @Test func unknownRecentMaterialResetsStreak() throws {
        let (calendar, days) = try testDays()
        let legacy = #"{"daysByMaterial":{},"recentMaterials":["crayon","retired","crayon"]}"#
        let history = try JSONDecoder().decode(StickerStyleHistory.self, from: Data(legacy.utf8))
        #expect(history.canShow(.crayon, on: days[14], calendar: calendar))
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
