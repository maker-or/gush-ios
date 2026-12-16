import Foundation
import simd

/*
 * The coin moment, line-only, ported from
 * `animation-exploration/src/sketch/main.js` (choreography in
 * `animation-exploration/CHOREOGRAPHY.md`). Keep the two in step: change the
 * sketch, then port the change here.
 *
 * Pour 0.15–0.9 · Splash (keeps pouring, intensity builds) 0.9–1.5 ·
 * Last drop (the coin rides the tail) 1.5–1.9 · Bounce → land 1.9–2.9 · Settled.
 */

typealias CMPoint = SIMD2<Double>

enum CMTime {
    static let pourStart = 0.15
    static let impact = 0.9
    static let pourEnd = 1.5 // keeps pouring onto the splash until here
    static let drainEnd = 1.9 // the tail, with the coin, reaches the puddle
    static let coinPeak = 2.22 // top of the bounce
    static let coinLand = 2.52
    static let total = 3.3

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

    /** 0 → 1 while the pour keeps hitting: everything builds toward the cut-off. */
    static func intensity(_ t: Double) -> Double { CM.easeInQuad(CM.remap(t, impact, pourEnd)) }

    /** How fast the contents stream down: slow at the start, faster as it falls and as intensity builds. */
    static func flowRate(_ t: Double) -> Double {
        if t < pourStart { return 0.2 }
        if t < impact { return CM.lerp(0.2, 1, CM.easeInQuad(CM.remap(t, pourStart, impact))) }
        return 1 + 0.7 * intensity(t)
    }

    /** Distance the contents have travelled: the integral of flowRate. */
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

enum CM {
    static func clamp01(_ v: Double) -> Double { min(1, max(0, v)) }
    static func lerp(_ a: Double, _ b: Double, _ t: Double) -> Double { a + (b - a) * t }
    static func remap(_ v: Double, _ a: Double, _ b: Double) -> Double { b == a ? 0 : clamp01((v - a) / (b - a)) }
    static func easeInQuad(_ t: Double) -> Double { t * t }
    static func easeInCubic(_ t: Double) -> Double { t * t * t }
    static func easeOutCubic(_ t: Double) -> Double { 1 - pow(1 - t, 3) }
    static func easeInOutQuad(_ t: Double) -> Double { t < 0.5 ? 2 * t * t : 1 - pow(-2 * t + 2, 2) / 2 }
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

    static let ink = SIMD4<Float>(29 / 255, 27 / 255, 25 / 255, 1)
    static let paper = SIMD4<Float>(251 / 255, 248 / 255, 242 / 255, 1)

    /** Ink at partial strength, mixed toward the paper (opaque, so overlapping joins don't darken). */
    static func ink(_ alpha: Double, on paper: SIMD4<Float>) -> SIMD4<Float> {
        let a = Float(clamp01(alpha))
        var c = paper + (ink - paper) * a
        c.w = 1
        return c
    }
}

// MARK: - Geometry for the GPU

struct CoinMomentDrawList {
    enum Kind { case stroke, clippedStroke, fillWinding, fillCover, clipToggle }

    struct Command {
        var kind: Kind
        var start: Int
        var count: Int
        var color: SIMD4<Float>
    }

    var verts: [SIMD2<Float>] = []
    var commands: [Command] = []
    var clipping = false
    var paper = CM.paper

    private mutating func push(_ kind: Kind, color: SIMD4<Float>, _ add: (inout [SIMD2<Float>]) -> Void) {
        let start = verts.count
        add(&verts)
        let count = verts.count - start
        guard count > 0 else { return }
        // merge into the previous command when nothing changes between them
        if kind == .stroke || kind == .clippedStroke, var last = commands.last,
           last.kind == kind, last.color == color, last.start + last.count == start {
            last.count += count
            commands[commands.count - 1] = last
            return
        }
        commands.append(Command(kind: kind, start: start, count: count, color: color))
    }

    private static func f(_ p: CMPoint) -> SIMD2<Float> { SIMD2(Float(p.x), Float(p.y)) }

