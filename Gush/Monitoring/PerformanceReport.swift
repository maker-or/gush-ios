import CoreTransferable
import Foundation
import UniformTypeIdentifiers

/// Only fixed categories and timings cross the boundary from the journal.
/// Never include recording IDs, prompts, raw errors, signposts or call stacks.
nonisolated struct PerformanceReport: Codable, Sendable {
    struct Environment: Codable, Equatable, Sendable {
        let version: String
        let build: String
        let os: String
        let hardware: String
        let simulator: Bool

        static var current: Self {
            let bundle = Bundle.main
            let os = ProcessInfo.processInfo.operatingSystemVersion
            #if targetEnvironment(simulator)
            let simulator = true
            let hardware = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] ?? "Simulator"
            #else
            let simulator = false
            var info = utsname()
            uname(&info)
            // The hardware class (e.g. iPhone17,1), never the device name or a device identifier.
            let hardware = withUnsafeBytes(of: &info.machine) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
            #endif
            return Self(version: bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?",
                        build: bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "?",
                        os: "\(os.majorVersion).\(os.minorVersion).\(os.patchVersion)", hardware: hardware, simulator: simulator)
        }
    }

    enum Work: String, Codable, CaseIterable, CodingKeyRepresentable, Sendable {
        case microphoneStart, playbackStart, recordingSave, stickerPlacement
        case prewarmCall, prewarmLead, transcription, transcriptSave, modelResponse, modelRetry, queueWait, thermalWait, artworkReady
        case candyMap, chromeMap, messagesRender
    }

    enum Animation: String, Codable, CaseIterable, CodingKeyRepresentable, Sendable {
        case homeScroll, homeScrollWith12OrMore, archiveScroll, rearrange, peelAndPlace, gem
    }

    enum Result: String, Codable, CaseIterable, CodingKeyRepresentable, Sendable {
        case personalized, deviceNotEligible, intelligenceOff, modelNotReady, modelUnavailable
        case noEligibleStyles, speechPermission, noRecognizer, noOnDeviceSpeech
        case speechStartFailed, speechFailed, speechEmpty, speechTimeout, modelFailed, validationFailed, generationSaveFailed
        case modelTemporaryFailure, interrupted
    }

    /// One generation attempt, with no timestamp or link back to the journal.
    /// An absent stage never ran. A retry is part of the same sticker request.
    struct StickerRequest: Codable, Sendable {
        let outcome: Result
        let resumed: Bool
        let totalMS: Double
        let stagesMS: [Work: Double]
    }

    static let requestLimit = 20

    /// First return after saving an unopened sticker. The two-minute peel timer
    /// runs independently of artwork generation.
    struct StickerReturns: Codable, Sendable {
        enum Observation: Sendable {
            case checked(artworkReady: Bool, timeSticker: Bool, timerRemainingMS: Double)
            case finished(waitMS: Double, timerRemainingMS: Double)
            case leftBeforeReady
        }

        private(set) var checked = 0
        private(set) var artworkReady = 0
        private(set) var readyToPeel = 0
        private(set) var timeStickersReady = 0
        private(set) var completedWaits = 0
        private(set) var totalWaitMS = 0.0
        private(set) var longestWaitMS = 0.0
        private(set) var totalPastTimerMS = 0.0
        private(set) var totalPeelWaitMS = 0.0
        private(set) var leftBeforeReady = 0
        var knownPeelWaits: Int { artworkReady - readyToPeel + completedWaits }

        mutating func add(_ observation: Observation) {
            switch observation {
            case let .checked(ready, fallback, remaining):
                guard remaining.isFinite, remaining >= 0 else { return }
                checked += 1
                guard ready else { return }
                artworkReady += 1
                if remaining == 0 { readyToPeel += 1 }
                totalPeelWaitMS += remaining
                if fallback { timeStickersReady += 1 }
            case let .finished(wait, remaining):
                guard wait.isFinite, wait >= 0, remaining.isFinite, remaining >= 0 else { return }
                completedWaits += 1
                totalWaitMS += wait
                longestWaitMS = max(longestWaitMS, wait)
                totalPastTimerMS += max(0, wait - remaining)
                // The timer and generation overlap. No wake-up is needed to
                // know the earliest peel once artwork has been committed.
                totalPeelWaitMS += max(wait, remaining)
            case .leftBeforeReady:
                leftBeforeReady += 1
            }
        }
    }

    struct Timing: Codable, Sendable {
        private(set) var count = 0
        private(set) var failures = 0
        private(set) var hotAtFinish = 0
        private(set) var totalMS = 0.0
        private(set) var longestMS = 0.0
        var meanMS: Double { count == 0 ? 0 : totalMS / Double(count) }

        mutating func add(milliseconds: Double, failed: Bool, hot: Bool) {
            count += 1
            if failed { failures += 1 }
            if hot { hotAtFinish += 1 }
            totalMS += milliseconds
            longestMS = max(longestMS, milliseconds)
        }
    }

    /// Main-thread callback intervals. These aren't a count of GPU frames.
    struct Intervals: Codable, Sendable {
        private(set) var count = 0
        private(set) var over25MS = 0
        private(set) var over100MS = 0
        private(set) var longestMS = 0.0

        mutating func sample(milliseconds: Double) {
            guard milliseconds.isFinite, milliseconds >= 0 else { return }
            count += 1
            if milliseconds > 25 { over25MS += 1 }
            if milliseconds > 100 { over100MS += 1 }
            longestMS = max(longestMS, milliseconds)
        }

        mutating func merge(_ other: Self) {
            count += other.count
            over25MS += other.over25MS
            over100MS += other.over100MS
            longestMS = max(longestMS, other.longestMS)
        }
    }

    /// iOS can omit a metric. Missing values must never read as a measured zero.
    struct Daily: Codable, Sendable {
        let start: Date
        let end: Date
        let build: String?
        let multipleVersions: Bool
        var foregroundSeconds: Double?
        var cpuSeconds: Double?
        var gpuSeconds: Double?
        var peakMemoryMB: Double?
        var hitchMSPerSecond: Double?
        var hangCount: Int?

        mutating func discardInvalidReadings() {
            for field in [\Self.foregroundSeconds, \.cpuSeconds, \.gpuSeconds, \.peakMemoryMB, \.hitchMSPerSecond] {
                if let value = self[keyPath: field], !value.isFinite || value < 0 { self[keyPath: field] = nil }
            }
            if let count = hangCount, count < 0 { hangCount = nil }
        }
    }

    struct Diagnostics: Codable, Sendable {
        var hangs = 0
        var longestHangMS = 0.0
        var crashes = 0
        var cpuExceptions = 0
        var memoryExceptions = 0
        var diskWriteExceptions = 0
        var slowLaunches = 0
        var total: Int { hangs + crashes + cpuExceptions + memoryExceptions + diskWriteExceptions + slowLaunches }

        mutating func merge(_ other: Self) {
            hangs += other.hangs
            if other.longestHangMS.isFinite { longestHangMS = max(longestHangMS, other.longestHangMS) }
            crashes += other.crashes
            cpuExceptions += other.cpuExceptions
            memoryExceptions += other.memoryExceptions
            diskWriteExceptions += other.diskWriteExceptions
            slowLaunches += other.slowLaunches
        }
    }

    let schemaVersion: Int
    let environment: Environment
    var work: [Work: Timing] = [:]
    var animations: [Animation: Intervals] = [:]
    var stickerResults: [Result: Int] = [:]
    // Older summaries have no request history. Keep their aggregate measurements.
    private(set) var recentRequests: [StickerRequest]?
    private(set) var stickerReturns: StickerReturns?
    var foregroundSecondsByThermalState: [AppPower.Heat: Double] = [:]
    var lowPowerForegroundSeconds = 0.0
    var memoryWarnings = 0
    var latestDailyReport: Daily?
    var diagnostics = Diagnostics()

    init(environment: Environment) {
        schemaVersion = 1
        self.environment = environment
    }

    enum Event: Sendable {
        case work(Work, milliseconds: Double, failed: Bool, hotAtFinish: Bool)
        case animation(Animation, Intervals)
        case sticker(StickerRequest)
        case stickerReturn(StickerReturns.Observation)
        case memoryWarning
        case daily(Daily)
        case diagnostics(Diagnostics)
    }

    mutating func add(_ event: Event) {
        switch event {
        case let .work(work, milliseconds, failed, hot):
            guard milliseconds.isFinite, milliseconds >= 0 else { return }
            self.work[work, default: Timing()].add(milliseconds: milliseconds, failed: failed, hot: hot)
        case let .animation(kind, intervals):
            if intervals.count > 0 { animations[kind, default: Intervals()].merge(intervals) }
        case let .stickerReturn(observation):
            if stickerReturns == nil { stickerReturns = StickerReturns() }
            stickerReturns?.add(observation)
        case let .sticker(request):
            stickerResults[request.outcome, default: 0] += 1
            guard request.totalMS.isFinite, request.totalMS >= 0,
                  request.stagesMS.values.allSatisfy({ $0.isFinite && $0 >= 0 }) else { return }
            if recentRequests == nil { recentRequests = [] }
            recentRequests?.insert(request, at: 0)
            if let count = recentRequests?.count, count > Self.requestLimit {
                recentRequests?.removeLast(count - Self.requestLimit)
            }
        case .memoryWarning: memoryWarnings += 1
        case var .daily(day):
            guard day.end > day.start, day.end > (latestDailyReport?.end ?? .distantPast) else { return }
            day.discardInvalidReadings()
            latestDailyReport = day
        case let .diagnostics(batch): diagnostics.merge(batch)
        }
    }

    func json() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(self)
    }
}

nonisolated extension Duration {
    var elapsedSeconds: Double {
        let (seconds, attoseconds) = components
        return Double(seconds) + Double(attoseconds) / 1e18
    }
}

// Export exactly the snapshot on screen. No file URL, journal access or upload.
nonisolated extension PerformanceReport: Transferable {
    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .json) { report in
            try report.json()
        }
        .suggestedFileName("Gush-performance.json")
    }
}
