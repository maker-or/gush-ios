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
    var micOff = false
    /** start straight at keeping it (for the states gallery) */
    var startKeeping = false
    var isPreview = false
    /** Welcome records a real sticker, ready for its reveal after setup. */
    var onWelcomeRecording: ((Int) -> Void)? = nil

    var onGemSaved: ((GemReward) -> Void)? = nil

    enum Phase: Equatable { case talking, settling, words }

    @State private var phase: Phase = .talking
    @State private var started = Date.now
    @State private var previewPaused = false
    @State private var previewAccumulated: TimeInterval = 0
    @State private var ripple = VoiceRipple()
    @State private var touchFocal: CGPoint?
    @State private var loadingStarted = Date.now
    @State private var generator: StickerGeneration?
    /** kept: saved the moment they tapped Done, while the loader carries on */
    @State private var saving = false
    @State private var saved = false
    @State private var savedSlot: Int?
    @State private var capture = RecordingCapture()
    @State private var captureRequest = 0
    @State private var draft: RecordingDraft?
    @State private var permissionDenied = false
    @State private var recordingError: String?
    /** leaving the app stopped the recording, not Done, so it isn't kept until they say so */
    @State private var cutOff = false

    /** what this pretend talk was, and what the phone made of it */
    static let script = [
        "okay so i just got out of the meeting,",
        "and it went so much better than i thought.",
        "i actually said the thing about the budget",
        "and nobody looked at me weird.",
        "i think i'm allowed to be proud of that.",
    ]
    static let litLine = 2
    static let sticker = StickerKind.chrome(block: "meeting", script: "nailed it")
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
                GemLoadingScreen(startedAt: loadingStarted)
                    .transition(.opacity)
                    // the recording is already safe; the loader still gets its moment, and the reward
                    // waits for Gush to be on screen
                    .task(id: saved && scenePhase == .active) {
                        guard saved, scenePhase == .active else { return }
                        let minimum: TimeInterval = onGemSaved == nil ? 1 : 0.32
                        let shown = Date.now.timeIntervalSince(loadingStarted)
                        if shown < minimum {
                            do { try await Task.sleep(for: .seconds(minimum - shown)) } catch { return }
                        }
                        finishSettling()
                    }
            }
        }
        .tint(Gush.accent)
        .overlay(alignment: .topLeading) {
            if !saved && ((phase != .talking && phase != .settling) || micOff || permissionDenied) {
                CloseButton { dismiss() }
                    .padding(.leading, 18)
                    .padding(.top, 8)
            }
        }
        .onAppear {
            started = .now
            if startKeeping { phase = .words }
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
            if phase == .settling, recordings.loadError == nil {
                Button("Try again") {
                    recordingError = nil
                    loadingStarted = .now
                    saveRecording()
                }
            }
            if phase == .settling {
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
        .statusBarHidden(phase == .words)
    }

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
            VStack(spacing: 16) {
                clock(paused: paused)
                voiceField(paused: paused)
                    .frame(maxHeight: .infinity)
                    .padding(.bottom, 16)
            }
        } secondary: {
            VStack(spacing: 16) {
                JournalPage { question }
                controls
            }
            .padding(.vertical, 20)
        } compact: {
            VStack(spacing: 0) {
                clock(paused: paused)
                Spacer(minLength: 16)
                voiceField(paused: paused)
                Spacer(minLength: 16)
                question
                Spacer(minLength: 20)
                controls
            }
        }
        .transition(.opacity)
    }

    private func clock(paused: Bool) -> some View {
        TimelineView(.animation(minimumInterval: 1, paused: paused)) { timeline in
            let t = elapsedTalkTime(at: timeline.date)
            Text(isPaused ? "\(Self.clock(t)) · paused" : Self.clock(t))
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(talkInk.opacity(0.62))
                .padding(.top, 18)
                .accessibilityIdentifier("recordingClock")
        }
    }

    private func voiceField(paused: Bool) -> some View {
        // Sampling and drawing are local to the field. The question, glass buttons
        // and clock don't need to be rebuilt for every microphone reading.
        TimelineView(.animation(minimumInterval: conservePower ? 1 / 15 : 1 / 30, paused: paused)) { timeline in
            let t = elapsedTalkTime(at: timeline.date)
            VectorField(t: t, ripple: ripple, touchFocal: touchFocal, ink: talkInk)
                .aspectRatio(1, contentMode: .fit)
                .frame(maxWidth: 340, maxHeight: 340)
                .padding(.horizontal, 20)
                .contentShape(.rect)
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { touchFocal = $0.location }
                        .onEnded { _ in
                            withAnimation(.spring(duration: 0.5, bounce: 0.3)) { touchFocal = nil }
                        }
                )
                .onChange(of: timeline.date) {
                    guard !paused else { return }
                    ripple.step(raw: isPreview ? Self.voice(t) : capture.level(), at: t)
                }
        }
        .onDisappear { touchFocal = nil }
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
        HStack {
            TalkCircleButton(systemImage: "xmark", label: "Close", size: 58, symbolColor: talkInk) {
                dismiss()
            }
            Spacer()
            TalkCircleButton(
                systemImage: "checkmark",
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
                systemImage: isPaused ? "play.fill" : "pause.fill",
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

    /** Done: the loader comes up and the recording is saved straight away, underneath it. */
    private func beginSettling() {
        loadingStarted = .now
        withAnimation(.easeOut(duration: 0.25)) { phase = .settling }
        saveRecording()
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
        let savedSlot: Int?
        if isPreview {
            store.keepPreview(Self.sticker, said: Self.script.joined(separator: " "), followUp: Self.followUp)
            savedSlot = nil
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
                savedSlot = stickerID
            } catch let error as VoiceAudioError {
                if case .capture = error {
                    logCaptureError(error)
                    try? FileManager.default.removeItem(at: draft.url)
                    self.draft = nil
                    self.generator = nil
                    phase = .talking
                }
                recordingError = error.localizedDescription
                return
            } catch {
                recordingError = "Gush couldn’t save your recording. Try again."
                return
            }
        }
        self.savedSlot = savedSlot
        saved = true
    }

    /** After the loader's moment: hand Home the Gem, or go back to the welcome. */
    private func finishSettling() {
        if let onGemSaved {
            let peelAt = savedSlot.flatMap(store.peelDeadline(id:)) ?? (isPreview ? .now + GushStore.prototypeWait : nil)
            onGemSaved(GemReward(slotID: savedSlot, loadingStarted: loadingStarted, peelAt: peelAt))
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) { dismiss() }
        } else {
            dismiss()
        }
    }

    /** A pretend voice: bursts of words with little pauses, 0–1. */
    static func voice(_ t: Double) -> Double {
        let phrase = (sin(t * 1.3) + 1) / 2 // phrases come and go
        let syllables = abs(sin(t * 9.1) * sin(t * 5.3 + 1))
        return min(1, phrase * (0.25 + syllables * 0.85))
    }

    static func clock(_ t: Double) -> String {
        let s = Int(t)
        return "\(s / 60):\(String(format: "%02d", s % 60))"
    }
}

