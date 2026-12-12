import Foundation

/// The first recording locks that day's commitment. An unfinished today is still in play.
struct TicketStreak {
    private struct Day {
        var count: Int
        let goal: Int
    }

    private let calendar: Calendar
    private var days: [Date: Day] = [:]

    init(calendar: Calendar) {
        self.calendar = calendar
    }

    mutating func record(at date: Date, goal: Int) {
        let day = calendar.startOfDay(for: date)
        days[day, default: Day(count: 0, goal: goal)].count += 1
    }

    func count(asOf date: Date) -> Int {
        var day = calendar.startOfDay(for: date)
        var count = 0
        while true {
            if let progress = days[day], progress.count >= progress.goal {
                count += 1
            } else if count > 0 || !calendar.isDate(day, inSameDayAs: date) {
                break
            }
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = calendar.startOfDay(for: previous)
        }
        return count
    }
}
