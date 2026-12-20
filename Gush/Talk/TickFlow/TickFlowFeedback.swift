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

// MARK: - The coin moment's sound

/**
 * The coin moment's sound track (`CoinSound.kt`). One-shots fire as playback crosses their
 * moment. The loops (charge, pour, burn or churn) follow the timeline every frame.
 */
final class CoinSound {
    private let output: any FeedbackOutput
    var podium = true { didSet { if podium != oldValue { stop() } } }
    var enabled = true { didSet { if !enabled { stop() } } }

    private var pouring = false
    private var pourSound = ""
    private var pourVolume = 0.0
    private var pourRate = 1.0

    init(output: any FeedbackOutput) { self.output = output }

    /// Playback moved forward from `prev` to `t` (coin time): fire every cue it crossed.
    func onAdvance(_ prev: Double, _ t: Double, look: CoinLook = .flow) {
        guard enabled, t > prev else { return }
        if look.smoke, !Cues.crossed([CoinCues.launch], at: \.t, from: prev, to: t).isEmpty {
            output.play(CoinCues.launch.sound, volume: CoinCues.launch.volume, rate: 1)
        }
        let cues = look.isBlast ? CoinCues.blast : (look.podium ? CoinCues.podium : CoinCues.lake)
        for cue in Cues.crossed(cues, at: \.t, from: prev, to: t) {
            output.play(cue.sound, volume: cue.volume, rate: 1)
        }
    }

    /**
     * Once per frame: keep the loops in step with the timeline. `advancing` is false while
     * paused, in a beat pause, or scrubbing. `out` is seconds since Continue (nil without clouds).
     */
    func update(_ t: Double, speed: Double, advancing: Bool, space: Bool, out: Double? = nil) {
        let live = enabled && advancing
        let energy = out.map { Flow.charge($0) } ?? 0
        let fillGain = out == nil || out! >= Flow.charge ? 0 : 0.08 * CM.easeInOutQuad(CM.remap(out!, 0.25, Flow.charge))
        // Feather a brief breathless dip just before release, matching the 130 ms haptic hold.
        let breath = out.map { 1 - 0.42 * CM.easeInOutQuad(CM.remap($0, Flow.release - 0.13, Flow.release - 0.04)) } ?? 1
        let fade = out.map { CM.easeInOutQuad(CM.remap($0, Flow.release, Flow.release + 0.12)) } ?? 1
        let chargeGain = CM.easeOutCubic(energy) * (0.22 + 0.55 * energy) * breath
        let gain = (fillGain + chargeGain) * (1 - fade)
        let rate = if let out, out < Flow.charge { CM.lerp(0.62, 0.82, CM.remap(out, 0.25, Flow.charge)) }
        else { CM.lerp(0.82, 1.68, energy * (0.45 + 0.55 * energy)) + (out.map { 0.28 * Flow.compression($0) - 0.36 * Flow.launch($0) } ?? 0) }
        output.loop("charge", sound: "sfx_charge_loop", on: live && gain > 0, volume: gain, rate: rate)

        let visibleStart = out != nil ? Flow.entry : CMTime.pourStart
        let pour = live && t >= visibleStart && t < CMTime.impact
        let u = CM.easeInQuad(CM.remap(t, CMTime.pourStart, CMTime.impact))
        let sound = space ? "sfx_pour_space_loop" : "sfx_pour_loop"
        if sound != pourSound && pouring {
            output.loop("pour", sound: pourSound, on: false, volume: 0, rate: 1) // the beam changed material mid-pour
            pouring = false
        }
        pourSound = sound
        if pouring && !pour && pourSound == "sfx_pour_space_loop" {
            // the pour stopped (it hit the ground, or a beat pause): let the space ring on from where it was
            output.play("sfx_pour_space_tail", volume: pourVolume, rate: pourRate)
        }
        pourVolume = CM.lerp(0.12, 0.7, u)
        pourRate = min(2, max(0.5, CM.lerp(0.85, 1.35, u) * slow(speed)))
        output.loop("pour", sound: sound, on: pour, volume: pourVolume, rate: pourRate)
        pouring = pour

        // the churn: heavier and higher as the intensity builds, cut dead at the pour's end
        let churning = live && t >= CMTime.impact && t < CMTime.pourEnd
        let i = CMTime.intensity(t)
        if podium {
            output.loop("churn", sound: "sfx_podium_burn_loop", on: churning, volume: CM.lerp(0.36, 0.68, i), rate: CM.lerp(0.86, 1.24, i))
        } else {
            output.loop("churn", sound: "sfx_churn_loop", on: churning, volume: CM.lerp(0.3, 0.75, i), rate: CM.lerp(0.9, 1.45, i) * slow(speed))
        }
    }

