import Foundation

/**
 * The tick flow's beats, ported from `android-exploration/.../coin/TickFlowScreen.kt` (`Flow`).
 * The Android exploration is the reference: every value here was tuned there by hand.
 *
 *  1. Sealing: the tick is pressed and the chest's front closes over the screen, seen so close
 *     that it's just wood. The lock pops in from outside the phone, the view pulls back to the
 *     whole chest (as Home draws it) and the clock rolls up to 2h 00m,
 *     sticks there, then ticks to 1h 59m and starts running down. Then Continue.
 *  2. Continue: the button shoots a bolt that fills the day bar on Home (`BoltReturn`).
 *
 * Times are real seconds from the tick (`since`). Anything tuned goes here.
 */
nonisolated enum Flow {
    static let chestY = 0.41 // the chest's centre, down the screen, once it's pulled back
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
    static let clockIn = zoomed + 0.05 // the clock rolls up
    static let clockFull = clockIn + 0.9
    static let twoHourHold = 2.0 // how long "2h 00m" sticks there, before it runs
    static let drainStart = clockFull + twoHourHold // the tick lands; the clock starts running down
    static let words = zoomed - 0.2 // the headline
    static let button = drainStart // Continue appears on the first 1h 59m frame
    static let glintStart = clockFull + 0.25
    static let glintEvery = 3.2 // a light runs over the gold now and then
    static let chestPop = 2.25 // the chest's size once it's pulled back

    static let waitSeconds = 2.0 * 60 * 60 // the sticker unlocks after two hours

    /// The time as "2h 00m", in whole minutes, no seconds.
    /// Rounded up while it sticks at 2h 00m; rounded down once running, so it reads 1h 59m at the tick.
    static func clockHM(_ remaining: Double, roundUp: Bool = true) -> String {
        let minutes = max(0, remaining) / 60
        let total = Int(roundUp ? minutes.rounded(.up) : minutes.rounded(.down))
        return String(format: "%dh %02dm", total / 60, total % 60)
    }

    /// The text the clock shows at `since`.
    static func clockText(since: Double) -> String {
        let remaining = waitSeconds - since
        let clockEase = CM.easeInOutCubic(CM.remap(since, clockIn, clockFull))
        let clockSince = since <= drainStart ? since : clockFull + (since - drainStart)
        let clockRemaining = waitSeconds - clockSince
        if since < clockFull { return clockHM(remaining * clockEase) }
        if since < drainStart { return clockHM(clockRemaining) }
        // after the tick, floor the minutes so it drops straight to 1h 59m: with no seconds
        // shown, rounding up would sit on 2h 00m for a minute with no visible change
        return clockHM(clockRemaining, roundUp: false)
    }
}