/** Smoothed voice envelope and short radial wave history for driving the dash field. */
private final class VoiceRipple {
    private(set) var level: Double = 0
    private var history: [(t: Double, amp: Double)] = []
    private var lastSampleT: Double = -1

    func step(raw: Double, at t: Double) {
        let clamped = min(1, max(0, raw))
        if t < lastSampleT {
            history.removeAll()
            lastSampleT = -1
        }
        let ticks = lastSampleT < 0 ? 1 : (t - lastSampleT) * 60
        let rate = 1 - pow(clamped > level ? 0.58 : 0.86, ticks)
        level += (clamped - level) * rate
        history.append((t, level))
        lastSampleT = t
        let cutoff = t - 1.2
        if let keepFrom = history.firstIndex(where: { $0.t >= cutoff }), keepFrom > 0 {
            history.removeFirst(keepFrom)
        }
    }

    /** Amplitude traveling outward from center (`norm = 0`) to edge (`norm = 1`). */
    func wave(at norm: Double, t: Double) -> Double {
        let targetT = t - norm * 0.65
        guard let first = history.first else { return level }
        if targetT <= first.t { return first.amp }
        for i in stride(from: history.count - 1, through: 1, by: -1) {
            let b = history[i]
            let a = history[i - 1]
            if targetT >= a.t {
                let span = max(0.0001, b.t - a.t)
                let f = min(1, max(0, (targetT - a.t) / span))
                return a.amp + (b.amp - a.amp) * f
            }
        }
        return level
    }
}

