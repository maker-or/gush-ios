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
 * The sealing after the tick, up to Continue; then `BoltReturn` takes it home. Everything is a pure
 * function of `since` (seconds since the tick); this only advances it and fires the sounds and
 * haptics it crosses.
 */
@Observable
final class TickFlowModel {
    private(set) var since = 0.0
    /// the chest has shut over the recording screen, which can go
    private(set) var recordingCovered = false

    @ObservationIgnored let output: any FeedbackOutput
    @ObservationIgnored let hold: PowerHold
    @ObservationIgnored private let seal: SealFeedback
    @ObservationIgnored private var handedOver = false
    @ObservationIgnored private lazy var ticker = FrameTicker { [weak self] dt in self?.tick(dt) }

    init(output: (any FeedbackOutput)? = nil) {
        let output = output ?? TickFlowRig()
        self.output = output
        seal = SealFeedback(output: output)
        hold = PowerHold(output: output)
    }

    var canContinue: Bool { since >= Flow.button }

    func start() { ticker.start() }

    /// The bolt takes over, sound and all.
    func handOver() {
        ticker.stop()
        handedOver = true
    }

    /// Left, or done: silence at once.
    func stop() {
        ticker.stop()
        if !handedOver { output.silence() }
    }

    /// Advance by `dt` real seconds, once per frame.
    func tick(_ dt: Double) {
        let dt = min(0.05, max(0, dt))
        seal.onAdvance(since, since + dt)
        since += dt
        hold.tick(dt)
        if since >= Flow.shut && !recordingCovered { recordingCovered = true }
    }
}

/** The seal, drawn from a `TickFlowModel`. The recording screen goes behind it until the chest shuts. */
struct TickFlowView: View {
    let model: TickFlowModel
    /// the recording is safely saved, so it's fine to leave
    let saved: Bool
    var pressesItself = false
    let onContinue: (ContinueTap) -> Void

    var body: some View {
        ZStack {
            if model.recordingCovered { HomeScreen.page.ignoresSafeArea() } // Home's page, which it becomes
            Canvas { g, size in drawSeal(g, size: size, since: model.since) }
                .ignoresSafeArea()
                .accessibilityHidden(true)
            SealWords(since: model.since, continueEnabled: saved && model.canContinue,
                      hold: model.hold, pressesItself: pressesItself, onContinue: onContinue)
        }
        .onAppear { model.start() }
        .onDisappear { model.stop() }
    }
}
