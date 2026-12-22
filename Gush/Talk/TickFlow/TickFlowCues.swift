import Foundation

/*
 * The tick flow's sound and haptic cue lists, as plain data, ported from the Android
 * exploration's `SealFeedback.kt`. Every cue sits at a
 * moment and fires as playback crosses it going forward (`prev < t <= now`), so the tracks
 * follow the beats, stop when paused, and stay silent when scrubbed. Playback lives in
 * `TickFlowFeedback.swift`.
 */

/** Android's predefined clicks, weakest to strongest. In one frame only the strongest plays. */
nonisolated enum Feel: Int, Comparable, Sendable {
    case texture, tick, click, heavy
    /// a raw buzz for `ms`: stronger than any click
    case pulse

    static func < (a: Feel, b: Feel) -> Bool { a.rawValue < b.rawValue }

    /// The Core Haptics transient each one maps to (tune by feel on a real iPhone).
    var intensity: Float {
        switch self {
        case .texture: 0.3
        case .tick: 0.5
        case .click: 0.75
        case .heavy, .pulse: 1
        }
    }

    var sharpness: Float {
        switch self {
        case .texture: 0.4
        case .tick: 0.6
        case .click: 0.7
        case .heavy: 0.85
        case .pulse: 0.5
        }
    }
}

nonisolated struct HapticCue: Equatable, Sendable {
    let t: Double
    let feel: Feel
    var ms = 0

    var power: Int { feel.rawValue * 1000 + ms }
}

nonisolated struct SoundCue: Equatable, Sendable {
    let t: Double
    let sound: String
    let volume: Double
    var rate = 1.0
}

nonisolated enum Cues {
    /// The cues that playback crossed moving forward from `prev` to `now`. Nothing if it didn't move forward.
    static func crossed<C>(_ cues: [C], at time: (C) -> Double, from prev: Double, to now: Double) -> [C] {
        guard now > prev else { return [] }
        return cues.filter { time($0) > prev && time($0) <= now }
    }

    /// In any one frame only the strongest crossed haptic plays.
    static func strongest(_ cues: [HapticCue], from prev: Double, to now: Double) -> HapticCue? {
        crossed(cues, at: \.t, from: prev, to: now).max { $0.power < $1.power }
    }
}

// MARK: - The seal (times are seconds since the tick)

nonisolated enum SealCues {
    /**
     *  - The halves rush in silently, nothing to feel.
     *  - They shut like two metal plates slapped together: one sharp heavy click.
     *  - The lock lands: a metal clack and the latch catching; the same heavy click.
     *  - The view pulls back: a warm chord slides into tune and lands as the chest stops. Faint
     *    ticks roll under the thumb with the move, closest while it's fastest, then one soft click.
     *  - Then quiet: the time is only a line of text now, so it winds up and ticks without a sound.
     */
    static let sounds = [
        SoundCue(t: Flow.shut, sound: "sfx_seal_slam", volume: 1),
        SoundCue(t: Flow.locked, sound: "sfx_seal_lock", volume: 0.9),
        // made for a 1.3 s pull back: its pitch lands true and it thums as the chest comes to rest
        SoundCue(t: Flow.zoom, sound: "sfx_seal_settle", volume: 1, rate: 1.3 / Flow.zoomLen),
    ]

    static let haptics: [HapticCue] = {
        var list = [HapticCue(t: Flow.shut, feel: .heavy), HapticCue(t: Flow.locked, feel: .heavy)]
        let rolls = 12
        for i in 1..<rolls {
            list.append(HapticCue(t: Flow.zoom + Flow.zoomLen * CM.inverseEaseInOutCubic(Double(i) / Double(rolls)), feel: .texture))
        }
        list.append(HapticCue(t: Flow.zoomed, feel: .click))
        return list
    }()
}