    /** Thick polyline with round joins and caps. */
    mutating func stroke(_ pts: [CMPoint], width: Double, color: SIMD4<Float>) {
        guard pts.count >= 2 else { return }
        let r = width / 2
        push(clipping ? .clippedStroke : .stroke, color: color) { v in
            for i in 0..<(pts.count - 1) {
                let a = pts[i]
                let b = pts[i + 1]
                let d = b - a
                let len = simd_length(d)
                guard len > 1e-6 else { continue }
                let n = CMPoint(-d.y, d.x) / len * r
                let q = [a + n, a - n, b + n, b - n].map(Self.f)
                v += [q[0], q[1], q[2], q[2], q[1], q[3]]
            }
            // round joins: a small disc at every point
            let seg = 6
            for p in pts {
                let c = Self.f(p)
                for k in 0..<seg {
                    let a0 = Double(k) / Double(seg) * .pi * 2
                    let a1 = Double(k + 1) / Double(seg) * .pi * 2
                    v += [c, Self.f(p + CMPoint(cos(a0), sin(a0)) * r), Self.f(p + CMPoint(cos(a1), sin(a1)) * r)]
                }
            }
        }
    }

    /** Paper fill of any closed outline (non-zero winding, through the stencil). */
    mutating func fill(_ pts: [CMPoint]) {
        guard pts.count >= 3 else { return }
        push(.fillWinding, color: paper) { v in
            let p0 = Self.f(pts[0])
            for i in 1..<(pts.count - 1) { v += [p0, Self.f(pts[i]), Self.f(pts[i + 1])] }
        }
        push(.fillCover, color: paper) { v in v += Self.box(pts) }
    }

    /** Toggle the clip region (call once to start clipping to `pts`, again with the same points to stop). */
    mutating func toggleClip(_ pts: [CMPoint]) {
        guard pts.count >= 3 else { return }
        push(.clipToggle, color: paper) { v in
            let p0 = Self.f(pts[0])
            for i in 1..<(pts.count - 1) { v += [p0, Self.f(pts[i]), Self.f(pts[i + 1])] }
        }
        clipping.toggle()
    }

    private static func box(_ pts: [CMPoint]) -> [SIMD2<Float>] {
        var lo = pts[0]
        var hi = pts[0]
        for p in pts {
            lo = simd_min(lo, p)
            hi = simd_max(hi, p)
        }
        let a = f(lo - 4)
        let b = f(hi + 4)
        let c = SIMD2(b.x, a.y)
        let d = SIMD2(a.x, b.y)
        return [a, c, b, a, b, d]
    }
}

// MARK: - Static choreography data

private struct Droplet {
    let x0, y0, vx, vy, size, seed: Double

    static func fan(seed: Double, count: Int, origin: CMPoint, spread: (Double, Double), speed: (Double, Double)) -> [Droplet] {
        (0..<count).map { i in
            let d = Double(i)
            let a = CM.lerp(spread.0, spread.1, d / Double(count - 1)) + (CM.hash(d, seed) - 0.5) * 0.3
            let sp = CM.lerp(speed.0, speed.1, CM.hash(d + 9, seed))
            return Droplet(
                x0: origin.x + cos(a) * 40, y0: origin.y,
                vx: cos(a) * sp, vy: sin(a) * sp,
                size: CM.lerp(10, 18, CM.hash(d + 3, seed)), seed: seed + d
            )
        }
    }
}

private struct Boom { let t0, size, seed: Double }

private enum Choreo {
    static let ground = 230.0
    static let impactDroplets = Droplet.fan(seed: 60, count: 10, origin: CMPoint(0, ground - 20), spread: (-2.85, -0.3), speed: (520, 820))
    static let coinHitDroplets = Droplet.fan(seed: 300, count: 7, origin: CMPoint(0, ground - 25), spread: (-2.6, -0.55), speed: (380, 620))

