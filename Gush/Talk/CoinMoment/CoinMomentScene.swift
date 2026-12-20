import SwiftUI

/*
 * The coin moment, ported from the Android exploration
 * (`android-exploration/.../coin/CoinMomentScene.kt`), which is the reference: it was tuned
 * there beat by beat. Drawn with SwiftUI's Canvas, whose GraphicsContext matches Compose's
 * DrawScope (paths, gradients, clips, transforms) one for one. The clouds are a Metal shader
 * (`CoinClouds.metal`).
 *
 * Pour 0.15–0.9 · Splash (keeps pouring, intensity builds) 0.9–1.5 ·
 * Last drop (the coin rides the tail) 1.5–1.9 · Bounce → land 1.9–2.9 · Settled.
 */

nonisolated enum CMTime {
    static let pourStart = 0.15
    static let impact = 0.9
    static let pourEnd = 1.5 // keeps pouring onto the splash until here
    static let cheer = pourEnd + 0.14 // the beam clears the text area
    static let drainEnd = 1.9 // the tail, with the coin, reaches the puddle
    static let coinPeak = 2.22 // top of the bounce
    static let coinLand = 2.52
    static let total = 3.3
    /// The moment plays at half the timeline's rate: 1× on screen is this pace.
    static let pace = 0.5

    static let holdAtEnd = 1.2
    static let beatEnds = [impact, pourEnd, drainEnd, coinLand + 0.4]
    static let beatPause = 1.1 // real seconds, not scaled by speed

    static func beatName(_ t: Double) -> String {
        if t < impact { return "1 · Pour" }
        if t < pourEnd { return "2 · Splash" }
        if t < drainEnd { return "3 · Last drop" }
        if t < coinLand + 0.4 { return "4 · Bounce → land" }
        return "5 · Settled"
    }

    /// 0 → 1 while the pour keeps hitting: everything builds toward the cut-off.
    static func intensity(_ t: Double) -> Double { CM.easeInQuad(CM.remap(t, impact, pourEnd)) }

    /// How fast the contents stream down: slow at the start, faster as it falls and as intensity builds.
    static func flowRate(_ t: Double) -> Double {
        if t < pourStart { return 0.2 }
        if t < impact { return CM.lerp(0.2, 1, CM.easeInQuad(CM.remap(t, pourStart, impact))) }
        return 1 + 0.7 * intensity(t)
    }

    /// Distance the contents have travelled: the integral of flowRate.
    static func flowDist(_ t: Double) -> Double {
        let step = 0.01
        var d = 0.0
        var x = 0.0
        while x < t {
            d += flowRate(x) * min(step, t - x)
            x += step
        }
        return d
    }
}

/** Easing and helpers, copied exactly from the Android source. */
nonisolated enum CM {
    static func clamp01(_ v: Double) -> Double { min(1, max(0, v)) }
    static func lerp(_ a: Double, _ b: Double, _ t: Double) -> Double { a + (b - a) * t }
    static func remap(_ v: Double, _ a: Double, _ b: Double) -> Double { b == a ? 0 : clamp01((v - a) / (b - a)) }
    static func easeInQuad(_ t: Double) -> Double { t * t }
    static func easeInCubic(_ t: Double) -> Double { t * t * t }
    static func easeOutCubic(_ t: Double) -> Double { 1 - pow(1 - t, 3) }
    static func easeInOutQuad(_ t: Double) -> Double { t < 0.5 ? 2 * t * t : 1 - pow(-2 * t + 2, 2) / 2 }
    static func easeInOutCubic(_ t: Double) -> Double { t < 0.5 ? 4 * t * t * t : 1 - pow(-2 * t + 2, 3) / 2 }
    /// Where easeInOutCubic reaches `y`: so a click can land on each step of an eased count.
    static func inverseEaseInOutCubic(_ y: Double) -> Double { y < 0.5 ? cbrt(y / 4) : 1 - cbrt((1 - y) / 4) }
    static func easeOutBack(_ t: Double, _ overshoot: Double = 1.70158) -> Double {
        let c3 = overshoot + 1
        return 1 + c3 * pow(t - 1, 3) + overshoot * pow(t - 1, 2)
    }
    static func hash(_ a: Double, _ b: Double) -> Double {
        let s = sin(a * 127.1 + b * 311.7) * 43758.5453
        return s - floor(s)
    }
    static func mod(_ v: Double, _ m: Double) -> Double {
        let r = v.truncatingRemainder(dividingBy: m)
        return r < 0 ? r + m : r
    }
}

/** A colour as Android writes it (0xAARRGGBB), so values copy across unchanged. */
nonisolated struct ARGB: Equatable {
    var a: Double, r: Double, g: Double, b: Double

    init(_ hex: UInt32) {
        a = Double((hex >> 24) & 0xFF) / 255
        r = Double((hex >> 16) & 0xFF) / 255
        g = Double((hex >> 8) & 0xFF) / 255
        b = Double(hex & 0xFF) / 255
    }

    init(a: Double, r: Double, g: Double, b: Double) {
        self.a = a; self.r = r; self.g = g; self.b = b
    }

    /// Compose's `copy(alpha =)`.
    func alpha(_ value: Double) -> ARGB { ARGB(a: min(1, max(0, value)), r: r, g: g, b: b) }

    var color: Color { Color(.sRGB, red: r, green: g, blue: b, opacity: a) }

    static func mix(_ x: ARGB, _ y: ARGB, _ t: Double) -> ARGB {
        ARGB(a: CM.lerp(x.a, y.a, t), r: CM.lerp(x.r, y.r, t), g: CM.lerp(x.g, y.g, t), b: CM.lerp(x.b, y.b, t))
    }

    static let white = ARGB(0xFFFF_FFFF)
    static let clear = ARGB(0x00FF_FFFF)
    static let transparent = ARGB(0x0000_0000)
    static let ink = ARGB(0xFF1D_1B19)
    static let paper = ARGB(0xFFFB_F8F2)
}

// MARK: - Drawing helpers matching Compose's DrawScope

