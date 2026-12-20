import SwiftUI

/**
 * The uniforms for the cloud shaders (`CoinClouds.metal`), ported from
 * `android-exploration/.../coin/GasWake.kt`. `out` is real seconds since Continue,
 * `t` the coin moment's own time.
 */
struct CloudWake {
    var clouds = true
    var podium = true

    func shader(size: CGSize, out: Double, t: Double) -> Shader {
        let w = Double(size.width), h = Double(size.height)
        let unit = min(w, h)
        let top = sceneTop(h * beamDesign / unit, podium: podium)
        let nose = (beamHeadY(t, frameTop: top) + 16 - top) / beamDesign
        let c = Flow.charge(out)
        let onset = CM.easeInOutQuad(CM.remap(out, Flow.charge, Flow.charge + 0.28))
        // Let the light travel with the actual nose instead of fading on a timer.
        let energy = (0.18 * onset + 0.82 * c) * (1 - CM.easeInOutQuad(CM.remap(nose, 0, 0.53)))
        // Catch the moving smoke quickly, then sustain the accelerating draw.
        let charge = 0.26 * onset + 0.74 * c
        let chargeDur = Flow.compress - Flow.charge
        let buildDur = Flow.release - Flow.compress
        let p = CM.remap(out, Flow.compress, Flow.release)
        let intake = out <= Flow.charge ? 0 : 0.5 * c * c * chargeDur + (p - 0.35 * p * p) * buildDur + max(0, out - Flow.release) * 0.3
        let boom = CM.remap(out, Flow.release, Flow.release + 0.42)
        let flightSpeed = (CMTime.impact - Flow.entry) / Flow.flight
        let flightT = min(t, CMTime.impact)
        let speed = (beamHeadY(flightT, frameTop: top) - beamHeadY(flightT - 0.005, frameTop: top)) * flightSpeed / (0.005 * beamDesign)
        let reward = CM.easeOutCubic(CM.remap(t, CMTime.coinLand - 0.14, CMTime.coinLand + 0.2))
        let podiumValue = podium ? (Choreo.ground - top) / beamDesign : 0
        let clock = [Float(out), Float(nose), Float(CM.easeInOutQuad(CM.remap(out, 0, Flow.covered))),
                     Float(CM.easeInOutQuad(CM.remap(t, CMTime.impact - 0.06, CMTime.impact + 0.42)))]
        var args: [Shader.Argument] = [
            .float2(Float(w), Float(h)),
            .float4(clock[0], clock[1], clock[2], clock[3]),
            .float(Float(energy)),
            .float(Float(charge)),
            .float(Float(Flow.compression(out))),
            .float(Float(Flow.launch(out))),
            .float(Float(speed)),
            .float(Float(reward)),
            .float(Float(podiumValue)),
        ]
        if clouds {
            args += [.float(Float(intake)), .float(Float(boom))]
            return Shader(function: ShaderLibrary.coinClouds, arguments: args)
        }
        return Shader(function: ShaderLibrary.coinGas, arguments: args)
    }
}