    /** Sprays come faster, bigger and further as the intensity builds. */
    static let sprays: [(t0: Double, list: [Droplet])] = {
        var out: [(Double, [Droplet])] = []
        var t0 = CMTime.impact + 0.14
        while t0 < CMTime.pourEnd + 0.05 {
            let i = CMTime.intensity(t0)
            let boost = 1 + 0.5 * i
            let list = Droplet.fan(
                seed: 200 + Double(out.count) * 13, count: 3 + Int((5 * i).rounded()),
                origin: CMPoint(0, ground - 20), spread: (-2.8, -0.35), speed: (380 * boost, 640 * boost)
            )
            out.append((t0, list))
            t0 += CM.lerp(0.14, 0.06, i)
        }
        return out
    }()

    /** One big boom on impact, smaller ones thumping faster as it builds, a small one for the coin. */
    static let booms: [Boom] = {
        var out = [Boom(t0: CMTime.impact, size: 1, seed: 0)]
        var t0 = CMTime.impact + 0.22
        var k = 1.0
        while t0 < CMTime.pourEnd {
            out.append(Boom(t0: t0, size: CM.lerp(0.55, 0.85, CMTime.intensity(t0)), seed: k))
            t0 += CM.lerp(0.22, 0.12, CMTime.intensity(t0))
            k += 1
        }
        out.append(Boom(t0: CMTime.drainEnd, size: 0.5, seed: 99))
        return out
    }()

    static let ringArcs: [(r: Double, a0: Double, len: Double, w: Double)] = [
        (1.0, 0.2, 2.6, 18), (1.14, 2.6, 2.2, 13), (0.88, 4.4, 2.0, 11),
        (1.24, 1.3, 1.7, 9), (1.06, 3.7, 2.6, 15), (0.95, 5.6, 1.4, 8),
    ]

    static let strands: [(r: Double, phase: Double)] = [(0.5, 0), (0.36, .pi * 2 / 3), (0.43, .pi * 4 / 3)]
}

// MARK: - Scene

struct CoinMomentScene {
    let t: Double
    let ambient: Double
    let space: Bool
    let paper: SIMD4<Float>
    let viewSize: CMPoint
    var list = CoinMomentDrawList()

    private let design = 760.0 // square design space, origin at centre
    private let ground = Choreo.ground
    private let columnW = 80.0
    private let coinR = 58.0
    private let tumble = 15.0 // rad/s while the coin falls with the tail
    private let twist = Double.pi * 2 / 380 // one full turn per 380 of pour
    private let orbit = 0.5
    private let flow: Double
    private let boil: Double
    private let columnTop: Double
    private let headStart: Double

    let scale: Double
    let offset: CMPoint

    /** `shake: false` keeps the camera still (Reduce Motion). */
    init(t: Double, ambient: Double, space: Bool, shake: Bool = true,
         paper: SIMD4<Float> = CM.paper, viewSize: CMPoint) {
        self.t = t
        self.ambient = ambient
        self.space = space
        self.paper = paper
        self.viewSize = viewSize
        list.paper = paper
        flow = CMTime.flowDist(t)
        boil = floor(ambient * 8)
        scale = min(viewSize.x, viewSize.y) / design
        // a phone is taller than the square design: start the pour just above the real top edge
        let frameTop = -(viewSize.y / 2) / scale
        headStart = min(-500, frameTop - 120)
        columnTop = min(-560, frameTop - 180)
        let s = shake ? Self.shake(t) : 0
        offset = CMPoint(
            viewSize.x / 2 + sin(ambient * 90) * s * scale,
            viewSize.y / 2 + cos(ambient * 113) * s * scale
        )
    }

    mutating func build() {
        drawColumn()
        if t < CMTime.drainEnd { drawCoin() } // inside the tail while it falls
        drawBooms(front: false)
        drawEnergyRing(front: false)
        drawSplash()
        drawEnergyRing(front: true)
        drawBooms(front: true)
        drawRipples()
        drawDroplets(Choreo.impactDroplets, from: CMTime.impact)
        for spray in Choreo.sprays { drawDroplets(spray.list, from: spray.t0) }
        drawDroplets(Choreo.coinHitDroplets, from: CMTime.drainEnd)
        if t >= CMTime.drainEnd { drawCoin() } // after the hit it sits in front of the puddle
    }

