import SwiftUI

/*
 * The sealing, ported from `android-exploration/.../coin/TickFlowScreen.kt` (`drawSeal`,
 * `drawDial`). This is the one place to rework it: the flow draws it from here.
 */

nonisolated enum SealColour {
    /** the chest's width at pop 1 */
    static let chestWidth = 88.0
    static let ringTop = ARGB(0xFFD65C12)
    static let ringBottom = ARGB(0xFFFFAD00)
    static let chestGold = ARGB(0xFFFFC900)
    static let chestWood = ARGB(0xFF0B66C3)
    static let chestWoodLight = ARGB(0xFF3A89D9)
    static let muted = ARGB(0xFF8C8580)
    static let clock = ARGB(0xFF0B66C3)
}

/** The light running over the chest's gold, 0…1; -1 between runs. */
nonisolated func sealGlint(_ since: Double) -> Double {
    guard since >= Flow.glintStart else { return -1 }
    let k = (since - Flow.glintStart).truncatingRemainder(dividingBy: Flow.glintEvery) / 0.6
    return k <= 1 ? k : -1
}

/** The sealing, start to finish, `since` seconds after the tick, covering `size`. */
nonisolated func drawSeal(_ g: GraphicsContext, size: CGSize, since: Double) {
    let w = Double(size.width), h = Double(size.height)
    let unit = SealColour.chestWidth
    // close up: so wide that its boards fill the screen, the seam across the middle
    let bigPop = w * Flow.closeW / unit
    let bigH = bigPop * unit * 43 / 46
    let bigCentre = CGPoint(x: w / 2, y: h / 2 + (0.5 - Flow.seam) * bigH)
    let smallPop = Flow.chestPop // still once it's in place: no breathing
    let smallCentre = CGPoint(x: w / 2, y: h * Flow.chestY)
    // pulling back: even in scale, so it reads as one steady move away
    let zoom = CM.easeInOutCubic(CM.remap(since, Flow.zoom, Flow.zoomed))
    let pop = exp(CM.lerp(log(bigPop), log(smallPop), zoom))
    let zk = (bigPop - pop) / (bigPop - smallPop) // how far the centre has moved, matched to the scale
    let c = CGPoint(x: CM.lerp(bigCentre.x, smallCentre.x, zk), y: CM.lerp(bigCentre.y, smallCentre.y, zk))
    // closing: the halves come in from off the edges, speeding up, and shut
    let close = CM.easeInCubic(CM.remap(since, Flow.close, Flow.shut))
    let apart = (1 - close) * h * 0.75
    let seam = c.y + (Flow.seam - 0.5) * pop * unit * 43 / 46
    // a jolt as they shut, a smaller one as the lock lands
    func jolt(_ at: Double, _ amount: Double) -> Double {
        let k = CM.remap(since, at, at + 0.28)
        return k <= 0 || k >= 1 ? 0 : sin(k * 50) * (1 - k) * amount
    }
    let shake = jolt(Flow.shut, 7) + jolt(Flow.locked, 4)
    // the lock: from us, big and out past the edges of the phone, down onto the wood
    let lk = CM.remap(since, Flow.lock, Flow.locked)
    let lock: Double = if lk <= 0 { 0 }
    else if lk < 1 { CM.lerp(Flow.lockFrom, 1, CM.easeInCubic(lk)) }
    else { 1 + 0.06 * sin(CM.remap(since, Flow.locked, Flow.locked + 0.25) * .pi) * (1 - CM.remap(since, Flow.locked, Flow.locked + 0.25)) }
    func dial(_ g: GraphicsContext, withLock: Bool) {
        drawDial(g, centre: CGPoint(x: c.x, y: c.y + shake), pop: pop,
                 glint: sealGlint(since),
                 lock: withLock ? lock * CM.lerp(Flow.lockSize, 1, zoom) : 0)
    }
    if close < 1 {
        // closing: each half drawn apart, clipped to its side of the seam. Translate first, then
        // clip: the other way round the halves would pass through each other.
        let far = Double(1 << 20)
        var top = g
        top.translateBy(x: 0, y: -apart)
        top.clip(to: Path(CGRect(x: -far, y: -far, width: 2 * far, height: seam + far)))
        dial(top, withLock: false)
        var bottom = g
        bottom.translateBy(x: 0, y: apart)
        bottom.clip(to: Path(CGRect(x: -far, y: seam, width: 2 * far, height: far)))
        dial(bottom, withLock: false)
    } else {
        dial(g, withLock: true)
    }
}

/** The chest, as Home draws it. */
nonisolated func drawDial(_ g: GraphicsContext, centre: CGPoint, pop: Double, glint: Double = -1, lock: Double = 1) {
    guard pop > 0 else { return }
    // Before impact the two clipped halves have no crest. The lock lands
    // independently, then reaches the Home proportions during the pullback.
    let chest = Draw.translated(g, centre.x, centre.y)
    ChestRenderer.dial.draw(chest, width: SealColour.chestWidth * pop, crestScale: lock, glint: glint)
}
