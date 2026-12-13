import CoreMotion
import Observation
import SwiftUI

/**
 * Where the light leans: the phone's tilt, from where you held it when home opened. The website
 * moves the stickers' light with the pointer; on iPhone, tipping the phone does it, so the candy
 * glints and the chrome's rainbow slides. Still when Reduce Motion is on (and in the simulator).
 */
@Observable
final class Tilt {
    /** -1…1 each way: x leans right, y leans towards you */
    private(set) var lean: SIMD2<Float> = .zero

    @ObservationIgnored private var motion: CMMotionManager?
    @ObservationIgnored private var rest: CMAttitude?
    @ObservationIgnored private var filtered: SIMD2<Float> = .zero

    func start(maximumAngle: Double = 0.5) {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        let manager = motion ?? CMMotionManager()
        motion = manager
        guard manager.isDeviceMotionAvailable, !manager.isDeviceMotionActive else { return }
        manager.deviceMotionUpdateInterval = 1 / 30
        manager.startDeviceMotionUpdates(to: .main) { [weak self] data, _ in
            guard let self, motion?.isDeviceMotionActive == true, let attitude = data?.attitude else { return }
            if rest == nil { rest = attitude.copy() as? CMAttitude }
            if let rest { attitude.multiply(byInverseOf: rest) }
            let x = Float(max(-1, min(1, attitude.roll / maximumAngle)))
            let y = Float(max(-1, min(1, attitude.pitch / maximumAngle)))
            // Same smoothing time as the former 60 Hz filter. Accumulate small motions
            // but don't redraw all visible shaders for stationary sensor noise.
            filtered += (SIMD2(x, -y) - filtered) * 0.33
            let delta = filtered - lean
            if max(abs(delta.x), abs(delta.y)) >= 0.005 { lean = filtered }
        }
    }

    func stop() {
        motion?.stopDeviceMotionUpdates()
        rest = nil
        filtered = .zero
        lean = .zero
    }
}

private struct StickerLighting: ViewModifier {
    let tilt: Tilt
    let active: Bool
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.conservePower) private var conservePower

    func body(content: Content) -> some View {
        let listen = active && phase == .active && !reduceMotion && !conservePower
        content
            .onAppear { if listen { tilt.start() } }
            .onChange(of: listen) { _, enabled in
                if enabled { tilt.start() } else { tilt.stop() }
            }
            .onDisappear { tilt.stop() }
    }
}

extension View {
    func stickerLighting(_ tilt: Tilt, active: Bool = true) -> some View {
        modifier(StickerLighting(tilt: tilt, active: active))
    }
}