    private static func shake(_ t: Double) -> Double {
        let T = CMTime.self
        if t >= T.impact, t < T.impact + 0.16 { return (1 - CM.remap(t, T.impact, T.impact + 0.16)) * 7 }
        if t >= T.impact, t < T.pourEnd { return CM.lerp(1, 5, T.intensity(t)) }
        if t >= T.drainEnd, t < T.drainEnd + 0.12 { return (1 - CM.remap(t, T.drainEnd, T.drainEnd + 0.12)) * 4 }
        if t >= T.coinLand, t < T.coinLand + 0.1 { return (1 - CM.remap(t, T.coinLand, T.coinLand + 0.1)) * 3 }
        return 0
    }

    // MARK: hand-drawn line

    private func jit(_ i: Double, _ seed: Double) -> Double { (CM.hash(i + seed * 17.3, boil) - 0.5) * 2 * 1.7 }

    /** Hand-drawn line through points: boiling jitter + smoothed corners. */
    private mutating func sketch(_ points: [CMPoint], closed: Bool = false, seed: Double = 0, width: Double = 3.2, fill: Bool = false, alpha: Double = 1) {
        let n = points.count
        guard n >= 2 else { return }
        var p = points
        for i in 0..<n {
            p[i] += CMPoint(jit(Double(i * 2), seed), jit(Double(i * 2 + 1), seed))
        }
        func mid(_ a: CMPoint, _ b: CMPoint) -> CMPoint { (a + b) / 2 }
        var path: [CMPoint] = []
        func quad(from a: CMPoint, control c: CMPoint, to b: CMPoint) {
            for k in 1...3 {
                let u = Double(k) / 3
                let v = 1 - u
                path.append(a * (v * v) + c * (2 * v * u) + b * (u * u))
            }
        }
        if closed {
            var cur = mid(p[n - 1], p[0])
            path.append(cur)
            for i in 0..<n {
                let next = mid(p[i], p[(i + 1) % n])
                quad(from: cur, control: p[i], to: next)
                cur = next
            }
        } else {
            var cur = p[0]
            path.append(cur)
            if n > 2 {
                for i in 1..<(n - 1) {
                    let next = mid(p[i], p[i + 1])
                    quad(from: cur, control: p[i], to: next)
                    cur = next
                }
            }
            path.append(p[n - 1])
        }
        if fill { list.fill(path) }
        list.stroke(path, width: width, color: CM.ink(alpha, on: paper))
    }

    private func ellipse(_ cx: Double, _ cy: Double, _ rx: Double, _ ry: Double, rot: Double = 0, count: Int = 14) -> [CMPoint] {
        let c = cos(rot)
        let s = sin(rot)
        return (0..<count).map { i in
            let a = Double(i) / Double(count) * .pi * 2
            let x = cos(a) * rx
            let y = sin(a) * ry
            return CMPoint(cx + x * c - y * s, cy + x * s + y * c)
        }
    }

    // MARK: pour

    private func tailY() -> Double {
        CM.lerp(columnTop - 40, ground - 12, CM.easeInQuad(CM.remap(t, CMTime.pourEnd, CMTime.drainEnd)))
    }

    private func twistAngle(_ y: Double) -> Double { (y - flow * 820) * twist }

    /** Space: a rope of three strands twisting; the outline is the outermost strand at each height. */
    private func ropeEdge(_ y: Double, _ side: Double, _ w: Double) -> Double {
        if !space { return waterEdge(y, side, w) }
        let a = twistAngle(y)
        var edge = 0.0
        for s in Choreo.strands {
            edge = max(edge, side * orbit * w * sin(a + s.phase) + s.r * w)
        }
        return side * edge + 6 * sin(y * 0.011 + t * 1.3)
    }

