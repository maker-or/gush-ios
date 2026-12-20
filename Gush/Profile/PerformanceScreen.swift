import SwiftUI

struct PerformanceScreen: View {
    @State private var snapshot: PerformanceReport?
    @State private var confirmingClear = false
    @State private var clearFailed = false

    var body: some View {
        Group {
            if let report = snapshot {
                JournalPages {
                    List { overview(report) }
                } secondary: {
                    List { measurements(report) }
                        .accessibilityIdentifier("performanceMeasurements")
                } compact: {
                    List {
                        overview(report)
                        measurements(report)
                    }
                    .accessibilityIdentifier("performanceMeasurements")
                }
            } else {
                ProgressView()
            }
        }
        .navigationTitle("performance report")
        .navigationBarTitleDisplayMode(.inline)
        .scrollContentBackground(.hidden)
        .background(OnboardingPaper.color.ignoresSafeArea())
        .tint(Gush.accent)
        .toolbar {
            Button("refresh report", systemImage: "arrow.clockwise") { Task { await refresh() } }
        }
        .task { await refresh() }
        .refreshable { await refresh() }
        .alert("Couldn’t clear the report", isPresented: $clearFailed) {
            Button("OK", role: .cancel) {}
        }
    }

    @ViewBuilder private func overview(_ report: PerformanceReport) -> some View {
        sharing(report)
        if let returns = report.stickerReturns, returns.checked > 0 {
            stickerReturns(returns)
        }
        animations(report)
    }

    @ViewBuilder private func measurements(_ report: PerformanceReport) -> some View {
        timings(report)
        device(report)
        apple(report)
        Section {
            Button("clear report", role: .destructive) { confirmingClear = true }
                .accessibilityIdentifier("clearPerformanceReport")
                .confirmationDialog("Clear these measurements?", isPresented: $confirmingClear, titleVisibility: .visible) {
                    Button("clear measurements", role: .destructive) {
                        Task {
                            do {
                                try await PerformanceStore.shared.clear()
                                await refresh()
                            } catch { clearFailed = true }
                        }
                    }
                } message: {
                    Text("Your recordings and stickers will stay. New measurements will start from zero.")
                }
        }
    }

    private func refresh() async {
        snapshot = await PerformanceStore.shared.snapshot()
    }

    private func sharing(_ report: PerformanceReport) -> some View {
        let device = report.environment
        return Section {
            ShareLink(item: report, preview: SharePreview("Gush performance report")) {
                Label("share report", systemImage: "square.and.arrow.up.fill")
            }
            .accessibilityIdentifier("sharePerformanceReport")
            NavigationLink {
                requestHistory
            } label: {
                LabeledContent("recent sticker requests", value: report.recentRequests?.count ?? 0, format: .number)
            }
            .accessibilityIdentifier("performanceRequestsRow")
        } header: {
            Text("Gush \(device.version) (\(device.build)) · \(device.hardware) · iOS \(device.os)\(device.simulator ? " · simulator" : "")")
                .textCase(nil)
        } footer: {
            Text("This report stays on your phone until you share it. It includes timings, counts, phone model, iOS version and app build. It leaves out audio, journal text, names and device IDs.")
        }
    }

    private var requestHistory: some View {
        let requests = snapshot?.recentRequests ?? []
        return JournalPages {
            List { requestGuide }
        } secondary: {
            List { requestRows(requests) }
        } compact: {
            List {
                if !requests.isEmpty { requestGuide }
                requestRows(requests)
            }
        }
        .monospacedDigit()
        .scrollContentBackground(.hidden)
        .background(OnboardingPaper.color.ignoresSafeArea())
        .navigationTitle("sticker requests")
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { await refresh() }
        .task { await refresh() }
    }

    private var requestGuide: some View {
        Section {
            Text("The prewarm call asks iOS to load the model. Its head start runs from that call to the first prompt. iOS doesn’t report when loading finishes.")
                .font(.subheadline).foregroundStyle(.secondary)
        } header: {
            Text("up to \(PerformanceReport.requestLimit) requests · newest first")
        } footer: {
            Text("Some stages overlap. Only stages that ran are shown.")
        }
    }

    @ViewBuilder private func requestRows(_ requests: [PerformanceReport.StickerRequest]) -> some View {
        if requests.isEmpty {
            Text("Save a recording to see how long each stage takes. Pull down to refresh after the sticker request finishes.")
                .foregroundStyle(.secondary)
        } else {
            ForEach(requests.indices, id: \.self) { index in
                let request = requests[index]
                Section {
                    LabeledContent(request.resumed ? "resume to finish" : "save to finish", value: ms(request.totalMS))
                        .fontWeight(.medium)
                    ForEach(PerformanceReport.Work.current, id: \.self) { stage in
                        if let value = request.stagesMS[stage] {
                            LabeledContent(stage.title, value: ms(value))
                                .accessibilityElement(children: .combine)
                                .accessibilityLabel(stage.title)
                                .accessibilityValue(ms(value))
                                .accessibilityIdentifier("request-\(index)-\(stage.rawValue)")
                        }
                    }
                } header: {
                    Text(index == 0 ? "latest · \(request.outcome.title)" : request.outcome.title)
                        .textCase(nil)
                }
            }
        }
    }

