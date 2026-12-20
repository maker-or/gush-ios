import QuartzCore
import SwiftUI

/**
 * Calls back once per display frame with the seconds since the last one, clamped to 0.05 s
 * as Android does, so a hitch never skips a beat.
 */
final class FrameTicker {
    private var link: CADisplayLink?
    private var last: CFTimeInterval?
    private let onFrame: (Double) -> Void

    init(_ onFrame: @escaping (Double) -> Void) { self.onFrame = onFrame }

    func start() {
        guard link == nil else { return }
        let link = CADisplayLink(target: Proxy(self), selector: #selector(Proxy.step(_:)))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120)
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func stop() {
        link?.invalidate()
        link = nil
        last = nil
    }

    fileprivate func step(_ now: CFTimeInterval) {
        let dt = last.map { min(0.05, max(0, now - $0)) } ?? 0
        last = now
        onFrame(dt)
    }

    /// The display link holds its target strongly: hold the ticker weakly through this.
    private final class Proxy: NSObject {
        weak var owner: FrameTicker?
        init(_ owner: FrameTicker) { self.owner = owner }
        @objc func step(_ link: CADisplayLink) { owner?.step(link.targetTimestamp) }
    }
}

/**
 * The flow after the tick (`TickFlowScreen.kt`): the seal, then the coin, then the cheer.
 * Everything is a pure function of `since` (seconds since the tick), `out` (seconds since
 * Continue) and `coinT` (the coin moment's own time); this only advances them and fires the
 * sounds and haptics they cross.
 */
@Observable
final class TickFlowModel {
    enum Stage { case timing, reward }

    private(set) var stage = Stage.timing
    private(set) var since = 0.0
    private(set) var out = 0.0
    private(set) var coinT = 0.0
    private(set) var ambient = 0.0
    /// the chest has shut over the recording screen, which can go
    private(set) var recordingCovered = false

    @ObservationIgnored private let seal: SealFeedback
    @ObservationIgnored private let sound: CoinSound
    @ObservationIgnored private let haptics: CoinHaptics
    @ObservationIgnored private let output: any FeedbackOutput
    @ObservationIgnored private lazy var ticker = FrameTicker { [weak self] dt in self?.tick(dt) }

    init(output: (any FeedbackOutput)? = nil) {
        let output = output ?? TickFlowRig()
        self.output = output
        seal = SealFeedback(output: output)
        sound = CoinSound(output: output)
        haptics = CoinHaptics(output: output)
    }

    var showsSeal: Bool { stage == .timing || out < Flow.covered }
    var canTalkAgain: Bool { stage == .reward && coinT >= CMTime.cheer + 0.45 }

    func start() { ticker.start() }

    /// Left, or done: silence at once.
    func stop() {
        ticker.stop()
        output.silence()
    }

    func continueToCoin() {
        guard stage == .timing, since >= Flow.button else { return }
        stage = .reward
    }

    /// Advance by `dt` real seconds, once per frame.
    func tick(_ dt: Double) {
        let dt = min(0.05, max(0, dt))
        ambient += dt
        // the seal's sounds and feel play on until Continue
        if stage == .timing { seal.onAdvance(since, since + dt) }
        since += dt
        if since >= Flow.shut && !recordingCovered { recordingCovered = true }
        guard stage == .reward else { return }
        haptics.charge(out, out + dt)
        out += dt
        var advancing = false
        if out >= Flow.coin && coinT < CMTime.total {
            let prev = coinT
            let next = min(CMTime.total, Flow.coinTime(out))
            haptics.onAdvance(prev, next)
            sound.onAdvance(prev, next)
            coinT = next
            advancing = true
        }
        sound.update(coinT, speed: CMTime.pace, advancing: advancing || out < Flow.coin, space: true, out: out)
        haptics.update(out: out, t: out >= Flow.coin ? coinT : nil, advancing: true)
        if coinT >= CMTime.total { ticker.stop() }
    }
}

/** The seal, coin and cheer, drawn from a `TickFlowModel`. The recording screen goes behind it until the chest shuts. */
struct TickFlowView: View {
    let model: TickFlowModel
    /// today's talks so far, this one included, and how many the day asks for
    let done: Int
    let of: Int
    let onTalkAgain: () -> Void
    /// the way out, once the cheer is up; nil until the recording is safely saved
    var onClose: (() -> Void)?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if model.recordingCovered { ARGB.paper.color.ignoresSafeArea() }
            if model.showsSeal {
                Canvas { g, size in drawSeal(g, size: size, since: model.since) }
                    .ignoresSafeArea()
                    .accessibilityHidden(true)
                SealWords(since: model.since, continueEnabled: model.stage == .timing) { model.continueToCoin() }
            }
            if model.stage == .reward {
                CoinMomentStage(t: model.coinT, out: model.out, ambient: model.ambient, look: .flow,
                                revealed: model.out >= Flow.covered, shake: !reduceMotion)
                    .ignoresSafeArea()
                if onClose != nil, model.coinT >= CMTime.cheer {
                    CoinWords(t: model.coinT, done: done, of: of)
                }
                if let onClose, model.coinT >= CMTime.cheer {
                    // Talk's own close button, rising in with the cheer's headline
                    let k = CM.easeOutCubic(CM.remap(model.coinT, CMTime.cheer + 0.12, CMTime.cheer + 0.32))
                    CloseButton(action: onClose)
                        .tint(.white)
                        .padding(.leading, 18)
                        .padding(.top, 8)
                        .opacity(k)
                        .offset(y: (1 - k) * 16)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
            }
        }
        .contentShape(.rect)
        .onTapGesture { if model.canTalkAgain { onTalkAgain() } }
        .accessibilityAction(named: "Talk again") { if model.canTalkAgain { onTalkAgain() } }
        .onAppear { model.start() }
        .onDisappear { model.stop() }
    }
}