    /** Water: one stream with soft swellings running down both sides together. */
    private func waterEdge(_ y: Double, _ side: Double, _ w: Double) -> Double {
        let d = y - flow * 760
        let swell = 0.09 * sin(d * 0.024) + 0.05 * sin(d * 0.061 + 1.3)
        let lean = 5 * sin(y * 0.008 + t * 2)
        return side * w * (0.86 + swell) + lean
    }

    private mutating func drawColumn() {
        let T = CMTime.self
        guard t >= T.pourStart, t <= T.drainEnd else { return }
        // starts slow just above the frame, then accelerates hard
        let headY = CM.lerp(headStart, ground - 12, CM.easeInCubic(CM.remap(t, T.pourStart, T.impact)))
        let topY = tailY()
        guard headY - topY >= 6 else { return }
        // falling fast stretches it thinner; once it's hitting, it swells as the intensity builds
        let w = t < T.impact
            ? columnW * CM.lerp(1, 0.82, CM.easeInQuad(CM.remap(t, T.pourStart, T.impact)))
            : columnW * CM.lerp(0.82, 1.1, T.intensity(t))

        let bottom = t < T.impact ? headY - 18 : headY
        var left: [CMPoint] = []
        var right: [CMPoint] = []
        var y = topY
        while y < bottom {
            left.append(CMPoint(ropeEdge(y, -1, w), y))
            right.append(CMPoint(ropeEdge(y, 1, w), y))
            y += 12
        }
        left.append(CMPoint(ropeEdge(bottom, -1, w), bottom))
        right.append(CMPoint(ropeEdge(bottom, 1, w), bottom))

        // contents flowing down inside, clipped to the silhouette
        let clip = left + [CMPoint(left.last!.x, headY + 30), CMPoint(right.last!.x, headY + 30)] + right.reversed()
        list.toggleClip(clip)
        if space { drawSpaceInside(w: w, topY: topY, headY: headY) } else { drawWaterInside(w: w, topY: topY, headY: headY) }
        drawRopeSeams(w: w, topY: topY, bottom: bottom)
        list.toggleClip(clip)

        sketch(left, seed: 41)
        sketch(right, seed: 40)

        if t < T.impact {
            let xl = ropeEdge(bottom, -1, w)
            let xr = ropeEdge(bottom, 1, w)
            let front = (0...10).map { i -> CMPoint in
                let u = Double(i) / 10
                return CMPoint(CM.lerp(xl, xr, u), bottom + 22 * sin(.pi * u) + 5 * sin(u * 13 + t * 20))
            }
            sketch(front, seed: 42)
        }
    }

    private mutating func drawRopeSeams(w: Double, topY: Double, bottom: Double) {
        guard space else { return } // water has no strands
        for k in 0..<Choreo.strands.count {
            var run: [CMPoint] = []
            var y = topY
            while y <= bottom {
                let a = twistAngle(y) + Choreo.strands[k].phase + .pi / 3
                if cos(a) > 0.15 {
                    run.append(CMPoint(orbit * w * 1.15 * sin(a), y))
                } else {
                    if run.count > 2 { sketch(run, seed: 70 + Double(k), width: 2.2, alpha: 0.75) }
                    run = []
                }
                y += 10
            }
            if run.count > 2 { sketch(run, seed: 70 + Double(k), width: 2.2, alpha: 0.75) }
        }
    }

    private mutating func drawWaterInside(w: Double, topY: Double, headY: Double) {
        for k in 0..<10 {
            let kd = Double(k)
            let y = columnTop - 60 + CM.mod(kd * 150 + flow * 760, 1500)
            guard y >= topY - 30, y <= headY + 30 else { continue }
            var band: [CMPoint] = []
            var x = -w + 4
            while x <= w - 4 {
                band.append(CMPoint(x, y + 15 * sin(x * 0.09 + kd * 2) + 8 * sin(x * 0.23 + kd)))
                x += 8
            }
            sketch(band, seed: 10 + kd, width: 2.8)
        }
        let xs = [-36.0, 28, -6, 44]
        for k in 0..<4 {
            let y = columnTop + CM.mod(Double(k) * 370 + flow * 900, 1500)
            sketch(ellipse(xs[k] * (w / columnW), y, 9, 7, rot: 0.4, count: 8), closed: true, seed: 30 + Double(k), width: 2.6)
        }
    }

