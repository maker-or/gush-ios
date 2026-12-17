#if DEBUG
import SwiftUI

/**
 * Exploration screen for the coin moment, drawn with Metal. Outside the user
 * flow: open it from Profile → "coin moment (debug)", or with the launch
 * argument `-screen coin-moment` (`Scripts/air.sh run coin-moment`). Debug builds only.
 *
 * Tap the drawing to replay. Half speed with a pause after each beat by default.
 */
struct CoinMomentScreen: View {
    @State private var model = CoinMomentModel()
    @Environment(\.dismiss) private var dismiss
    /** opened from Profile, not by launch argument: offer the way back */
    @Environment(\.isPresented) private var isPresented

    var body: some View {
        ZStack(alignment: .topLeading) {
            CoinMomentMetalView(source: model)
                .ignoresSafeArea()
                .onTapGesture { model.replay() }

            VStack(alignment: .leading, spacing: 4) {
                Text(CMTime.beatName(model.t))
                    .font(.system(size: 24, weight: .semibold))
                Text(model.note)
                    .font(.system(size: 13).monospacedDigit())
                    .opacity(0.55)
            }
            .foregroundStyle(Color(ink))
            .padding(.horizontal, 22)
            .padding(.top, 8)
            .allowsHitTesting(false)
        }
        .overlay(alignment: .bottom) { controls }
        .background(Color(paper).ignoresSafeArea())
        .statusBarHidden()
        .toolbar(.hidden, for: .navigationBar)
    }

    private var controls: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                pill(model.playing ? "Pause" : "Play") { model.togglePlay() }
                pill("Replay") { model.replay() }
                Slider(
                    value: Binding(get: { model.t }, set: { model.scrub(to: $0) }),
                    in: 0...CMTime.total,
                    onEditingChanged: { editing in if editing { model.playing = false } }
                )
                .tint(Color(ink))
            }
            HStack(spacing: 8) {
                if isPresented { pill("Close") { dismiss() } }
                pill(model.speedLabel) { model.cycleSpeed() }
                pill("Beats", on: model.beats) { model.toggleBeats() }
                pill(model.space ? "Beam: space" : "Beam: water") { model.space.toggle() }
            }
        }
        .padding(12)
        .background(Color(paper).opacity(0.92), in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color(ink).opacity(0.15)))
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
    }

    private func pill(_ title: String, on: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(on ? Color(paper) : Color(ink))
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
                .background(on ? Color(ink) : Color(paper), in: Capsule())
                .overlay(Capsule().stroke(Color(ink), lineWidth: 1.2))
        }
        .buttonStyle(.plain)
    }

    private var ink: UIColor { UIColor(red: 29 / 255, green: 27 / 255, blue: 25 / 255, alpha: 1) }
    private var paper: UIColor { UIColor(red: 251 / 255, green: 248 / 255, blue: 242 / 255, alpha: 1) }
}

// MARK: - Playback

@Observable
final class CoinMomentModel: CoinMomentSource {
    var t = 0.0
    var playing = true
    var speed = 0.5
    var beats = true
    var space = true
    private(set) var inBeatPause = false

    @ObservationIgnored var ambient = 0.0
    let shake = true
    let paper = CM.paper
    @ObservationIgnored private var hold = 0.0
    @ObservationIgnored private var beatPause = 0.0
    @ObservationIgnored private var pausedAt: Double?

    var speedLabel: String { speed == 0.25 ? "0.25×" : speed == 0.5 ? "0.5×" : "1×" }

    var note: String {
        inBeatPause ? "end of beat · next one in a moment" : String(format: "%.2fs · %@", t, speedLabel)
    }

    func replay() {
        t = 0
        hold = 0
        beatPause = 0
        pausedAt = nil
        inBeatPause = false
        playing = true
    }

    func togglePlay() {
        if !playing, t >= CMTime.total { replay() } else { playing.toggle() }
    }

    func scrub(to value: Double) {
        t = value
        hold = 0
        beatPause = 0
        pausedAt = nil
        inBeatPause = false
    }

    func cycleSpeed() { speed = speed == 0.25 ? 0.5 : speed == 0.5 ? 1 : 0.25 }

    func toggleBeats() {
        beats.toggle()
        beatPause = 0
        inBeatPause = false
    }

    /** Advance by `dt` real seconds. Called once per frame by the renderer. */
    func tick(_ dt: Double) {
        ambient += dt
        guard playing else { return }
        if hold > 0 {
            hold -= dt * speed
            if hold <= 0 { replay() }
            return
        }
        if beatPause > 0 {
            beatPause -= dt
            if beatPause <= 0 { inBeatPause = false }
            return
        }
        let previous = t
        var next = t + dt * speed
        if beats, let end = CMTime.beatEnds.first(where: { $0 != pausedAt && previous < $0 && next >= $0 }) {
            // stop just short of the boundary so the caption names the beat that just finished
            next = end - 0.0005
            pausedAt = end
            beatPause = CMTime.beatPause
            inBeatPause = true
        }
        if next >= CMTime.total {
            next = CMTime.total
            hold = CMTime.holdAtEnd
        }
        t = next
    }
}

#Preview {
    CoinMomentScreen()
}
#endif
