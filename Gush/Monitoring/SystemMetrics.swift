import Foundation
import MetricKit

/// Keep only the daily totals and incident counts. Apple's payloads can contain
/// stack traces, exception messages, paths and identifiers. Never persist them.
enum SystemMetrics {
    static func start() {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-test-journal") { return }
        #endif
        if #available(iOS 27, *) {
            Reports.start()
        } else {
            MXMetricManager.shared.add(LegacyReports.shared)
        }
    }
}

@available(iOS 27, *)
private nonisolated enum Reports {
    static let manager = MetricManager()

    static func start() {
        Task.detached(priority: .utility) {
            for await report in manager.metricReports {
                guard !report.intervalEntries.isEmpty else { continue }
                var day = PerformanceReport.Daily(start: report.timeRange.start, end: report.timeRange.end,
                                                  build: report.environment?.applicationBuildVersion,
                                                  multipleVersions: report.environment?.includesMultipleApplicationVersions ?? false)
                // The other intervals overlap the full-day totals.
                for value in report.intervalEntries.fullDayEntry.values {
                    switch value {
                    case let .totalForegroundTime(metric): day.foregroundSeconds = metric.value.converted(to: .seconds).value
                    case let .cpuTime(metric): day.cpuSeconds = metric.value.converted(to: .seconds).value
                    case let .gpuTime(metric): day.gpuSeconds = metric.value.converted(to: .seconds).value
                    case let .peakMemory(metric): day.peakMemoryMB = metric.value.converted(to: .megabytes).value
                    case let .hitchTime(metric): day.hitchMSPerSecond = metric.ratio.converted(to: .baseUnit()).value
                    case let .hangTime(metric): day.hangCount = metric.histogram.buckets.reduce(0) { $0 + $1.count }
                    default: break
                    }
                }
                await PerformanceStore.shared.record(.daily(day))
            }
        }
        Task.detached(priority: .utility) {
            let build = PerformanceReport.Environment.current.build
            for await report in manager.diagnosticReports where report.environment.applicationBuildVersion == build {
                var counts = PerformanceReport.Diagnostics()
                switch report.result {
                case let .hang(hang):
                    counts.hangs = 1
                    counts.longestHangMS = hang.hangDuration.converted(to: .milliseconds).value
                case .crash: counts.crashes = 1
                case .cpuException: counts.cpuExceptions = 1
                case .memoryException: counts.memoryExceptions = 1
                case .diskWriteException: counts.diskWriteExceptions = 1
                case .appLaunch: counts.slowLaunches = 1
                @unknown default: continue
                }
                await PerformanceStore.shared.record(.diagnostics(counts))
            }
        }
    }
}

/// On iOS 26 the framework still delivers arrays of Objective-C payloads on its own queue.
private nonisolated final class LegacyReports: NSObject, MXMetricManagerSubscriber {
    @MainActor static let shared = LegacyReports()

    func didReceive(_ payloads: [MXMetricPayload]) {
        for payload in payloads {
            var day = PerformanceReport.Daily(start: payload.timeStampBegin, end: payload.timeStampEnd,
                                              build: payload.metaData?.applicationBuildVersion,
                                              multipleVersions: payload.includesMultipleApplicationVersions)
            day.foregroundSeconds = payload.applicationTimeMetrics?.cumulativeForegroundTime.converted(to: .seconds).value
            day.cpuSeconds = payload.cpuMetrics?.cumulativeCPUTime.converted(to: .seconds).value
            day.gpuSeconds = payload.gpuMetrics?.cumulativeGPUTime.converted(to: .seconds).value
            day.peakMemoryMB = payload.memoryMetrics?.peakMemoryUsage.converted(to: .megabytes).value
            if let ratio = payload.animationMetrics?.hitchTimeRatio {
                // The older API is a Measurement<Unit> without a typed base unit.
                switch ratio.unit.symbol {
                case "ms/s", "ms/sec", "ms per s": day.hitchMSPerSecond = ratio.value
                case "s/s", "s per s": day.hitchMSPerSecond = ratio.value * 1000
                default: break
                }
            }
            if let histogram = payload.applicationResponsivenessMetrics?.histogrammedApplicationHangTime {
                var count = 0
                for case let bucket as MXHistogramBucket<UnitDuration> in histogram.bucketEnumerator {
                    count += bucket.bucketCount
                }
                day.hangCount = count
            }
            Performance.record(.daily(day))
        }
    }

    func didReceive(_ payloads: [MXDiagnosticPayload]) {
        let build = PerformanceReport.Environment.current.build
        func current(_ diagnostic: MXDiagnostic) -> Bool { diagnostic.metaData.applicationBuildVersion == build }
        var counts = PerformanceReport.Diagnostics()
        for payload in payloads {
            for hang in payload.hangDiagnostics ?? [] where current(hang) {
                counts.hangs += 1
                counts.longestHangMS = max(counts.longestHangMS, hang.hangDuration.converted(to: .milliseconds).value)
            }
            counts.crashes += payload.crashDiagnostics?.count(where: current) ?? 0
            counts.cpuExceptions += payload.cpuExceptionDiagnostics?.count(where: current) ?? 0
            counts.diskWriteExceptions += payload.diskWriteExceptionDiagnostics?.count(where: current) ?? 0
            counts.slowLaunches += payload.appLaunchDiagnostics?.count(where: current) ?? 0
        }
        if counts.total > 0 { Performance.record(.diagnostics(counts)) }
    }
}
