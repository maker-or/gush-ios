#if DEBUG
import SwiftUI

/**
 * The coin lab, ported from `android-exploration/.../coin/CoinMomentScreen.kt`. Outside the
 * user flow: open it from Profile → "coin moment (debug)", or with the launch argument
 * `-screen coin-moment`. Debug builds only.
 *
 * Plays the clouds' fill and charge, the beam and the cheer straight through at the
 * moment's own pace (`CMTime.pace`); beat pauses are a toggle. Tap the drawing to replay.
 */
struct CoinMomentScreen: View {
    @State private var model = CoinMomentModel()
    @Environment(\.dismiss) private var dismiss
    /** opened from Profile, not by launch argument: offer the way back */
    @Environment(\.isPresented) private var isPresented

    var body: some View {
        ZStack(alignment: .topLeading) {
            ZStack {
                if model.filling {
                    Canvas { g, size in drawSeal(g, size: size, since: Flow.button + 0.5 + model.elapsed) }
                }
                CoinMomentStage(t: model.t, out: model.look.smoke ? model.elapsed : nil, ambient: model.ambient,
                                look: model.look, revealed: !model.filling)
            }
            .ignoresSafeArea()
            .contentShape(.rect)
            .onTapGesture { tap(); model.replay() }

            if model.look.isBlast && model.t >= CMTime.cheer {
                CoinWords(t: model.t, done: 1, of: 3, showsHint: false)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(model.beat)
                    .font(.system(size: 24, weight: .semibold))
                Text(model.note)
                    .font(.system(size: 13).monospacedDigit())
                    .opacity(0.55)
            }
            .foregroundStyle(model.look.isBlast && model.t >= CMTime.impact ? Color.white : ARGB.ink.color)
            .padding(.horizontal, 22)
            .padding(.top, 8)
            .allowsHitTesting(false)
        }
        .overlay(alignment: .bottom) { controls }
        .background(model.look.palette.paper.color.ignoresSafeArea())
        .statusBarHidden()
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { model.run() }
        .onDisappear { model.stop() }
    }

    /// controls: light system taps only, never sounds
    private func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }

    private var controls: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                LabPill(model.playing ? "Pause" : "Play") { tap(); model.togglePlay() }
                LabPill("Replay") { tap(); model.replay() }
                Slider(
                    value: Binding(get: { model.t }, set: { next in
                        // feel the beats under your thumb
                        if model.boundaries.contains(where: { (model.t < $0) != (next < $0) }) {
                            UISelectionFeedbackGenerator().selectionChanged()
                        }
                        model.playing = false
                        model.scrub(to: next)
                    }),
                    in: model.start...CMTime.total
                )
                .tint(ARGB.ink.color)
            }
            FlowLayout(spacing: 8) {
                if isPresented { LabPill("Close") { dismiss() } }
                LabPill(model.speedLabel) { tap(); model.cycleSpeed() }
                LabPill("Clouds", on: model.look.smoke && model.look.clouds) {
                    tap()
                    if model.look.smoke && !model.look.clouds { model.look.clouds = true } else { model.look.clouds = true; model.toggleSmoke() }
                }
                LabPill("Smoke", on: model.look.smoke && !model.look.clouds) {
                    tap()
                    if model.look.smoke && model.look.clouds { model.look.clouds = false } else { model.look.clouds = false; model.toggleSmoke() }
                }
                LabPill(model.look.isBlast ? "Blast" : (model.look.podium ? "Podium" : "Lake"), on: model.look.podium) { tap(); model.togglePodium() }
                LabPill("Beats", on: model.beats) { tap(); model.toggleBeats() }
                LabPill(model.look.space ? "Beam: space" : "Beam: water") { tap(); model.look.space.toggle() }
                LabPill("Look: \(model.look.palette.name.lowercased())") { tap(); model.cyclePalette() }
                LabPill("Head: \(model.look.head.label)") { tap(); model.cycleHead() }
                LabPill("Haptics", on: model.hapticsOn) { tap(); model.toggleHaptics() }
                LabPill("Sound", on: model.soundOn) { tap(); model.toggleSound() }
            }
        }
        .padding(12)
        .background(ARGB.paper.alpha(0.92).color, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(ARGB.ink.alpha(0.15).color))
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
    }
}

