import Foundation

/**
 * The tick flow's beats, ported from `android-exploration/.../coin/TickFlowScreen.kt` (`Flow`).
 * The Android exploration is the reference: every value here was tuned there by hand.
 *
 *  1. Sealing: the tick is pressed and the chest's front closes over the screen, seen so close
 *     that it's just wood. The lock pops in from outside the phone, the view pulls back to the
 *     whole chest (as Home draws it), the ring sweeps on and the clock rolls up to 2h : 00m,
 *     sticks there, then ticks to 1h : 59m and starts running down. Then Continue.
 *  2. Reward: Continue brings the clouds in over the seal; they charge, the beam strikes and the rays settle.
 *  3. The cheer, and tap anywhere to talk again.
 *
 * Seal times are real seconds from the tick (`since`). Cloud times are real seconds from
 * Continue (`out`). The coin moment runs on its own timeline (`coinT`, see `CMTime`).
 * Anything tuned goes here, so the flow and the labs play the same thing.
 */
nonisolated enum Flow {
    static let chestY = 0.47 // the chest's centre, down the screen, once it's pulled back
    static let seam = 0.4575 // the middle of the gold band, down the chest
    static let close = 0.05 // the two halves start moving in…

    // the beats (SealFeedback's sounds and haptics follow them)
    static let closeLen = 0.45 // how long the halves take to shut
    static let lockGap = 0.2 // the pause before the lock comes
    static let lockLen = 0.22 // how long the lock takes to land
    static let lockFrom = 1.3 // how big the lock starts, against its size on the chest
    static let hold = 0.3 // the pause on the close-up before pulling back
    static let zoomLen = 1.3 // how long the pull back takes
    static let lockSize = 0.75 // the lock on the chest here, against Home's
    static let closeW = 2.8 // how wide the chest is, against the screen, while it's closing

    static let shut = close + closeLen // …and shut together
    static let lock = shut + lockGap // the lock pops in from us…
    static let locked = lock + lockLen // …and lands on the wood
    static let zoom = locked + hold // the view slowly pulls back
    static let zoomed = zoom + zoomLen
    static let ringIn = zoomed + 0.05 // the ring sweeps on, the clock rolling up with it
    static let ringDone = ringIn + 0.9
    static let twoHourHold = 2.0 // how long "2h : 00m" sticks there, ring full
    static let drainStart = ringDone + twoHourHold // the tick lands; the ring starts going down
    static let words = zoomed - 0.2 // the headline
    static let body = ringDone // the line under the clock
    static let button = drainStart // Continue appears on the first 1h : 59m frame
    static let glintStart = ringDone + 0.25
    static let glintEvery = 3.2 // a light runs over the gold now and then
    static let ringPop = 210.0 / 124.0 // the dial here, against Home's

    static let covered = 2.45 // remove the seal only under solid cloud
    static let charge = covered + 0.12
    static let compress = charge + 4.0
    static let release = compress + 1.25
    static let launched = release + 0.12
    /// The beam spends about a second accelerating above the viewport.
    static let coin = release - 0.96
    /// Only the visible flight is sped up. The flow and the lab share this clock and its
    /// inverse, so scrubbing and audio stay aligned across the speed change.
    static let flight = 0.50
    static let entry = (release - coin) * CMTime.pace

    static func coinTime(_ out: Double) -> Double {
        if out < release { return (out - coin) * CMTime.pace }
        if out < release + flight { return CM.lerp(entry, CMTime.impact, (out - release) / flight) }
        return CMTime.impact + (out - release - flight) * CMTime.pace
    }

    static func elapsed(_ t: Double) -> Double {
        if t < entry { return coin + t / CMTime.pace }
        if t < CMTime.impact { return release + flight * CM.remap(t, entry, CMTime.impact) }
        return release + flight + (t - CMTime.impact) / CMTime.pace
    }

    static func charge(_ out: Double) -> Double { CM.remap(out, charge, compress) }
    static func compression(_ out: Double) -> Double { CM.easeInOutQuad(CM.remap(out, compress, release)) }
    static func launch(_ out: Double) -> Double { CM.easeOutCubic(CM.remap(out, release, launched)) }

    static let waitSeconds = 2.0 * 60 * 60 // the sticker unlocks after two hours

    /// What's left of the two hours, 0–1.
    static func left(_ since: Double) -> Double { (waitSeconds - since) / waitSeconds }

    /// The time as "2h : 00m" (small h/m, spaced colon), in whole minutes, no seconds.
    /// Rounded up while it sticks at 2h : 00m; rounded down once running, so it reads 1h : 59m at the tick.
    static func clockHM(_ remaining: Double, roundUp: Bool = true) -> String {
        let minutes = max(0, remaining) / 60
        let total = Int(roundUp ? minutes.rounded(.up) : minutes.rounded(.down))
        return String(format: "%dh : %02dm", total / 60, total % 60)
    }

    /// The text the clock shows at `since`.
    static func clockText(since: Double) -> String {
        let remaining = waitSeconds - since
        let ringEase = CM.easeInOutCubic(CM.remap(since, ringIn, ringDone))
        let clockSince = since <= drainStart ? since : ringDone + (since - drainStart)
        let clockRemaining = waitSeconds - clockSince
        if since < ringDone { return clockHM(remaining * ringEase) }
        if since < drainStart { return clockHM(clockRemaining) }
        // after the tick, floor the minutes so it drops straight to 1h : 59m: with no seconds
        // shown, rounding up would sit on 2h : 00m for a minute with no visible change
        return clockHM(clockRemaining, roundUp: false)
    }
}