    private mutating func drawSpaceInside(w: Double, topY: Double, headY: Double) {
        let layers: [(count: Int, speed: Double, star: Bool, size: Double)] = [
            (12, 500, false, 3.5), (7, 820, true, 12), (4, 1150, true, 22),
        ]
        for (li, layer) in layers.enumerated() {
            let l = Double(li)
            for k in 0..<layer.count {
                let kd = Double(k)
                let y = columnTop - 60 + CM.mod(CM.hash(kd, l + 1) * 1500 + flow * layer.speed, 1500)
                guard y >= topY - 20, y <= headY + 20 else { continue }
                let x = CM.lerp(-w + 10, w - 10, CM.hash(kd, l + 7))
                let seed = 300 + l * 20 + kd
                if !layer.star {
                    sketch(ellipse(x, y, layer.size, layer.size, count: 6), closed: true, seed: seed, width: 2.2)
                    continue
                }
                let r = layer.size * (0.75 + 0.25 * sin(t * 9 + kd * 2.3))
                let pts = (0..<8).map { i -> CMPoint in
                    let a = Double(i) / 8 * .pi * 2 - .pi / 2
                    let rr = i % 2 == 0 ? r : r * 0.3
                    return CMPoint(x + cos(a) * rr, y + sin(a) * rr)
                }
                sketch(pts, closed: true, seed: seed, width: 2.4)
            }
        }
        for k in 0..<3 {
            let y = columnTop + CM.mod(Double(k) * 520 + flow * 1400, 1500)
            guard y >= topY, y <= headY else { continue }
            let x = CM.lerp(-w * 0.6, w * 0.6, CM.hash(Double(k), 40))
            sketch([CMPoint(x, y), CMPoint(x, y + 46)], seed: 360 + Double(k), width: 2)
        }
    }

    // MARK: splash

    private func splashShape() -> (rx: Double, spikes: Double) {
        let T = CMTime.self
        let burst = CM.easeOutCubic(CM.remap(t, T.impact, T.impact + 0.3))
        let calm = CM.easeInOutQuad(CM.remap(t, T.drainEnd, T.coinLand + 0.4))
        let i = T.intensity(t)
        let rx = CM.lerp(CM.lerp(70, 250, burst) + 70 * i, 205, calm)
        let up = CM.easeOutCubic(CM.remap(t, T.impact, T.impact + 0.2))
        let down = 1 - CM.easeInQuad(CM.remap(t, T.pourEnd + 0.1, T.drainEnd))
        let wobble = 1 + 0.2 * sin(t * (17 + 12 * i)) + 0.12 * sin(t * (29 + 14 * i) + 1)
        let churn = wobble * CM.lerp(0.65, 1.45, i)
        let coinHit = 85 * sin(.pi * CM.remap(t, T.drainEnd, T.drainEnd + 0.32))
        return (rx, 150 * up * down * churn + coinHit)
    }

    private mutating func drawSplash() {
        guard t >= CMTime.impact else { return }
        let (rx, spikes) = splashShape()
        var pts: [CMPoint] = []
        let n = 30
        for i in 0...n {
            let u = Double(i) / Double(n) * 2 - 1
            let edge = 1 - u * u
            let dance = sin(t * 7) * 0.35
            let crown = pow(abs(sin(u * .pi * 1.7 + 0.5 + dance)), 3) * edge
            pts.append(CMPoint(u * rx, ground - 8 - 16 * edge - spikes * crown))
        }
        for i in stride(from: n - 1, to: 0, by: -1) {
            let u = Double(i) / Double(n) * 2 - 1
            pts.append(CMPoint(u * rx, ground + 12 * sqrt(1 - u * u)))
        }
        sketch(pts, closed: true, seed: 50, fill: true)
    }