/** A lab control: ink outline, filled when on. */
struct LabPill: View {
    let title: String
    var on = false
    let action: () -> Void

    init(_ title: String, on: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.on = on
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(on ? ARGB.paper.color : ARGB.ink.color)
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
                .background(on ? ARGB.ink.color : ARGB.paper.color, in: Capsule())
                .overlay(Capsule().stroke(ARGB.ink.color, lineWidth: 1.2))
        }
        .buttonStyle(.plain)
    }
}

/** Wraps its children onto as many rows as they need (Compose's FlowRow). */
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = rows(subviews, width: proposal.width ?? .infinity)
        let height = rows.map(\.height).reduce(0, +) + spacing * CGFloat(max(0, rows.count - 1))
        let width = rows.map(\.width).max() ?? 0
        return CGSize(width: proposal.width ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in rows(subviews, width: bounds.width) {
            var x = bounds.minX
            for i in row.items {
                let size = subviews[i].sizeThatFits(.unspecified)
                subviews[i].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += row.height + spacing
        }
    }

    private func rows(_ subviews: Subviews, width: CGFloat) -> [(items: [Int], width: CGFloat, height: CGFloat)] {
        var rows: [(items: [Int], width: CGFloat, height: CGFloat)] = []
        var current: (items: [Int], width: CGFloat, height: CGFloat) = ([], 0, 0)
        for i in subviews.indices {
            let size = subviews[i].sizeThatFits(.unspecified)
            let next = current.items.isEmpty ? size.width : current.width + spacing + size.width
            if next > width && !current.items.isEmpty {
                rows.append(current)
                current = ([i], size.width, size.height)
            } else {
                current = (current.items + [i], next, max(current.height, size.height))
            }
        }
        if !current.items.isEmpty { rows.append(current) }
        return rows
    }
}

// MARK: - Playback

/** Playback for the coin lab: speed, beat pauses, scrubbing, replay on a loop (`CoinMomentModel` in Kotlin). */
@Observable
final class CoinMomentModel {
    var look = CoinLook.flow
    var playing = true
    var speed = 1.0 // relative to CMTime.pace
    private(set) var beats = false // plays straight through
    private(set) var inBeatPause = false
    private(set) var hapticsOn = true
    private(set) var soundOn = true
    private(set) var ambient = 0.0
    /// Negative time plays the clouds' lead-in without shifting any coin cues.
    private(set) var t = 0.0

    @ObservationIgnored private let output: any FeedbackOutput
    @ObservationIgnored private let sound: CoinSound
    @ObservationIgnored private let haptics: CoinHaptics
    @ObservationIgnored private var hold = 0.0
    @ObservationIgnored private var beatPause = 0.0
    @ObservationIgnored private var pausedAt: Double?
    @ObservationIgnored private lazy var ticker = FrameTicker { [weak self] dt in self?.tick(dt) }

    init(output: (any FeedbackOutput)? = nil) {
        let output = output ?? TickFlowRig()
        self.output = output
        sound = CoinSound(output: output)
        haptics = CoinHaptics(output: output)
        t = start
    }

    var start: Double { look.smoke ? -Flow.coin * CMTime.pace : 0 }
    var elapsed: Double { look.smoke ? Flow.elapsed(t) : t / CMTime.pace }
    var filling: Bool { look.smoke && elapsed < Flow.covered }
    var boundaries: [Double] {
        let ends = look.isBlast ? [CMTime.impact, CMTime.pourEnd, CMTime.cheer + 0.36] : CMTime.beatEnds
        return look.smoke ? [Flow.covered, Flow.charge, Flow.compress, Flow.release].map { ($0 - Flow.coin) * CMTime.pace } + ends : ends
    }

