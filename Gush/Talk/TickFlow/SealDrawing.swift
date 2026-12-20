import SwiftUI

/*
 * The sealing, ported from `android-exploration/.../coin/TickFlowScreen.kt` (`drawSeal`,
 * `drawDial`). This is the one place to rework it: the flow and the seal lab both draw it from here.
 */

nonisolated enum SealColour {
    static let ringTop = ARGB(0xFFD65C12)
    static let ringBottom = ARGB(0xFFFFAD00)
    static let chestGold = ARGB(0xFFFFC900)
    static let chestGoldDeep = ARGB(0xFFDB9E00)
    static let chestWood = ARGB(0xFFB05729)
    static let chestWoodLight = ARGB(0xFFD47036)
    static let chestInk = ARGB(0xFF4D2108)
    static let muted = ARGB(0xFF8C8580)
    static let clock = ARGB(0xFFA85429)
}

/** The sealing, start to finish, `since` seconds after the tick, covering `size`. */
nonisolated func drawSeal(_ g: GraphicsContext, size: CGSize, since: Double) {
    let glintAt = since - Flow.glintStart < 0 ? -1 : (since - Flow.glintStart).truncatingRemainder(dividingBy: Flow.glintEvery) / 0.6
    let w = Double(size.width), h = Double(size.height)
    let unit = 124 * 0.74 * 46 / 62 // the chest's width at pop 1
    // close up: so wide that its boards fill the screen, the seam across the middle
    let bigPop = w * Flow.closeW / unit
    let bigH = bigPop * unit * 43 / 46
    let bigCentre = CGPoint(x: w / 2, y: h / 2 + (0.5 - Flow.seam) * bigH)
    let smallPop = Flow.ringPop // still once it's in place: no breathing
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
    // the clock freezes while "2h : 00m" is shown; after the hold the ring starts going down
    let ringEase = CM.easeInOutCubic(CM.remap(since, Flow.ringIn, Flow.ringDone))
    let clockSince = since <= Flow.drainStart ? since : Flow.ringDone + (since - Flow.drainStart)
    func dial(_ g: GraphicsContext, withLock: Bool) {
        drawDial(g, centre: CGPoint(x: c.x, y: c.y + shake), pop: pop,
                 sweep: ringEase * Flow.left(clockSince),
                 textAlpha: CM.easeOutCubic(CM.remap(since, Flow.ringIn, Flow.ringIn + 0.2)),
                 time: Flow.clockText(since: since),
                 glint: glintAt >= 0 && glintAt <= 1 ? glintAt : -1,
                 lock: withLock ? lock * CM.lerp(Flow.lockSize, 1, zoom) : 0,
                 showRing: since >= Flow.ringIn)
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

/** The chest in its ring, as Home draws it, with the time in the ring's gap. */
nonisolated func drawDial(_ g: GraphicsContext, centre: CGPoint, pop: Double, sweep: Double, textAlpha: Double, time: String,
                          glint: Double = -1, lock: Double = 1, showRing: Bool = true) {
    let ring = 124 * pop
    guard ring > 0 else { return }
    let width = 11 * pop
    let topY = centre.y - ring / 2
    // open at the bottom: start half the 100° gap past 6 o'clock and run clockwise over the top
    let arc = 260.0
    func arcPath(_ degrees: Double) -> Path {
        var p = Path()
        let steps = max(2, Int(degrees / 2))
        for i in 0...steps {
            let a = (140 + degrees * Double(i) / Double(steps)) * .pi / 180
            let q = CGPoint(x: centre.x + cos(a) * ring / 2, y: centre.y + sin(a) * ring / 2)
            if i == 0 { p.move(to: q) } else { p.addLine(to: q) }
        }
        return p
    }
    let ringStyle = StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round)
    if showRing { g.stroke(arcPath(arc), with: .color(SealColour.ringBottom.alpha(0.18).color), style: ringStyle) }
    if sweep > 0 {
        g.stroke(arcPath(arc * sweep), with: Draw.vertical([SealColour.ringTop, SealColour.ringBottom], topY, topY + ring), style: ringStyle)
    }
    // Before impact the two clipped halves have no crest. The lock lands
    // independently, then reaches the Home proportions during the pullback.
    let chest = Draw.translated(g, centre.x, centre.y)
    ChestRenderer.dial.draw(chest, width: ring * 0.74 * 46 / 62, crestScale: lock, glint: glint)

    // the time, in the ring's gap, level with its two ends; letters (the h and m of "2h : 00m")
    // are smaller than the digits, on the same baseline
    if textAlpha > 0 {
        let size = 30 * pop
        let ink = SealColour.clock.alpha(textAlpha).color
        var runs: [(String, Bool)] = []
        for ch in time {
            let small = ch.isLetter
            if let last = runs.last, last.1 == small { runs[runs.count - 1].0.append(ch) } else { runs.append((String(ch), small)) }
        }
        let text = runs.reduce(Text(verbatim: "")) { joined, run in
            let piece = Text(verbatim: run.0).font(.system(size: run.1 ? size * 0.62 : size, weight: .black))
            return Text("\(joined)\(piece)")
        }
        .foregroundStyle(ink)
        let resolved = g.resolve(text)
        let measured = resolved.measure(in: CGSize(width: 10_000, height: 10_000))
        let baseline = resolved.firstBaseline(in: measured)
        let y = centre.y + ring / 2 + size * 0.32
        g.draw(resolved, at: CGPoint(x: centre.x - measured.width / 2, y: y - baseline), anchor: .topLeading)
    }
}

/// Three ink rings swell and ripple with the voice.
struct VoiceDrawing: View {
    let level: Double
    let ambient: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Canvas { g, size in
            let c = CGPoint(x: size.width / 2, y: size.height / 2)
            let minDim = min(size.width, size.height)
            let time = reduceMotion ? 0 : ambient
            let energy = reduceMotion ? 0 : level
            let boil = floor(time * 8)
            for ring in 0..<3 {
                let rf = Double(ring)
                let base = minDim * (0.3 - rf * 0.06) * (1 + 0.18 * energy * (1 - rf * 0.25))
                var path = Path()
                let n = 48
                for i in 0..<n {
                    let a = Double(i) * 2 * .pi / Double(n)
                    let wob = energy * 0.18 * sin(a * 5 + time * 7 + rf) + 0.04 * sin(a * 3 - time * 4 + rf * 2)
                        + 0.012 * sin(boil * 12.9 + Double(i) * 7.3 + rf)
                    let r = base * (1 + wob)
                    let p = CGPoint(x: c.x + cos(a) * r, y: c.y + sin(a) * r)
                    if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
                }
                path.closeSubpath()
                let opacity = (1 - rf * 0.3) * (reduceMotion ? 0.5 + 0.5 * level : 1)
                g.stroke(path, with: .color(ARGB.ink.alpha(opacity).color), style: StrokeStyle(lineWidth: 3.2 - rf * 0.6, lineJoin: .round))
            }
        }
        .frame(maxWidth: 300, maxHeight: 300)
        .accessibilityHidden(true)
    }
}

/** A pretend voice: bursts of words with little pauses, 0–1. */
nonisolated func pretendVoice(_ t: Double) -> Double {
    let phrase = (sin(t * 1.3) + 1) / 2
    let syllables = abs(sin(t * 9.1) * sin(t * 5.3 + 1))
    return min(1, phrase * (0.25 + syllables * 0.85))
}