    /// Slow motion lowers the loops a little, like a slowed recording, without turning them to mud.
    private func slow(_ speed: Double) -> Double { min(2, max(0.5, CM.lerp(0.8, 1, speed))) }

    /// Paused, scrubbed or replayed: silence at once (no reverb tail).
    func stop() {
        pouring = false
        output.silence()
    }
}

// MARK: - The coin moment's haptics

/**
 * The coin moment's haptic track (`CoinHaptics.kt`). The single hits are transients; on
 * iPhone the pulse trains play as one smooth continuous curve (`CoinCues.rumble`).
 */
final class CoinHaptics {
    private let output: any FeedbackOutput
    var enabled = true { didSet { if !enabled { stop() } } }

    init(output: any FeedbackOutput) { self.output = output }

    private static let chargeHits = CoinCues.charging.filter { !$0.train }
    private static let trackHits = CoinCues.track.filter { !$0.train }

    /// The cloud charge moved forward from `prev` to `now` (seconds since Continue).
    func charge(_ prev: Double, _ now: Double) { play(Self.chargeHits, prev, now) }

    /// The coin moment moved forward from `prev` to `t` during normal playback.
    func onAdvance(_ prev: Double, _ t: Double, look: CoinLook = .flow) {
        // Only the alternative lab scenes have a coin landing after the beam cuts off.
        play(Self.trackHits, prev, look.isBlast ? min(t, CMTime.pourEnd) : t)
    }

    /// Once per frame: the continuous curve. Quiet unless playback is moving forward.
    func update(out: Double?, t: Double?, advancing: Bool) {
        output.rumble(enabled && advancing ? CoinCues.rumble(out: out, t: t) : nil)
    }

    private func play(_ events: [HapticCue], _ prev: Double, _ t: Double) {
        guard enabled, let cue = Cues.strongest(events, from: prev, to: t) else { return }
        output.haptic(cue)
    }

    /// Paused, scrubbed or replayed: let go at once.
    func stop() { output.rumble(nil) }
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

    init(chestOnly: Bool = false) {
        let names = (try? FileManager.default.contentsOfDirectory(atPath: Bundle.main.bundlePath))?
            .filter { $0.hasPrefix("sfx_") && $0.hasSuffix(".wav") } ?? []
        for name in names {
            let isChest = name.hasPrefix("sfx_chest_")
            guard isChest == chestOnly || name == "sfx_seal_lock.wav" else { continue }
            let url = Bundle.main.bundleURL.appending(path: name)
            guard let file = try? AVAudioFile(forReading: url),
                  let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(file.length))
            else { continue }
            do { try file.read(into: buffer) } catch { continue }
            buffers[String(name.dropLast(4))] = buffer
        }
        format = buffers.values.first?.format
        // every sound is mono 44.1 kHz, so one format serves every voice
        for _ in 0..<(chestOnly ? 4 : 14) { voices.append(attach()) }
        if chestOnly {
            engine.prepare()
            return
        }
        for key in ["charge", "pour", "churn"] { loops[key] = (attach(), "") }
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