    private mutating func drawDroplets(_ drops: [Droplet], from t0: Double) {
        let dt = t - t0
        guard dt >= 0, dt <= 1.2 else { return }
        let g = 2000.0
        for d in drops {
            let x = d.x0 + d.vx * dt
            let y = d.y0 + d.vy * dt + 0.5 * g * dt * dt
            if y > ground + 4, dt > 0.1 { continue }
            let vy = d.vy + g * dt
            let stretch = 1 + min(0.8, hypot(d.vx, vy) / 1400)
            sketch(ellipse(x, y, d.size * stretch, d.size * 0.55, rot: atan2(vy, d.vx), count: 10),
                   closed: true, seed: d.seed, width: 2.6, fill: true)
        }
    }

    private mutating func drawRipples() {
        for (t0, seed) in [(CMTime.drainEnd, 140.0), (CMTime.coinLand, 142), (CMTime.coinLand + 0.18, 144)] {
            let u = CM.remap(t, t0, t0 + 0.9)
            guard u > 0, u < 1 else { continue }
            let rx = CM.lerp(40, 185, CM.easeOutCubic(u))
            sketch(ellipse(0, ground - 4, rx, rx * 0.11, count: 18), closed: true, seed: seed, width: 2.4, alpha: 1 - u)
        }
    }

    // MARK: energy ring

    /** Closed outline of a stroke along `line`, fattest at `bias`, sharp at both ends. */
    private func taper(_ line: [CMPoint], _ maxW: Double, _ bias: Double) -> [CMPoint] {
        let n = line.count
        var l: [CMPoint] = []
        var r: [CMPoint] = []
        for i in 0..<n {
            let d = line[min(n - 1, i + 1)] - line[max(0, i - 1)]
            let len = max(simd_length(d), 1e-6)
            let u = Double(i) / Double(n - 1)
            let k = u < bias ? u / bias : (1 - u) / (1 - bias)
            let w = maxW * pow(sin(.pi / 2 * k), 0.8)
            let nrm = CMPoint(-d.y, d.x) / len * w
            l.append(line[i] + nrm)
            r.append(line[i] - nrm)
        }
        return l + r.reversed()
    }

    private func ringStrength() -> Double {
        let T = CMTime.self
        guard t >= T.impact else { return 0 }
        let on = CM.easeOutCubic(CM.remap(t, T.impact, T.impact + 0.18))
        let coin = 0.5 * sin(.pi * CM.remap(t, T.drainEnd, T.drainEnd + 0.4))
        let off = 1 - CM.easeInQuad(CM.remap(t, T.pourEnd, T.drainEnd + 0.2))
        return max(on * off * CM.lerp(0.75, 1.25, T.intensity(t)), coin)
    }

    private mutating func drawEnergyRing(front: Bool) {
        let s = ringStrength()
        guard s > 0.02 else { return }
        let rx = splashShape().rx
        let spin = -(t - CMTime.impact) * (5 + 4 * CMTime.intensity(t))
        for (i, arc) in Choreo.ringArcs.enumerated() {
            let a0 = arc.a0 + spin * (1 + Double(i) * 0.12)
            guard (sin(a0 + arc.len / 2) > 0) == front else { continue }
            let r = rx * arc.r * CM.lerp(0.7, 1, s)
            let line = (0...16).map { k -> CMPoint in
                let a = a0 + arc.len * Double(k) / 16
                return CMPoint(cos(a) * r, ground - 6 + sin(a) * r * 0.22 - 10 * s)
            }
            sketch(taper(line, arc.w * s, 0.35), closed: true, seed: 500 + Double(i), width: 2.4, fill: true)
        }
    }

    // MARK: sonic booms

    private mutating func dashedArc(_ rx: Double, _ ry: Double, _ a0: Double, _ a1: Double, dashes: Int, seed: Double, width: Double, alpha: Double) {
        let step = (a1 - a0) / Double(dashes)
        for d in 0..<dashes {
            let s0 = a0 + step * (Double(d) + 0.12)
            let s1 = a0 + step * (Double(d) + 0.88)
            let pts = (0...5).map { k -> CMPoint in
                let a = CM.lerp(s0, s1, Double(k) / 5)
                return CMPoint(cos(a) * rx, ground - 4 + sin(a) * ry)
            }
            sketch(pts, seed: seed + Double(d), width: width, alpha: alpha)
        }
    }

