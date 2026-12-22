import Foundation

/**
 * How loud you're speaking right now, 0–1, for the voice drawing (`VoiceLevel.kt`). It reads
 * the level from the recording already running (`RecordingCapture.voiceLevel()`); nothing else
 * listens and nothing is kept.
 */
@Observable
final class VoiceListener {
    private(set) var level = 0.0
    /// seconds the drawing has been running
    private(set) var ambient = 0.0
    /// the loudest the voice got before each wave left the core, by the wave's number
    private(set) var waves: [Int: Double] = [:]
    private var loudest = 0.0

    /// One frame: ease towards what was heard, quick to rise and slower to fall, so it feels like it's listening.
    func step(dt: Double, heard: Double) {
        ambient += min(0.05, max(0, dt))
        level += (heard - level) * (heard > level ? 0.6 : 0.15)
        loudest = max(loudest, level)
        let wave = Int(ambient / VoiceGlow.every)
        if waves[wave] == nil {
            waves[wave] = loudest
            loudest = level
            waves = waves.filter { $0.key > wave - 6 }
        }
    }

    /// Speech sits around -45 to -15 dBFS: map that to 0–1.
    nonisolated static func level(dBFS db: Double) -> Double {
        min(1, max(0, (db + 50) / 35))
    }
}
