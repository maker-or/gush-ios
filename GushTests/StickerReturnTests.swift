import Foundation
import SwiftUI
import Testing
@testable import Gush

@MainActor
struct StickerReturnTests {
    private let now = Date(timeIntervalSince1970: 1_840_000_000)
    private let start = ContinuousClock.now

    private func slot(_ id: Int, state: DaySlot.State = .generating, remaining: TimeInterval? = 0,
                      fallback: Bool = false) -> DaySlot {
        let recording = VoiceRecording(id: UUID(), recordedAt: now - 200, duration: 4)
        return DaySlot(id: id, kind: .crayon("private sticker"), moment: "private moment", state: state,
                       said: "private transcript", recording: recording, keptAt: now - 200,
                       peelAt: remaining.map { now + $0 }, isTimeSticker: state == .generating ? nil : fallback)
    }

    @Test func firstReturnSeparatesArtworkAndPeelReadinessAndOmitsJournalContent() throws {
        let suite = "Gush.returns.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        var report = PerformanceReport(environment: .current)
        let tracker = StickerReturnTracker(defaults: defaults) { event, _ in report.add(event) }
        tracker.update(.active, entries: [], opening: nil)
        let entries = [
            slot(1000, state: .open(at: "yesterday")),
            slot(1001, state: .waiting(until: now - 10), fallback: true),
            slot(1002, state: .waiting(until: now + 12)),
            slot(1003, remaining: 1),
            slot(1004, remaining: -1),
            slot(1005, remaining: nil),
            slot(1006, state: .waiting(until: now - 1)),
            DaySlot(id: 1007, kind: .crayon("preview"), moment: "test", state: .generating)
        ]
        tracker.update(.inactive, entries: entries, opening: nil)
        tracker.update(.active, entries: entries, opening: nil)
        #expect(report.stickerReturns == nil)
        tracker.update(.background, entries: entries, opening: nil)
        tracker.update(.inactive, entries: entries, opening: 1006)
        tracker.update(.active, entries: entries, opening: 1006, now: now, instant: start)
        tracker.update(.active, entries: entries, opening: nil)
        let initial = try #require(report.stickerReturns)
        #expect(initial.checked == 5)
        #expect(initial.artworkReady == 2 && initial.readyToPeel == 1)
        #expect(initial.timeStickersReady == 1 && initial.completedWaits == 0)
        tracker.finished(1003, at: start + .seconds(3))
        tracker.finished(1003, at: start + .seconds(9))
        tracker.finished(1004, at: start + .milliseconds(500))
        tracker.update(.background, entries: entries, opening: nil)
        tracker.finished(1005, at: start + .seconds(100))
        tracker.update(.active, entries: entries, opening: nil)
        let reloaded = StickerReturnTracker(defaults: defaults) { event, _ in report.add(event) }
        reloaded.update(.active, entries: entries, opening: nil)
        let stats = try #require(report.stickerReturns)
        #expect(stats.checked == 5 && stats.completedWaits == 2 && stats.leftBeforeReady == 1)
        #expect(stats.totalWaitMS == 3500 && stats.longestWaitMS == 3000 && stats.totalPastTimerMS == 2500)
        #expect(stats.totalPeelWaitMS == 15500 && stats.knownPeelWaits == 3)
        let json = String(decoding: try report.json(), as: UTF8.self)
        #expect(!json.contains("private") && !json.contains("1003"))
        for recording in entries.compactMap(\.recording) {
            #expect(!json.contains(recording.id.uuidString))
        }
    }

    @Test func coldLaunchCountsPendingWelcomeAndExcludesTimeAway() throws {
        let suite = "Gush.returns.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        var report = PerformanceReport(environment: .current)
        let tracker = StickerReturnTracker(defaults: defaults) { event, measuredAt in
            #expect(measuredAt == start)
            report.add(event)
        }
        let entries = [slot(1000, remaining: nil), slot(1001, remaining: 110)]
        tracker.update(.active, entries: entries, opening: nil, now: now, instant: start)
        tracker.finished(1000, at: start + .milliseconds(200))
        tracker.finished(1001, at: start + .seconds(4))
        let stats = try #require(report.stickerReturns)
        #expect(stats.checked == 2 && stats.artworkReady == 0 && stats.readyToPeel == 0)
        #expect(stats.totalWaitMS == 4200 && stats.totalPastTimerMS == 200)
        #expect(stats.totalPeelWaitMS == 110200 && stats.knownPeelWaits == 2)
    }
}
