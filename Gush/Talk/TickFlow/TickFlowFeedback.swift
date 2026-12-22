import AVFoundation
import CoreHaptics
import OSLog

private let feedbackLog = Logger(subsystem: "dev.pipper.gush", category: "TickFlowFeedback")

/** Where the tick flow's sounds and haptics go: the speaker and the Taptic Engine, or a test's recorder. */
protocol FeedbackOutput: AnyObject {
    /// a one-shot at its own pitch; one-shots always play at normal speed, even in slow motion
    func play(_ sound: String, volume: Double, rate: Double)
    /// a continuous loop, its volume and rate following the timeline every frame; `on: false` stops it
    func loop(_ key: String, sound: String, on: Bool, volume: Double, rate: Double)
    func haptic(_ cue: HapticCue)
    /// the continuous haptic curve; nil is quiet
    func rumble(_ level: (intensity: Float, sharpness: Float)?)
    /// paused, scrubbed or replayed: silence everything at once
    func silence()
}

// MARK: - The seal

/** The seal's sound and haptic track (`SealFeedback.kt`). */
final class SealFeedback {
    private let output: any FeedbackOutput
    var sound = true { didSet { if !sound { output.silence() } } }
    var haptics = true { didSet { if !haptics { output.rumble(nil) } } }

    init(output: any FeedbackOutput) { self.output = output }

    /// Playback moved forward from `prev` to `t` (seconds since the tick): fire what it crossed.
    func onAdvance(_ prev: Double, _ t: Double) {
        if sound {
            for cue in Cues.crossed(SealCues.sounds, at: \.t, from: prev, to: t) {
                output.play(cue.sound, volume: cue.volume, rate: cue.rate)
            }
        }
        if haptics, let cue = Cues.strongest(SealCues.haptics, from: prev, to: t) { output.haptic(cue) }
    }

    func stop() { output.silence() }
}

// MARK: - The real output

/**
 * Plays the flow's WAVs (synthesised by `android-exploration/tools/make_sfx.py`) through
 * AVAudioEngine, each voice through a varispeed so its rate can change, and its haptics
 * through Core Haptics. It uses whatever audio session Talk left: ambient, so it follows the
 * ring/silent switch like the rest of the app's feedback.
 */
final class TickFlowRig: FeedbackOutput {
    private struct Voice {
        let player = AVAudioPlayerNode()
        let speed = AVAudioUnitVarispeed()
    }

    private let engine = AVAudioEngine()
    private var buffers: [String: AVAudioPCMBuffer] = [:]
    private var voices: [Voice] = []
    private var nextVoice = 0
    private var loops: [String: (voice: Voice, sound: String)] = [:]
    private let format: AVAudioFormat?

    private var haptics: CHHapticEngine?
    private var rumblePlayer: (any CHHapticAdvancedPatternPlayer)?
    private var rumbling = false

    /// `only`: just these sounds, with no loops or rumble.
    init(chestOnly: Bool = false, only: Set<String>? = nil) {
        let names = (try? FileManager.default.contentsOfDirectory(atPath: Bundle.main.bundlePath))?
            .filter { $0.hasPrefix("sfx_") && $0.hasSuffix(".wav") } ?? []
        for name in names {
            let isChest = name.hasPrefix("sfx_chest_")
            guard only?.contains(String(name.dropLast(4))) ?? (isChest == chestOnly || name == "sfx_seal_lock.wav") else { continue }
            let url = Bundle.main.bundleURL.appending(path: name)
            guard let file = try? AVAudioFile(forReading: url),
                  let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(file.length))
            else { continue }
            do { try file.read(into: buffer) } catch { continue }
            buffers[String(name.dropLast(4))] = buffer
        }
        format = buffers.values.first?.format
        // every sound is mono 44.1 kHz, so one format serves every voice
        for _ in 0..<(only != nil ? 6 : chestOnly ? 4 : 14) { voices.append(attach()) }
        if chestOnly || only != nil {
            engine.prepare()
            return
        }
        for key in ["power", "hold"] { loops[key] = (attach(), "") }
        engine.prepare()

