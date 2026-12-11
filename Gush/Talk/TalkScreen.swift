import AVFoundation
import OSLog
import SwiftUI

private let talkLog = Logger(subsystem: "dev.pipper.gush", category: "Talk")

/**
 * Talking, then keeping it. Opened by holding "hold to talk" on home.
 *
 * Talking: the day's question, a waveform with rings spreading out from it, the words, and the
 * time. "done" reviews the recording and ✕ throws away the draft. The states gallery uses a script.
 *
 * Keeping it, the half minute that makes it yours (and gives the phone time to make the sticker):
 *   1. "how did that feel?": run a finger over a glass sheet of colourful shapes and keep the
 *      colour that feels right, no words for feelings, no skipping (done comes straight here);
 *   3. the blank gets pressed: its shape appears, its words stay hidden, with when it opens;
 *   4. stick it on your sheet, and back home the day's question has changed to follow up.
 *
 * If the microphone is off, it says so plainly, with the way to turn it on and the way back.
 */
struct TalkScreen: View {
    @Environment(GushStore.self) private var store
    @Environment(RecordingLibrary.self) private var recordings
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    var micOff = false
    /** start straight at keeping it (for the states gallery) */
    var startKeeping = false
    /** start straight at how it felt (`-screen feel`) */
    var startFeeling = false
    var isPreview = false
    var surface: HomeSurface = .white
    /** plain paper behind instead of the theme's background (the welcome's first moment) */
    var plainPaper = false
    /** Welcome records a real sticker, ready for its reveal after setup. */
    var onWelcomeRecording: ((Int) -> Void)? = nil

    enum Phase: Equatable { case talking, settling, words, feel, pressed }

    @State private var phase: Phase = .talking
    @State private var started = Date.now
    @State private var previewPaused = false
    @State private var previewAccumulated: TimeInterval = 0
    @State private var ripple = VoiceRipple()
    @State private var touchFocal: CGPoint?
    @State private var feeling: String?
    @State private var generator: StickerGeneration?
    @State private var stuck = false
    @State private var capture = RecordingCapture()
    @State private var player = RecordingPlayer()
    @State private var draft: RecordingDraft?
    @State private var permissionDenied = false
    @State private var recordingError: String?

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

    /** Ink follows the theme: navy on the sky, otherwise the page's own ink (dark on White, light on Dark). */
    private var talkInk: Color {
        surface == .sky && !plainPaper ? Gush.text : Gush.ink
    }