nonisolated enum Draw {
    static func linear(_ stops: [(Double, ARGB)], _ start: CGPoint, _ end: CGPoint) -> GraphicsContext.Shading {
        .linearGradient(Gradient(stops: stops.map { .init(color: $0.1.color, location: $0.0) }), startPoint: start, endPoint: end)
    }

    static func linear(_ colors: [ARGB], _ start: CGPoint, _ end: CGPoint) -> GraphicsContext.Shading {
        linear(evenly(colors), start, end)
    }

    static func vertical(_ stops: [(Double, ARGB)], _ startY: Double, _ endY: Double) -> GraphicsContext.Shading {
        linear(stops, CGPoint(x: 0, y: startY), CGPoint(x: 0, y: endY))
    }

    static func vertical(_ colors: [ARGB], _ startY: Double, _ endY: Double) -> GraphicsContext.Shading {
        vertical(evenly(colors), startY, endY)
    }

    static func horizontal(_ stops: [(Double, ARGB)], _ startX: Double, _ endX: Double) -> GraphicsContext.Shading {
        linear(stops, CGPoint(x: startX, y: 0), CGPoint(x: endX, y: 0))
    }

    static func horizontal(_ colors: [ARGB], _ startX: Double, _ endX: Double) -> GraphicsContext.Shading {
        horizontal(evenly(colors), startX, endX)
    }

    static func radial(_ stops: [(Double, ARGB)], center: CGPoint, radius: Double) -> GraphicsContext.Shading {
        .radialGradient(Gradient(stops: stops.map { .init(color: $0.1.color, location: $0.0) }),
                        center: center, startRadius: 0, endRadius: max(0.0001, radius))
    }

    static func radial(_ colors: [ARGB], center: CGPoint, radius: Double) -> GraphicsContext.Shading {
        radial(evenly(colors), center: center, radius: radius)
    }

    static func evenly(_ colors: [ARGB]) -> [(Double, ARGB)] {
        colors.enumerated().map { (colors.count > 1 ? Double($0.offset) / Double(colors.count - 1) : 0, $0.element) }
    }

    static func line(_ g: GraphicsContext, _ shading: GraphicsContext.Shading, _ a: CGPoint, _ b: CGPoint,
                     width: Double, cap: CGLineCap = .butt) {
        var p = Path()
        p.move(to: a)
        p.addLine(to: b)
        g.stroke(p, with: shading, style: StrokeStyle(lineWidth: width, lineCap: cap))
    }

    static func line(_ g: GraphicsContext, _ color: ARGB, _ a: CGPoint, _ b: CGPoint, width: Double, cap: CGLineCap = .butt) {
        line(g, .color(color.color), a, b, width: width, cap: cap)
    }

    static func circle(_ g: GraphicsContext, _ shading: GraphicsContext.Shading, _ r: Double, _ c: CGPoint) {
        g.fill(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)), with: shading)
    }

    static func circle(_ g: GraphicsContext, _ color: ARGB, _ r: Double, _ c: CGPoint) {
        circle(g, .color(color.color), r, c)
    }

    static func oval(_ g: GraphicsContext, _ shading: GraphicsContext.Shading, _ rect: CGRect) {
        g.fill(Path(ellipseIn: rect), with: shading)
    }

    static func rect(_ x: Double, _ y: Double, _ w: Double, _ h: Double) -> CGRect { CGRect(x: x, y: y, width: w, height: h) }

    /// Compose's `scale(sx, sy, pivot)`.
    static func scaled(_ g: GraphicsContext, _ sx: Double, _ sy: Double, pivot: CGPoint) -> GraphicsContext {
        var c = g
        c.translateBy(x: pivot.x, y: pivot.y)
        c.scaleBy(x: sx, y: sy)
        c.translateBy(x: -pivot.x, y: -pivot.y)
        return c
    }

    /// Compose's `rotate(degrees, pivot)`.
    static func rotated(_ g: GraphicsContext, degrees: Double, pivot: CGPoint) -> GraphicsContext {
        var c = g
        c.translateBy(x: pivot.x, y: pivot.y)
        c.rotate(by: .degrees(degrees))
        c.translateBy(x: -pivot.x, y: -pivot.y)
        return c
    }

    static func translated(_ g: GraphicsContext, _ x: Double, _ y: Double) -> GraphicsContext {
        var c = g
        c.translateBy(x: x, y: y)
        return c
    }

    static func clipped(_ g: GraphicsContext, _ path: Path) -> GraphicsContext {
        var c = g
        c.clip(to: path)
        return c
    }

    static func clipped(_ g: GraphicsContext, _ rect: CGRect) -> GraphicsContext {
        clipped(g, Path(rect))
    }

    static func plus(_ g: GraphicsContext) -> GraphicsContext {
        var c = g
        c.blendMode = .plusLighter
        return c
    }

    static func faded(_ g: GraphicsContext, _ alpha: Double) -> GraphicsContext {
        var c = g
        c.opacity *= alpha
        return c
    }
}

// MARK: - Settings

/** The design space is a square this many units across, with the origin at the centre. */
nonisolated let beamDesign = 760.0

nonisolated func sceneShakeOffset(_ t: Double, ambient: Double, unit: Double) -> CGPoint {
    let amp: Double
    if t >= CMTime.impact && t < CMTime.impact + 0.16 {
        amp = (1 - CM.remap(t, CMTime.impact, CMTime.impact + 0.16)) * 7
    } else if t >= CMTime.impact && t < CMTime.pourEnd {
        amp = CM.lerp(1, 5, CMTime.intensity(t))
    } else if t >= CMTime.drainEnd && t < CMTime.drainEnd + 0.12 {
        amp = (1 - CM.remap(t, CMTime.drainEnd, CMTime.drainEnd + 0.12)) * 4
    } else if t >= CMTime.coinLand && t < CMTime.coinLand + 0.1 {
        amp = (1 - CM.remap(t, CMTime.coinLand, CMTime.coinLand + 0.1)) * 3
    } else {
        amp = 0
    }
    guard amp > 0 else { return .zero }
    return CGPoint(x: sin(ambient * 90) * amp * unit, y: cos(ambient * 113) * amp * unit)
}

nonisolated func beamHeadY(_ t: Double, frameTop: Double) -> Double {
    CM.lerp(min(-500, frameTop - 120), Choreo.ground - 12, CM.easeInCubic(CM.remap(t, CMTime.pourStart, CMTime.impact)))
}

/**
 * How the coin moment is painted. The drawing is the sketch in every look: same ink lines,
 * wobble, ticks and dashes. `colour` only adds colour and depth under those lines.
 * `line` is the sketch with no colour.
 */
nonisolated struct CoinPalette: Equatable {
    let name: String
    let paper: ARGB
    let ink: ARGB
    var colour = false

    static let colourful = CoinPalette(name: "Colour", paper: .paper, ink: .ink, colour: true)
    static let line = CoinPalette(name: "Line", paper: .paper, ink: .ink)
    static let all = [colourful, line]
}

/** How the beam's falling end looks, before it hits. */
nonisolated enum BeamHead: String, CaseIterable {
    /// the sketch's soft rounded front
    case round
    /// it swells into a white-hot ball, shedding sparks; the beam is its tail
    case comet
    /// no hard end: it fades into the page and its light streaks run on past it
    case dissolve
    case comic
    /// the end is hidden inside a glowing blue heat shield
    case shield

    var label: String { rawValue }
}

private nonisolated struct Energy {
    let night: ARGB, deep: ARGB, royal: ARGB, blue: ARGB, ice: ARGB
}

private nonisolated let spaceEnergy = Energy(night: ARGB(0xFF04061A), deep: ARGB(0xFF0A1450), royal: ARGB(0xFF2338E0),
                                             blue: ARGB(0xFF3F6BFF), ice: ARGB(0xFF9FC4FF))
private nonisolated let cloudEnergy = Energy(night: ARGB(0xFF143F91), deep: ARGB(0xFF2466CC), royal: ARGB(0xFF168BE5),
                                             blue: ARGB(0xFF32D5F6), ice: ARGB(0xFFA3FBFF))

/** Home's warm colours, for the glossy look. */
private nonisolated enum Warm {
    static let gold = ARGB(0xFFFFC900)
    static let goldLight = ARGB(0xFFFFE58A)
    static let goldDeep = ARGB(0xFFE09A00)
    static let amber = ARGB(0xFFC8640A)
}

// MARK: - Choreography

nonisolated struct Droplet { let x0, y0, vx, vy, size, seed: Double }
nonisolated struct Spray { let t0: Double; let list: [Droplet] }
nonisolated struct Boom { let t0, size, seed: Double }
nonisolated struct RingArc { let r, a0, len, w: Double }
nonisolated struct Strand { let r, phase: Double }

