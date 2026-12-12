import OSLog
import Sentry
import SwiftUI

// No SentrySDK.start call. Unconfigured SDK spans are inert.
extension View {
    /**
     * Measures everything from when this view appears to when it goes: the slow and frozen frames
     * Sentry counts during it, and a profile of what the app was busy with.
     */
    /// `every`: for a screen that stays up a long time, like Home, end the measurement and start
    /// a fresh one this often, so it's sent while the screen's still open.
    /// It also stops while the app's in the background. It never changes the view itself, so the
    /// screen's own state is untouched.
    /// `isFront`: false while another screen covers this one, like Peel over Home. It's still
    /// measured, but warnings filed meanwhile belong to the screen on top.
    func monitored(_ name: String, operation: String, every: Duration? = nil, isFront: Bool = true) -> some View {
        modifier(MonitoredSpan(name: name, operation: operation, every: every, isFront: isFront))
    }
}

private struct MonitoredSpan: ViewModifier {
    let name: String
    let operation: String
    let every: Duration?
    let isFront: Bool
    @State private var transaction: Span?
    @State private var visible = false
    /** bumped each time a measurement starts, so the roll-over timer restarts with it */
    @State private var started = 0
    @Environment(\.scenePhase) private var scenePhase

    func body(content: Content) -> some View {
        content
            .onAppear {
                visible = true
                if scenePhase == .active { begin() }
            }
            .onDisappear {
                visible = false
                end()
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { if visible { begin() } } else { end() }
            }
            .onChange(of: isFront) { _, front in
                // back on top: warnings belong to this screen again
                if front, let transaction { SentrySDK.configureScope { $0.span = transaction } }
            }
            .task(id: started) {
                guard let every, transaction != nil else { return }
                try? await Task.sleep(for: every)
                guard !Task.isCancelled else { return }
                // always send what's measured so far; only start again while it's still in use
                end()
                if visible, scenePhase == .active { begin() }
            }
    }

    private func begin() {
        guard transaction == nil else { return }
        transaction = SentrySDK.startTransaction(name: name, operation: operation, bindToScope: isFront)
        started += 1
    }

    private func end() {
        transaction?.finish()
        transaction = nil
    }
}

/**
 * Sticker generation, as Sentry sees it. Each recording gets a "Sticker generation" trace: its
 * steps (transcription, the model's pick, any revision) with timings, and tags for the outcome. A
 * sticker that falls back to a stand-in also files a warning, grouped by why, so the reasons show
 * up as issues with counts. Only timings, lengths and reasons: never what anyone said.
 */
enum StickerReport {
    private static let timing = Logger(subsystem: "dev.pipper.gush", category: "StickerTiming")
    /** Compare time from save to artwork against the demo wait. */
    private static let window = GushStore.prototypeWait

    static func start(_ slot: DaySlot, resumed: Bool) -> Span {
        let trace = SentrySDK.startTransaction(name: "Sticker generation", operation: "sticker.generate")
        trace.setTag(value: resumed ? "yes" : "no", key: "resumed")
        trace.setTag(value: slot.isWelcomeRecording == true ? "yes" : "no", key: "welcome")
        if let duration = slot.recording?.duration {
            seconds(trace, "recording_length", duration)
        }
        if let kept = slot.keptAt {
            // time spent queued behind earlier stickers (or since the app was closed, when resumed)
            seconds(trace, "queued", Date.now.timeIntervalSince(kept))
        }
        return trace
    }

    enum Result: String {
        case saved
        /** it was made but couldn't be written to the journal: it's made again at the next launch */
        case notSaved = "not_saved"
        /** the sticker was gone by the time generation finished (deleted, or data reset) */
        case lost
    }

    /** Call once the sticker's saved, or hasn't been: only a saved one counts as ready. */
    static func finish(_ trace: Span, slot: DaySlot, resumed: Bool, result: Result, personalized: Bool = false) {
        if let kept = slot.keptAt {
            let took = Date.now.timeIntervalSince(kept)
            if result == .saved && personalized {
                timing.info("Artwork ready after \(took, privacy: .public)s, resumed: \(resumed, privacy: .public)")
            }
            seconds(trace, "kept_to_result", took)
            if result == .saved { trace.setTag(value: took <= window ? "yes" : "no", key: "within_two_minutes") }
        }
        trace.setTag(value: result.rawValue, key: "result")
        if result == .lost { trace.setTag(value: "lost", key: "outcome") }
        let standIn = trace.tags["outcome"] == "fallback"
        trace.finish(status: standIn || result != .saved ? .internalError : .ok)
        switch result {
        case .saved:
            if standIn { fellBack(reason: trace.tags["fallback_reason"] ?? "unknown", slot: slot, resumed: resumed) }
        case .notSaved:
            warn("Sticker couldn't be saved", fingerprint: ["sticker-not-saved"], slot: slot, resumed: resumed)
        case .lost:
            break
        }
    }

    /**
     * A timing on the trace, in seconds: as a measurement (for Sentry's charts) and as span data
     * named `<name>_seconds` (which Sentry's search can filter and average).
     */
    static func seconds(_ trace: Span?, _ name: String, _ value: TimeInterval) {
        trace?.setMeasurement(name: name, value: NSNumber(value: value), unit: MeasurementUnitDuration.second)
        trace?.setData(value: value, key: "\(name)_seconds")
    }

    /** A sticker that came from the stand-ins, not the model: one warning issue per reason. */
    private static func fellBack(reason: String, slot: DaySlot, resumed: Bool) {
        warn("Sticker fell back to a stand-in: \(reason)", fingerprint: ["sticker-fallback", reason],
             tags: ["fallback_reason": reason], slot: slot, resumed: resumed)
    }

    private static func warn(_ message: String, fingerprint: [String], tags: [String: String] = [:],
                             slot: DaySlot, resumed: Bool) {
        SentrySDK.capture(message: message) { scope in
            scope.setLevel(.warning)
            scope.setFingerprint(fingerprint)
            for (key, value) in tags { scope.setTag(value: value, key: key) }
            scope.setTag(value: resumed ? "yes" : "no", key: "resumed")
            scope.setTag(value: slot.isWelcomeRecording == true ? "yes" : "no", key: "welcome")
        }
    }
}