        if CHHapticEngine.capabilitiesForHardware().supportsHaptics {
            haptics = try? CHHapticEngine()
            haptics?.playsHapticsOnly = true
            haptics?.isAutoShutdownEnabled = true
            haptics?.resetHandler = { [weak self] in
                Task { @MainActor in
                    self?.rumblePlayer = nil
                    self?.rumbling = false
                    try? self?.haptics?.start()
                }
            }
        }
    }

    private func attach() -> Voice {
        let v = Voice()
        engine.attach(v.player)
        engine.attach(v.speed)
        engine.connect(v.player, to: v.speed, format: format)
        engine.connect(v.speed, to: engine.mainMixerNode, format: format)
        return v
    }

    /// The engine stops when the session changes under it (Talk hands the session back after recording): start it again.
    private func running() -> Bool {
        if engine.isRunning { return true }
        do {
            try engine.start()
            return true
        } catch {
            feedbackLog.error("Sound engine start failed: \(error.localizedDescription, privacy: .public)")
            return false
        }
    }

    /// Rests the engine; the next sound starts it again.
    func pause() { engine.pause() }

    func play(_ sound: String, volume: Double, rate: Double) {
        guard let buffer = buffers[sound], running() else { return }
        let v = voices[nextVoice]
        nextVoice = (nextVoice + 1) % voices.count
        v.player.stop()
        v.player.volume = Float(volume)
        v.speed.rate = Float(rate)
        v.player.scheduleBuffer(buffer, at: nil, options: .interrupts)
        v.player.play()
    }

    func loop(_ key: String, sound: String, on: Bool, volume: Double, rate: Double) {
        guard let slot = loops[key] else { return }
        guard on else {
            if slot.voice.player.isPlaying { slot.voice.player.stop() }
            return
        }
        slot.voice.player.volume = Float(volume)
        slot.voice.speed.rate = Float(min(2, max(0.5, rate)))
        if slot.voice.player.isPlaying && slot.sound == sound { return }
        guard let buffer = buffers[sound], running() else { return }
        slot.voice.player.stop()
        slot.voice.player.scheduleBuffer(buffer, at: nil, options: [.loops, .interrupts])
        slot.voice.player.play()
        loops[key] = (slot.voice, sound)
    }

    func haptic(_ cue: HapticCue) {
        guard let haptics else { return }
        let params = [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: cue.feel.intensity),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: cue.feel.sharpness),
        ]
        let event = cue.feel == .pulse
            ? CHHapticEvent(eventType: .hapticContinuous, parameters: params, relativeTime: 0, duration: Double(cue.ms) / 1000)
            : CHHapticEvent(eventType: .hapticTransient, parameters: params, relativeTime: 0)
        do {
            try haptics.start()
            let player = try haptics.makePlayer(with: CHHapticPattern(events: [event], parameters: []))
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            feedbackLog.error("Haptic failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    func rumble(_ level: (intensity: Float, sharpness: Float)?) {
        guard let haptics else { return }
        guard let level else {
            if rumbling { try? rumblePlayer?.stop(atTime: CHHapticTimeImmediate) }
            rumbling = false
            return
        }
        do {
            if rumblePlayer == nil {
                // one long continuous event at full strength, turned down by the intensity control
                let event = CHHapticEvent(eventType: .hapticContinuous, parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: 1),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5),
                ], relativeTime: 0, duration: 30)
                rumblePlayer = try haptics.makeAdvancedPlayer(with: CHHapticPattern(events: [event], parameters: []))
            }
            if !rumbling {
                try haptics.start()
                try rumblePlayer?.start(atTime: CHHapticTimeImmediate)
                rumbling = true
            }
            try rumblePlayer?.sendParameters([
                CHHapticDynamicParameter(parameterID: .hapticIntensityControl, value: level.intensity, relativeTime: 0),
                // sharpness control is relative to the event's 0.5
                CHHapticDynamicParameter(parameterID: .hapticSharpnessControl, value: level.sharpness - 0.5, relativeTime: 0),
            ], atTime: CHHapticTimeImmediate)
        } catch {
            feedbackLog.error("Rumble failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    func silence() {
        for v in voices where v.player.isPlaying { v.player.stop() }
        for slot in loops.values where slot.voice.player.isPlaying { slot.voice.player.stop() }
        rumble(nil)
    }
}