/** Fixed data: droplet fans, sprays, booms, ring arcs. */
nonisolated enum Choreo {
    static let ground = 230.0

    static func droplets(_ seed: Double, _ count: Int, _ ox: Double, _ oy: Double, _ a0: Double, _ a1: Double,
                         _ s0: Double, _ s1: Double) -> [Droplet] {
        (0..<count).map { i in
            let a = CM.lerp(a0, a1, Double(i) / (Double(count) - 1)) + (CM.hash(Double(i), seed) - 0.5) * 0.3
            let sp = CM.lerp(s0, s1, CM.hash(Double(i) + 9, seed))
            return Droplet(x0: ox + cos(a) * 40, y0: oy, vx: cos(a) * sp, vy: sin(a) * sp,
                           size: CM.lerp(10, 18, CM.hash(Double(i) + 3, seed)), seed: seed + Double(i))
        }
    }

    // upward fan; screen y points down, so -pi/2 is up
    static let impactDroplets = droplets(60, 10, 0, ground - 20, -2.85, -0.3, 520, 820)

    // smaller sprays while the pour keeps hitting: faster, bigger and further as the intensity builds
    static let sprays: [Spray] = {
        var list: [Spray] = []
        var t0 = CMTime.impact + 0.14
        while t0 < CMTime.pourEnd + 0.05 {
            let i = CMTime.intensity(t0)
            let count = 3 + Int((5 * i).rounded())
            let boost = 1 + 0.5 * i
            list.append(Spray(t0: t0, list: droplets(200 + Double(list.count) * 13, count, 0, ground - 20, -2.8, -0.35,
                                                     380 * boost, 640 * boost)))
            t0 += CM.lerp(0.14, 0.06, i)
        }
        return list
    }()

    static let coinHitDroplets = droplets(300, 7, 0, ground - 25, -2.6, -0.55, 380, 620)

    // one big boom on impact, smaller ones thumping out faster as the pour builds, a small one when the coin hits
    static let booms: [Boom] = {
        var list = [Boom(t0: CMTime.impact, size: 1, seed: 0)]
        var t0 = CMTime.impact + 0.22
        var k = 1
        while t0 < CMTime.pourEnd {
            list.append(Boom(t0: t0, size: CM.lerp(0.55, 0.85, CMTime.intensity(t0)), seed: Double(k)))
            t0 += CM.lerp(0.22, 0.12, CMTime.intensity(t0))
            k += 1
        }
        list.append(Boom(t0: CMTime.drainEnd, size: 0.5, seed: 99))
        return list
    }()

    static let ringArcs = [
        RingArc(r: 1, a0: 0.2, len: 2.6, w: 18), RingArc(r: 1.14, a0: 2.6, len: 2.2, w: 13),
        RingArc(r: 0.88, a0: 4.4, len: 2, w: 11), RingArc(r: 1.24, a0: 1.3, len: 1.7, w: 9),
        RingArc(r: 1.06, a0: 3.7, len: 2.6, w: 15), RingArc(r: 0.95, a0: 5.6, len: 1.4, w: 8),
    ]

    static let strands = [Strand(r: 0.5, phase: 0), Strand(r: 0.36, phase: .pi * 2 / 3), Strand(r: 0.43, phase: .pi * 4 / 3)]
}

// MARK: - The scene

private nonisolated struct P { var x: Double; var y: Double }

/**
 * One frame of the coin moment. `shake = false` keeps the camera still.
 */
