#if DEBUG
import SwiftUI

/**
 * The seal lab, ported from `android-exploration/.../coin/SealLabScreen.kt`: the sealing on its
 * own, to replay and tune. It plays from the tick (the recording screen behind, closed over by
 * the chest) through the lock and the pull back to the countdown, holds, and plays again. Its
 * beats are set in `Flow`; the drawing is `drawSeal`, which the flow draws too.
 * Launch argument `-screen seal-lab`. Debug builds only.
 */
struct SealLabScreen: View {
    @State private var model = SealLabModel()

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ARGB.paper.color.ignoresSafeArea()
            let since = max(0, model.t)
            // the recording screen, behind, until the chest has shut over it
            if since < Flow.shut { RecordingStill(ambient: model.ambient) }
            if model.t >= 0 {
                Canvas { g, size in drawSeal(g, size: size, since: since) }
                    .ignoresSafeArea()
                SealWords(since: since, continueEnabled: false) {}
            }
            Text(String(format: "%.2fs", model.t))
                .font(.system(size: 13).monospacedDigit())
                .foregroundStyle(ARGB.ink.alpha(0.45).color)
                .padding(14)
        }
        .overlay(alignment: .bottom) { controls }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { model.run() }
        .onDisappear { model.stop() }
    }

    private func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                LabPill(model.playing ? "Pause" : "Play") { tap(); model.togglePlay() }
                LabPill("Replay") { tap(); model.replay() }
                Slider(value: Binding(get: { model.t }, set: { model.scrub(to: $0) }), in: -SealLabModel.lead...SealLabModel.end)
                    .tint(ARGB.ink.color)
            }
            FlowLayout(spacing: 8) {
                LabPill(model.speed == 0.25 ? "0.25×" : model.speed == 0.5 ? "0.5×" : "1×") { tap(); model.cycleSpeed() }
                LabPill("Sound", on: model.soundOn) { tap(); model.soundOn.toggle() }
                LabPill("Haptics", on: model.hapticsOn) { tap(); model.hapticsOn.toggle() }
            }
        }
        .padding(10)
        .background(ARGB.paper.alpha(0.94).color, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(ARGB.ink.alpha(0.15).color))
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
    }
}

/** The recording screen as it looks the moment you press the tick, for the seal to close over. */
private struct RecordingStill: View {
    let ambient: Double

    var body: some View {
        VStack(spacing: 0) {
            Text("0:42")
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundStyle(ARGB.ink.alpha(0.62).color)
                .padding(.top, 18)
            Spacer().frame(height: 28)
            Text("What made today\nfeel like today?")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(ARGB.ink.color)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            VoiceDrawing(level: pretendVoice(ambient), ambient: ambient)
                .frame(maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity)
    }
}

/** Playback for the seal lab. */
@Observable
final class SealLabModel {
    /// the recording screen on its own for a moment before the tick
    static let lead = 0.6
    /// long enough to see the tick, the countdown resume and the ring start down
    static let end = Flow.drainStart + 2.5

    private(set) var t = -lead // seconds since the tick
    private(set) var ambient = 0.0
    private(set) var playing = true
    private(set) var speed = 1.0
    var soundOn = true { didSet { feedback.sound = soundOn } }
    var hapticsOn = true { didSet { feedback.haptics = hapticsOn } }

    @ObservationIgnored private let feedback: SealFeedback
    @ObservationIgnored private var hold = 0.0
    @ObservationIgnored private lazy var ticker = FrameTicker { [weak self] dt in self?.tick(dt) }

    init(output: (any FeedbackOutput)? = nil) {
        feedback = SealFeedback(output: output ?? TickFlowRig())
    }

    func run() { ticker.start() }

    func stop() {
        ticker.stop()
        feedback.stop()
    }

    func replay() {
        feedback.stop()
        t = -Self.lead
        hold = 0
        playing = true
    }

    func togglePlay() {
        playing.toggle()
        if !playing { feedback.stop() }
        if playing && t >= Self.end { replay() }
    }

    /// Scrubbing fires nothing: silence, and jump.
    func scrub(to: Double) {
        playing = false
        hold = 0
        feedback.stop()
        t = min(Self.end, max(-Self.lead, to))
    }

    func cycleSpeed() { speed = speed == 1 ? 0.5 : speed == 0.5 ? 0.25 : 1 }

    /// Advance by `dt` real seconds, once per frame.
    func tick(_ dt: Double) {
        ambient += dt
        guard playing else { return }
        if hold > 0 {
            hold -= dt
            if hold <= 0 { replay() }
            return
        }
        let prev = t
        t += dt * speed
        feedback.onAdvance(prev, t)
        if t >= Self.end {
            t = Self.end
            hold = 1.6
        }
    }
}

#Preview {
    SealLabScreen()
}
#endif
