import AVFoundation
import OSLog
import SwiftUI

private let talkLog = Logger(subsystem: "dev.pipper.gush", category: "Talk")

/// Records a voice note and saves it when the user taps Done.
struct TalkScreen: View {
    @Environment(GushStore.self) private var store
    @Environment(RecordingLibrary.self) private var recordings
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.conservePower) private var conservePower
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var micOff = false
    /** start straight at keeping it (for the states gallery) */
    var startKeeping = false
    var isPreview = false
    /** Welcome records a real sticker, ready for its reveal after setup. */
    var onWelcomeRecording: ((Int) -> Void)? = nil
    /** Continue after the seal: hands the screen over to Home, which plays the bolt into the day bar. */
    var onContinue: ((BoltReturn) -> Void)? = nil
    /** the states gallery: already sealed, and presses Continue by itself */
    var startSealed = false

    /** sealed: the chest shuts on it, while the recording is saved underneath */
    enum Phase: Equatable { case talking, settling, words, sealed }

    @State private var phase: Phase = .talking
    @State private var started = Date.now
    @State private var previewPaused = ProcessInfo.processInfo.arguments.contains("-talkPaused")
    @State private var previewAccumulated: TimeInterval = 0
    @State private var listener = VoiceListener()
    @State private var loadingStarted = Date.now
    @State private var generator: StickerGeneration?
    /** kept: saved the moment they tapped Done, while the loader carries on */
    @State private var saving = false
    @State private var saved = false
    @State private var capture = RecordingCapture()
    @State private var captureRequest = 0
    @State private var draft: RecordingDraft?
    @State private var permissionDenied = false
    @State private var recordingError: String?
    /** leaving the app stopped the recording, not Done, so it isn't kept until they say so */
    @State private var cutOff = false
    /** the seal after the tick */
    @State private var tickFlow: TickFlowModel?

    /** what this pretend talk was, and what the phone made of it */
    static let script = [
        "okay so i just got out of the meeting,",
        "and it went so much better than i thought.",
        "i actually said the thing about the budget",
        "and nobody looked at me weird.",
        "i think i'm allowed to be proud of that.",
    ]
    static let litLine = 2
    static let sticker = StickerKind.knit("meeting|nailed it")
    static let followUp = "how's the rest of the day after that meeting?"

    private let talkInk = Gush.ink

    var body: some View {
        ZStack {
            OnboardingPaper.color.ignoresSafeArea()
            switch phase {
            case .talking:
                if micOff || permissionDenied { MicOff(ink: talkInk, onBack: { dismiss() }) } else { talking }
            case .words:
                WordsBack(lines: Self.script, lit: Self.litLine, ink: talkInk, onDone: beginSettling)
                    .transition(.opacity)
            case .settling:
                StickerPreparation()
                .transition(.opacity)
                // the recording is already safe; wait for Gush to be on screen before dismissing
                .task(id: saved && scenePhase == .active) {
                    guard saved, scenePhase == .active else { return }
                    // long enough to read, so it never just flashes past
                    let minimum: TimeInterval = 1.4
                    let shown = Date.now.timeIntervalSince(loadingStarted)
                    if shown < minimum {
                        do { try await Task.sleep(for: .seconds(minimum - shown)) } catch { return }
                    }
                    // only Welcome's first recording comes here; it goes on to setup and its own reveal
                    dismiss()
                }
            case .sealed:
                if let tickFlow {
                    // the recording screen stays behind the chest until it has shut over it
                    if !tickFlow.recordingCovered { talking.allowsHitTesting(false) }
                    TickFlowView(model: tickFlow, saved: saved, pressesItself: startSealed) { leave(tickFlow, tap: $0) }
                }
            }
        }
        .tint(Gush.accent)
        .overlay(alignment: .topLeading) {
            if !saved && ((phase != .talking && !isKeeping) || micOff || permissionDenied) {
                CloseButton { dismiss() }
                    .padding(.leading, 18)
                    .padding(.top, 8)
            }
        }
        .onAppear {
            started = .now
            if !isPreview { store.askNextQuestion() }
            if startKeeping { phase = .words }
            if startSealed { beginSettling() }
        }
        .task(id: scenePhase == .background ? nil : captureRequest) {
            guard !isPreview, !micOff, scenePhase != .background, !permissionDenied,
                  phase == .talking, draft == nil, recordingError == nil else { return }
            await beginCapture()
        }
        .onChange(of: scenePhase) { _, scene in
            if scene == .background {
                if capture.startedAt != nil { finishCapture(confirmed: false) }
                else { capture.discard() }
            }
            if scene == .active && permissionDenied && AVAudioApplication.shared.recordPermission == .granted {
                permissionDenied = false
                captureRequest += 1
            }
        }
        .onDisappear {
            capture.discard()
            if let draft, !saving { try? FileManager.default.removeItem(at: draft.url) }
        }
        .alert("Recording unavailable", isPresented: Binding(get: { recordingError != nil }, set: { if !$0 { recordingError = nil } })) {
            if phase == .talking {
                Button("Try again") { recordingError = nil; captureRequest += 1 }
            }
            // after a failed rollback the library needs Gush reopened, and another save can't work
            if isKeeping, recordings.loadError == nil {
                Button("Try again") {
                    recordingError = nil
                    loadingStarted = .now
                    saveRecording()
                }
            }
            if isKeeping {
                Button("Close", role: .cancel) { dismiss() }
            } else {
                Button("OK", role: .cancel) { recordingError = nil }
            }
        } message: {
            Text(recordingError ?? "")
        }
        .alert("Keep what you said?", isPresented: Binding(get: { cutOff && scenePhase == .active },
                                                            set: { if !$0 { cutOff = false } })) {
            Button("Keep it") {
                cutOff = false
                beginSettling()
            }
            Button("Let it go", role: .destructive) {
                cutOff = false
                dismiss()
            }
        } message: {
            Text("You left Gush while you were talking.")
        }
        .statusBarHidden(phase == .words || phase == .sealed)
    }

    /** the recording is being saved, under the loader or the seal */
    private var isKeeping: Bool { phase == .settling || phase == .sealed }

    private var isPaused: Bool { isPreview ? previewPaused : capture.isPaused }

    private func elapsedTalkTime(at date: Date) -> TimeInterval {
        if isPreview {
            return previewAccumulated + (previewPaused ? 0 : max(0, date.timeIntervalSince(started)))
        }
        return capture.elapsed(at: date)
    }

    private func togglePause() {
        if isPreview {
            if previewPaused {
                started = .now
                previewPaused = false
            } else {
                previewAccumulated += max(0, Date.now.timeIntervalSince(started))
                previewPaused = true
            }
        } else {
            capture.togglePause()
        }
    }

    private var talking: some View {
        let paused = isPaused || scenePhase != .active || (!isPreview && capture.startedAt == nil)
        return JournalPages {
            voiceField(paused: paused)
                .frame(maxHeight: .infinity)
                .padding(.vertical, 16)
        } secondary: {
            VStack(spacing: 16) {
                JournalPage { question }
                controls
            }
            .padding(.vertical, 20)
        } compact: {
            VStack(spacing: 0) {
                question
                    .padding(.top, 36)
                voiceField(paused: paused)
                    .frame(maxHeight: .infinity)
                controls
            }
        }
        .transition(.opacity)
    }

    /// No timer on this screen, on purpose: a running clock makes people watch themselves talk.
    private func voiceField(paused: Bool) -> some View {
        // Sampling and drawing are local to the drawing. The question and glass
        // buttons don't need to be rebuilt for every microphone reading.
        TimelineView(.animation(minimumInterval: conservePower ? 1 / 15 : 1 / 30, paused: paused)) { timeline in
            VoiceGlow(level: paused ? 0 : listener.level, ambient: listener.ambient, waves: listener.waves)
                .onChange(of: timeline.date) { old, new in
                    guard !paused else { return }
                    let t = elapsedTalkTime(at: new)
                    listener.step(dt: new.timeIntervalSince(old), heard: isPreview ? Self.voice(t) : capture.voiceLevel())
                }
        }
        // paused, it's still there but resting
        .opacity(isPaused ? 0.4 : 1)
        .animation(.easeOut(duration: 0.25), value: isPaused)
    }

    private var question: some View {
        Text(store.question)
            .font(.system(size: 32, weight: .bold, design: .rounded))
            .foregroundStyle(talkInk)
            .multilineTextAlignment(.center)
            .lineSpacing(-2)
            .padding(.horizontal, 32)
            .accessibilityAddTraits(.isHeader)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var controls: some View {
        VStack(spacing: 14) {
            // always has its place, so nothing shifts when it comes and goes
            Text("take your time")
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundStyle(talkInk.opacity(0.62))
                .opacity(isPaused ? 1 : 0)
                .accessibilityHidden(!isPaused)
                .animation(.easeOut(duration: 0.2), value: isPaused)
            buttons
        }
    }

    private var buttons: some View {
        HStack {
            TalkCircleButton(glyph: .close, label: "Close", size: 58, symbolColor: talkInk) {
                dismiss()
            }
            Spacer()
            TalkCircleButton(
                glyph: .done,
                label: "Done",
                size: 66,
                symbolColor: Color(red: 0.04, green: 0.38, blue: 0.16),
                glassTint: Color(red: 0.30, green: 0.86, blue: 0.50).opacity(0.45)
            ) {
                if isPreview {
                    beginSettling()
                } else {
                    finishCapture()
                }
            }
            .disabled(!isPreview && capture.startedAt == nil)
            Spacer()
            TalkCircleButton(
                glyph: isPaused ? .resume : .pause,
                label: isPaused ? "Resume recording" : "Pause recording",
                size: 58,
                symbolColor: talkInk
            ) {
                togglePause()
            }
            .disabled(!isPreview && capture.startedAt == nil)
        }
        .frame(maxWidth: 320)
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }

    private func logCaptureError(_ error: Error) {
        if let voice = error as? VoiceAudioError, let underlying = voice.underlyingError {
            let nsError = underlying as NSError
            talkLog.error("Capture failed: domain=\(nsError.domain, privacy: .public) code=\(nsError.code, privacy: .public)")
        } else {
            talkLog.error("Capture failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    private func beginCapture() async {
        guard await AVAudioApplication.requestRecordPermission() else {
            if !Task.isCancelled { permissionDenied = true }
            return
        }
        guard !Task.isCancelled, capture.startedAt == nil else { return }
        do {
            try await Performance.measure(.microphoneStart) { try await capture.start() }
            let generation = StickerGeneration()
            generation.prewarm()
            generator = generation
        } catch is CancellationError {
            // The recorder closed before audio setup finished.
        } catch {
            logCaptureError(error)
            recordingError = VoiceAudioError.capture(underlying: error).localizedDescription
        }
    }

    /** `confirmed`: they tapped Done. Otherwise it's held until they choose to keep it. */
    private func finishCapture(confirmed: Bool = true) {
        do {
            draft = try capture.finish()
            if confirmed { beginSettling() } else { cutOff = true }
        } catch {
            logCaptureError(error)
            recordingError = VoiceAudioError.capture(underlying: error).localizedDescription
        }
    }

    /**
     * Done: the recording is saved straight away, underneath what comes next.
     * Welcome's first recording gets the loader, then setup and its own reveal;
     * every other one is sealed in the chest and ends on the day bar.
     */
    private func beginSettling() {
        loadingStarted = .now
        saveRecording()
        if onWelcomeRecording != nil {
            withAnimation(.easeOut(duration: 0.25)) { phase = .settling }
        } else {
            tickFlow = TickFlowModel()
            phase = .sealed
        }
    }

    /** Continue, once the recording is safely kept: Home takes over from the seal's last frame. */
    private func leave(_ flow: TickFlowModel, tap: ContinueTap) {
        guard saved else { return }
        guard let onContinue else { dismiss(); return }
        flow.handOver()
        onContinue(BoltReturn(sealed: flow.since, tap: tap, output: flow.output))
    }

    private func saveRecording() {
        guard !saved, !saving else { return }
        saving = true
        Task {
            defer { saving = false }
            await commitRecording()
        }
    }

    private func commitRecording() async {
        if isPreview {
            store.keepPreview(Self.sticker, said: Self.script.joined(separator: " "), followUp: Self.followUp)
        } else {
            guard let draft, let generator else {
                recordingError = VoiceAudioError.capture(underlying: nil).localizedDescription
                return
            }
            do {
                let stickerID = try await Performance.measure(.recordingSave) {
                    try await store.keep(draft, using: recordings, generator: generator,
                                         isWelcomeRecording: onWelcomeRecording != nil)
                }
                self.draft = nil
                onWelcomeRecording?(stickerID)
            } catch let error as VoiceAudioError {
                if case .capture = error {
                    logCaptureError(error)
                    try? FileManager.default.removeItem(at: draft.url)
                    self.draft = nil
                    self.generator = nil
                    tickFlow?.stop()
                    tickFlow = nil
                    phase = .talking
                }
                recordingError = error.localizedDescription
                return
            } catch {
                recordingError = "Gush couldn’t save your recording. Try again."
                return
            }
        }
        saved = true
    }

    /** A pretend voice: bursts of words with little pauses, 0–1. */
    static func voice(_ t: Double) -> Double {
        let phrase = (sin(t * 1.3) + 1) / 2 // phrases come and go
        let syllables = abs(sin(t * 9.1) * sin(t * 5.3 + 1))
        return min(1, phrase * (0.25 + syllables * 0.85))
    }
}

/** The controls' signs, all drawn with one line so none looks heavier than the others. */
nonisolated private struct TalkGlyph: Shape {
    enum Kind { case close, done, pause, resume }
    let kind: Kind

    static let line = StrokeStyle(lineWidth: 3.2, lineCap: .round, lineJoin: .round)

    func path(in rect: CGRect) -> Path {
        let strokes: [[(CGFloat, CGFloat)]] = switch kind {
        case .close: [[(-7, -7), (7, 7)], [(7, -7), (-7, 7)]]
        case .done: [[(-9, 1), (-3, 8), (9, -8)]]
        case .pause: [[(-5, -8), (-5, 8)], [(5, -8), (5, 8)]]
        case .resume: [[(-5, -8), (9, 0), (-5, 8), (-5, -8)]]
        }
        return Path { path in
            for stroke in strokes {
                path.addLines(stroke.map { CGPoint(x: rect.midX + $0.0, y: rect.midY + $0.1) })
                if kind == .resume { path.closeSubpath() }
            }
        }
    }
}

/** Circular Liquid Glass control button for the talking controls bar. */
private struct TalkCircleButton: View {
    let glyph: TalkGlyph.Kind
    let label: String
    var size: CGFloat = 58
    var symbolColor: Color = Gush.text
    var glassTint: Color? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            TalkGlyph(kind: glyph)
                .stroke(symbolColor, style: TalkGlyph.line)
                .frame(width: size, height: size)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .glassEffect(
            glassTint.map { .regular.tint($0).interactive() } ?? .regular.interactive(),
            in: .circle
        )
        .accessibilityLabel(label)
        .sensoryFeedback(.impact(weight: .light), trigger: glyph)
    }
}

/** Sleek Liquid Glass capsule action button for the talk flow. */
private struct TalkActionButton: View {
    let title: String
    var systemImage: String?
    var ink: Color = Gush.text
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Group {
                if let systemImage {
                    Label(title, systemImage: systemImage)
                } else {
                    Text(title)
                }
            }
            .font(.headline)
            .foregroundStyle(ink)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
        }
        .buttonStyle(.glass)
        .controlSize(.large)
        .sensoryFeedback(.impact(weight: .light), trigger: title)
    }
}

