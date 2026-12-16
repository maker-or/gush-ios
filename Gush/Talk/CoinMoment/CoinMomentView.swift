import SwiftUI

/**
 * The coin moment after a recording is saved: the peak the session ends on.
 * Plays once at full speed, holds on the settled coin, then calls `onFinished`.
 * Choreography: `animation-exploration/CHOREOGRAPHY.md`; tune it on the
 * exploration screen (`-screen coin-moment`, debug builds).
 */
struct CoinMomentView: View {
    /** the screen's paper, so it carries on seamlessly from what was there */
    var paper: Color = .white
    let onFinished: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var playback: CoinMomentPlayback?

    /** how long it holds on the settled coin before handing back */
    static let hold = 0.9

    var body: some View {
        ZStack {
            paper
            if let playback {
                CoinMomentMetalView(source: playback)
            }
        }
        .ignoresSafeArea()
        .accessibilityElement()
        .accessibilityLabel("You earned a coin")
        .onAppear {
            guard playback == nil else { return }
            playback = CoinMomentPlayback(paper: Self.components(of: paper), shake: !reduceMotion, onFinished: onFinished)
        }
        // Backstop: the drawing drives the clock, so if it never draws (no Metal,
        // app in the background) still hand back once the moment's time is up.
        .task {
            try? await Task.sleep(for: .seconds(CMTime.total + Self.hold + 1))
            playback?.finish()
        }
    }

    private static func components(of color: Color) -> SIMD4<Float> {
        let c = UIColor(color)
        var r: CGFloat = 1, g: CGFloat = 1, b: CGFloat = 1, a: CGFloat = 1
        c.getRed(&r, green: &g, blue: &b, alpha: &a)
        return SIMD4(Float(r), Float(g), Float(b), 1)
    }
}

/** One play-through, advanced by the renderer each frame. */
final class CoinMomentPlayback: CoinMomentSource {
    private(set) var t = 0.0
    private(set) var ambient = 0.0
    let space = true
    let shake: Bool
    let paper: SIMD4<Float>
    private var held = 0.0
    private var onFinished: (() -> Void)?

    init(paper: SIMD4<Float>, shake: Bool, onFinished: @escaping () -> Void) {
        self.paper = paper
        self.shake = shake
        self.onFinished = onFinished
    }

    func tick(_ dt: Double) {
        ambient += dt
        guard t < CMTime.total else {
            held += dt
            if held >= CoinMomentView.hold { finish() }
            return
        }
        t = min(CMTime.total, t + dt)
    }

    /** Hand back exactly once. */
    func finish() {
        let done = onFinished
        onFinished = nil
        done?()
    }
}
