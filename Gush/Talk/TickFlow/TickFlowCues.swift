import Foundation

/*
 * The tick flow's sound and haptic cue lists, as plain data, ported from the Android
 * exploration's `SealFeedback.kt`, `CoinSound.kt` and `CoinHaptics.kt`. Every cue sits at a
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
    /// Part of a pulse train. On iPhone a train plays as a smooth continuous curve instead.
    var train = false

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
     *  - The clock winds up to two hours: a ratchet following the ring's easing, rising in pitch.
     *  - It sticks on 2h : 00m, then one sharp tick as the countdown starts.
     */
    static let sounds: [SoundCue] = {
        var list = [
            SoundCue(t: Flow.shut, sound: "sfx_seal_slam", volume: 1),
            SoundCue(t: Flow.locked, sound: "sfx_seal_lock", volume: 0.9),
            // made for a 1.3 s pull back: its pitch lands true and it thums as the chest comes to rest
            SoundCue(t: Flow.zoom, sound: "sfx_seal_settle", volume: 1, rate: 1.3 / Flow.zoomLen),
        ]
        list += windSteps.map { SoundCue(t: $0.t, sound: "sfx_seal_wind", volume: CM.lerp(0.45, 0.8, $0.k), rate: CM.lerp(0.9, 1.35, $0.k)) }
        list.append(SoundCue(t: Flow.drainStart, sound: "sfx_seal_wind", volume: 1, rate: 1.35))
        return list
    }()

    static let haptics: [HapticCue] = {
        var list = [HapticCue(t: Flow.shut, feel: .heavy), HapticCue(t: Flow.locked, feel: .heavy)]
        let rolls = 12
        for i in 1..<rolls {
            list.append(HapticCue(t: Flow.zoom + Flow.zoomLen * CM.inverseEaseInOutCubic(Double(i) / Double(rolls)), feel: .texture))
        }
        list.append(HapticCue(t: Flow.zoomed, feel: .click))
        list += windSteps.map { HapticCue(t: $0.t, feel: .texture) }
        list.append(HapticCue(t: Flow.drainStart, feel: .click))
        return list
    }()

    /// The clock winding: one click for each step of the time rolling up, following its easing.
    private static let windSteps: [(t: Double, k: Double)] = {
        let steps = 22
        return (1..<steps).map { i in
            let k = Double(i) / Double(steps)
            return (Flow.ringIn + (Flow.ringDone - Flow.ringIn) * CM.inverseEaseInOutCubic(k), k)
        }
    }()
}

// MARK: - The coin moment

