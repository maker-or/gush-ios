import SwiftUI

/*
 * Continue, as a press and hold: a black button like a storm cloud. Lightning crackles through it
 * from under the finger, it swells, shakes and hums harder as it fills, and letting go fires the bolt (`BoltReturn`). A quick tap isn't
 * enough: the power drains away again and the button shakes its head. Holding on past full
 * overcharges it, and the longer that lasts, the harder the bolt hits (`Charge.force`).
 */

/** The power in Continue after some holding. */
nonisolated struct Charge: Equatable, Sendable {
    /// seconds of holding that fill it
    static let fill = 0.8
    /// seconds at full for the hold to settle in
    static let settle = 0.45
    /// seconds of holding on past full until it can't take any more
    static let most = 2.4
    /// let go below this much and nothing fires
    static let least = 0.35

    /// 0 empty … 1 full
    var power = 0.0
    /// 0 … 1 as holding on at full settles in: the bridge between building up and letting go
    var full = 0.0
    /// 0 … 1 as it's overcharged: the longer it's held, the bigger the blast
    var over = 0.0
    /// seconds held: the shake and the sparks run on it
    var clock = 0.0
    /// how many times it has breathed at full, quicker the more it's overcharged
    var breaths = 0.0

    /// How hard it hits: 1 is just full, a half-filled one is smaller, an overcharged one nearly double.
    var force: Double { CM.lerp(0.65, 1, power) + 0.9 * over }

    mutating func hold(_ dt: Double) {
        clock += dt
        power = min(1, power + dt / Self.fill)
        guard power >= 1 else { return }
        full = min(1, full + dt / Self.settle)
        over = min(1, over + dt / Self.most)
        breaths += dt * PowerSound.throb * PowerSound.bend(over)
    }

    /// Let go too soon, it winds back down the way it came.
    mutating func drain(_ dt: Double) {
        power = max(0, power - dt / 0.22)
        full = max(0, full - dt / 0.1)
        over = max(0, over - dt / 0.1)
    }

    static func after(_ seconds: Double) -> Charge {
        var charge = Charge()
        for _ in 0..<max(0, Int((seconds * 120).rounded())) { charge.hold(1.0 / 120) }
        return charge
    }
}

/** One hold on Continue: how much power it has built, and its hum. */
@Observable
final class PowerHold {
    private(set) var charge = Charge()
    /// how far across the screen the finger is
    private(set) var x = 0.0
    private(set) var holding = false
    /// it has fired, and stays as it was for the bolt to take over
    private(set) var fired = false
    /// seconds since it was let go too soon
    private(set) var refused: Double?

    @ObservationIgnored private let output: any FeedbackOutput

    init(output: any FeedbackOutput) { self.output = output }

    /// `after`: already held this long, for the lab.
    func begin(x: Double, after: Double = 0) {
        guard !fired, !holding else { return }
        self.x = x
        holding = true
        refused = nil
        if after > 0 { charge = .after(after) }
        output.haptic(HapticCue(t: 0, feel: .tick))
    }

    func move(x: Double) { if holding { self.x = x } }

    /// Let go. True if there was power enough to fire.
    func release() -> Bool {
        guard holding else { return false }
        holding = false
        guard charge.power >= Charge.least else {
            refused = 0
            output.haptic(HapticCue(t: 0, feel: .tick))
            return false
        }
        fired = true
        return true
    }

    /// The touch was taken away, by a call or a system gesture: drain, and say nothing.
    func cancel() { holding = false }

    /// The lab: empty and ready to go again.
    func reset() {
        holding = false
        (charge, fired, refused) = (Charge(), false, nil)
        PowerSound.stop(output)
    }

    /// Advance by `dt` seconds, once per frame.
    func tick(_ dt: Double) {
        guard !fired else { return } // the bolt carries the sound on from here
        if holding {
            let before = charge
            charge.hold(dt)
            PowerSound.play(output, charge)
            if before.power < 1, charge.power >= 1 { output.haptic(HapticCue(t: 0, feel: .click)) }
            // and a thump when it can't take any more
            if before.over < 1, charge.over >= 1 { output.haptic(HapticCue(t: 0, feel: .heavy)) }
        } else {
            if charge.power > 0 {
                charge.drain(dt)
                if charge.power > 0 { PowerSound.play(output, charge) } else { PowerSound.stop(output) }
            }
            if let since = refused { refused = since < 0.5 ? since + dt : nil }
        }
    }
}