    var speedLabel: String { speed == 0.5 ? "0.5×" : speed == 1 ? "1×" : "2×" }
    var note: String { inBeatPause ? "end of beat · next one in a moment" : String(format: "%.2fs · %@", elapsed, speedLabel) }
    var beat: String {
        if filling { return look.clouds ? "Cloud fill" : "Smoke fill" }
        if look.smoke && elapsed < Flow.charge { return "Drift" }
        if look.smoke && elapsed < Flow.compress { return "Charge" }
        if look.smoke && elapsed < Flow.release { return "Compress" }
        if look.smoke && elapsed < Flow.launched { return "Release" }
        if look.isBlast {
            if t < CMTime.impact { return "1 · Beam" }
            if t < CMTime.pourEnd { return "2 · Blast" }
            return t < CMTime.cheer + 0.36 ? "3 · Cheer" : "4 · Settled"
        }
        return CMTime.beatName(t)
    }

    func run() { ticker.start() }

    func stop() {
        ticker.stop()
        output.silence()
    }

    func togglePodium() {
        look.podium.toggle()
        sound.podium = look.podium
    }

    func toggleSmoke() {
        look.smoke.toggle()
        replay()
    }

    func cycleHead() {
        let all = BeamHead.allCases
        look.head = all[(all.firstIndex(of: look.head)! + 1) % all.count]
        replay()
    }

    func cyclePalette() {
        let all = CoinPalette.all
        look.palette = all[((all.firstIndex(of: look.palette) ?? 0) + 1) % all.count]
    }

    func toggleSound() {
        soundOn.toggle()
        sound.enabled = soundOn
    }

    func toggleHaptics() {
        hapticsOn.toggle()
        haptics.enabled = hapticsOn
    }

    func replay() {
        haptics.stop()
        sound.stop()
        t = start
        hold = 0
        beatPause = 0
        pausedAt = nil
        inBeatPause = false
        playing = true
    }

    func togglePlay() {
        if !playing && t >= CMTime.total { replay() } else { playing.toggle() }
        if !playing { haptics.stop(); sound.stop() }
    }

    /// Scrubbing fires nothing: silence, and jump.
    func scrub(to: Double) {
        haptics.stop()
        sound.stop()
        t = min(CMTime.total, max(start, to))
        hold = 0
        beatPause = 0
        pausedAt = nil
        inBeatPause = false
    }

    /// Timeline seconds per real second.
    private var rate: Double { speed * CMTime.pace }

    func cycleSpeed() { speed = speed == 0.5 ? 1 : speed == 1 ? 2 : 0.5 }

    func toggleBeats() {
        beats.toggle()
        beatPause = 0
        inBeatPause = false
    }

    /// Advance by `dt` real seconds, once per frame.
    func tick(_ dt: Double) {
        ambient += dt
        let advancing = step(dt)
        sound.update(t, speed: rate, advancing: advancing, space: look.space, out: look.smoke ? elapsed : nil)
        haptics.update(out: look.smoke ? elapsed : nil, t: t >= 0 ? t : nil, advancing: advancing)
    }

    /// True when the timeline actually moved forward this frame (not paused, holding or in a beat pause).
    private func step(_ dt: Double) -> Bool {
        guard playing else { return false }
        if hold > 0 {
            hold -= dt * rate
            if hold <= 0 { replay() }
            return false
        }
        if beatPause > 0 {
            beatPause -= dt
            if beatPause <= 0 { inBeatPause = false }
            return false
        }
        let prev = t
        var next = look.smoke ? Flow.coinTime(elapsed + dt * speed) : t + dt * rate
        if beats, let end = boundaries.first(where: { $0 != pausedAt && prev < $0 && next >= $0 }) {
            // stop just short of the boundary so the caption names the beat that just finished
            next = end - 0.0005
            pausedAt = end
            beatPause = CMTime.beatPause
            inBeatPause = true
        }
        if look.smoke { haptics.charge(elapsed, Flow.elapsed(next)) }
        haptics.onAdvance(prev, next, look: look)
        sound.onAdvance(prev, next, look: look)
        if next >= CMTime.total {
            next = CMTime.total
            hold = CMTime.holdAtEnd
        }
        t = next
        return true
    }
}

#Preview {
    CoinMomentScreen()
}
#endif