    var body: some View {
        ZStack {
            Group {
                if plainPaper {
                    OnboardingPaper.color
                } else {
                    HomeSurfaceBackground(surface: surface)
                }
            }
                .ignoresSafeArea()
            switch phase {
            case .talking:
                if micOff || permissionDenied { MicOff(ink: talkInk, onBack: { dismiss() }) } else { talking }
            case .words:
                Group {
                    if isPreview {
                        WordsBack(lines: Self.script, lit: Self.litLine, ink: talkInk) { advance(to: .feel) }
                    } else if let draft {
                        recordingReview(draft)
                    }
                }
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            case .settling:
                Settling(ink: talkInk) { advance(to: .feel) }
                    .transition(.opacity)
            case .feel:
                // chosen: it's kept, face down, and back home its countdown starts
                Feel(ink: talkInk) { colour in
                    feeling = colour
                    return stick()
                }
                .transition(.opacity)
            case .pressed:
                Pressed(kind: Self.sticker, stuck: $stuck, ink: talkInk) { _ = stick() }
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
        .gushTheme()
        .tint(Gush.accent)
        .overlay(alignment: .topLeading) {
            if !stuck && ((phase != .talking && phase != .settling) || micOff || permissionDenied) {
                CloseButton { dismiss() }
                    .padding(.leading, 18)
                    .padding(.top, 8)
            }
        }
        .onAppear {
            started = .now
            if startKeeping { phase = .words }
            if startFeeling { phase = .feel }
        }
        .task {
            if !isPreview && !micOff { await beginCapture() }
        }
        .task(id: player.isPlaying) { await player.trackProgress() }
        .onChange(of: scenePhase) { _, scene in
            if scene != .active { player.pause() }
            if scene == .background && capture.startedAt != nil { finishCapture() }
            if scene == .active && permissionDenied && AVAudioApplication.shared.recordPermission == .granted {
                permissionDenied = false
                Task { await beginCapture() }
            }
        }
        .onDisappear {
            player.stop()
            capture.discard()
            if let draft { try? FileManager.default.removeItem(at: draft.url) }
        }
        .alert("Recording unavailable", isPresented: Binding(get: { recordingError != nil }, set: { if !$0 { recordingError = nil } })) {
            if phase == .talking {
                Button("Try again") { Task { await beginCapture() } }
            }
            Button("OK", role: .cancel) { recordingError = nil }
        } message: {
            Text(recordingError ?? "")
        }
        .recordingPlaybackAlert(player)
        .statusBarHidden(phase != .talking)
        // here, not where it's presented: Home and the welcome both open it
        .monitored("Talk", operation: "ui.talk")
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
        TimelineView(.animation(paused: isPaused)) { timeline in
            let t = elapsedTalkTime(at: timeline.date)
            let rawLevel = isPaused ? 0 : (isPreview ? Self.voice(t) : capture.level())
            VStack(spacing: 0) {
                Text(isPaused ? "\(Self.clock(t)) · paused" : Self.clock(t))
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(talkInk.opacity(0.62))
                    .padding(.top, 18)

                Spacer(minLength: 16)

                VectorField(t: t, ripple: ripple, touchFocal: touchFocal, ink: talkInk)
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
                        ripple.step(raw: rawLevel, at: t)
                    }

                Spacer(minLength: 16)

                Text(store.question)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(talkInk)
                    .multilineTextAlignment(.center)
                    .lineSpacing(-2)
                    .padding(.horizontal, 32)
                    .accessibilityAddTraits(.isHeader)

                Spacer(minLength: 20)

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
                            advance(to: .settling)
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
                .padding(.horizontal, 44)
                .padding(.bottom, 8)
            }
        }
        .transition(.opacity)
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
            try capture.start()
            let generation = StickerGeneration()
            generation.prewarm()
            generator = generation
        } catch {
            logCaptureError(error)
            recordingError = VoiceAudioError.capture(underlying: error).localizedDescription
        }
    }

    private func finishCapture() {
        do {
            draft = try capture.finish()
            advance(to: .settling)
        } catch {
            logCaptureError(error)
            recordingError = VoiceAudioError.capture(underlying: error).localizedDescription
        }
    }

    private func recordingReview(_ draft: RecordingDraft) -> some View {
        VStack(spacing: 22) {
            Spacer()
            Text("your recording")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(talkInk)
                .accessibilityAddTraits(.isHeader)
            RecordingPlaybackRow(recording: draft.recording, url: draft.url, player: player, title: "Voice note")
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(Gush.card, in: .rect(cornerRadius: 20, style: .continuous))
            Spacer()
            TalkActionButton(title: "continue", systemImage: "arrow.right", ink: talkInk) {
                player.stop()
                advance(to: .feel)
            }
        }
        .padding(28)
    }

    private func advance(to next: Phase) {
        withAnimation(.smooth(duration: 0.5)) { phase = next }
    }