/**
 * The sound and rumble of the power, as one line through three states. Building, a tone winds up an
 * octave. Held at full, it opens into a throbbing chord on the note it reached. Let go, both slide on
 * up with the bolt and melt into its hit. `Scripts/PowerSounds/make.py` makes the two loops.
 */
enum PowerSound {
    /// The held chord's throb, a second, which the button breathes with.
    nonisolated static let throb = 4.0

    /// Overcharging winds the pitch, and the throb with it, up a fifth.
    nonisolated static func bend(_ over: Double) -> Double { pow(1.5, over) }

    /// `leaving`: 0 … 1 as the bolt takes it away.
    static func play(_ output: any FeedbackOutput, _ charge: Charge, leaving: Double = 0) {
        // an even cross-fade, so it never sags at the top: the chord is already coming in underneath
        // as the tone gets there, and never quite replaces it
        let chord = 0.45 * CM.easeInOutQuad(CM.remap(charge.power, 0.7, 1)) + 0.55 * CM.easeInOutQuad(charge.full)
        let away = 1 - CM.easeInOutQuad(CM.remap(leaving, 0.3, 1))
        let slide = pow(2, CM.easeInQuad(leaving)) * bend(charge.over)
        let level = CM.lerp(0.1, 0.62, CM.easeInQuad(charge.power)) * min(1, charge.power / 0.06) * away
        output.loop("power", sound: "sfx_power_build", on: true, volume: level * cos(chord * .pi / 2 * 0.78),
                    rate: min(2, 0.5 * pow(2, charge.power) * slide))
        output.loop("hold", sound: "sfx_power_hold", on: true, volume: CM.lerp(0.62, 0.9, charge.over) * sin(chord * .pi / 2) * away,
                    rate: min(2, slide))
        let beat = 1 - charge.full * 0.35 * (0.5 - 0.5 * sin(charge.breaths * 2 * .pi))
        let strain = CM.lerp(0.12, 0.7, charge.power) + 0.3 * charge.over
        output.rumble((intensity: Float(strain * beat * away), sharpness: Float(CM.lerp(0.2, 0.55, charge.power) + 0.25 * charge.over)))
    }

    static func stop(_ output: any FeedbackOutput) {
        output.loop("power", sound: "sfx_power_build", on: false, volume: 0, rate: 1)
        output.loop("hold", sound: "sfx_power_hold", on: false, volume: 0, rate: 1)
        output.rumble(nil)
    }
}

/** How Continue looks at one moment. The seal draws it while it's held, and the bolt as it fires, so they match. */
struct PowerPill {
    static let yellow = Color(red: 1, green: 0.85, blue: 0.25)

    /// the button at rest, in the canvas's own space
    let rect: CGRect
    /// where the finger is, in the same space
    let x: Double
    var charge = Charge()
    /// seconds since it was let go too soon
    var refused: Double?
    /// 0 … 1 as it empties into the bolt
    var spent = 0.0
    /// 0 … 1 as it fades instead, for Reduce Motion
    var fade = 0.0
    /// Reduce Motion: it fills, but nothing shakes or sparks
    var still = false

    private var power: Double { charge.power }
    private var full: Double { charge.full }

