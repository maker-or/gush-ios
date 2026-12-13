import SwiftUI

/// Journal IDs stay here. Only aggregate observations reach the report.
@MainActor
final class StickerReturnTracker {
    private struct Wait {
        let start: ContinuousClock.Instant
        let timerRemainingMS: Double
    }

    private static let lastCheckedKey = "gushLastStickerCheckedOnReturn"
    private let defaults: UserDefaults
    private let record: (PerformanceReport.Event, ContinuousClock.Instant) -> Void
    private var waiting: [Int: Wait] = [:]
    private var returning = true

    init(defaults: UserDefaults, record: @escaping (PerformanceReport.Event, ContinuousClock.Instant) -> Void = {
        Performance.record($0, measuredAt: $1)
    }) {
        self.defaults = defaults
        self.record = record
    }

    func update(_ phase: ScenePhase, entries: [DaySlot], opening: Int?,
                now: Date = .now, instant: ContinuousClock.Instant = .now) {
        if phase == .background {
            returning = true
            for wait in waiting.values { record(.stickerReturn(.leftBeforeReady), wait.start) }
            waiting.removeAll()
        }
        // A permission prompt or Control Center can cause inactive → active
        // without the user ever leaving Gush.
        guard phase == .active, returning else { return }
        returning = false
        let last = defaults.integer(forKey: Self.lastCheckedKey)
        var newest = last
        // Saved IDs increase monotonically. A single private cursor avoids a
        // journal rewrite or a growing list of IDs on every foreground event.
        for slot in entries.reversed() {
            guard slot.id > last else { break }
            guard slot.recording != nil, slot.keptAt != nil,
                  slot.isGenerating || slot.isTimeSticker != nil else { continue }
            newest = max(newest, slot.id)
            guard slot.isPending, slot.id != opening else { continue }
            let remaining = max(0, slot.countdownDeadline?.timeIntervalSince(now) ?? 0) * 1000
            record(.stickerReturn(.checked(artworkReady: !slot.isGenerating, timeSticker: slot.isTimeSticker == true,
                                           timerRemainingMS: remaining)), instant)
            if slot.isGenerating {
                waiting[slot.id] = Wait(start: instant, timerRemainingMS: remaining)
            }
        }
        if newest > last { defaults.set(newest, forKey: Self.lastCheckedKey) }
    }

    func finished(_ id: Int, at instant: ContinuousClock.Instant = .now) {
        guard let wait = waiting.removeValue(forKey: id) else { return }
        let elapsed = wait.start.duration(to: instant).elapsedSeconds * 1000
        record(.stickerReturn(.finished(waitMS: elapsed, timerRemainingMS: wait.timerRemainingMS)), wait.start)
    }
}
