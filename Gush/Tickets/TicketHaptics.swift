import CoreHaptics
import OSLog

@MainActor
final class TicketHaptics {
    private let log = Logger(subsystem: "dev.pipper.gush", category: "TicketHaptics")
    private var engine: CHHapticEngine?
    private var player: (any CHHapticPatternPlayer)?

    func prepare() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics, engine == nil else { return }
        do {
            let engine = try CHHapticEngine()
            engine.playsHapticsOnly = true
            engine.isAutoShutdownEnabled = true
            try engine.start()
            self.engine = engine
        } catch {
            log.debug("Ticket haptics preparation failed: \(error.localizedDescription)")
        }
    }

    func playTalk() {
        play(events: [transient(at: 0, intensity: 0.5, sharpness: 0.38)])
    }

    func playClaim(elapsed: TimeInterval) {
        let remaining = TicketTokens.buildup - elapsed
        guard remaining > 0 else { return }
        let startingIntensity = Float(0.2 + 0.4 * elapsed / TicketTokens.buildup)
        let buildup = CHHapticEvent(eventType: .hapticContinuous,
                                    parameters: [.init(parameterID: .hapticIntensity, value: 1),
                                                 .init(parameterID: .hapticSharpness, value: 0.24)],
                                    relativeTime: 0, duration: remaining)
        let ramp = CHHapticParameterCurve(parameterID: .hapticIntensityControl, controlPoints: [
            .init(relativeTime: 0, value: startingIntensity),
            .init(relativeTime: remaining * 0.99, value: 0.6),
            .init(relativeTime: remaining, value: 1),
        ], relativeTime: 0)
        play(events: [buildup, transient(at: remaining, intensity: 1, sharpness: 0.8)],
             curves: [ramp])
    }

    func cancelPlayback() {
        try? player?.stop(atTime: CHHapticTimeImmediate)
        player = nil
    }

    func stop() {
        cancelPlayback()
        engine?.stop(completionHandler: nil)
        engine = nil
    }

    private func play(events: [CHHapticEvent], curves: [CHHapticParameterCurve] = []) {
        prepare()
        guard let engine else { return }
        cancelPlayback()
        do {
            // The engine can idle between talks. Starting an already running engine is harmless.
            try engine.start()
            let pattern = try CHHapticPattern(events: events, parameterCurves: curves)
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
            self.player = player
        } catch {
            log.debug("Ticket haptic playback failed: \(error.localizedDescription)")
            stop()
        }
    }

    private func transient(at time: TimeInterval, intensity: Float, sharpness: Float) -> CHHapticEvent {
        CHHapticEvent(eventType: .hapticTransient,
                      parameters: [.init(parameterID: .hapticIntensity, value: intensity),
                                   .init(parameterID: .hapticSharpness, value: sharpness)],
                      relativeTime: time)
    }
}