    func draw(_ g: GraphicsContext) {
        guard spent < 1, fade < 1 else { return }
        let over = still ? 0 : charge.over
        let step = floor(charge.clock / 0.06)
        // pressed flat at first, then it swells as if it can't hold what's in it, and bursts
        let press = min(1, power / 0.08) * (1 - CM.remap(power, 0.08, 0.3))
        let swell = CM.easeInQuad(power)
        // held at full it breathes, straining, in time with the sound
        let breath = still ? 0 : full * sin(charge.breaths * 2 * .pi)
        let throb = (0.07 + 0.05 * over) * breath
        let w = rect.width * (1 + 0.015 * press + 0.035 * swell + 0.025 * over)
        let h = rect.height * (1 - 0.1 * press + 0.24 * swell + 0.22 * over + throb + 0.3 * sin(spent * .pi))
        let shake = still ? 0 : sin(charge.clock * 95) * (4 + 4 * over) * power * power * (1 - spent)
        let no = still ? 0 : refused.map { sin($0 * 38) * 7 * max(0, 1 - $0 / 0.4) } ?? 0
        let whole = CGRect(x: rect.midX - w / 2 + shake + no, y: rect.midY - h / 2, width: w, height: h)
        // fired, all of it rushes in to where the finger was, and up the bolt
        let left = CM.lerp(whole.minX, x - 9, spent), right = CM.lerp(whole.maxX, x + 9, spent)
        let body = CGRect(x: left, y: whole.minY, width: max(0, right - left), height: h)
        let pill = Path(roundedRect: body, cornerRadius: min(h, body.width) / 2)
        let finger = CGPoint(x: min(whole.maxX - h / 2, max(whole.minX + h / 2, x)), y: whole.midY)

        let glow = (0.35 + 0.3 * over) * max(0, breath)
        var g = g
        // Reduce Motion: it only fades
        if still { g.opacity = 1 - fade }
        // lightning leaping off its edge, further out the fuller it is
        if power > 0.3, spent == 0, !still {
            let k = CM.remap(power, 0.3, 1)
            for i in 0..<(6 + Int(6 * over)) where CM.hash(Double(i), step) < 0.25 + 0.6 * k {
                let above = i.isMultiple(of: 2)
                let at = body.minX + h / 2 + (w - h) * CM.hash(Double(i) + 20, step)
                let edge = above ? body.minY + 3 : body.maxY - 3
                let out = (above ? -1.0 : 1) * (8 + 20 * k + 16 * over) * (0.6 + 0.4 * CM.hash(Double(i) + 30, step))
                let lean = (CM.hash(Double(i) + 40, step) - 0.5) * 30
                Self.spike(g, from: CGPoint(x: at, y: edge), to: CGPoint(x: at + lean, y: edge + out),
                      width: 5 + 5 * k + 5 * over, bend: 7, seed: Double(i) + 50, step: step)
            }
        }
        g.fill(pill, with: .color(ARGB.ink.color))
        label(g, in: body, colour: .white)

        guard power > 0 else { return }
        if spent > 0 {
            g.fill(pill, with: .color(Self.yellow))
            g.fill(pill, with: .color(.white.opacity(glow * (1 - spent))))
            return
        }
        if full > 0, !still { arcs(g, round: body, step: step) }
        var inside = g
        inside.clip(to: pill)
        // it crackles out from under the finger, reaching for the ends
        if !still {
            for i in 0..<6 {
                let side: Double = i.isMultiple(of: 2) ? -1 : 1
                let end = side < 0 ? body.minX : body.maxX
                let reach = min(1, power * 1.6 + 0.12) * (0.6 + 0.4 * CM.hash(Double(i) + 60, step))
                let to = CGPoint(x: CM.lerp(finger.x, end, reach), y: body.minY + h * CM.hash(Double(i) + 70, step))
                Self.spike(inside, from: finger, to: to, width: 5 + 7 * power, bend: h * 0.3, seed: Double(i) + 80, step: step)
            }
        }
        // and a jagged heart of it grows until the whole button is lit
        let heart = heart(at: finger, body: body, step: still ? 0 : step)
        inside.fill(heart, with: .color(Self.yellow))
        if full > 0, !still {
            // it glows white-hot with each breath, and black cracks run in from its ends: about to give
            inside.fill(heart, with: .color(.white.opacity(glow)))
            for i in 0..<(6 + Int(6 * over)) {
                let left = i.isMultiple(of: 2)
                let y = body.minY + h * (0.12 + 0.76 * CM.hash(Double(i) + 110, step))
                let reach = full * w * (0.1 + 0.16 * CM.hash(Double(i) + 120, step) + 0.07 * over)
                let from = CGPoint(x: left ? body.minX - 2 : body.maxX + 2, y: y)
                let to = CGPoint(x: from.x + (left ? reach : -reach), y: CM.lerp(y, body.midY, 0.5))
                Self.spike(inside, from: from, to: to, width: 8, bend: 16, seed: Double(i) + 130, step: step, colour: ARGB.ink.color)
            }
        }
        inside.clip(to: heart)
        label(inside, in: body, colour: ARGB.ink.color)
    }

