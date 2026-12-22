import SwiftUI

/*
 * The way home after a talk. Letting go of Continue (`PowerHold`) sends a bolt of lightning up from
 * under the screen, right below the finger, into the next piece of the day bar, while the seal's
 * page clears to Home and its chest flies to its place at the top. It's drawn over the real Home,
 * which is already usable underneath.
 */

/** The bolt's beats, in seconds from letting go of Continue. Anything tuned goes here. */
nonisolated enum BoltBeats {
    static let fire = 0.05
    static let hit = 0.18 // the bolt reaches the bar, which jumps and fills (`DayBar`)
    static let letGo = 0.48 // its foot leaves the bottom…
    static let gone = 0.62 // …and it's all in the bar
    static let calm = 0.98 // the bar stops crackling
    static let total = 1.02

    static let pageClear = 0.18 // Home is in full view as the bolt gets there
    static let chestLeaves = 0.1
    static let chestHome = 0.56

    /// how often the lightning jumps to a new shape
    static let flicker = 0.075

    /// The bolt's corners from under the screen (0) up to the bar (1), and how far each swings to the side.
    static let corners: [(up: Double, side: Double)] = [
        (0, 0), (0.15, 12), (0.41, -72), (0.57, -62), (0.76, 36), (0.92, -26), (1, 0),
    ]
}

/** One return to Home: where the seal was when Continue was let go, and the clock that plays it. */
@Observable
final class BoltReturn {
    /// seconds since the tick when Continue was let go: the seal's picture carries on from there
    let sealed: Double
    /// Continue, where it was on screen
    let button: CGRect
    /// how far across the screen it was pressed: the bolt comes up from below there
    var tapX: Double
    /// what Continue held when it was let go: the more, the bigger the bolt and its hit
    var charge: Charge
    /// the lab: seconds since Continue was let go too soon
    var refused: Double?
    private(set) var t = 0.0
    /// the bolt is in the bar
    private(set) var landed = false
    private(set) var chestHome = false
    private(set) var finished = false

    @ObservationIgnored private let output: any FeedbackOutput
    @ObservationIgnored private var reduced = false
    @ObservationIgnored private lazy var ticker = FrameTicker { [weak self] dt in self?.tick(dt) }

    init(sealed: Double, tap: ContinueTap, output: any FeedbackOutput) {
        self.sealed = sealed
        button = tap.button
        tapX = tap.x
        charge = tap.charge
        self.output = output
    }

    /// Reduce Motion: the page only fades, and the bar is simply full.
    var isReduced: Bool { reduced }

    func start(reduced: Bool) {
        self.reduced = reduced
        ticker.start()
    }

    /// Home shaking after an overcharged hit.
    var quake: CGSize {
        let since = t - BoltBeats.hit
        guard !reduced, since >= 0, since < 0.5, charge.over > 0.05 else { return .zero }
        let much = 11 * charge.over * exp(-since * 7) * (1 - since / 0.5)
        return CGSize(width: sin(since * 71) * much * 0.6, height: cos(since * 58) * much)
    }

    func stop() {
        ticker.stop()
        PowerSound.stop(output)
    }

    func tick(_ dt: Double) {
        guard !finished else { return }
        let before = t
        t += dt
        let hit = reduced ? 0.3 : BoltBeats.hit
        // the held sound rides up with the bolt and is gone just after it lands
        let sung = hit + 0.1
        if t >= 0, before < sung {
            if t < sung {
                PowerSound.play(output, charge, leaving: t / sung)
            } else {
                PowerSound.stop(output)
            }
        }
        if !reduced, before < BoltBeats.fire, t >= BoltBeats.fire {
            output.play("sfx_launch", volume: min(1, 0.7 * charge.force), rate: 1.15 - 0.3 * charge.over)
            output.haptic(HapticCue(t: BoltBeats.fire, feel: .click))
        }
        if !chestHome, t >= (reduced ? 0 : BoltBeats.chestHome) { chestHome = true }
        if !landed, t >= hit {
            landed = true
            // overcharged, it lands lower and louder, with a boom under it that you feel
            let boom = charge.over > 0.15
            if !reduced {
                output.play("sfx_plaza_impact", volume: min(0.68, 0.5 * charge.force), rate: 1.25 - 0.45 * charge.over)
                if boom { output.play("sfx_impact", volume: 0.6 * charge.over, rate: 0.6) }
            }
            output.play("sfx_sparkle", volume: 0.3, rate: 1)
            output.haptic(HapticCue(t: hit, feel: .heavy))
            if boom, !reduced { output.haptic(HapticCue(t: hit, feel: .pulse, ms: Int(100 + 350 * charge.over))) }
        }
        if t >= BoltBeats.total {
            finished = true
            ticker.stop()
        }
    }