    private func stick() -> Bool {
        if isPreview {
            store.keepPreview(Self.sticker, said: Self.script.joined(separator: " "), followUp: Self.followUp)
        } else {
            guard let draft, let generator else {
                recordingError = VoiceAudioError.capture(underlying: nil).localizedDescription
                return false
            }
            do {
                let stickerID = try store.keep(draft, mood: feeling, using: recordings, generator: generator,
                                               isWelcomeRecording: onWelcomeRecording != nil)
                self.draft = nil
                onWelcomeRecording?(stickerID)
            } catch let error as VoiceAudioError {
                recordingError = error.localizedDescription
                return false
            } catch {
                recordingError = "Gush couldn’t save your recording. Try again."
                return false
            }
        }
        stuck = true
        Task {
            do { try await Task.sleep(for: .seconds(0.55)) } catch { return }
            guard !Task.isCancelled else { return }
            dismiss()
        }
        return true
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
@Observable
private final class VoiceRipple {
    private(set) var level: Double = 0
    private var history: [(t: Double, amp: Double)] = []
    private var lastSampleT: Double = -1

    func step(raw: Double, at t: Double) {
        let clamped = min(1, max(0, raw))
        let rate = clamped > level ? 0.42 : 0.14
        level += (clamped - level) * rate
        if t < lastSampleT {
            history.removeAll()
            lastSampleT = -1
        }
        if lastSampleT < 0 || t - lastSampleT >= 1.0 / 30.0 {
            history.append((t, level))
            lastSampleT = t
            let cutoff = t - 1.2
            if let keepFrom = history.firstIndex(where: { $0.t >= cutoff }), keepFrom > 0 {
                history.removeFirst(keepFrom)
            }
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
        VStack(alignment: .leading, spacing: 14) {
            Text("you said")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(ink.opacity(0.65))
                .textCase(.uppercase)
                .tracking(1.5)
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
        .padding(.horizontal, 30)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .task {
            do {
                for i in 0..<lines.count {
                    try await Task.sleep(for: .seconds(i == 0 ? 0.35 : 0.55))
                    withAnimation(.smooth(duration: 0.45)) { shown = i + 1 }
                }
                try await Task.sleep(for: .seconds(1.4))
            } catch { return } // cancelled: the view is gone, don't advance its owner
            guard !Task.isCancelled else { return }
            onDone()
        }
        .sensoryFeedback(.selection, trigger: shown)
    }
}

/** 2. One tap: how did that feel? */
/**
 * A short breath between talking and how it felt, so finishing doesn't feel instant: three soft
 * dots rising one after another and "taking that in", for about a second and a half. With Reduce
 * Motion the dots stay still.
 */
private struct Settling: View {
    var ink: Color = Gush.text
    let onDone: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 18) {
            TimelineView(.animation(paused: reduceMotion)) { context in
                let t = context.date.timeIntervalSinceReferenceDate
                HStack(spacing: 10) {
                    ForEach(0..<3, id: \.self) { i in
                        let wave = reduceMotion ? 0 : max(0, sin(t * 6 - Double(i) * 0.9))
                        Circle()
                            .fill(ink.opacity(0.35 + 0.45 * wave))
                            .frame(width: 11, height: 11)
                            .offset(y: -8 * wave)
                    }
                }
            }
            .frame(height: 30)
            .accessibilityHidden(true)

            Text("taking that in")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(ink.opacity(0.55))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
        .task {
            do { try await Task.sleep(for: .seconds(1.5)) } catch { return }
            guard !Task.isCancelled else { return }
            onDone()
        }
    }
}

/**
 * How did that feel, in colour, not words. A glass sheet rises, full of small playful shapes all in
 * one stone grey, each hiding a colour. Run a finger over them: the shapes near it swell up, and the
 * one under it paints the whole screen its colour, which the glass picks up too. Lift, and that colour stays; "this one"
 * keeps it. No colour means anything in particular, and there's no skipping.
 */
private struct Feel: View {
    var ink: Color = Gush.text
    let onPick: (String) -> Bool

    /** the shape under the finger right now, if any */
    @State private var touch: CGPoint?
    /** the shape whose colour is chosen */
    @State private var chosen: Int?
    @State private var kept = false
    /** the choice being kept, snapshotted when "this one" is tapped */
    @State private var picked: Int?

    static let columns = 10
    static let rows = 9
    static let symbols = [
        "circle.fill", "star.fill", "seal.fill", "triangle.fill", "diamond.fill",
        "hexagon.fill", "sparkle", "cloud.fill", "moon.fill", "drop.fill",
        "capsule.portrait.fill", "square.fill", "suit.club.fill", "octagon.fill", "rhombus.fill",
    ]

    static var count: Int { columns * rows }

    /** colours run round the wheel across the sheet, so a sweep of the finger is a sweep of colour */
    static func colour(_ i: Int) -> Color {
        Color(hue: Double(i) / Double(count), saturation: 0.62, brightness: 0.96)
    }

    private var colour: Color? { chosen.map(Self.colour) }

    var body: some View {
        ZStack(alignment: .bottom) {
            // the whole screen takes on the colour
            (colour ?? .clear)
                .opacity(0.55)
                .ignoresSafeArea()
                .animation(.smooth(duration: 0.3), value: chosen)

            VStack(spacing: 0) {
                Spacer()
                Text("how did that feel?")
                    .font(.system(size: 34, weight: .semibold))
                    .tracking(-0.8)
                    .foregroundStyle(ink)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                sheet
            }
        }
        .sensoryFeedback(.selection, trigger: chosen)
        .sensoryFeedback(.success, trigger: kept)
        // `-feelPreview`: start with a colour picked, for screenshots
        .onAppear {
            if ProcessInfo.processInfo.arguments.contains("-feelPreview") { chosen = 8 }
        }
        // owned by the view: dismissing (Close) cancels this, so a late pick can't save after Close
        .task(id: kept) {
            guard kept, let picked else { return }
            do { try await Task.sleep(for: .seconds(0.35)) } catch { return }
            guard !Task.isCancelled else { return }
            if !onPick(Self.name(picked)) { kept = false; self.picked = nil }
        }
    }

    private var sheet: some View {
        VStack(spacing: 18) {
            field
                .frame(height: 330)

            Button {
                guard let chosen, !kept else { return }
                picked = chosen // snapshot: `chosen` may move before the delay ends
                kept = true // the .task(id: kept) below owns the delay, so Close/teardown cancels it
            } label: {
                Text("this one")
                    .font(.headline)
                    .foregroundStyle(Gush.onInk)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 17)
                    .background(Gush.ink, in: Capsule())
            }
            .buttonStyle(.plain)
            .disabled(chosen == nil)
            .opacity(chosen == nil ? 0.35 : 1)
            .animation(.smooth(duration: 0.2), value: chosen == nil)
        }
        .padding(.horizontal, 20)
        .padding(.top, 22)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity)
        .background {
            // glass, so the colour behind shines through and catches its edge
            Color.clear
                .glassEffect(.regular, in: UnevenRoundedRectangle(topLeadingRadius: 36, topTrailingRadius: 36, style: .continuous))
                .ignoresSafeArea(edges: .bottom)
        }
    }

    /** the shapes, scattered a little off a grid, each swelling as the finger comes near */
    private var field: some View {
        GeometryReader { geo in
            let cellW = geo.size.width / CGFloat(Self.columns)
            let cellH = geo.size.height / CGFloat(Self.rows)
            let base = min(cellW, cellH) * 0.42
            ZStack {
                ForEach(0..<Self.count, id: \.self) { i in
                    let at = Self.centre(i, cellW: cellW, cellH: cellH)
                    let near = nearness(at, reach: max(cellW, cellH) * 2.4)
                    let on = chosen == i
                    Image(systemName: Self.symbols[(i * 7) % Self.symbols.count])
                        .font(.system(size: base, weight: .bold))
                        .foregroundStyle(Self.stone(i, on: on).gradient)
                        .shadow(color: .black.opacity(on ? 0.22 : 0.08), radius: on ? 5 : 1.5, y: 1.5)
                        .scaleEffect(1 + 1.6 * near + (on && touch == nil ? 0.7 : 0))
                        .rotationEffect(.degrees(Self.tilt(i) + (on ? 12 : 0) * near))
                        .position(at)
                        .zIndex(near)
                        .animation(.spring(duration: 0.28, bounce: 0.45), value: near)
                        .animation(.spring(duration: 0.3, bounce: 0.5), value: on)
                        .accessibilityElement()
                        .accessibilityLabel(Feel.name(i))
                        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
                        .accessibilityAction { if !kept { chosen = i } }
                }
            }
            .contentShape(.rect)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        guard !kept else { return }
                        touch = value.location
                        chosen = Self.nearest(to: value.location, cellW: cellW, cellH: cellH)
                    }
                    .onEnded { _ in touch = nil }
            )
        }
    }

    /** 0 far away, 1 right under the finger */
    private func nearness(_ p: CGPoint, reach: CGFloat) -> CGFloat {
        guard let touch else { return 0 }
        let d = hypot(p.x - touch.x, p.y - touch.y)
        return max(0, 1 - d / reach)
    }

    static func centre(_ i: Int, cellW: CGFloat, cellH: CGFloat) -> CGPoint {
        let col = i % columns
        let row = i / columns
        // a little scatter, the same every time, so it feels hand-placed
        let jx: [CGFloat] = [0.12, -0.1, 0.06, -0.14, 0.09, -0.05, 0.13]
        let jy: [CGFloat] = [-0.1, 0.12, -0.06, 0.08, -0.13, 0.1, 0.04]
        return CGPoint(
            x: (CGFloat(col) + 0.5 + jx[i % jx.count]) * cellW,
            y: (CGFloat(row) + 0.5 + jy[(i * 3) % jy.count]) * cellH
        )
    }

    /**
     * The shapes themselves are all one neutral warm stone grey; only the screen shows the colour
     * you're on. The chosen one goes a shade deeper so you can find it again.
     */
    static func stone(_ i: Int, on: Bool) -> Color {
        let v = on ? 0.24 : 0.52
        return Color(red: v, green: v * 0.97, blue: v * 0.91)
    }

    static func tilt(_ i: Int) -> Double { [-14, 9, -4, 16, -10, 5, 12, -7][i % 8] }

    static func nearest(to p: CGPoint, cellW: CGFloat, cellH: CGFloat) -> Int {
        (0..<count).min { a, b in
            let pa = centre(a, cellW: cellW, cellH: cellH)
            let pb = centre(b, cellW: cellW, cellH: cellH)
            return hypot(pa.x - p.x, pa.y - p.y) < hypot(pb.x - p.x, pb.y - p.y)
        } ?? 0
    }

    /** for VoiceOver only: which colour a shape is, never what it means */
    static func name(_ i: Int) -> String {
        let hue = Double(i) / Double(count)
        let colour = switch hue {
        case ..<0.04, 0.94...: "red"
        case ..<0.11: "orange"
        case ..<0.18: "yellow"
        case ..<0.42: "green"
        case ..<0.53: "teal"
        case ..<0.68: "blue"
        case ..<0.80: "purple"
        default: "pink"
        }
        return "\(colour) shape"
    }
}