    private func stickerReturns(_ stats: PerformanceReport.StickerReturns) -> some View {
        func fraction(_ count: Int) -> String {
            let percent = (Double(count) / Double(stats.checked)).formatted(.percent.precision(.fractionLength(0...1)))
            return "\(percent) · \(count) of \(stats.checked)"
        }
        return Section {
            LabeledContent("artwork ready", value: fraction(stats.artworkReady))
                .accessibilityElement(children: .combine)
                .accessibilityLabel("artwork ready")
                .accessibilityValue(fraction(stats.artworkReady))
                .accessibilityIdentifier("performanceArtworkReady")
            LabeledContent("ready to peel", value: fraction(stats.readyToPeel))
            if stats.timeStickersReady > 0 {
                LabeledContent("time stickers included", value: stats.timeStickersReady, format: .number)
            }
            if stats.knownPeelWaits > 0 {
                LabeledContent("average until peelable", value: ms(stats.totalPeelWaitMS / Double(stats.knownPeelWaits)))
            }
            if stats.completedWaits > 0 {
                let count = Double(stats.completedWaits)
                LabeledContent("average artwork wait", value: ms(stats.totalWaitMS / count))
                    .accessibilityIdentifier("performanceArtworkWait")
                LabeledContent("longest artwork wait", value: ms(stats.longestWaitMS))
                LabeledContent("average wait past timer", value: ms(stats.totalPastTimerMS / count))
                LabeledContent("completed waits", value: stats.completedWaits, format: .number)
            }
            if stats.leftBeforeReady > 0 {
                LabeledContent("left before artwork was ready", value: stats.leftBeforeReady, format: .number)
            }
        } header: {
            Text("stickers on return")
        } footer: {
            Text("Each unopened sticker counts once when you first return. Time until peeling includes the timer. Averages exclude stickers ready at return and artwork still unfinished when you left again.")
        }
        .monospacedDigit()
    }

    private func animations(_ report: PerformanceReport) -> some View {
        Section {
            if report.animations.isEmpty {
                Text("Scroll your stickers, drag one or peel a new one to measure smoothness.")
                    .foregroundStyle(.secondary)
            }
            ForEach(PerformanceReport.Animation.allCases, id: \.self) { kind in
                if let samples = report.animations[kind] {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(kind.title)
                        Text("\(samples.over25MS) of \(samples.count) gaps over 25 ms\n\(samples.over100MS) over 100 ms · longest \(ms(samples.longestMS))")
                            .font(.subheadline).foregroundStyle(.secondary).monospacedDigit()
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("performanceAnimation-\(kind.rawValue)")
                }
            }
        } header: {
            Text("sticker motion")
        } footer: {
            Text("Long gaps between screen updates on the main thread can feel like stutters. iOS measures rendered hitches separately.")
        }
    }

    @ViewBuilder
    private func timings(_ report: PerformanceReport) -> some View {
        if !report.work.isEmpty {
            Section("timings") {
                ForEach(PerformanceReport.Work.current, id: \.self) { kind in
                    if let stats = report.work[kind] {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(kind.title)
                            Text("avg \(ms(stats.meanMS)) · longest \(ms(stats.longestMS))\n\(stats.count) measured · \(stats.failures) failed")
                                .font(.subheadline).foregroundStyle(.secondary).monospacedDigit()
                            if stats.hotAtFinish > 0 {
                                Text("\(stats.hotAtFinish) ended at serious or critical heat")
                                    .font(.subheadline).foregroundStyle(.secondary)
                            }
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier("performanceWork-\(kind.rawValue)")
                    }
                }
            }
        }
        if !report.stickerResults.isEmpty {
            Section("generation attempts") {
                ForEach(PerformanceReport.Result.allCases, id: \.self) { result in
                    if let count = report.stickerResults[result] {
                        LabeledContent(result.title, value: count, format: .number)
                    }
                }
            }
        }
    }

    private func device(_ report: PerformanceReport) -> some View {
        let heat = report.foregroundSecondsByThermalState
        return Section {
            LabeledContent("time in Gush", value: seconds(heat.values.reduce(0, +)))
            LabeledContent("serious heat", value: seconds(heat[.serious] ?? 0))
            LabeledContent("critical heat", value: seconds(heat[.critical] ?? 0))
            LabeledContent("low power mode", value: seconds(report.lowPowerForegroundSeconds))
            LabeledContent("memory warnings", value: report.memoryWarnings, format: .number)
        } header: {
            Text("while active")
        } footer: {
            Text("Counts reset when you clear this report or update Gush or iOS. Heat levels come from iOS and apply to the whole phone.")
        }
    }

