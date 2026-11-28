import AVFoundation
import SwiftUI

/**
 * Talking, then keeping it. Opened by holding "hold to talk" on home.
 *
 * Talking: the day's question, a waveform with rings spreading out from it, the words, and the
 * time. "done" reviews the recording and ✕ throws away the draft. The states gallery uses a script.
 *
 * Keeping it, the half minute that makes it yours (and gives the phone time to make the sticker):
 *   1. your words come back, the line the sticker is about lit up;
 *   2. "how did that feel?", one tap;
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
    var isPreview = false

    enum Phase: Equatable { case talking, words, feel, pressed }

    @State private var phase: Phase = .talking
    @State private var started = Date.now
    @State private var feeling: String?
    @State private var stuck = false
    @State private var capture = RecordingCapture()
    @State private var player = RecordingPlayer()
    @State private var draft: RecordingDraft?
    @State private var permissionDenied = false
    @State private var recordingError: String?

    private var sticker: StickerKind { isPreview ? Self.sticker : .candy(feeling.flatMap { $0.isEmpty ? nil : $0 } ?? "today", .grape) }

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

    var body: some View {
        ZStack {
            Gush.page.ignoresSafeArea()
            switch phase {
            case .talking:
                if micOff || permissionDenied { MicOff(onBack: { dismiss() }) } else { talking }
            case .words:
                Group {
                    if isPreview {
                        WordsBack(lines: Self.script, lit: Self.litLine) { advance(to: .feel) }
                    } else if let draft {
                        recordingReview(draft)
                    }
                }
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            case .feel:
                Feel { choice in
                    feeling = choice
                    advance(to: .pressed)
                }
                .transition(.opacity.combined(with: .move(edge: .trailing)))
            case .pressed:
                Pressed(kind: sticker, stuck: $stuck) { stick() }
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
        .overlay(alignment: .topLeading) {
            if !stuck {
                CloseButton { dismiss() }
                    .padding(.leading, 18)
                    .padding(.top, 8)
            }
        }
        .onAppear {
            started = .now
            if startKeeping { phase = .words }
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
    }

    private var talking: some View {
        TimelineView(.animation) { timeline in
            let t = max(0, (isPreview ? started : capture.startedAt).map { timeline.date.timeIntervalSince($0) } ?? 0)
            let level = isPreview ? Self.voice(t) : capture.level()
            VStack(spacing: 0) {
                Headline(text: store.question, size: 30)
                    .padding(.horizontal, 28)
                    .padding(.top, 70)
                Spacer(minLength: 0)
                ZStack {
                    ForEach(0..<3) { i in Ring(t: t, index: i, level: level) }
                    Image(systemName: "waveform")
                        .font(.system(size: 58, weight: .medium))
                        .foregroundStyle(.white)
                        .accessibilityHidden(true)
                }
                .frame(height: 260)
                Text(Self.clock(t))
                    .font(.system(size: 26, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                    .padding(.top, 6)
                Group {
                    if isPreview {
                        LiveWords(lines: Self.script, t: t)
                    } else {
                        Text(capture.startedAt == nil ? "starting microphone…" : "recording…")
                            .foregroundStyle(.secondary)
                    }
                }
                    .frame(height: 70)
                    .padding(.horizontal, 30)
                    .padding(.top, 10)
                Spacer(minLength: 0)
                PrimaryButton(title: "done", systemImage: "checkmark") {
                    if isPreview {
                        Sound.seal.play(volume: 0.5)
                        advance(to: .words)
                    } else {
                        finishCapture()
                    }
                }
                .disabled(!isPreview && capture.startedAt == nil)
                .padding(.horizontal, 40)
                .padding(.bottom, 20)
            }
        }
        .transition(.opacity)
    }

    private func beginCapture() async {
        guard await AVAudioApplication.requestRecordPermission() else {
            if !Task.isCancelled { permissionDenied = true }
            return
        }
        guard !Task.isCancelled, capture.startedAt == nil else { return }
        do {
            Sound.prepare([.tick, .seal, .pop])
            try capture.start()
        } catch {
            recordingError = VoiceAudioError.capture.localizedDescription
        }
    }

    private func finishCapture() {
        do {
            draft = try capture.finish()
            advance(to: .words)
        } catch {
            recordingError = VoiceAudioError.capture.localizedDescription
        }
    }

    private func recordingReview(_ draft: RecordingDraft) -> some View {
        VStack(spacing: 22) {
            Spacer()
            Headline(text: "your recording")
            RecordingPlaybackRow(recording: draft.recording, url: draft.url, player: player, title: "Voice note")
            Spacer()
            PrimaryButton(title: "continue", systemImage: "arrow.right") {
                player.stop()
                advance(to: .feel)
            }
        }
        .padding(28)
    }

    private func advance(to next: Phase) {
        withAnimation(.smooth(duration: 0.5)) { phase = next }
    }

    private func stick() {
        if !isPreview {
            guard let draft else {
                stuck = false
                recordingError = VoiceAudioError.capture.localizedDescription
                return
            }
            do {
                try recordings.keep(draft)
                self.draft = nil
            } catch {
                stuck = false
                recordingError = "Gush couldn’t save your recording. Try again."
                return
            }
        }
        Sound.pop.play()
        store.keep(sticker, said: isPreview ? Self.script.joined(separator: " ") : "", followUp: isPreview ? Self.followUp : store.question)
        Task {
            try? await Task.sleep(for: .seconds(0.55))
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

/** One ring on the water: it keeps spreading while you talk, brighter the louder you are. */
private struct Ring: View {
    let t: Double
    let index: Int
    let level: Double

