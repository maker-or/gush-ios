import Foundation
import OSLog

enum Performance {
    nonisolated static func record(_ event: PerformanceReport.Event, measuredAt: ContinuousClock.Instant = .now) {
        Task { await PerformanceStore.shared.record(event, measuredAt: measuredAt) }
    }

    static func foreground(_ power: AppPower?) {
        let now = ContinuousClock.now
        Task { await PerformanceStore.shared.foreground(power, at: now) }
    }

    @discardableResult
    nonisolated static func finish(_ work: PerformanceReport.Work, since start: ContinuousClock.Instant,
                                   at end: ContinuousClock.Instant = .now, failed: Bool = false) -> Double {
        let duration = start.duration(to: end).elapsedSeconds * 1000
        record(.work(work, milliseconds: duration, failed: failed, hotAtFinish: AppPower.current.hot), measuredAt: start)
        return duration
    }

    static func measure<T>(_ work: PerformanceReport.Work, for request: StickerRequestTimer? = nil,
                           _ operation: @MainActor () async throws -> T) async rethrows -> T {
        if work == .modelResponse { request?.firstResponseStarted(at: .now) }
        let start = ContinuousClock.now
        func end(failed: Bool) {
            let duration = finish(work, since: start, failed: failed)
            request?.add(work, milliseconds: duration)
        }
        do {
            let value = try await operation()
            end(failed: false)
            return value
        } catch {
            // A cancelled model call still consumed time.
            // Dismissing an unrelated UI operation (e.g. opening the mic) is expected.
            if request != nil || !(error is CancellationError) { end(failed: true) }
            throw error
        }
    }
}

/// Owned by one queued recording. No global lookup or persistent correlation ID.
@MainActor
final class StickerRequestTimer {
    struct Prewarm {
        let startedAt: ContinuousClock.Instant
        let callMS: Double
    }

    let startedAt: ContinuousClock.Instant
    let resumed: Bool
    private let prewarm: Prewarm?
    private var stages: [PerformanceReport.Work: Double] = [:]

    init(resumed: Bool, prewarm: Prewarm? = nil, startedAt: ContinuousClock.Instant = .now) {
        self.startedAt = startedAt
        self.resumed = resumed
        self.prewarm = prewarm
        stages[.prewarmCall] = prewarm?.callMS
    }

    func firstResponseStarted(at start: ContinuousClock.Instant) {
        guard let prewarm else { return }
        // Foundation Models doesn't expose a ready callback. This is lead time,
        // including speech and queueing, and can overlap the other stages.
        stages[.prewarmLead] = Performance.finish(.prewarmLead, since: prewarm.startedAt, at: start)
    }

    func add(_ work: PerformanceReport.Work, milliseconds: Double) {
        // The phone can need to cool more than once during a single request.
        stages[work, default: 0] += milliseconds
    }

    func summary(_ outcome: PerformanceReport.Result, at end: ContinuousClock.Instant = .now) -> PerformanceReport.StickerRequest {
        .init(outcome: outcome, resumed: resumed, totalMS: startedAt.duration(to: end).elapsedSeconds * 1000,
              stagesMS: stages)
    }

    func complete(_ outcome: PerformanceReport.Result) {
        let end = ContinuousClock.now
        if outcome == .personalized && !resumed {
            Performance.finish(.artworkReady, since: startedAt, at: end)
        }
        // Clearing during a slow request must also clear its earlier measurements.
        Performance.record(.sticker(summary(outcome, at: end)), measuredAt: prewarm?.startedAt ?? startedAt)
    }
}