/** 1. Your words come back, one line at a time, the line the sticker is about lit up. */
private struct WordsBack: View {
    let lines: [String]
    let lit: Int
    var ink: Color = Gush.text
    let onDone: () -> Void
    @State private var shown = 0

    var body: some View {
        JournalPages {
            heading
        } secondary: {
            JournalPage { transcript.padding(.horizontal, 24) }
        } compact: {
            JournalPage {
                VStack(alignment: .leading, spacing: 14) {
                    heading
                    transcript
                }
                .padding(.horizontal, 30)
                .padding(.vertical, 60)
            }
        }
        .task {
            do {
                for i in 0..<lines.count {
                    try await Task.sleep(for: .seconds(i == 0 ? 0.35 : 0.55))
                    withAnimation(.smooth(duration: 0.45)) { shown = i + 1 }
                }
                try await Task.sleep(for: .seconds(1.4))
            } catch { return }
            guard !Task.isCancelled else { return }
            onDone()
        }
        .sensoryFeedback(.selection, trigger: shown)
    }

    private var heading: some View {
        Text("you said")
            .font(.system(size: 13, weight: .bold, design: .rounded))
            .foregroundStyle(ink.opacity(0.65))
            .textCase(.uppercase)
            .tracking(1.5)
    }

    private var transcript: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(lines.enumerated()), id: \.offset) { i, line in
                Text(line)
                    .font(.system(size: 24, weight: i == lit ? .bold : .medium))
                    .foregroundStyle(i == lit ? .white : ink.opacity(0.9))
                    .padding(.horizontal, i == lit ? 10 : 0)
                    .padding(.vertical, i == lit ? 3 : 0)
                    .background {
                        if i == lit && shown > i {
                            RoundedRectangle(cornerRadius: 8).fill(Gush.accent)
                        }
                    }
                    .opacity(shown > i ? 1 : 0)
                    .offset(y: shown > i ? 0 : 10)
            }
        }
    }
}