nonisolated struct CoinMomentScene {
    let t: Double
    let ambient: Double
    let space: Bool
    var shake = true
    var palette = CoinPalette.line
    var head = BeamHead.comet
    var cartoon = false
    var podium = false

    private var comicBeam: Bool { head == .comic && colour && space }
    private var cel: Bool { cartoon && palette.colour }
    private var energy: Energy { cel ? cloudEnergy : spaceEnergy }
    private var paper: ARGB { palette.paper }
    private var colour: Bool { palette.colour }
    private let ground = Choreo.ground
    private let columnW = 80.0
    private let coinR = 58.0
    private let tumble = 15.0 // rad/s while the coin falls with the tail
    private let twist = Double.pi * 2 / 380 // one full turn per 380 of pour
    private let orbit = 0.5
    private var jitter: Double { cel ? 0.55 : 1.7 }
    private let boilFps = 8.0

    init(t: Double, ambient: Double, space: Bool, shake: Bool = true, palette: CoinPalette = .line,
         head: BeamHead = .comet, cartoon: Bool = false, podium: Bool = false) {
        self.t = t
        self.ambient = ambient
        self.space = space
        self.shake = shake
        self.palette = palette
        self.head = head
        self.cartoon = cartoon
        self.podium = podium
    }

    /// Draws into `g`, which covers `size` with its origin at the top left.
    func draw(_ g: GraphicsContext, size: CGSize, paintPaper: Bool = true) {
        let w = Double(size.width), h = Double(size.height)
        let scale = min(w, h) / beamDesign
        // a phone is taller than the square design: start the pour just above the real top edge
        let frameTop = sceneTop(h / scale, podium: podium)
        if paintPaper { g.fill(Path(CGRect(origin: .zero, size: size)), with: .color(paper.color)) }
        if podium && comicBeam {
            let offset = shake && t < CMTime.pourEnd ? sceneShakeOffset(t, ambient: ambient, unit: scale) : .zero
            let headY = (beamHeadY(t, frameTop: frameTop) + 4 - frameTop) * scale
            ComicImpact(t: t, motion: shake).draw(g, size: size, shake: offset, headY: headY)
            return
        }
        let frame = Frame(t: t, ambient: ambient, flow: CMTime.flowDist(t), boil: floor(ambient * boilFps),
                          columnTop: min(-560, frameTop - 300), visibleTop: frameTop, aspect: h / min(w, h))
        let shakePx = shake ? sceneShakeOffset(t, ambient: ambient, unit: scale) : .zero
        let ox = w / 2 + shakePx.x
        let oy = -frameTop * scale + shakePx.y

        var s = g
        s.translateBy(x: ox, y: oy)
        s.scaleBy(x: scale, y: scale)

        if podium && t >= CMTime.impact && t < CMTime.drainEnd {
            // Podium and beam share the same shake offset, so contact stays locked at GROUND - 8.
            drawColumn(Draw.clipped(s, Draw.rect(-2000, frame.visibleTop - 40, 4000, Choreo.ground - 8 - (frame.visibleTop - 40))), frame)
        } else {
            drawColumn(s, frame)
        }
        if t < CMTime.drainEnd {
            drawCoin(s, frame) // inside the beam core while it falls
            if head == .comic && colour && t >= CMTime.pourEnd {
                let pose = cloverCoinPose(t, aspectHeight: frame.aspect, podium: podium)
                let cy = Choreo.ground - 8 - pose.extent - pose.rise
                let sheathFade = 1 - CM.easeInQuad(CM.remap(t, CMTime.drainEnd - 0.06, CMTime.drainEnd))
                let r = 68 * pose.scale
                if sheathFade > 0.01 && r > 1 {
                    let c = CGPoint(x: 0, y: cy)
                    Draw.circle(s, Draw.radial([(0, ComicBeamPalette.lake.core.alpha(0.42 * sheathFade)),
                                                (0.55, ComicBeamPalette.lake.light.alpha(0.24 * sheathFade)),
                                                (1, .transparent)], center: c, radius: r), r, c)
                }
            }
        }
        if !podium {
            drawEnergyRing(s, frame, front: false)
            drawSplash(s, frame)
            drawEnergyRing(s, frame, front: true)
            drawDroplets(s, frame, Choreo.impactDroplets, CMTime.impact)
            for spray in Choreo.sprays { drawDroplets(s, frame, spray.list, spray.t0) }
            drawDroplets(s, frame, Choreo.coinHitDroplets, CMTime.drainEnd)
        }
        if t >= CMTime.drainEnd { drawCoin(s, frame) } // after the hit it sits in front of the puddle
    }

    /** Per-frame values the Android class kept as fields. */
    private struct Frame {
        let t: Double
        let ambient: Double
        let flow: Double
        let boil: Double
        let columnTop: Double
        let visibleTop: Double
        let aspect: Double
    }

    // ---------- hand-drawn line ----------

    private func jit(_ i: Int, _ seed: Double, _ f: Frame) -> Double { (CM.hash(Double(i) + seed * 17.3, f.boil) - 0.5) * 2 * jitter }

    /// Ink at partial strength.
    private func ink(_ alpha: Double) -> ARGB { (cel ? energy.night : palette.ink).alpha(palette.ink.a * CM.clamp01(alpha)) }

    private func sketchPath(_ points: [P], closed: Bool, seed: Double, _ f: Frame) -> Path {
        let n = points.count
        let px = (0..<n).map { points[$0].x + jit($0 * 2, seed, f) }
        let py = (0..<n).map { points[$0].y + jit($0 * 2 + 1, seed, f) }
        var path = Path()
        if closed {
            path.move(to: CGPoint(x: (px[n - 1] + px[0]) / 2, y: (py[n - 1] + py[0]) / 2))
            for i in 0..<n {
                let j = (i + 1) % n
                path.addQuadCurve(to: CGPoint(x: (px[i] + px[j]) / 2, y: (py[i] + py[j]) / 2), control: CGPoint(x: px[i], y: py[i]))
            }
            path.closeSubpath()
        } else {
            path.move(to: CGPoint(x: px[0], y: py[0]))
            if n > 2 {
                for i in 1..<(n - 1) {
                    path.addQuadCurve(to: CGPoint(x: (px[i] + px[i + 1]) / 2, y: (py[i] + py[i + 1]) / 2),
                                      control: CGPoint(x: px[i], y: py[i]))
                }
            }
            path.addLine(to: CGPoint(x: px[n - 1], y: py[n - 1]))
        }
        return path
    }

    /**
     * Hand-drawn line through points: boiling jitter + smoothed corners. `fill` paints paper
     * under it. With colour on, `paint` replaces that paper and `depth` shades inside, under the line.
     */
    private func sketch(_ g: GraphicsContext, _ f: Frame, _ points: [P], closed: Bool = false, seed: Double = 0,
                        width: Double = 3.2, fill: Bool = false, alpha: Double = 1,
                        paint: GraphicsContext.Shading? = nil, depth: ((GraphicsContext) -> Void)? = nil) {
        guard points.count >= 2 else { return }
        let path = sketchPath(points, closed: closed, seed: seed, f)
        let coloured = colour && paint != nil
        if coloured, let paint { g.fill(path, with: paint) } else if fill { g.fill(path, with: .color(paper.color)) }
        if coloured, let depth { depth(Draw.clipped(g, path)) }
        g.stroke(path, with: .color(ink(alpha).color), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }

    /// The same jittered points sketch() draws through, for colour that has to sit under an open line.
    private func jittered(_ points: [P], _ seed: Double, _ f: Frame) -> [P] {
        points.enumerated().map { P(x: $0.element.x + jit($0.offset * 2, seed, f), y: $0.element.y + jit($0.offset * 2 + 1, seed, f)) }
    }

    private func ellipse(_ cx: Double, _ cy: Double, _ rx: Double, _ ry: Double, _ rot: Double = 0, _ count: Int = 14) -> [P] {
        let c = cos(rot), s = sin(rot)
        return (0..<count).map { i in
            let a = Double(i) / Double(count) * .pi * 2
            let x = cos(a) * rx, y = sin(a) * ry
            return P(x: cx + x * c - y * s, y: cy + x * s + y * c)
        }
    }

    // ---------- colour ----------

    /// Round and lit from the top left: a light core falling off to a darker edge.
    private func lit(_ cx: Double, _ cy: Double, _ r: Double, _ light: ARGB, _ dark: ARGB) -> GraphicsContext.Shading {
        Draw.radial([light, dark], center: CGPoint(x: cx - r * 0.35, y: cy - r * 0.35), radius: r * 1.5)
    }

    /// A small soft highlight, for shine.
    private func gleam(_ g: GraphicsContext, _ x: Double, _ y: Double, _ rx: Double, _ ry: Double, _ alpha: Double) {
        Draw.oval(g, .color(ARGB.white.alpha(CM.clamp01(alpha)).color), Draw.rect(x - rx, y - ry, rx * 2, ry * 2))
    }

    // A fill for "everywhere" in design space (the origin is the frame's centre); clips keep it to the shape.
    private let everywhere = CGRect(x: -3000, y: -3000, width: 6000, height: 6000)

    private func polygon(_ pts: [P]) -> Path {
        var path = Path()
        guard let first = pts.first else { return path }
        path.move(to: CGPoint(x: first.x, y: first.y))
        for p in pts { path.addLine(to: CGPoint(x: p.x, y: p.y)) }
        path.closeSubpath()
        return path
    }

    // ---------- the column ----------

    private func twistAngle(_ y: Double, _ f: Frame) -> Double { (y - f.flow * 820) * twist }

    private func ropeEdge(_ y: Double, _ side: Double, _ w: Double, _ f: Frame) -> Double {
        if !space { return waterEdge(y, side, w, f) }
        let a = twistAngle(y, f)
        var edge = 0.0
        for s in Choreo.strands { edge = max(edge, side * orbit * w * sin(a + s.phase) + s.r * w) }
        // a slow sway along the whole length, so it isn't a perfect spring
        return side * edge + 6 * sin(y * 0.011 + t * 1.3)
    }

    /// Water: one stream with soft swellings travelling down, like a pour from a jug.
    private func waterEdge(_ y: Double, _ side: Double, _ w: Double, _ f: Frame) -> Double {
        let d = y - f.flow * 760
        let swell = 0.09 * sin(d * 0.024) + 0.05 * sin(d * 0.061 + 1.3)
        let lean = 5 * sin(y * 0.008 + t * 2)
        return side * w * (0.86 + swell) + lean
    }

    private func drawColumn(_ g: GraphicsContext, _ f: Frame) {
        guard t >= CMTime.pourStart, t <= CMTime.drainEnd else { return }
        // the head starts slow just above the frame, then accelerates hard; the tail drains after impact
        let headY = beamHeadY(t, frameTop: f.visibleTop)
        let topY = CM.lerp(f.columnTop - 40, ground - 12, CM.easeInQuad(CM.remap(t, CMTime.pourEnd, CMTime.drainEnd)))
        if comicBeam {
            drawComicBeam(Draw.translated(g, 0, headY), top: topY - headY, width: 1,
                          falling: t < CMTime.impact, palette: .lake)
            return
        }
        guard headY - topY >= 6 else { return }
        // falling fast stretches it thinner; once it's hitting, it swells as the intensity builds
        let w = t < CMTime.impact ? columnW * CM.lerp(1, 0.82, CM.easeInQuad(CM.remap(t, CMTime.pourStart, CMTime.impact)))
            : columnW * CM.lerp(0.82, 1.1, CMTime.intensity(t))

        let falling = t < CMTime.impact
        // under the shield the beam keeps the sketch's rounded end
        let shape: BeamHead = falling && head != .shield ? head : .round
        let frontDepth: Double = switch shape {
        case .round, .shield, .comic: 18
        case .comet: w * 1.05 // the ball's lower half
        case .dissolve: 0
        }
        let bottom = falling ? headY - frontDepth : (podium ? ground + 22 : headY)
        // comet: the walls swell into a round head over the last stretch
        func swell(_ y: Double) -> Double {
            shape == .comet ? 1 + 0.42 * pow(sin(.pi / 2 * CM.clamp01(1 - (bottom - y) / 110)), 2) : 1
        }
        var left: [P] = []
        var right: [P] = []
        var y = topY
        while y < bottom {
            left.append(P(x: ropeEdge(y, -1, w * swell(y), f), y: y))
            right.append(P(x: ropeEdge(y, 1, w * swell(y), f), y: y))
            y += 12
        }
        left.append(P(x: ropeEdge(bottom, -1, w * swell(bottom), f), y: bottom))
        right.append(P(x: ropeEdge(bottom, 1, w * swell(bottom), f), y: bottom))

        var front: [P]?
        if falling && shape != .dissolve {
            let xl = left.last!.x, xr = right.last!.x
            if shape == .comet {
                front = (0..<17).map { i in
                    // the round underside of the ball
                    let u = Double(i) / 16, v = u * 2 - 1
                    return P(x: CM.lerp(xl, xr, u), y: bottom + frontDepth * sqrt(max(0, 1 - v * v)))
                }
            } else {
                front = (0..<11).map { i in
                    // the sketch's soft rounded front
                    let u = Double(i) / 10
                    return P(x: CM.lerp(xl, xr, u), y: bottom + 22 * sin(.pi * u) + 5 * sin(u * 13 + t * 20))
                }
            }
        }

        // The charge stretches into the shield. Return to the original material at impact.
        let heat = head == .shield && space && falling && colour ? 1 - CM.easeInQuad(CM.remap(t, CMTime.impact - 0.09, CMTime.impact)) : 0
        if colour {
            let l = jittered(left, 41, f)
            let r = jittered(right, 40, f)
            var body = Path()
            body.move(to: CGPoint(x: l[0].x, y: l[0].y))
            for p in l { body.addLine(to: CGPoint(x: p.x, y: p.y)) }
            if let front { for p in jittered(front, 42, f) { body.addLine(to: CGPoint(x: p.x, y: p.y)) } }
            for p in r.reversed() { body.addLine(to: CGPoint(x: p.x, y: p.y)) }
            body.closeSubpath()
            // the material is light: deep night blue with streaks of energy pouring down through it
            Draw.faded(g, 1 - 0.24 * heat).fill(body, with: Draw.vertical([energy.night, energy.deep, energy.night],
                                                                           f.columnTop * 0.6, ground))
            let inner = Draw.clipped(g, body)
            if cel {
                // Wide bands of light and shadow read through the rotating strands.
                let e = energy
                inner.fill(Path(everywhere), with: Draw.horizontal([
                    (0, e.deep), (0.13, e.deep), (0.15, e.royal), (0.27, e.royal), (0.29, e.blue), (0.40, e.blue),
                    (0.42, e.ice), (0.48, .white), (0.55, e.ice), (0.57, e.blue), (0.72, e.blue), (0.74, e.royal),
                    (0.86, e.royal), (0.88, e.deep), (1, e.night),
                ], -w, w))
            } else {
                drawEnergy(inner, f, w, topY, bottom)
            }
            if heat > 0 && !cel {
                // Leave the twisting seams and plasma ribbons over the hot core.
                let e = energy
                Draw.faded(inner, heat * 0.92).fill(Path(everywhere), with: Draw.horizontal([
                    (0, e.blue.alpha(0)), (0.2, e.royal.alpha(0.56)), (0.38, e.blue), (0.47, e.ice), (0.5, .white),
                    (0.53, e.ice), (0.62, e.blue), (0.8, e.royal.alpha(0.56)), (1, e.blue.alpha(0)),
                ], -w, w))
                let nose = CGPoint(x: (left.last!.x + right.last!.x) / 2, y: headY - 18)
                Draw.circle(Draw.faded(inner, heat), Draw.radial([.white, e.ice, .transparent], center: nose, radius: w), w, nose)
            }
            // the comet's head burns white-hot at its heart
            if shape == .comet && falling {
                let cx = (left.last!.x + right.last!.x) / 2
                let r = w * 1.3
                Draw.oval(Draw.plus(inner), Draw.radial([.white, energy.ice.alpha(0.85), energy.blue.alpha(0.45), .transparent],
                                                        center: CGPoint(x: cx, y: bottom + frontDepth * 0.1), radius: r),
                          Draw.rect(cx - r, bottom - r, r * 2, r * 2))
            }
        }

        // contents flowing down inside, clipped to the twisted silhouette
        var clip = Path()
        clip.move(to: CGPoint(x: left[0].x, y: left[0].y))
        for p in left { clip.addLine(to: CGPoint(x: p.x, y: p.y)) }
        clip.addLine(to: CGPoint(x: right.last!.x, y: headY + 30))
        clip.addLine(to: CGPoint(x: left.last!.x, y: headY + 30))
        for p in right.reversed() { clip.addLine(to: CGPoint(x: p.x, y: p.y)) }
        clip.closeSubpath()
        let inside = Draw.clipped(g, clip)
        if space { drawSpaceInside(inside, f, w, topY, headY) } else { drawWaterInside(inside, f, w, topY, headY) }
        drawRopeSeams(inside, f, w, topY, bottom)

        if shape == .dissolve && falling {
            // the end fades away into the page, and the light runs on past it
            let fadeTop = bottom - 150
            Draw.clipped(g, clip).fill(Path(Draw.rect(-w * 3, fadeTop, w * 6, bottom + 40 - fadeTop)),
                                       with: Draw.vertical([(0, paper.alpha(0)), (1, paper)], fadeTop, bottom + 2))
            drawRunningStreaks(g, w, bottom)
            // walls drawn in pieces, fading out towards the end
            for (pts, seed) in [(left, 41.0), (right, 40.0)] {
                var i = 0
                while i < pts.count - 1 {
                    let piece = Array(pts[i..<min(pts.count, i + 5)])
                    let a = CM.clamp01((bottom - piece.last!.y) / 150)
                    if piece.count >= 2 && a > 0.02 { sketch(g, f, piece, seed: seed + Double(i), alpha: a) }
                    i += 4
                }
            }
            return
        }

        // side walls: the strands bulge out as they twist past the edge
        sketch(g, f, left, seed: 41)
        sketch(g, f, right, seed: 40)
        if let front { sketch(g, f, front, seed: 42) }
        if shape == .comet && falling { drawSparks(g, w, bottom, (left.last!.x + right.last!.x) / 2) }
        if head == .shield && falling { drawShield(g, f, w, headY, (left.last!.x + right.last!.x) / 2, max(topY, f.visibleTop)) }
    }

    /**
     * The heat shield: a bow of glowing plasma pushed out ahead of the falling end, hiding it.
     * In the line look it's drawn in ink like the rest of the sketch.
     */
    private func drawShield(_ g: GraphicsContext, _ f: Frame, _ w: Double, _ headY: Double, _ cx: Double, _ seenTop: Double) {
        let fall = CM.easeInCubic(CM.remap(t, CMTime.pourStart, CMTime.impact))
        let noseY = headY + 16
        let len = CM.lerp(120, 270, fall) // how far back up the sides it streams
        let reach = 46.0 // depth over which it opens to full width
        // one layer: a crescent between an outer and an inner bow
        func layer(_ width: Double, _ thick: Double, _ flick: Double, _ seed: Int) -> [P] {
            var outer: [P] = []
            var inner: [P] = []
            let n = 18
            for i in 0...n {
                let d = len * pow(Double(i) / Double(n), 1.6)
                let open = sqrt(min(d, reach) / reach) * (1 + 0.18 * max(0, d - reach) / len)
                // the trailing edges flicker more the further back they are
                let lick = flick * (d / len) * sin(d * 0.07 + ambient * 31 + Double(seed))
                    + flick * 0.5 * (d / len) * sin(d * 0.13 - ambient * 47 + Double(seed) * 2)
                let y = noseY - d
                outer.append(P(x: width * open + lick, y: y))
                let di = max(0, d - thick)
                let openI = sqrt(min(di, reach) / reach) * (1 + 0.18 * max(0, di - reach) / len)
                inner.append(P(x: max(0, width * openI * 0.82 - thick * 0.3) + lick * 0.6, y: y))
            }
            // right side up from the nose, then back down the inside, then the left side
            var pts: [P] = []
            for p in outer.reversed() { pts.append(P(x: cx + p.x, y: p.y)) }
            for p in outer.dropFirst() { pts.append(P(x: cx - p.x, y: p.y)) }
            for p in inner.reversed().dropLast() { pts.append(P(x: cx - p.x, y: p.y)) }
            for p in inner { pts.append(P(x: cx + p.x, y: p.y)) }
            return pts
        }
        if !colour {
            // line look: the bow in ink, and a few streaks flying back off it
            sketch(g, f, Array(layer(w * 1.45, 18, 6, 1)[0..<37]), seed: 610, width: 3)
            sketch(g, f, Array(layer(w * 1.2, 12, 4, 2)[0..<37]), seed: 611, width: 2.2, alpha: 0.7)
            for k in 0..<6 {
                let side: Double = k % 2 == 0 ? -1 : 1
                let x = cx + side * w * CM.lerp(1, 1.6, CM.hash(Double(k), 620))
                let y0 = noseY - len * CM.lerp(0.35, 0.8, CM.hash(Double(k), 621)) - 20 * sin(ambient * 20 + Double(k))
                sketch(g, f, [P(x: x, y: y0), P(x: x + side * 6, y: y0 - CM.lerp(30, 70, CM.hash(Double(k), 622)))],
                       seed: 630 + Double(k), width: 2, alpha: 0.8)
            }
            return
        }
        // colour: ribbons of light wound round the beam along its own twist, gathering into a
        // rounded nose that hides the end, then winding back up the beam, burning out as they go
        let ribbons = 10
        let runLen = max(120, (headY - seenTop) * CM.lerp(0.3, 0.4, fall))
        // a soft haze round the nose to tie them together
        Draw.oval(g, Draw.radial([energy.blue.alpha(0.35), energy.royal.alpha(0.12), .transparent],
                                 center: CGPoint(x: cx, y: noseY - 24), radius: w * 1.5),
                  Draw.rect(cx - w * 1.6, noseY - w * 1.6, w * 3.2, w * 1.9))
        for pass in 0...1 { // the far side of the twist first, dimmer, then the near side over the beam
            for k in 0..<ribbons {
                let phase = Double(k) * .pi * 2 / Double(ribbons)
                let len = runLen * CM.lerp(0.7, 1, CM.hash(Double(k), 702))
                let shimmer = 0.85 + 0.15 * sin(ambient * 3 + Double(k) * 1.3)
                let body = CM.lerp(16, 26, CM.hash(Double(k), 704))
                var prev: P?
                var d = 0.0
                while d <= len {
                    let y = noseY - d
                    let l = ropeEdge(y, -1, w, f)
                    let r = ropeEdge(y, 1, w, f)
                    let mid = (l + r) / 2
                    let half = (r - l) / 2
                    let open = sqrt(min(d, reach) / reach)
                    let ang = twistAngle(y, f) + phase
                    let near = cos(ang)
                    let x = CM.lerp(cx, mid, open) + sin(ang) * half * 1.12 * open
                    let p = P(x: x, y: y)
                    if let q = prev, (pass == 1) == (near >= 0) {
                        // brightest at the nose, burning out up the beam; dimmer round the back
                        let along = 1 - d / len
                        let face = near >= 0 ? CM.lerp(0.55, 1, near) : CM.lerp(0.35, 0.15, -near)
                        let a = pow(along, 0.8) * face * shimmer
                        let p0 = CGPoint(x: q.x, y: q.y), p1 = CGPoint(x: p.x, y: p.y)
                        let wide = body * max(open, 0.4)
                        Draw.line(g, energy.blue.alpha(0.55 * a), p0, p1, width: wide, cap: .round)
                        Draw.line(g, energy.ice.alpha(0.7 * a), p0, p1, width: wide * 0.42, cap: .round)
                        Draw.line(g, ARGB.white.alpha(0.85 * a * along), p0, p1, width: body * 0.14, cap: .round)
                    }
                    prev = p
                    d += 8
                }
            }
        }
    }

    /// Dissolve: streaks of the beam's light running on below where it fades out.
    private func drawRunningStreaks(_ g: GraphicsContext, _ w: Double, _ bottom: Double) {
        for k in 0..<9 {
            let h1 = CM.hash(Double(k), 401), h2 = CM.hash(Double(k), 402)
            let x = CM.lerp(-w * 0.75, w * 0.75, h1) + 5 * sin(t * 9 + Double(k))
            let y0 = bottom - CM.lerp(110, 40, h2)
            let len = CM.lerp(90, 190, CM.hash(Double(k), 403)) * (0.8 + 0.2 * sin(ambient * 14 + Double(k)))
            let width = CM.lerp(2, 6, h2)
            let p0 = CGPoint(x: x, y: y0), p1 = CGPoint(x: x, y: y0 + len)
            let body = colour ? energy.blue : palette.ink
            Draw.line(g, Draw.vertical([(0, body.alpha(0.9)), (1, body.alpha(0))], y0, y0 + len), p0, p1, width: width, cap: .round)
            if colour {
                Draw.line(g, Draw.vertical([(0, energy.ice), (1, energy.ice.alpha(0))], y0, y0 + len * 0.7),
                          p0, CGPoint(x: x, y: y0 + len * 0.7), width: width * 0.4, cap: .round)
            }
        }
    }

    /// Comet: sparks shed off the ball's shoulders, falling behind it as it plunges.
    private func drawSparks(_ g: GraphicsContext, _ w: Double, _ bottom: Double, _ cx: Double) {
        for k in 0..<14 {
            let h1 = CM.hash(Double(k), 411), h2 = CM.hash(Double(k), 412)
            let lag = CM.mod(h1 * 220 + ambient * CM.lerp(260, 420, h2), 220)
            let side: Double = k % 2 == 0 ? -1 : 1
            let x = cx + side * (w * 1.25 + lag * CM.lerp(0.15, 0.45, h2))
            let y = bottom - lag * 1.1
            let fade = 1 - lag / 220
            let r = CM.lerp(2, 4.5, h2) * fade
            if r < 0.4 { continue }
            let c = colour ? (k % 3 == 0 ? ARGB.white : energy.blue) : palette.ink
            Draw.circle(g, c.alpha(0.9 * fade), r, CGPoint(x: x, y: y))
        }
    }

    /**
     * The beam's material: streaks of light pouring down through deep blue, white-hot at their
     * cores fading out to electric blue, flickering, adding up brighter where they overlap.
     */
    private func drawEnergy(_ g: GraphicsContext, _ f: Frame, _ w: Double, _ topY: Double, _ bottom: Double) {
        let plus = Draw.plus(g)
        // a soft core: brighter in the middle, falling off to the walls (kept faint)
        plus.fill(Path(everywhere), with: Draw.horizontal([
            (0, .transparent), (0.3, energy.royal.alpha(0.12)), (0.5, energy.blue.alpha(0.2)),
            (0.7, energy.royal.alpha(0.12)), (1, .transparent),
        ], -w * 1.1, w * 1.1))
        let boost = t >= CMTime.impact ? CM.lerp(1, 1.5, CMTime.intensity(t)) : 1
        for k in 0..<34 {
            let h1 = CM.hash(Double(k), 201), h2 = CM.hash(Double(k), 202), h3 = CM.hash(Double(k), 203)
            let len = CM.lerp(70, 280, h2 * h2)
            // pouring down faster than the stars, each at its own speed
            let y0 = f.columnTop - 300 + CM.mod(h1 * 1800 + f.flow * CM.lerp(1100, 1700, h3), 1800)
            if y0 + len < topY || y0 > bottom { continue }
            let x = CM.lerp(-w * 0.85, w * 0.85, CM.hash(Double(k), 204)) + 6 * sin(y0 * 0.01 + Double(k))
            let flicker = 0.55 + 0.45 * sin(ambient * CM.lerp(9, 23, h3) + Double(k) * 1.7)
            let width = CM.lerp(3, 13, CM.hash(Double(k), 205))
            let a = min(1, flicker * boost)
            let p0 = CGPoint(x: x, y: y0), p1 = CGPoint(x: x, y: y0 + len)
            // the wide blue body of the streak, then its white-hot core
            Draw.line(plus, Draw.vertical([(0, .transparent), (0.45, energy.blue.alpha(0.8 * a)), (1, .transparent)], y0, y0 + len),
                      p0, p1, width: width * 2.6, cap: .round)
            Draw.line(plus, Draw.vertical([(0, .transparent), (0.4, energy.ice.alpha(0.9 * a)), (0.55, ARGB.white.alpha(a)),
                                           (1, .transparent)], y0, y0 + len),
                      p0, p1, width: width * 0.7, cap: .round)
        }
    }

    /// Light inside the lake: a bright pool where the beam pours in, light up the crown, streaks across the water.
    private func lakeLight(_ g: GraphicsContext, _ rx: Double, _ top: Double) {
        let plus = Draw.plus(g)
        let pour = t < CMTime.drainEnd + 0.3
            ? CM.lerp(0.7, 1, CMTime.intensity(t)) * (1 - CM.remap(t, CMTime.pourEnd, CMTime.drainEnd + 0.3) * 0.6) : 0.4
        // the pool where it pours in
        Draw.oval(plus, Draw.radial([energy.ice.alpha(0.85 * pour), energy.blue.alpha(0.6 * pour), .transparent],
                                    center: CGPoint(x: 0, y: ground - 8), radius: rx * 0.75),
                  Draw.rect(-rx, top, rx * 2, ground + 20 - top))
        // up the crown
        plus.fill(Path(everywhere), with: Draw.vertical([(0, energy.blue.alpha(0.55 * pour)), (1, .transparent)], top, ground - 6))
        // streaks across the water, drifting outwards from the middle
        for k in 0..<14 {
            let h1 = CM.hash(Double(k), 301), h2 = CM.hash(Double(k), 302)
            let side: Double = k % 2 == 0 ? 1 : -1
            let x0 = side * CM.mod(h1 * rx + ambient * CM.lerp(40, 110, h2), rx * 0.95)
            let y = ground - 2 + CM.lerp(-8, 9, CM.hash(Double(k), 303))
            let len = CM.lerp(24, 70, h2)
            let a = max(0, 0.45 + 0.55 * sin(ambient * CM.lerp(8, 19, h1) + Double(k))) * CM.lerp(0.6, 1, pour)
            let p0 = CGPoint(x: x0 - len / 2, y: y), p1 = CGPoint(x: x0 + len / 2, y: y)
            Draw.line(plus, Draw.horizontal([(0, .transparent), (0.5, energy.ice.alpha(a)), (1, .transparent)], p0.x, p1.x),
                      p0, p1, width: 4, cap: .round)
        }
    }

    /// Water: wavy drip lines and bubbles.
    private func drawWaterInside(_ g: GraphicsContext, _ f: Frame, _ w: Double, _ topY: Double, _ headY: Double) {
        for k in 0..<10 {
            let y = f.columnTop - 60 + CM.mod(Double(k) * 150 + f.flow * 760, 1500)
            if y < topY - 30 || y > headY + 30 { continue }
            var band: [P] = []
            var x = -w + 4
            while x <= w - 4 {
                band.append(P(x: x, y: y + 15 * sin(x * 0.09 + Double(k) * 2) + 8 * sin(x * 0.23 + Double(k))))
                x += 8
            }
            sketch(g, f, band, seed: 10 + Double(k), width: 2.8)
        }
        let xs = [-36.0, 28, -6, 44]
        for k in 0..<4 {
            let y = f.columnTop + CM.mod(Double(k) * 370 + f.flow * 900, 1500)
            let x = xs[k] * (w / columnW)
            sketch(g, f, ellipse(x, y, 9, 7, 0.4, 8), closed: true, seed: 30 + Double(k), width: 2.6,
                   paint: lit(x, y, 9, .white, energy.ice))
        }
    }

    /// Space: stars and specks streaming down at three depths (parallax).
    private func drawSpaceInside(_ g: GraphicsContext, _ f: Frame, _ w: Double, _ topY: Double, _ headY: Double) {
        let layers: [(count: Int, speed: Double, star: Bool, size: Double)] = [(12, 500, false, 3.5), (7, 820, true, 12), (4, 1150, true, 22)]
        for (li, l) in layers.enumerated() {
            for k in 0..<l.count {
                let y = f.columnTop - 60 + CM.mod(CM.hash(Double(k), Double(li) + 1) * 1500 + f.flow * l.speed, 1500)
                if y < topY - 20 || y > headY + 20 { continue }
                let x = CM.lerp(-w + 10, w - 10, CM.hash(Double(k), Double(li) + 7))
                let seed = 300 + Double(li) * 20 + Double(k)
                if !l.star {
                    sketch(g, f, ellipse(x, y, l.size, l.size, 0, 6), closed: true, seed: seed, width: 2.2,
                           paint: .color(energy.ice.color))
                    continue
                }
                // four-point star that twinkles as it falls
                let r = l.size * (0.75 + 0.25 * sin(t * 9 + Double(k) * 2.3))
                let pts = (0..<8).map { i -> P in
                    let a = Double(i) / 8 * .pi * 2 - .pi / 2
                    let rr = i % 2 == 0 ? r : r * 0.3
                    return P(x: x + cos(a) * rr, y: y + sin(a) * rr)
                }
                sketch(g, f, pts, closed: true, seed: seed, width: 2.4, paint: lit(x, y, r, .white, energy.ice))
            }
        }
        // a few speed streaks so it reads as moving fast
        for k in 0..<3 {
            let y = f.columnTop + CM.mod(Double(k) * 520 + f.flow * 1400, 1500)
            if y < topY || y > headY { continue }
            let x = CM.lerp(-w * 0.6, w * 0.6, CM.hash(Double(k), 40))
            sketch(g, f, [P(x: x, y: y), P(x: x, y: y + 46)], seed: 360 + Double(k), width: 2)
        }
    }

    /// Folds where the strands meet, curving across the front. Colour adds the groove's shadow beside each fold.
    private func drawRopeSeams(_ g: GraphicsContext, _ f: Frame, _ w: Double, _ topY: Double, _ bottom: Double) {
        guard space else { return } // water has no strands
        for (k, strand) in Choreo.strands.enumerated() {
            var run: [P] = []
            func flush() {
                if run.count > 2 {
                    if colour {
                        var groove = Path()
                        groove.move(to: CGPoint(x: run[0].x + 5, y: run[0].y))
                        for p in run { groove.addLine(to: CGPoint(x: p.x + 5, y: p.y)) }
                        g.stroke(groove, with: .color((cel ? energy.ice : energy.night.alpha(0.45)).color),
                                 style: StrokeStyle(lineWidth: cel ? 13 : 9, lineCap: .round, lineJoin: .round))
                    }
                    sketch(g, f, run, seed: 70 + Double(k), width: 2.2, alpha: 0.75)
                }
                run = []
            }
            var y = topY
            while y <= bottom {
                let a = twistAngle(y, f) + strand.phase + .pi / 3
                // only the seams on the near side of the rope are visible
                if cos(a) > 0.15 { run.append(P(x: orbit * w * 1.15 * sin(a), y: y)) } else { flush() }
                y += 10
            }
            flush()
        }
    }

    // ---------- splash ----------

    private func splashShape() -> (rx: Double, spikes: Double) {
        // crown bursts wide on impact, then the puddle calms to a smaller rest
        let burst = CM.easeOutCubic(CM.remap(t, CMTime.impact, CMTime.impact + 0.3))
        let calm = CM.easeInOutQuad(CM.remap(t, CMTime.drainEnd, CMTime.coinLand + 0.4))
        let i = CMTime.intensity(t)
        let rx = CM.lerp(CM.lerp(70, 250, burst) + 70 * i, 205, calm)
        // spikes shoot up on impact, keep churning while the pour keeps hitting, fall back once it has drained
        let up = CM.easeOutCubic(CM.remap(t, CMTime.impact, CMTime.impact + 0.2))
        let down = 1 - CM.easeInQuad(CM.remap(t, CMTime.pourEnd + 0.1, CMTime.drainEnd))
        let churn = (1 + 0.2 * sin(t * (17 + 12 * i)) + 0.12 * sin(t * (29 + 14 * i) + 1)) * CM.lerp(0.65, 1.45, i)
        // the coin's own, smaller splash when it hits
        let coinHit = 85 * sin(.pi * CM.remap(t, CMTime.drainEnd, CMTime.drainEnd + 0.32))
        return (rx, 150 * up * down * churn + coinHit)
    }

    private func drawSplash(_ g: GraphicsContext, _ f: Frame) {
        guard t >= CMTime.impact else { return }
        let (rx, spikes) = splashShape()
        var pts: [P] = []
        let n = 30
        for i in 0...n {
            let u = Double(i) / Double(n) * 2 - 1
            let edge = 1 - u * u
            let dance = sin(t * 7) * 0.35 // crown peaks shift while it churns
            let crown = pow(abs(sin(u * .pi * 1.7 + 0.5 + dance)), 3) * edge
            pts.append(P(x: u * rx, y: ground - 8 - 16 * edge - spikes * crown))
        }
        for i in stride(from: n - 1, through: 1, by: -1) {
            let u = Double(i) / Double(n) * 2 - 1
            pts.append(P(x: u * rx, y: ground + 12 * sqrt(1 - u * u)))
        }
        // colour: the same material as the beam, a lake of night blue lit from within
        let top = pts.map(\.y).min()! - 10
        let e = energy
        let paint = cel
            ? Draw.vertical([(0, e.ice), (0.28, e.blue), (0.31, e.royal), (0.7, e.royal), (0.74, e.deep), (1, e.night)], top, ground + 14)
            : Draw.vertical([e.deep, e.night], top, ground + 14)
        sketch(g, f, pts, closed: true, seed: 50, fill: true, paint: paint, depth: { lakeLight($0, rx, top) })
    }

    private func drawDroplets(_ g: GraphicsContext, _ f: Frame, _ list: [Droplet], _ t0: Double) {
        let dt = t - t0
        guard dt >= 0, dt <= 1.2 else { return }
        let grav = 2000.0
        for d in list {
            let x = d.x0 + d.vx * dt
            let y = d.y0 + d.vy * dt + 0.5 * grav * dt * dt
            if y > ground + 4 && dt > 0.1 { continue } // landed back in the puddle
            let vy = d.vy + grav * dt
            let rot = atan2(vy, d.vx)
            let stretch = 1 + min(0.8, hypot(d.vx, vy) / 1400)
            let r = d.size * 0.7
            sketch(g, f, ellipse(x, y, d.size * stretch, d.size * 0.55, rot, 10), closed: true, seed: d.seed, width: 2.6, fill: true,
                   paint: lit(x, y, r, energy.ice, Int(d.seed) % 3 == 0 ? energy.deep : energy.royal),
                   depth: { gleam($0, x - r * 0.35, y - r * 0.3, r * 0.24, r * 0.18, 0.85) })
        }
    }

    // ---------- the coin ----------

    private func tailY(_ f: Frame) -> Double {
        CM.lerp(f.columnTop - 40, ground - 12, CM.easeInQuad(CM.remap(t, CMTime.pourEnd, CMTime.drainEnd)))
    }

    /// tilt: the flip around its horizontal axis; 0 (or any multiple of pi) is face-on.
    private func coinPose(_ f: Frame) -> (y: Double, tilt: Double, squash: Double) {
        let hitY = ground - (podium ? 16 : 34)
        let restY = ground - 66
        let hitTilt = CMTime.drainEnd * tumble
        // riding down inside the last of the pour, tumbling; it stops at the puddle surface
        if t < CMTime.drainEnd { return (min(tailY(f) + 70, hitY), t * tumble, 0) }
        // bounce: up and back down, the flips slowing so it lands face-on
        let faceOn = (hitTilt / .pi).rounded(.up) * .pi + .pi * 2
        let tilt = CM.lerp(hitTilt, faceOn, CM.easeOutCubic(CM.remap(t, CMTime.drainEnd, CMTime.coinLand)))
        let y = t < CMTime.coinPeak ? CM.lerp(hitY, ground - 260, CM.easeOutCubic(CM.remap(t, CMTime.drainEnd, CMTime.coinPeak)))
            : CM.lerp(ground - 260, restY, CM.easeInQuad(CM.remap(t, CMTime.coinPeak, CMTime.coinLand)))
        let land = CM.remap(t, CMTime.coinLand, CMTime.coinLand + 0.35)
        let squash = t >= CMTime.coinLand ? sin(land * .pi * 2.5) * (1 - land) * 0.22 : 0
        return (y, tilt, squash)
    }

    private func drawCoin(_ g: GraphicsContext, _ f: Frame) {
        guard t >= CMTime.pourEnd else { return }
        if colour {
            drawCloverCoin(g, t: t, ambient: ambient, podium: podium, aspect: f.aspect)
            return
        }
        let (y0, tilt, squash) = coinPose(f)
        let open = max(0.12, abs(cos(tilt))) // 1 = face-on
        let rx = coinR * (1 + squash * 0.9)
        let ry = coinR * open * (1 - squash)
        let y = y0 + coinR * squash // squash keeps its bottom on the puddle
        // thickness peeks out while it's tilted
        if open < 0.92 {
            let off = sin(tilt) * 7
            sketch(g, f, ellipse(0, y + off, rx, ry, 0, 16), closed: true, seed: 120, width: 3, fill: true,
                   paint: Draw.vertical([Warm.goldDeep, Warm.amber], y + off - ry, y + off + ry))
        }
        sketch(g, f, ellipse(0, y, rx, ry, 0, 16), closed: true, seed: 121, fill: true,
               paint: Draw.radial([Warm.goldLight, Warm.gold, Warm.goldDeep], center: CGPoint(x: -rx * 0.3, y: y - ry * 0.35), radius: rx * 1.45),
               depth: { gleam($0, -rx * 0.4, y - ry * 0.5, rx * 0.26, ry * 0.12, 0.8 * open) })
        if open > 0.45 {
            let a = CM.clamp01((open - 0.45) * 2.5)
            sketch(g, f, ellipse(0, y, rx * 0.66, ry * 0.66), closed: true, seed: 122, width: 2.4, alpha: a,
                   paint: Draw.radial([Warm.goldDeep, Warm.gold, Warm.goldLight].map { $0.alpha(a) },
                                      center: CGPoint(x: -rx * 0.3, y: y - ry * 0.35), radius: rx * 1.05))
        }
        // shine ticks once it has landed
        let shine = CM.easeOutBack(CM.remap(t, CMTime.coinLand + 0.1, CMTime.coinLand + 0.4), 2)
        guard shine > 0 else { return }
        for (i, a) in [-0.9, -0.45, 0].enumerated() {
            let ang = -Double.pi / 4 + a
            let r0 = coinR + 16
            let len = 22 * shine * (i == 1 ? 1.3 : 1)
            sketch(g, f, [P(x: cos(ang) * r0, y: y + sin(ang) * r0), P(x: cos(ang) * (r0 + len), y: y + sin(ang) * (r0 + len))],
                   seed: 130 + Double(i), width: 3)
        }
    }

    // ---------- energy ring ----------

    /// Closed outline of a stroke along `line`, fattest at `bias`, sharp at both ends.
    private func taper(_ line: [P], _ maxW: Double, _ bias: Double) -> [P] {
        let n = line.count
        var l: [P] = []
        var r: [P] = []
        for i in 0..<n {
            let a = line[max(0, i - 1)], b = line[min(n - 1, i + 1)]
            let dx = b.x - a.x, dy = b.y - a.y
            let h = hypot(dx, dy)
            let len = h > 0 ? h : 1
            let u = Double(i) / (Double(n) - 1)
            let k = u < bias ? u / bias : (1 - u) / (1 - bias)
            let w = maxW * pow(sin(.pi / 2 * k), 0.8)
            l.append(P(x: line[i].x - dy / len * w, y: line[i].y + dx / len * w))
            r.append(P(x: line[i].x + dy / len * w, y: line[i].y - dx / len * w))
        }
        return l + r.reversed()
    }

    private func ringStrength() -> Double {
        guard t >= CMTime.impact else { return 0 }
        let on = CM.easeOutCubic(CM.remap(t, CMTime.impact, CMTime.impact + 0.18))
        let coin = 0.5 * sin(.pi * CM.remap(t, CMTime.drainEnd, CMTime.drainEnd + 0.4))
        let off = 1 - CM.easeInQuad(CM.remap(t, CMTime.pourEnd, CMTime.drainEnd + 0.2))
        return max(on * off * CM.lerp(0.75, 1.25, CMTime.intensity(t)), coin)
    }

    /// Tapered arcs circling the impact; back halves hide behind the splash, front halves sit over it.
    private func drawEnergyRing(_ g: GraphicsContext, _ f: Frame, front: Bool) {
        let s = ringStrength()
        guard s > 0.02 else { return }
        let rx = splashShape().rx
        // spins faster as the intensity builds; decreasing angle = left to right across the front
        let spin = -(t - CMTime.impact) * (5 + 4 * CMTime.intensity(t))
        let ribbons = [energy.royal, energy.blue, energy.ice, energy.blue, energy.royal, energy.ice]
        for (i, arc) in Choreo.ringArcs.enumerated() {
            let a0 = arc.a0 + spin * (1 + Double(i) * 0.12)
            let isFront = sin(a0 + arc.len / 2) > 0
            if front != isFront { continue }
            let r = rx * arc.r * CM.lerp(0.7, 1, s)
            let line = (0..<17).map { k -> P in
                let a = a0 + arc.len * Double(k) / 16
                return P(x: cos(a) * r, y: ground - 6 + sin(a) * r * 0.22 - 10 * s)
            }
            // colour: ribbons of the beam's energy, the far side sunk towards night blue, lighter along the top edge
            let base = ribbons[i % ribbons.count]
            let c = front ? base : ARGB.mix(base, energy.night, 0.35)
            let top = line.map(\.y).min()! - arc.w * s
            sketch(g, f, taper(line, arc.w * s, 0.35), closed: true, seed: 500 + Double(i), width: 2.4, fill: true,
                   paint: Draw.vertical([ARGB.mix(c, .white, 0.35), c], top, top + arc.w * s * 2))
        }
    }
}