    /// Lightning running along its edges, the same that crackles round the bar when the bolt gets there.
    private func arcs(_ g: GraphicsContext, round body: CGRect, step: Double) {
        let over = charge.over
        for i in 0..<(4 + Int(4 * over)) {
            let side: Double = i.isMultiple(of: 2) ? -1 : 1
            let edge = side < 0 ? body.minY : body.maxY
            let width = 70 + 50 * CM.hash(Double(i) + 140, step)
            let start = body.minX + body.height / 2 + (body.width - body.height - width) * CM.hash(Double(i) + 150, step)
            let points = (0...5).map { n -> CGPoint in
                let k = Double(n) / 5
                let out = sin(k * .pi) * (18 + 14 * over) + (n == 0 || n == 5 ? 0 : (CM.hash(Double(n) + Double(i) * 11, step) - 0.5) * 11)
                return CGPoint(x: start + width * k, y: edge + side * out * full)
            }
            g.fill(BoltReturnView.ribbon(points, widths: points.map { _ in (4 + 2 * over) * full }), with: .color(Self.yellow))
        }
    }

    /// A spiky burst round the finger. Full, it covers the button from end to end.
    private func heart(at c: CGPoint, body: CGRect, step: Double) -> Path {
        if power >= 1 { return Path(body.insetBy(dx: -20, dy: -20)) }
        let grow = CM.easeInQuad(power)
        let across = 20 + max(c.x - body.minX, body.maxX - c.x) * 1.5 * grow
        let down = 14 + body.height * (0.4 * power + 1.2 * grow)
        var p = Path()
        for i in 0..<22 {
            let a = Double(i) / 22 * 2 * .pi
            let r = (i.isMultiple(of: 2) ? 1 : 0.62) * (0.82 + 0.18 * CM.hash(Double(i) + 100, step))
            let q = CGPoint(x: c.x + cos(a) * across * r, y: c.y + sin(a) * down * r)
            if i == 0 { p.move(to: q) } else { p.addLine(to: q) }
        }
        p.closeSubpath()
        return p
    }

    /// One small bolt, thick where it starts and sharp where it ends.
    static func spike(_ g: GraphicsContext, from: CGPoint, to: CGPoint, width: Double, bend: Double, seed: Double, step: Double,
                       colour: Color = PowerPill.yellow) {
        let points = (0...4).map { i -> CGPoint in
            let k = Double(i) / 4
            let off = i == 0 || i == 4 ? 0 : (CM.hash(seed + Double(i) * 13, step) - 0.5) * bend
            let dx = to.x - from.x, dy = to.y - from.y, d = max(0.001, hypot(dx, dy))
            return CGPoint(x: from.x + dx * k - dy / d * off, y: from.y + dy * k + dx / d * off)
        }
        g.fill(BoltReturnView.ribbon(points, widths: [1, 0.85, 0.65, 0.4, 0].map { $0 * width }), with: .color(colour))
    }

    private func label(_ g: GraphicsContext, in body: CGRect, colour: Color) {
        guard spent == 0 else { return }
        // the words go as the lightning breaks through them; full, it says what to do
        let shown = power >= 1 ? 1 : 1 - CM.remap(power, 0, 0.14)
        guard shown > 0 else { return }
        var g = g
        g.opacity *= shown
        let words = Text(power >= 1 ? "Let go!" : "Hold to continue")
            .font(.system(size: power >= 1 ? 22 + 8 * charge.over : 18, weight: power >= 1 ? .heavy : .bold)).foregroundStyle(colour)
        g.draw(words, at: CGPoint(x: body.midX, y: body.midY))
    }

    static func star(_ g: GraphicsContext, at c: CGPoint, radius r: Double) {
        guard r > 0.2 else { return }
        var p = Path()
        for i in 0..<8 {
            let a = Double(i) * .pi / 4
            let d = i.isMultiple(of: 2) ? r : r * 0.36
            let q = CGPoint(x: c.x + cos(a) * d, y: c.y + sin(a) * d)
            if i == 0 { p.move(to: q) } else { p.addLine(to: q) }
        }
        p.closeSubpath()
        g.fill(p, with: .color(yellow))
    }
}
