// Run with swiftc Gush/Model/TicketStreak.swift Scripts/check-ticket-streak.swift -o /tmp/gush-streak && /tmp/gush-streak
import Foundation

@main
struct CheckTicketStreak {
    static func main() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Los_Angeles")!
        let start = calendar.date(from: DateComponents(year: 2026, month: 3, day: 7, hour: 12))!
        func day(_ index: Int) -> Date { calendar.date(byAdding: .day, value: index, to: start)! }
        var streak = TicketStreak(calendar: calendar)
        func earn(_ gems: Int, on index: Int, goal: Int = 5) {
            for _ in 0..<gems { streak.record(at: day(index), goal: goal) }
        }
        func check(_ index: Int, _ expected: Int) {
            precondition(streak.count(asOf: day(index)) == expected, "Wrong streak on day \\(index)")
        }

        check(0, 0)
        earn(4, on: 0)
        check(0, 0)
        earn(1, on: 0)
        check(0, 1)
        earn(3, on: 0)
        check(0, 1)
        earn(3, on: 1)
        check(1, 1) // still time to finish
        check(2, 0) // the previous day was missed
        earn(1, on: 2, goal: 1)
        check(2, 1)
        earn(10, on: 3, goal: 10)
        check(3, 2)
        check(4, 2)
        check(5, 0) // no recordings at all yesterday
        earn(2, on: 1)
        check(2, 3) // consecutive days across a daylight-saving change
        print("Ticket streak checks passed")
    }
}