/** Voice-reactive radial matrix of crisp dashes converging toward the center (or touch focal point). */
private struct VectorField: View {
    let t: Double
    let ripple: VoiceRipple
    var touchFocal: CGPoint?
    var ink: Color = Gush.text

    var body: some View {
        Canvas { gc, size in
            let cols = 12
            let rows = 12
            let padX = size.width * 0.06
            let padY = size.height * 0.06
            let stepX = (size.width - padX * 2) / CGFloat(cols - 1)
            let stepY = (size.height - padY * 2) / CGFloat(rows - 1)
            let cx = touchFocal?.x ?? (size.width / 2)
            let cy = touchFocal?.y ?? (size.height / 2)
            let maxDist = hypot(size.width / 2 - padX, size.height / 2 - padY)

            for r in 0..<rows {
                for c in 0..<cols {
                    let gx = padX + CGFloat(c) * stepX
                    let gy = padY + CGFloat(r) * stepY
                    let dx = gx - cx
                    let dy = gy - cy
                    let dist = hypot(dx, dy)
                    let norm = min(1.2, dist / max(1, maxDist))
                    let normD = Double(norm)

                    let localAmp: Double = ripple.wave(at: normD, t: t)
                    let liveAmp: Double = ripple.level
                    let wave: Double = sin(normD * 8.5 - t * 5.2)
                    let posWave: Double = max(0, wave)
                    let proximity: Double = max(0, 1.0 - normD * 0.85)

                    // Outward push + swirl + length kick when speaking
                    let radialAngle: Double = Double(atan2(dy, dx))
                    let twist: Double = wave * 0.42 * localAmp + (1.0 - normD * 0.6) * liveAmp * 0.35
                    let angle: CGFloat = CGFloat(radialAngle + twist)

                    let push: CGFloat = CGFloat(posWave * localAmp * 6.5)
                    let px = gx + cos(CGFloat(radialAngle)) * push
                    let py = gy + sin(CGFloat(radialAngle)) * push

                    let restLen: Double = 2.0 + proximity * 8.5
                    let voiceLen: Double = localAmp * (6.0 + proximity * 10.5 + posWave * 6.5)
                    let length: CGFloat = CGFloat(restLen + voiceLen)

                    let baseAlpha: Double = 0.16 + proximity * 0.42
                    let voiceAlpha: Double = localAmp * (0.34 + posWave * 0.16)
                    let alpha: Double = min(0.95, baseAlpha + voiceAlpha)
                    let strokeWidth: CGFloat = CGFloat(1.45 + localAmp * 1.15)

                    let half = length / 2
                    let ux = cos(angle) * half
                    let uy = sin(angle) * half
                    var path = Path()
                    path.move(to: CGPoint(x: px - ux, y: py - uy))
                    path.addLine(to: CGPoint(x: px + ux, y: py + uy))
                    gc.stroke(
                        path,
                        with: .color(ink.opacity(alpha)),
                        style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                    )
                }
            }
        }
        .accessibilityHidden(true)
    }
}

/** Circular Liquid Glass control button for the talking controls bar. */
private struct TalkCircleButton: View {
    let systemImage: String
    let label: String
    var size: CGFloat = 58
    var symbolColor: Color = Gush.text
    var glassTint: Color? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: size * 0.36, weight: .semibold))
                .foregroundStyle(symbolColor)
                .frame(width: size, height: size)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .glassEffect(
            glassTint.map { .regular.tint($0).interactive() } ?? .regular.interactive(),
            in: .circle
        )
        .accessibilityLabel(label)
        .sensoryFeedback(.impact(weight: .light), trigger: systemImage)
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