/// One small snapshot per installation. Reads, aggregation and coalesced writes all
/// run on this actor, never on a display callback or in the recording library.
actor PerformanceStore {
    static let shared = PerformanceStore(directory: directory, environment: .current)

    private static var directory: URL? {
        #if DEBUG
        let args = ProcessInfo.processInfo.arguments
        if args.contains("-test-journal") {
            // A test may relaunch with the same isolated profile to verify persistence.
            guard let index = args.firstIndex(of: "-test-profile"),
                  let id = args.dropFirst(index + 1).first.flatMap(UUID.init(uuidString:)) else { return nil }
            return URL.temporaryDirectory.appending(path: "gush-metrics-\(id)", directoryHint: .isDirectory)
        }
        #endif
        return URL.applicationSupportDirectory.appending(path: "Performance", directoryHint: .isDirectory)
    }

    private let file: URL?
    private var report: PerformanceReport
    private var loaded = false
    private var scheduled: Task<Void, Never>?
    private let log = Logger(subsystem: "dev.pipper.gush", category: "Performance")

    private var active: (power: AppPower, start: ContinuousClock.Instant)?
    private var lastClear: ContinuousClock.Instant?

    init(directory: URL?, environment: PerformanceReport.Environment) {
        file = directory?.appending(path: "summary.json")
        report = PerformanceReport(environment: environment)
    }

    /// Read on first use inside the actor, not in the singleton initializer on launch.
    private func load() {
        guard !loaded else { return }
        loaded = true
        guard let file else { return }
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let previous = try decoder.decode(PerformanceReport.self, from: Data(contentsOf: file))
            guard previous.schemaVersion == report.schemaVersion,
                  previous.environment == report.environment else { return }
            report = previous
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
            #if DEBUG
            // Exercise the model-only rows on Simulator in an isolated test journal.
            let process = ProcessInfo.processInfo
            if process.arguments.contains("-test-journal"),
               let fixture = process.environment["GUSH_TEST_STICKER_REQUEST"],
               let request = try? JSONDecoder().decode(PerformanceReport.StickerRequest.self, from: Data(fixture.utf8)) {
                report.add(.sticker(request))
            }
            #endif
        } catch {
            log.error("Could not read the previous performance summary")
        }
    }

    func record(_ event: PerformanceReport.Event, measuredAt: ContinuousClock.Instant = .now) {
        // A completion queued on another executor before Clear can reach the actor later.
        if let lastClear, measuredAt < lastClear { return }
        load()
        report.add(event)
        switch event {
        case .diagnostics, .daily: flush()
        // A background completion may be the last event before suspension.
        case .sticker where active == nil, .stickerReturn where active == nil: flush()
        default: scheduleWrite()
        }
    }

    func foreground(_ power: AppPower?, at transition: ContinuousClock.Instant) {
        load()
        guard power != active?.power else { return }
        // A checkpoint may have already counted time past this queued transition.
        let now = max(transition, lastClear ?? transition, active?.start ?? transition)
        accrue(until: now)
        active = power.map { ($0, now) }
        if power == nil { flush() } else { scheduleWrite() }
    }

    private func accrue(until now: ContinuousClock.Instant) {
        guard let active, now > active.start else { return }
        let seconds = active.start.duration(to: now).elapsedSeconds
        report.foregroundSecondsByThermalState[active.power.heat, default: 0] += seconds
        if active.power.lowPower { report.lowPowerForegroundSeconds += seconds }
        self.active = (active.power, now)
    }

    func snapshot() -> PerformanceReport {
        load()
        accrue(until: .now)
        // A tester may quit immediately after opening the report. Checkpoint any
        // pending events now, without waiting for the normal coalescing window.
        if scheduled != nil { flush() }
        return report
    }

    func clear() throws {
        if let file {
            do { try FileManager.default.removeItem(at: file) }
            catch let error as CocoaError where error.code == .fileNoSuchFile { }
        }
        loaded = true
        scheduled?.cancel()
        scheduled = nil
        report = PerformanceReport(environment: report.environment)
        let now = ContinuousClock.now
        lastClear = now
        active?.start = now
    }

    private func scheduleWrite() {
        guard scheduled == nil, file != nil else { return }
        scheduled = Task {
            do { try await Task.sleep(for: .seconds(5)) } catch { return }
            guard !Task.isCancelled else { return }
            flush()
        }
    }

    private func flush() {
        scheduled?.cancel()
        scheduled = nil
        guard let file else { return }
        accrue(until: .now)
        do {
            var directory = file.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            var flags = URLResourceValues()
            flags.isExcludedFromBackup = true
            try directory.setResourceValues(flags)
            try report.json().write(to: file, options: .atomic)
        } catch {
            log.error("Could not save the performance summary")
        }
    }
}