    private mutating func drawBooms(front: Bool) {
        for b in Choreo.booms {
            let u = (t - b.t0) / 0.34
            guard u >= 0, u <= 1 else { continue }
            let r = CM.lerp(110, 400, CM.easeOutCubic(u)) * b.size
            let fade = 1 - u
            let width = CM.lerp(3.4, 1.2, u)
            let seed = 800 + b.seed * 20
            let (a0, a1) = front ? (0.0, Double.pi) : (Double.pi, Double.pi * 2)
            dashedArc(r, r * 0.2, a0, a1, dashes: 7, seed: seed, width: width, alpha: fade)
            dashedArc(r * 0.86, r * 0.86 * 0.2, a0, a1, dashes: 6, seed: seed + 9, width: width * 0.6, alpha: fade * 0.7)
            if front {
                dashedArc(r * 0.92, r * 0.75, .pi, .pi * 2, dashes: 8, seed: seed + 15, width: width, alpha: fade * 0.85)
            }
        }
    }

    // MARK: coin

    private func coinPose() -> (y: Double, tilt: Double, squash: Double) {
        let T = CMTime.self
        let hitTilt = T.drainEnd * tumble
        // rides the tail down, stopping at the puddle surface where the hit picks it up
        if t < T.drainEnd { return (min(tailY() + 70, ground - 34), t * tumble, 0) }
        let faceOn = ceil(hitTilt / .pi) * .pi + .pi * 2
        let tilt = CM.lerp(hitTilt, faceOn, CM.easeOutCubic(CM.remap(t, T.drainEnd, T.coinLand)))
        let y = t < T.coinPeak
            ? CM.lerp(ground - 34, ground - 260, CM.easeOutCubic(CM.remap(t, T.drainEnd, T.coinPeak)))
            : CM.lerp(ground - 260, ground - 66, CM.easeInQuad(CM.remap(t, T.coinPeak, T.coinLand)))
        let land = CM.remap(t, T.coinLand, T.coinLand + 0.35)
        let squash = t >= T.coinLand ? sin(land * .pi * 2.5) * (1 - land) * 0.22 : 0
        return (y, tilt, squash)
    }

    private mutating func drawCoin() {
        guard t >= CMTime.pourEnd else { return }
        let pose = coinPose()
        let open = max(0.12, abs(cos(pose.tilt)))
        let rx = coinR * (1 + pose.squash * 0.9)
        let ry = coinR * open * (1 - pose.squash)
        let y = pose.y + coinR * pose.squash
        if open < 0.92 {
            sketch(ellipse(0, y + sin(pose.tilt) * 7, rx, ry, count: 16), closed: true, seed: 120, width: 3, fill: true)
        }
        sketch(ellipse(0, y, rx, ry, count: 16), closed: true, seed: 121, fill: true)
        if open > 0.45 {
            sketch(ellipse(0, y, rx * 0.66, ry * 0.66), closed: true, seed: 122, width: 2.4, alpha: CM.clamp01((open - 0.45) * 2.5))
        }
        let shine = CM.easeOutBack(CM.remap(t, CMTime.coinLand + 0.1, CMTime.coinLand + 0.4), 2)
        guard shine > 0 else { return }
        for (i, a) in [-0.9, -0.45, 0].enumerated() {
            let ang = -Double.pi / 4 + a
            let r0 = coinR + 16
            let len = 22 * shine * (i == 1 ? 1.3 : 1)
            sketch([
                CMPoint(cos(ang) * r0, y + sin(ang) * r0),
                CMPoint(cos(ang) * (r0 + len), y + sin(ang) * (r0 + len)),
            ], seed: 130 + Double(i), width: 3)
        }
    }
}
