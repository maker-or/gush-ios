import CoreMotion
import Observation
import UIKit

/**
 * Where the light leans: the phone's tilt, from where you held it when home opened. The website
 * moves the stickers' light with the pointer; on iPhone, tipping the phone does it, so the candy
 * glints and the chrome's rainbow slides. Still when Reduce Motion is on (and in the simulator).
 */
@Observable
final class Tilt {
    /** -1…1 each way: x leans right, y leans towards you */
    private(set) var lean: SIMD2<Float> = .zero

    @ObservationIgnored private let motion = CMMotionManager()
    @ObservationIgnored private var rest: CMAttitude?

    func start(interval: TimeInterval = 1 / 60, maximumAngle: Double = 0.5) {
        guard motion.isDeviceMotionAvailable, !UIAccessibility.isReduceMotionEnabled, !motion.isDeviceMotionActive else { return }
        motion.deviceMotionUpdateInterval = interval
        motion.startDeviceMotionUpdates(to: .main) { [weak self] data, _ in
            guard let self, let attitude = data?.attitude else { return }
            if rest == nil { rest = attitude.copy() as? CMAttitude }
            if let rest { attitude.multiply(byInverseOf: rest) }
            let x = Float(max(-1, min(1, attitude.roll / maximumAngle)))
            let y = Float(max(-1, min(1, attitude.pitch / maximumAngle)))
            // ease towards the new lean so the light glides rather than jitters
            lean += (SIMD2(x, -y) - lean) * 0.18
        }
    }

    func stop() {
        motion.stopDeviceMotionUpdates()
        rest = nil
        lean = .zero
    }
}
