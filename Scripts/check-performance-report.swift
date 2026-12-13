// Run on macOS with swiftc -D DEBUG -swift-version 6 -default-isolation MainActor Gush/Model/AppPower.swift Gush/Monitoring/{PerformanceReport,PerformanceStore}.swift Scripts/check-performance-report.swift -o /tmp/gush-report && /tmp/gush-report -test-journal
import CoreTransferable
import Foundation
import UniformTypeIdentifiers

@main
struct CheckPerformanceReport {
    static let phone = PerformanceReport.Environment(version: "1.0", build: "7", os: "26.1", hardware: "iPhone17,1", simulator: false)

    static func main() async throws {
        try await checkSummary()
        try await checkStore()
        #if DEBUG
        // Keep the shared store in memory while exercising the app's measurement helpers.
        precondition(CommandLine.arguments.contains("-test-journal"))
        try await checkRequests()
        #endif
        print("Performance report checks passed")
    }

    static func checkSummary() async throws {
        var report = PerformanceReport(environment: phone)
        report.add(.work(.modelResponse, milliseconds: 100, failed: false, hotAtFinish: false))
        report.add(.work(.modelResponse, milliseconds: 300, failed: true, hotAtFinish: true))
        report.add(.work(.modelResponse, milliseconds: .nan, failed: false, hotAtFinish: false))
        report.add(.work(.modelResponse, milliseconds: -12, failed: true, hotAtFinish: true))
        let timing = report.work[.modelResponse]!
        precondition(timing.count == 2 && timing.failures == 1 && timing.meanMS == 200 && timing.longestMS == 300)
        precondition(timing.hotAtFinish == 1)

        var gaps = PerformanceReport.Intervals()
        for ms in [16, 25, 25.1, 100, 150, Double.infinity, -1] { gaps.sample(milliseconds: ms) }
        report.add(.animation(.homeScrollWith12OrMore, gaps))
        report.add(.animation(.homeScrollWith12OrMore, gaps))
        report.add(.animation(.rearrange, .init()))
        let samples = report.animations[.homeScrollWith12OrMore]!
        precondition(samples.count == 10 && samples.over25MS == 6 && samples.over100MS == 2 && samples.longestMS == 150)
        precondition(report.animations.count == 1)
        report.add(.sticker(.init(outcome: .personalized, resumed: false, totalMS: 930,
                                  stagesMS: [.prewarmCall: 0.4, .prewarmLead: 2100, .modelResponse: 300, .modelRetry: 500])))
        report.add(.sticker(.init(outcome: .speechTimeout, resumed: true, totalMS: 45000, stagesMS: [.transcription: 45000])))
        report.add(.stickerReturn(.checked(artworkReady: true, timeSticker: true, timerRemainingMS: 4000)))
        report.add(.stickerReturn(.checked(artworkReady: false, timeSticker: false, timerRemainingMS: 500)))
        report.add(.stickerReturn(.finished(waitMS: 700, timerRemainingMS: 500)))
        report.add(.stickerReturn(.finished(waitMS: .nan, timerRemainingMS: 0)))
        report.add(.stickerReturn(.finished(waitMS: 80, timerRemainingMS: -120)))
        report.add(.memoryWarning)
        report.add(.diagnostics(.init(hangs: 1, longestHangMS: 550, crashes: 1)))
        report.add(.diagnostics(.init(hangs: 2, longestHangMS: 350, cpuExceptions: 1)))
        precondition(report.diagnostics.total == 5 && report.diagnostics.longestHangMS == 550)

        let today = Date(timeIntervalSince1970: 1_750_000_000)
        let yesterday = today.addingTimeInterval(-86_400)
        let day = PerformanceReport.Daily(start: yesterday, end: today, build: "7", multipleVersions: false,
                                           cpuSeconds: .infinity, gpuSeconds: -1, peakMemoryMB: 54, hitchMSPerSecond: 0)
        report.add(.daily(day))
        report.add(.daily(.init(start: yesterday.addingTimeInterval(-86_400), end: yesterday, build: "6", multipleVersions: true)))
        precondition(report.latestDailyReport?.build == "7")
        let data = try report.json()
        precondition(report.exportedContentTypes() == [.json])
        precondition(report.suggestedFilename == "Gush-performance.json")
        let shared = try await report.exported(as: .json)
        precondition(shared == data)
        let destination = URL.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: destination) }
        let file = try await report.export(to: destination, contentType: .json)
        let fileContents = try Data(contentsOf: file)
        precondition(file.lastPathComponent == "Gush-performance.json" && fileContents == data)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        precondition(Set(json.keys) == ["schemaVersion", "environment", "work", "animations", "stickerResults", "recentRequests", "stickerReturns",
                                        "foregroundSecondsByThermalState", "lowPowerForegroundSeconds", "memoryWarnings",
                                        "latestDailyReport", "diagnostics"])
        let returns = json["stickerReturns"] as! [String: Double]
        precondition(returns == ["checked": 2, "artworkReady": 1, "readyToPeel": 0, "timeStickersReady": 1,
                                 "completedWaits": 1, "totalWaitMS": 700, "longestWaitMS": 700,
                                 "totalPastTimerMS": 200, "totalPeelWaitMS": 4700, "leftBeforeReady": 0])
        let environment = json["environment"] as! [String: Any]
        precondition(Set(environment.keys) == ["version", "build", "os", "hardware", "simulator"])
        let results = json["stickerResults"] as! [String: Int]
        precondition(results == ["personalized": 1, "speechTimeout": 1])
        let requests = json["recentRequests"] as! [[String: Any]]
        precondition(requests.count == 2 && requests[0]["outcome"] as? String == "speechTimeout")
        precondition(requests.allSatisfy { Set($0.keys) == ["outcome", "resumed", "totalMS", "stagesMS"] })
        let resumed = requests[0]["stagesMS"] as! [String: Double]
        precondition(resumed == ["transcription": 45000])
        let first = requests[1]["stagesMS"] as! [String: Double]
        precondition(first == ["prewarmCall": 0.4, "prewarmLead": 2100, "modelResponse": 300, "modelRetry": 500])
        let daily = json["latestDailyReport"] as! [String: Any]
        precondition(daily["hitchMSPerSecond"] as? Double == 0 && daily["cpuSeconds"] == nil && daily["gpuSeconds"] == nil)
        precondition(daily["hangCount"] == nil && daily["peakMemoryMB"] as? Double == 54)
        // Repeated events must only change counters, never append a timeline.
        for _ in 0..<100_000 { report.add(.animation(.homeScrollWith12OrMore, gaps)) }
        let large = try report.json()
        precondition(large.count < data.count + 64)
        for n in 1...1000 {
            report.add(.sticker(.init(outcome: .personalized, resumed: false, totalMS: Double(n), stagesMS: [:])))
        }
        let recent = report.recentRequests!
        precondition(recent.count == PerformanceReport.requestLimit && recent.first?.totalMS == 1000)
        precondition(recent.last?.totalMS == Double(1001 - PerformanceReport.requestLimit))
        precondition(report.stickerResults[.personalized] == 1001)
        report.add(.sticker(.init(outcome: .modelFailed, resumed: false, totalMS: 100, stagesMS: [.modelResponse: .nan])))
        let bounded = try report.json()
        precondition(bounded.count < 6000 && report.recentRequests?.first?.totalMS == 1000)
    }

    static func checkRequests() async throws {
        let start = ContinuousClock.now - .seconds(5)
        let request = StickerRequestTimer(resumed: false, prewarm: .init(startedAt: start - .seconds(2), callMS: 0.25),
                                          startedAt: start)
        request.add(.transcription, milliseconds: 370)
        request.add(.thermalWait, milliseconds: 100)
        request.add(.thermalWait, milliseconds: 200)
        let answer = await Performance.measure(.modelResponse, for: request) { 42 }
        precondition(answer == 42)
        enum TestError: Error { case failed }
        do {
            try await Performance.measure(.modelRetry, for: request) { throw TestError.failed }
            preconditionFailure("A failed request must still throw")
        } catch TestError.failed {}
        let result = request.summary(.modelFailed, at: start + .seconds(6))
        precondition(result.totalMS == 6000 && result.outcome == .modelFailed && !result.resumed)
        precondition(result.stagesMS[.prewarmCall] == 0.25 && result.stagesMS[.prewarmLead]! >= 7000)
        precondition(result.stagesMS[.transcription] == 370 && result.stagesMS[.thermalWait] == 300)
        precondition(result.stagesMS[.modelResponse] != nil && result.stagesMS[.modelRetry] != nil)
        let next = StickerRequestTimer(resumed: true, startedAt: start)
        next.firstResponseStarted(at: start + .seconds(1))
        let resumed = next.summary(.modelUnavailable, at: start + .seconds(2))
        precondition(resumed.resumed && resumed.totalMS == 2000 && resumed.stagesMS.isEmpty)
        let cancelled = StickerRequestTimer(resumed: true)
        do {
            try await Performance.measure(.modelResponse, for: cancelled) { throw CancellationError() }
            preconditionFailure("Cancellation must propagate")
        } catch is CancellationError {}
        let interrupted = cancelled.summary(.modelFailed)
        precondition(interrupted.stagesMS[.modelResponse] != nil && interrupted.stagesMS[.prewarmLead] == nil)
    }

    static func checkStore() async throws {
        let folder = URL.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = PerformanceStore(directory: folder, environment: phone)
        let start = ContinuousClock.now - .seconds(40)
        let cool = AppPower(heat: .nominal, lowPower: false)
        let hot = AppPower(heat: .serious, lowPower: true)
        precondition(!cool.hot && hot.hot && AppPower(heat: .critical, lowPower: false).hot)
        await store.foreground(cool, at: start)
        await store.foreground(cool, at: start + .seconds(2))
        await store.foreground(hot, at: start + .seconds(5))
        await store.foreground(nil, at: start + .seconds(15))
        await store.foreground(cool, at: start + .seconds(25))
        await store.foreground(nil, at: start + .seconds(28))
        await store.record(.sticker(.init(outcome: .modelNotReady, resumed: false, totalMS: 80, stagesMS: [.recordingSave: 80])))
        await store.record(.stickerReturn(.checked(artworkReady: true, timeSticker: false, timerRemainingMS: 0)))
        await store.record(.memoryWarning)
        let report = await store.snapshot()
        precondition(report.foregroundSecondsByThermalState == [.nominal: 8, .serious: 10])
        precondition(report.lowPowerForegroundSeconds == 10)
        // These transitions reach the actor after a snapshot already counted their interval.
        let delayed = PerformanceStore(directory: nil, environment: phone)
        await delayed.foreground(cool, at: start)
        let checkpoint = await delayed.snapshot()
        await delayed.foreground(hot, at: start + .seconds(5))
        await delayed.foreground(nil, at: start + .seconds(10))
        let afterDelay = await delayed.snapshot()
        precondition(afterDelay.foregroundSecondsByThermalState == checkpoint.foregroundSecondsByThermalState)
        precondition(afterDelay.lowPowerForegroundSeconds == 0)
        let resources = try folder.resourceValues(forKeys: [.isExcludedFromBackupKey])
        precondition(resources.isExcludedFromBackup == true)
        let reloaded = await PerformanceStore(directory: folder, environment: phone).snapshot()
        precondition(reloaded.memoryWarnings == 1 && reloaded.stickerResults[.modelNotReady] == 1)
        precondition(reloaded.recentRequests?.first?.stagesMS == [.recordingSave: 80])
        precondition(reloaded.stickerReturns?.readyToPeel == 1)
        var legacy = try JSONSerialization.jsonObject(with: report.json()) as! [String: Any]
        legacy.removeValue(forKey: "recentRequests")
        legacy.removeValue(forKey: "stickerReturns")
        try JSONSerialization.data(withJSONObject: legacy).write(to: folder.appending(path: "summary.json"))
        let migrated = await PerformanceStore(directory: folder, environment: phone).snapshot()
        precondition(migrated.recentRequests == nil && migrated.stickerReturns == nil && migrated.memoryWarnings == 1)
        let other = PerformanceReport.Environment(version: "1.0", build: "8", os: phone.os, hardware: phone.hardware, simulator: false)
        let updated = await PerformanceStore(directory: folder, environment: other).snapshot()
        precondition(updated.memoryWarnings == 0 && updated.stickerResults.isEmpty)

        let sentinel = folder.appending(path: "unrelated")
        try Data("test".utf8).write(to: sentinel)
        let failed = PerformanceReport.StickerRequest(outcome: .modelFailed, resumed: false, totalMS: 200, stagesMS: [.modelResponse: 150])
        await store.record(.sticker(failed))
        let queuedBeforeClear = ContinuousClock.now
        try await store.clear()
        try await store.clear()
        await store.record(.memoryWarning, measuredAt: queuedBeforeClear)
        await store.record(.work(.modelResponse, milliseconds: 150, failed: false, hotAtFinish: false),
                           measuredAt: queuedBeforeClear)
        await store.record(.sticker(failed), measuredAt: queuedBeforeClear)
        await store.record(.stickerReturn(.finished(waitMS: 900, timerRemainingMS: 0)), measuredAt: queuedBeforeClear)
        let cleared = await store.snapshot()
        precondition(cleared.stickerReturns == nil)
        precondition(cleared.memoryWarnings == 0 && cleared.work.isEmpty && cleared.stickerResults.isEmpty && cleared.recentRequests == nil)
        let files = try FileManager.default.contentsOfDirectory(atPath: folder.path)
        precondition(files == ["unrelated"])

        // A corrupt summary must never block the app or the next measurement.
        try Data("bad JSON".utf8).write(to: folder.appending(path: "summary.json"))
        let recovery = PerformanceStore(directory: folder, environment: phone)
        await recovery.record(.memoryWarning)
        let recovered = await recovery.snapshot()
        precondition(recovered.memoryWarnings == 1)
    }
}