    var body: some View {
        let grow = ((t + Double(index) * 0.8) / 2.4).truncatingRemainder(dividingBy: 1)
        Ellipse()
            .stroke(.white, lineWidth: 3)
            .frame(width: 420, height: 420)
            .scaleEffect(x: 0.15 + grow, y: (0.15 + grow) * 0.35)
            .opacity((1 - grow) * (0.12 + level * 0.6))
            .offset(y: 90)
            .allowsHitTesting(false)
    }
}

/** Your words as you say them: the script appears word by word, the newest line brightest. */
private struct LiveWords: View {
    let lines: [String]
    let t: Double

    var body: some View {
        let words = lines.joined(separator: " ").split(separator: " ")
        let shown = min(words.count, Int(max(0, t - 0.6) * 2.6))
        let text = words.prefix(shown).joined(separator: " ")
        Text(text.isEmpty ? "listening…" : text)
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(.white.opacity(text.isEmpty ? 0.6 : 0.9))
            .multilineTextAlignment(.center)
            .lineLimit(3, reservesSpace: true)
            .truncationMode(.head)
            .animation(.smooth(duration: 0.2), value: shown)
            .accessibilityLabel("What you're saying")
    }
}

/** 1. Your words come back, one line at a time, the line the sticker is about lit up. */
private struct WordsBack: View {
    let lines: [String]
    let lit: Int
    let onDone: () -> Void
    @State private var shown = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("you said")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.7))
                .textCase(.uppercase)
                .tracking(1.5)
            ForEach(Array(lines.enumerated()), id: \.offset) { i, line in
                Text(line)
                    .font(.system(size: 24, weight: i == lit ? .bold : .medium))
                    .foregroundStyle(.white.opacity(i == lit ? 1 : 0.92))
                    .padding(.horizontal, i == lit ? 8 : 0)
                    .padding(.vertical, i == lit ? 2 : 0)
                    .background {
                        if i == lit && shown > i {
                            RoundedRectangle(cornerRadius: 6).fill(Gush.orange)
                        }
                    }
                    .opacity(shown > i ? 1 : 0)
                    .offset(y: shown > i ? 0 : 10)
            }
        }
        .padding(.horizontal, 30)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .task {
            for i in 0..<lines.count {
                try? await Task.sleep(for: .seconds(i == 0 ? 0.35 : 0.55))
                withAnimation(.smooth(duration: 0.45)) { shown = i + 1 }
                if i == lit { Sound.tick.play(volume: 0.4) }
            }
            try? await Task.sleep(for: .seconds(1.4))
            onDone()
        }
        .sensoryFeedback(.selection, trigger: shown)
    }
}

/** 2. One tap: how did that feel? */
private struct Feel: View {
    let onPick: (String) -> Void
    private let feelings: [(String, Color)] = [
        ("proud", Gush.orange), ("light", Color(red: 0.4, green: 0.8, blue: 1)),
        ("buzzing", Gush.yellow), ("tired", Color(red: 0.8, green: 0.48, blue: 1)),
        ("heavy", Color(red: 0.55, green: 0.6, blue: 0.75)), ("calm", Color(red: 0.62, green: 1, blue: 0.3)),
    ]
    @State private var picked: String?