/** The microphone is off: say so, give the way to turn it on, and the way back. */
private struct MicOff: View {
    var ink: Color = Gush.text
    let onBack: () -> Void

    var body: some View {
        JournalPages {
            JournalPage { message.padding(.vertical, 56) }
        } secondary: {
            JournalPage { actions }
        } compact: {
            JournalPage {
                VStack(spacing: 18) {
                    Spacer(minLength: 0)
                    message
                    Spacer(minLength: 0)
                    actions
                }
                .padding(.top, 56)
            }
        }
    }

    private var message: some View {
        VStack(spacing: 18) {
            Image(systemName: "mic.slash.fill")
                .font(.system(size: 56, weight: .medium))
                .foregroundStyle(ink.opacity(0.8))
                .frame(height: 100)
                .accessibilityHidden(true)
            Text("gush can't hear you yet")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 20)
                .accessibilityAddTraits(.isHeader)
            Text("the microphone is off for gush. turn it on in settings and you can say it out loud.")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(ink.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)
        }
    }

    private var actions: some View {
        VStack(spacing: 18) {
            TalkActionButton(title: "turn on the microphone", systemImage: "mic.fill", ink: ink) {
                if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
            }
            .padding(.horizontal, 24)
            Button("back to my sheet", action: onBack)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(ink.opacity(0.65))
                .padding(.vertical, 10)
                .padding(.bottom, 16)
        }
    }
}