/** 3 and 4. Your sticker lands, then drops onto your sheet. */
private struct Pressed: View {
    let kind: StickerKind
    @Binding var stuck: Bool
    var ink: Color = Gush.text
    let onStick: () -> Void
    @State private var pressed = false
    @State private var drag: CGSize = .zero

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                Spacer()
                Text(pressed ? "your sticker is ready" : "making your sticker…")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(ink)
                    .multilineTextAlignment(.center)
                    .contentTransition(.opacity)
                    .accessibilityAddTraits(.isHeader)
                StickerView(kind: kind, width: min(geo.size.width * 0.68, 260))
                    .scaleEffect(pressed ? 1 : 0.4)
                    .opacity(pressed ? 1 : 0)
                    .rotationEffect(.degrees(pressed ? -5 : -18))
                    .offset(drag)
                    .offset(y: stuck ? geo.size.height : 0)
                    .scaleEffect(stuck ? 0.4 : 1)
                    .padding(.vertical, 34)
                    .gesture(
                        DragGesture()
                            .onChanged { drag = $0.translation }
                            .onEnded { value in
                                if value.translation.height > 120 { stickIt() } else {
                                    withAnimation(.spring(duration: 0.4, bounce: 0.4)) { drag = .zero }
                                }
                            }
                    )
                    .accessibilityLabel("Your new sticker")
                Spacer()
                TalkActionButton(title: "stick it on my sheet", systemImage: "arrow.down", ink: ink) { stickIt() }
                    .padding(.horizontal, 44)
                    .opacity(pressed ? 1 : 0)
                Text("or drag it down")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(ink.opacity(0.58))
                    .padding(.top, 10)
                    .padding(.bottom, 18)
                    .opacity(pressed ? 1 : 0)
            }
            .frame(maxWidth: .infinity)
        }
        .task {
            do { try await Task.sleep(for: .seconds(0.4)) } catch { return }
            guard !Task.isCancelled else { return }
            withAnimation(.spring(duration: 0.7, bounce: 0.45)) { pressed = true }
        }
        .sensoryFeedback(.impact(weight: .heavy), trigger: pressed)
        .sensoryFeedback(.success, trigger: stuck)
    }

    private func stickIt() {
        guard !stuck else { return }
        withAnimation(.easeIn(duration: 0.45)) { stuck = true }
        onStick()
    }
}

/** The microphone is off: say so, give the way to turn it on, and the way back. */
private struct MicOff: View {
    var ink: Color = Gush.text
    let onBack: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "mic.slash")
                .font(.system(size: 56, weight: .medium))
                .foregroundStyle(ink.opacity(0.8))
                .frame(height: 100)
                .accessibilityHidden(true)
            Text("gush can't hear you yet")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(ink)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            Text("the microphone is off for gush. turn it on in settings and you can say it out loud.")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(ink.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)
            Spacer()
            TalkActionButton(title: "turn on the microphone", systemImage: "mic.fill", ink: ink) {
                if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
            }
            .padding(.horizontal, 40)
            Button("back to my sheet", action: onBack)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(ink.opacity(0.65))
                .padding(.vertical, 10)
                .padding(.bottom, 16)
        }
    }
}