    @ViewBuilder
    private func apple(_ report: PerformanceReport) -> some View {
        Section("latest daily report from iOS") {
            if let day = report.latestDailyReport {
                Text("\(day.start.formatted(date: .abbreviated, time: .omitted)) – \(day.end.formatted(date: .abbreviated, time: .omitted))")
                    .foregroundStyle(.secondary)
                if day.multipleVersions { Text("includes multiple app versions") }
                else if let build = day.build { LabeledContent("build", value: build) }
                if let value = day.foregroundSeconds { LabeledContent("foreground", value: seconds(value)) }
                if let value = day.cpuSeconds { LabeledContent("CPU time", value: seconds(value)) }
                if let value = day.gpuSeconds { LabeledContent("GPU time", value: seconds(value)) }
                if let value = day.peakMemoryMB { LabeledContent("peak memory", value: "\(number(value)) MB") }
                if let value = day.hitchMSPerSecond { LabeledContent("animation hitches", value: "\(number(value)) ms/s") }
                if let value = day.hangCount { LabeledContent("hangs", value: value, format: .number) }
            } else {
                Text("No daily report yet. iOS can take a day or more to deliver one. You can share Gush’s measurements now.")
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("performanceDailyPending")
            }
        }
        let diagnostics = report.diagnostics
        if diagnostics.total > 0 {
            Section("diagnostics received from iOS") {
                if diagnostics.hangs > 0 {
                    LabeledContent("hang reports", value: "\(diagnostics.hangs)")
                    LabeledContent("longest hang", value: ms(diagnostics.longestHangMS))
                }
                if diagnostics.crashes > 0 { LabeledContent("crashes", value: "\(diagnostics.crashes)") }
                if diagnostics.slowLaunches > 0 { LabeledContent("slow launches", value: "\(diagnostics.slowLaunches)") }
                if diagnostics.cpuExceptions > 0 { LabeledContent("CPU exceptions", value: "\(diagnostics.cpuExceptions)") }
                if diagnostics.memoryExceptions > 0 { LabeledContent("memory exceptions", value: "\(diagnostics.memoryExceptions)") }
                if diagnostics.diskWriteExceptions > 0 { LabeledContent("disk write exceptions", value: "\(diagnostics.diskWriteExceptions)") }
            }
        }
    }

    private func number(_ value: Double) -> String { value.formatted(.number.precision(.fractionLength(0...2))) }
    private func seconds(_ value: Double) -> String { "\(number(value)) s" }
    private func ms(_ value: Double) -> String {
        if value > 0, value < 0.01 { return "<0.01 ms" }
        return value >= 1000 ? seconds(value / 1000) : "\(number(value)) ms"
    }
}

private extension PerformanceReport.Animation {
    var title: String {
        switch self {
        case .homeScroll: "home scroll · under 12 stickers"
        case .homeScrollWith12OrMore: "home scroll · 12+ stickers"
        case .archiveScroll: "your life scroll"
        case .rearrange: "moving a sticker"
        case .peelAndPlace: "peeling and placing"
        case .gem: "gem reveal"
        }
    }
}

private extension PerformanceReport.Work {
    // Older reports can still decode timings from retired renderers.
    static var current: [Self] { allCases.filter { $0 != .candyMap && $0 != .chromeMap } }

    var title: String {
        switch self {
        case .microphoneStart: "starting the mic"
        case .playbackStart: "starting playback"
        case .recordingSave: "saving a recording"
        case .stickerPlacement: "saving sticker placement"
        case .prewarmCall: "prewarm call"
        case .prewarmLead: "prewarm head start"
        case .transcription: "on-device transcription"
        case .transcriptSave: "saving transcription"
        case .modelResponse: "on-device model"
        case .modelRetry: "model retry"
        case .queueWait: "waiting for earlier stickers"
        case .thermalWait: "waiting for the phone to cool"
        case .artworkReady: "save to personalized sticker"
        case .candyMap, .chromeMap: "archived sticker rendering"
        case .messagesRender: "rendering a Messages sticker"
        }
    }
}

private extension PerformanceReport.Result {
    var title: String {
        switch self {
        case .personalized: "personalized sticker"
        case .deviceNotEligible: "model unsupported on device"
        case .intelligenceOff: "Apple Intelligence off"
        case .modelNotReady: "model not ready"
        case .modelUnavailable: "model unavailable"
        case .noEligibleStyles: "no eligible styles"
        case .speechPermission: "speech access unavailable"
        case .noRecognizer: "no speech recognizer"
        case .noOnDeviceSpeech: "on-device speech unavailable"
        case .speechStartFailed: "speech recognizer couldn’t start"
        case .speechFailed: "transcription failed"
        case .speechEmpty: "no speech detected"
        case .speechTimeout: "transcription timed out"
        case .modelFailed: "model request failed"
        case .modelTemporaryFailure: "temporary model error"
        case .interrupted: "generation interrupted"
        case .validationFailed: "sticker validation failed"
        case .generationSaveFailed: "sticker save failed"
        }
    }
}