    var body: some View {
        VStack(spacing: 28) {
            Spacer()
            Headline(text: "how did that feel?", size: 34)
            FlowChips(items: feelings, picked: picked) { name in
                picked = name
                Sound.tick.play(volume: 0.5)
                Task {
                    try? await Task.sleep(for: .seconds(0.35))
                    onPick(name)
                }
            }
            .padding(.horizontal, 24)
            Spacer()
            QuietButton(title: "skip") { onPick("") }
                .padding(.bottom, 24)
        }
        .sensoryFeedback(.impact(weight: .light), trigger: picked)
    }
}

/** The feelings as glass chips, two rows. */
private struct FlowChips: View {
    let items: [(String, Color)]
    let picked: String?
    let onPick: (String) -> Void

    var body: some View {
        let rows = [Array(items.prefix(3)), Array(items.suffix(from: 3))]
        GlassEffectContainer(spacing: 10) {
            VStack(spacing: 12) {
                ForEach(0..<rows.count, id: \.self) { r in
                    HStack(spacing: 10) {
                        ForEach(rows[r], id: \.0) { name, colour in
                            Button { onPick(name) } label: {
                                HStack(spacing: 8) {
                                    Circle().fill(colour).frame(width: 12, height: 12)
                                    Text(name).font(.system(size: 19, weight: .semibold))
                                }
                                .padding(.horizontal, 18)
                                .padding(.vertical, 12)
                            }
                            .buttonStyle(.plain)
                            .glassEffect(picked == name ? .regular.tint(colour.opacity(0.6)).interactive() : .regular.interactive(), in: .capsule)
                            .scaleEffect(picked == name ? 1.08 : 1)
                            .animation(.spring(duration: 0.3, bounce: 0.5), value: picked)
                        }
                    }
                }
            }
        }
    }
}

/** 3 and 4. The blank gets pressed (its shape, never its words), then stick it on your sheet. */
private struct Pressed: View {
    let kind: StickerKind
    @Binding var stuck: Bool
    let onStick: () -> Void
    @State private var pressed = false
    @State private var drag: CGSize = .zero

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                Spacer()
                Headline(text: pressed ? "it's being made" : "pressing your sticker…", size: 32)
                    .contentTransition(.opacity)
                Text("ready at \(GushStore.inTwoHours). we'll let you know.")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.top, 8)
                    .opacity(pressed ? 1 : 0)
                StickerView(kind: kind, width: geo.size.width * 0.72, blank: BlankLook(fill: pressed ? 0.06 : 0))
                    .scaleEffect(pressed ? 1 : 0.4)
                    .opacity(pressed ? 1 : 0)
                    .rotationEffect(.degrees(pressed ? -6 : -20))
                    .offset(drag)
                    .offset(y: stuck ? geo.size.height : 0)
                    .scaleEffect(stuck ? 0.4 : 1)
                    .padding(.vertical, 36)
                    .gesture(
                        DragGesture()
                            .onChanged { drag = $0.translation }
                            .onEnded { value in
                                if value.translation.height > 120 { stickIt() } else {
                                    withAnimation(.spring(duration: 0.4, bounce: 0.4)) { drag = .zero }
                                }
                            }
                    )
                    .accessibilityLabel("Your sticker, being made")
                Spacer()
                PrimaryButton(title: "stick it on my sheet", systemImage: "arrow.down") { stickIt() }
                    .padding(.horizontal, 40)
                    .opacity(pressed ? 1 : 0)
                Text("or drag it down")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.top, 8)
                    .padding(.bottom, 16)
                    .opacity(pressed ? 1 : 0)
            }
            .frame(maxWidth: .infinity)
        }
        .task {
            try? await Task.sleep(for: .seconds(0.4))
            Sound.seal.play()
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
    let onBack: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "mic.slash")
                .font(.system(size: 56, weight: .medium))
                .foregroundStyle(.white.opacity(0.8))
                .frame(height: 100)
                .accessibilityHidden(true)
            Headline(text: "gush can't hear you yet", size: 30)
            Text("the microphone is off for gush. turn it on in settings and you can say it out loud.")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(.white.opacity(0.85))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)
            Spacer()
            PrimaryButton(title: "turn on the microphone", systemImage: "mic.fill") {
                if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
            }
            .padding(.horizontal, 40)
            QuietButton(title: "back to my sheet", action: onBack)
                .padding(.bottom, 16)
        }
    }
}
