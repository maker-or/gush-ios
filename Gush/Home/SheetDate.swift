import SwiftUI

/// The daily commitment shown at the top of Home and in its onboarding preview.
struct HomeDailyTicket: View {
    let date: Date
    let isVisible: Bool
    var fadesInPreview = true

    @Environment(GushStore.self) private var store
    @Environment(\.calendar) private var calendar
    @AppStorage(GushStore.dailyTalkGoalKey) private var savedGoal = 0
    @AppStorage(GushStore.reminderCountKey) private var legacyReminders = 0

    var body: some View {
        let goal = GushStore.dailyTalkGoal(saved: savedGoal, legacyReminders: legacyReminders)
        let progress = store.ticketProgress(on: date, goal: goal, calendar: calendar)
        GoldenTicketView(date: date, goal: goal, completed: progress.completed, claimedAt: progress.claimedAt,
                         blendsIntoSheet: fadesInPreview, castsShadow: false)
            .frame(maxWidth: 324)
            .environment(\.ticketIsVisible, isVisible)
            .accessibilityIdentifier("sheetDate")
    }
}