    /// The lab's slider: jump to a moment, silently.
    func seek(_ to: Double) {
        t = to
        chestHome = to >= BoltBeats.chestHome
        landed = to >= BoltBeats.hit
        finished = to >= BoltBeats.total
    }
}

/** Draws a `BoltReturn` over Home. `chest`, `piece` and `bar` are Home's own, in global coordinates. */
struct BoltReturnView: View {
    let model: BoltReturn
    let chest: CGPoint
    /// the piece of the day bar it strikes
    let piece: CGRect
    let bar: CGRect


    var body: some View {
        GeometryReader { geo in
            // the lab shows Home smaller than life, so global isn't always this view's own space
            let frame = geo.frame(in: .global)
            let scale = max(0.01, frame.width / max(1, geo.size.width))
            let own = CGAffineTransform(translationX: -frame.minX, y: -frame.minY)
                .concatenating(CGAffineTransform(scaleX: 1 / scale, y: 1 / scale))
            // what it strikes shakes with Home; the bolt itself doesn't
            let quake = model.quake
            Self(model: model, chest: chest.applying(own),
                 piece: piece.applying(own).offsetBy(dx: quake.width, dy: quake.height),
                 bar: bar.applying(own).offsetBy(dx: quake.width, dy: quake.height)).drawing
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var drawing: some View {
        let t = model.t
        return ZStack {
            HomeScreen.page.opacity(1 - CM.easeInOutQuad(CM.remap(t, 0, model.isReduced ? 0.3 : BoltBeats.pageClear)))
            SealWords(since: model.sealed + t, continueEnabled: false, showsContinue: false)
                .opacity(1 - CM.easeOutCubic(CM.remap(t, 0, 0.12)))
            Canvas { g, size in
                // an overcharged hit lights up the page for an instant
                let flash = model.isReduced || t < BoltBeats.hit ? 0 : model.charge.over * 0.45 * (1 - CM.remap(t, BoltBeats.hit, BoltBeats.hit + 0.18))
                if flash > 0 { g.fill(Path(CGRect(origin: .zero, size: size)), with: .color(PowerPill.yellow.opacity(flash))) }
                if !model.chestHome { drawChest(g, size: size, t: t) }
                if model.isReduced {
                    pill(fade: CM.remap(t, 0, 0.2), t: t).draw(g)
                } else {
                    if t >= BoltBeats.hit { drawCharge(g, t: t) }
                    drawButton(g, size: size, t: t)
                    if t >= BoltBeats.fire { drawBolt(g, size: size, t: t) }
                }
            }
        }
    }

    /** The seal's chest, from the middle of the page to its place on Home. */
    private func drawChest(_ g: GraphicsContext, size: CGSize, t: Double) {
        let k = CM.remap(t, BoltBeats.chestLeaves, BoltBeats.chestHome)
        let start = CGPoint(x: size.width / 2, y: size.height * Flow.chestY)
        let end = ChestRenderer.homeWidth / SealColour.chestWidth
        let centre = CGPoint(x: CM.lerp(start.x, chest.x, CM.easeInOutQuad(k)),
                             y: CM.lerp(start.y, chest.y, CM.easeInOutCubic(k)))
        let pop = exp(CM.lerp(log(Flow.chestPop), log(end), CM.easeInOutCubic(k)))
        drawDial(g, centre: centre, pop: pop, glint: sealGlint(model.sealed + t))
    }

    private func pill(spent: Double = 0, fade: Double = 0, t: Double) -> PowerPill {
        PowerPill(rect: model.button, x: model.tapX, charge: model.charge,
                  refused: model.refused, spent: spent, fade: fade, still: model.isReduced)
    }

    /** Continue as it was let go, spent once it has fired. */
    private func drawButton(_ g: GraphicsContext, size: CGSize, t: Double) {
        let spent = CM.easeInOutQuad(CM.remap(t, BoltBeats.fire, BoltBeats.fire + 0.15))
        guard spent < 1 else { return }
        // the page stays clear under it: Home's tabs and mic come up only once it has fired
        var cover = g
        cover.opacity = 1 - spent
        let top = model.button.minY - 44
        cover.fill(Path(CGRect(x: 0, y: top, width: size.width, height: size.height - top)),
                   with: .linearGradient(Gradient(stops: [.init(color: HomeScreen.page.opacity(0), location: 0),
                                                          .init(color: HomeScreen.page, location: 0.25)]),
                                         startPoint: CGPoint(x: 0, y: top), endPoint: CGPoint(x: 0, y: size.height)))
        pill(spent: spent, t: t).draw(g)
    }

    private func drawBolt(_ g: GraphicsContext, size: CGSize, t: Double) {
        // the tip runs up to the bar, it stands and flickers, then its foot follows into the bar
        let tip = CM.remap(t, BoltBeats.fire, BoltBeats.hit)
        let foot = CM.easeInQuad(CM.remap(t, BoltBeats.letGo, BoltBeats.gone))
        guard tip > foot else { return }
        let step = floor((t - BoltBeats.fire) / BoltBeats.flicker)
        let from = CGPoint(x: model.tapX, y: size.height + 24)
        let to = CGPoint(x: piece.midX, y: piece.midY)
        let all = BoltBeats.corners.enumerated().map { i, corner in
            let ends = i == 0 || i == BoltBeats.corners.count - 1
            let jumpX = ends ? 0 : (CM.hash(Double(i), step) - 0.5) * 34
            let jumpY = ends ? 0 : (CM.hash(Double(i) + 7, step) - 0.5) * 26
            let x = CM.lerp(from.x, to.x, corner.up) + corner.side + jumpX
            return (up: corner.up, at: CGPoint(x: ends ? x : min(size.width - 16, max(16, x)), y: CM.lerp(from.y, to.y, corner.up) + jumpY))
        }
        func point(_ u: Double) -> CGPoint {
            for (a, b) in zip(all, all.dropFirst()) where u <= b.up {
                let k = CM.remap(u, a.up, b.up)
                return CGPoint(x: CM.lerp(a.at.x, b.at.x, k), y: CM.lerp(a.at.y, b.at.y, k))
            }
            return to
        }
        // both ends are drawn out to a sharp point: the tip stabs into the piece, and once the foot
        // leaves the bottom of the screen it's a point too
        let spike = min(0.085, (tip - foot) / 2)
        let ups = ([foot, foot + spike, tip - spike, tip] + all.map(\.up).filter { $0 > foot && $0 < tip }).sorted()
        // thick at the bottom, thinner by the bar, with sharp corners; it thins as it leaves
        let fade = (1 - 0.5 * foot) * model.charge.force
        let widths = ups.map { up in
            let tail = foot > 0 ? min(1, (up - foot) / spike) : 1
            return CM.lerp(20, 13, up) * fade * min(1, (tip - up) / spike) * tail
        }
        g.fill(Self.ribbon(ups.map(point), widths: widths), with: .color(PowerPill.yellow))
        // overcharged, it forks at its corners: more of them, reaching further
        for (n, i) in [4, 2, 3, 1, 5].enumerated() where model.charge.over * 5 > Double(n) + 0.4 {
            let corner = all[i]
            guard corner.up > foot, corner.up < tip else { continue }
            let side: Double = BoltBeats.corners[i].side < 0 ? -1 : 1
            let reach = (45 + 95 * model.charge.over) * (0.7 + 0.3 * CM.hash(Double(i) + 40, step))
            PowerPill.spike(g, from: corner.at, to: CGPoint(x: corner.at.x + side * reach, y: corner.at.y - reach * 0.75),
                            width: 9 * fade, bend: 26, seed: Double(i) + 60, step: step)
        }
    }

    /** The bar, live for a moment: a yellow rim round the struck piece alone, with arcs and stars off it. */
    private func drawCharge(_ g: GraphicsContext, t: Double) {
        let life = 1 - CM.remap(t, BoltBeats.gone, BoltBeats.calm)
        guard life > 0 else { return }
        // it jumps with the piece, and is round where the bar ends
        let rim = DayBar.jumping(piece, since: t - BoltBeats.hit, force: model.charge.force).insetBy(dx: -1.5, dy: -1.5)
        let left = piece.minX - bar.minX < 1 ? rim.height / 2 : DayBar.corner + 1.5
        let right = bar.maxX - piece.maxX < 1 ? rim.height / 2 : DayBar.corner + 1.5
        g.stroke(UnevenRoundedRectangle(topLeadingRadius: left, bottomLeadingRadius: left,
                                        bottomTrailingRadius: right, topTrailingRadius: right).path(in: rim),
                 with: .color(PowerPill.yellow), lineWidth: 4 * life)
        let step = floor(t / BoltBeats.flicker)
        // a jagged loop leaping off each edge and back, and wider ones round it when overcharged
        for ring in 0...Int(model.charge.over * 2.4) { for side in [-1.0, 1.0] {
            let wide = 1 + 0.6 * Double(ring)
            let step = step + Double(ring) * 31
            let edge = side < 0 ? piece.minY : piece.maxY
            let width = min(piece.width, 90) * wide * (0.7 + 0.3 * CM.hash(side, step))
            let start = piece.midX - width / 2 + (CM.hash(side + 3, step) - 0.5) * 24
            var arc: [CGPoint] = []
            for i in 0...5 {
                let k = Double(i) / 5
                let out = sin(k * .pi) * 17 * wide + (i == 0 || i == 5 ? 0 : (CM.hash(Double(i) + side * 11, step) - 0.5) * 12)
                arc.append(CGPoint(x: start + width * k, y: edge + side * out * life))
            }
            g.fill(Self.ribbon(arc, widths: arc.map { _ in 4 * life }), with: .color(PowerPill.yellow))
        } }
        // stars thrown out by the hit, slowing as they go
        let out = CM.easeOutCubic(CM.remap(t, BoltBeats.hit, BoltBeats.calm))
        let stars = 7 + Int(9 * model.charge.over)
        for i in 0..<stars {
            let a = Double(i) / Double(stars) * 2 * .pi + 0.4
            let reach = (26 + 46 * CM.hash(Double(i), 4)) * model.charge.force
            PowerPill.star(g, at: CGPoint(x: piece.midX + cos(a) * reach * 1.5 * out, y: piece.midY + sin(a) * reach * out),
                 radius: (5 + 5 * CM.hash(Double(i), 8)) * (1 - out * out) * model.charge.force)
        }
    }

    /** A line of changing width with sharp, mitred corners. */
    nonisolated static func ribbon(_ points: [CGPoint], widths: [Double]) -> Path {
        guard points.count > 1 else { return Path() }
        func normal(_ a: CGPoint, _ b: CGPoint) -> CGVector {
            let dx = b.x - a.x, dy = b.y - a.y, d = max(0.001, hypot(dx, dy))
            return CGVector(dx: -dy / d, dy: dx / d)
        }
        var left: [CGPoint] = [], right: [CGPoint] = []
        for i in points.indices {
            let into = normal(points[max(0, i - 1)], points[max(1, i)])
            let out = i + 1 < points.count ? normal(points[i], points[i + 1]) : into
            let before = i == 0 ? out : into
            let sum = CGVector(dx: before.dx + out.dx, dy: before.dy + out.dy)
            let length = max(0.001, hypot(sum.dx, sum.dy))
            // a mitre, but never a long spike on a tight corner
            let reach = widths[i] / 2 * min(1.8, 2 / length)
            let n = CGVector(dx: sum.dx / length * reach, dy: sum.dy / length * reach)
            left.append(CGPoint(x: points[i].x + n.dx, y: points[i].y + n.dy))
            right.append(CGPoint(x: points[i].x - n.dx, y: points[i].y - n.dy))
        }
        var p = Path()
        p.addLines(left + right.reversed())
        p.closeSubpath()
        return p
    }
}