nonisolated enum CoinCues {
    /// One-shot when the beam enters the top edge (coin time).
    static let launch = SoundCue(t: Flow.entry, sound: "sfx_launch", volume: 0.82)

    static let blast = [
        SoundCue(t: CMTime.impact, sound: "sfx_plaza_impact", volume: 0.92),
        SoundCue(t: CMTime.cheer, sound: "sfx_sparkle", volume: 0.32),
    ]

    /// Alternate podium previews in Coin Lab.
    static let podium: [SoundCue] = [
        SoundCue(t: CMTime.impact, sound: "sfx_plaza_impact", volume: 0.92),
        SoundCue(t: CMTime.pourEnd + 0.02, sound: "sfx_tumble", volume: 0.7),
        SoundCue(t: CMTime.drainEnd, sound: "sfx_clink", volume: 0.38),
        SoundCue(t: CMTime.coinLand, sound: "sfx_clink", volume: 1),
        SoundCue(t: CMTime.coinLand + 0.1, sound: "sfx_sparkle", volume: 0.32),
    ]

    /// Lake mode (coin time), the lab's fallback.
    static let lake: [SoundCue] = {
        var list = [SoundCue(t: CMTime.impact, sound: "sfx_impact", volume: 0.75)]
        // droplet sprays: tiny patters, louder as the intensity builds
        for spray in Choreo.sprays {
            list.append(SoundCue(t: spray.t0, sound: "sfx_patter", volume: CM.lerp(0.18, 0.45, CMTime.intensity(spray.t0))))
        }
        list += [
            SoundCue(t: CMTime.pourEnd, sound: "sfx_gurgle", volume: 0.8),
            SoundCue(t: CMTime.pourEnd + 0.02, sound: "sfx_tumble", volume: 0.7),
            SoundCue(t: CMTime.drainEnd, sound: "sfx_plip", volume: 0.85),
            SoundCue(t: CMTime.drainEnd + 0.05, sound: "sfx_lap", volume: 0.35),
            SoundCue(t: CMTime.coinLand, sound: "sfx_clink", volume: 1),
            SoundCue(t: CMTime.coinLand + 0.1, sound: "sfx_sparkle", volume: 0.32),
            SoundCue(t: CMTime.coinLand + 0.05, sound: "sfx_lap", volume: 0.3),
        ]
        return list
    }()

    /// How hard the pour presses at intensity `i`.
    static func pressure(_ t: Double, _ i: Double, train: Bool = false) -> HapticCue {
        if i < 0.25 { return HapticCue(t: t, feel: .texture, train: train) }
        if i < 0.5 { return HapticCue(t: t, feel: .tick, train: train) }
        if i < 0.7 { return HapticCue(t: t, feel: .click, train: train) }
        if i < 0.85 { return HapticCue(t: t, feel: .heavy, train: train) }
        return HapticCue(t: t, feel: .pulse, ms: Int(CM.lerp(25, 40, CM.remap(i, 0.85, 1))), train: train)
    }

    /// The coin moment's haptics (coin time).
    static let track: [HapticCue] = {
        // impact: a heavy hit; the pour will outgrow it
        var list = [HapticCue(t: CMTime.impact, feel: .heavy)]
        // keeps pouring: pressure building, harder and closer together as the intensity rises
        var t = CMTime.impact + 0.06
        while t < CMTime.pourEnd {
            let e = pressure(t, CMTime.intensity(t), train: true)
            list.append(e)
            // a pulse needs room to stop before the next one, or it smears into one buzz
            t += max(CM.lerp(0.075, 0.045, CMTime.intensity(t)), Double(e.ms) / 1000 + 0.025)
        }
        // each sonic boom kicks one level above the pressure around it
        for b in Choreo.booms where b.t0 > CMTime.impact && b.t0 < CMTime.pourEnd {
            let i = CMTime.intensity(b.t0)
            list.append(i < 0.7 ? HapticCue(t: b.t0, feel: .heavy) : HapticCue(t: b.t0, feel: .pulse, ms: 50))
        }
        // pour cut-off: nothing; the pressure stopping dead is the signal
        // the coin hits the podium: a smaller echo of the impact
        list.append(HapticCue(t: CMTime.drainEnd, feel: .click))
        // the coin lands: firm click, then one small tap as the squash rebounds
        list.append(HapticCue(t: CMTime.coinLand, feel: .heavy))
        list.append(HapticCue(t: CMTime.coinLand + 0.6 * 0.35, feel: .tick))
        return list.sorted { $0.t < $1.t }
    }()

    /// The cloud charge and release (seconds since Continue).
    static let charging: [HapticCue] = {
        var list = [
            HapticCue(t: 0.45, feel: .texture), HapticCue(t: 0.98, feel: .texture),
            HapticCue(t: 1.48, feel: .tick), HapticCue(t: 1.95, feel: .tick),
        ]
        var at = Flow.charge + 0.08
        while at < Flow.compress - 0.055 {
            let u = Flow.charge(at)
            list.append(pressure(at, u * 0.66, train: true))
            at += CM.lerp(0.245, 0.062, u)
        }
        list.append(HapticCue(t: Flow.compress, feel: .heavy))
        var build = Flow.compress + 0.16
        let peak = Flow.release - 0.13
        while build < peak {
            let v = CM.remap(build, Flow.compress + 0.16, peak)
            let e: HapticCue = if v < 0.18 { HapticCue(t: build, feel: .click, train: true) }
            else if v < 0.38 { HapticCue(t: build, feel: .heavy, train: true) }
            else { HapticCue(t: build, feel: .pulse, ms: Int(CM.lerp(20, 48, CM.remap(v, 0.38, 1))), train: true) }
            list.append(e)
            build += max(CM.lerp(0.18, 0.115, v), Double(e.ms) / 1000 + 0.055)
        }
        // A strong release kick, then taps decaying down the shaft, leaving the approach quiet.
        list += [
            HapticCue(t: Flow.release, feel: .pulse, ms: 54),
            HapticCue(t: Flow.release + Flow.flight * 0.17, feel: .click),
            HapticCue(t: Flow.release + Flow.flight * 0.34, feel: .tick),
            HapticCue(t: Flow.release + Flow.flight * 0.51, feel: .tick),
            HapticCue(t: Flow.release + Flow.flight * 0.70, feel: .texture),
        ]
        return list
    }()

    /**
     * On iPhone the pulse trains above play as one smooth continuous curve: what the Android
     * phone's motor, with no amplitude control, could only fake with ever closer clicks.
     * Returns intensity and sharpness, or nil when it's quiet. `out` is seconds since Continue,
     * `t` the coin moment's time (nil before it starts).
     */
    static func rumble(out: Double?, t: Double?) -> (intensity: Float, sharpness: Float)? {
        if let out {
            // the charge: rising suction
            if out >= Flow.charge + 0.08 && out < Flow.compress - 0.055 {
                let k = Flow.charge(out)
                return (Float(CM.lerp(0.18, 0.55, k)), Float(CM.lerp(0.35, 0.55, k)))
            }
            // the squeeze: heavier throbs condensing, then a breathless hold before the release
            if out >= Flow.compress + 0.16 && out < Flow.release - 0.13 {
                let v = CM.remap(out, Flow.compress + 0.16, Flow.release - 0.13)
                return (Float(CM.lerp(0.6, 1, v)), Float(CM.lerp(0.5, 0.7, v)))
            }
        }
        if let t, t >= CMTime.impact + 0.06 && t < CMTime.pourEnd {
            // the pour pressing on the podium, building to the cut-off; it stops dead at POUR_END
            let i = CMTime.intensity(t)
            return (Float(CM.lerp(0.3, 1, i)), Float(CM.lerp(0.4, 0.7, i)))
        }
        return nil
    }
}
