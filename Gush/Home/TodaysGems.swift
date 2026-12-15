import SwiftUI

/// Which of today's gems are earned, and where the next one goes.
struct TicketGems {
    let goal: Int
    let total: Int
    /** a gem is on its way to this ticket */
    let expectsGem: Bool
    /** when the day's last needed Gem was kept */
    let claimedAt: Date?

    var completed: Int { min(total, goal) }
    /** past the goal they share one bonus gem */
    var extra: Int { max(0, total - goal) }
    /** the next gem's place */
    var target: Int { completed }
    /** the newest gem's place */
    var landed: Int { max(0, min(total - 1, goal)) }
    var landingCompletesGoal: Bool { total == goal - 1 }
    private var showsBonus: Bool { extra > 0 || (expectsGem && target == goal) }
    /** sockets shown: the goal's, and the bonus gem's once there's one (or one's on its way) */
    var sockets: Int { max(1, goal + (showsBonus ? 1 : 0)) }

    /** the gems on `date`'s ticket, holding back one that's still on its way */
    @MainActor static func on(_ date: Date, store: GushStore, calendar: Calendar, configuredGoal: Int,
                              pendingGem: GemReward?, previewGems: PreviewGems?) -> TicketGems {
        let recordings = store.ticketGems(on: date, calendar: calendar)
        let goal = recordings.first?.commitment ?? configuredGoal
        // a saved recording isn't shown until its gem lands
        let isHeldBack = pendingGem?.slotID.map { id in recordings.contains { $0.id == id } } ?? false
        // a saved recording only lands on the day it was kept: past midnight it isn't this ticket's
        let expectsGem = pendingGem.map { $0.slotID == nil || isHeldBack } ?? false
        // practice gems from the states gallery only count on the day they landed
        let practice = previewGems.map { calendar.isDate($0.day, inSameDayAs: date) ? $0.count : 0 } ?? 0
        let shown = isHeldBack ? recordings.filter { $0.id != pendingGem?.slotID } : recordings
        let total = shown.count + practice
        let claimedAt = goal > 0 && shown.count >= goal ? shown[goal - 1].keptAt ?? shown[goal - 1].date : nil
        return TicketGems(goal: goal, total: total, expectsGem: expectsGem, claimedAt: claimedAt)
    }
}

struct GemLanding: Equatable {
    let rect: CGRect
    let cut: GemCut
    /** the ticket's shade where it lands */
    let color: Color
    /** it's the last gem the day needs */
    let completesGoal: Bool
    /** the ticket's day */
    let day: Date
    /** false when the gem on its way belongs to another day's ticket */
    var receives = true
}

/// Gems landed by the states gallery's practice runs: shown on that day's ticket, never saved.
struct PreviewGems: Equatable {
    let day: Date
    var count: Int
}

struct GemLandingAnchor: PreferenceKey {
    struct Location {
        let bounds: Anchor<CGRect>
        let cut: GemCut
        let color: Color
        let completesGoal: Bool
        let day: Date
        let receives: Bool
    }

    static let defaultValue: Location? = nil

    static func reduce(value: inout Location?, nextValue: () -> Location?) {
        value = nextValue() ?? value
    }
}
