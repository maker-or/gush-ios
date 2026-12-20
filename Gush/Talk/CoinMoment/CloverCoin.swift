import SwiftUI

/*
 * The clover coin, ported from `android-exploration/.../coin/CloverCoin.kt`: a short cylinder
 * projected orthographically, its face foreshortening as the edge opens. It rides down from
 * above the screen inside the beam's tail, hits the podium, bounces and lands with sparkles.
 * Drawn in the coin moment's design space.
 */

private nonisolated let forest = ARGB(0xFF074C33)
private nonisolated let lime = ARGB(0xFFB8FF10)
private nonisolated let ice = ARGB(0xFFF5FFD6)

private nonisolated let leaf: Path = {
    var p = Path()
    p.move(to: .zero)
    p.addCurve(to: CGPoint(x: -25, y: -42), control1: CGPoint(x: -10, y: -6), control2: CGPoint(x: -32, y: -24))
    p.addCurve(to: CGPoint(x: 0, y: -44), control1: CGPoint(x: -20, y: -56), control2: CGPoint(x: -5, y: -55))
    p.addCurve(to: CGPoint(x: 25, y: -42), control1: CGPoint(x: 7, y: -55), control2: CGPoint(x: 21, y: -55))
    p.addCurve(to: .zero, control1: CGPoint(x: 32, y: -24), control2: CGPoint(x: 10, y: -6))
    return p
}()

nonisolated struct CloverCoinPose {
    let angle: Double
    let roll: Double
    let scale: Double
    let face: Double
    let depth: Double
    let extent: Double
    let rise: Double
}

nonisolated func cloverCoinPose(_ t: Double, aspectHeight: Double, podium: Bool = true) -> CloverCoinPose {
    let hit = CMTime.drainEnd
    let land = CMTime.coinLand
    let flip = CM.easeOutCubic(CM.remap(t, hit, land))
    let rebound = CM.remap(t, land, land + 0.36)
    let wobble = sin(.pi * 2.5 * rebound) * (1 - rebound)
    let angle = t < hit ? 1.47 + (t - hit) * 15 : CM.lerp(1.47, 4 * .pi + 0.73, flip) + 0.18 * wobble
    let roll = CM.lerp(.pi / 2, 0.67, CM.easeInQuad(CM.remap(t, hit, land))) + 0.09 * wobble
    let scale = t < hit ? CM.lerp(0.38, 0.56, CM.easeInQuad(CM.remap(t, CMTime.pourEnd, hit)))
        : CM.lerp(0.56, 1.08, CM.easeOutCubic(CM.remap(t, hit, CMTime.coinPeak)))
    let face = max(0.003, abs(cos(angle)))
    let depth = 32 * abs(sin(angle))
    let extent = (100 * hypot(face * sin(roll), cos(roll)) + depth / 2 * sin(roll)) * scale
    let rise: Double
    if t < hit {
        // Start above the top edge of the screen and ride inside the beam's draining tail core.
        let frameTop = sceneTop(aspectHeight * beamDesign, podium: podium)
        let startTop = min(-560, frameTop - 300) - 40
        let targetY = Choreo.ground - 8 - extent
        let tailStart = CM.lerp(startTop, targetY, CM.easeInQuad(CM.remap(t, CMTime.pourEnd, hit)))
        let coinY = tailStart + min(245, max(0, targetY - tailStart) * 0.65)
        rise = max(0, targetY - coinY)
    } else if t < CMTime.coinPeak {
        rise = 221 * CM.easeOutCubic(CM.remap(t, hit, CMTime.coinPeak))
    } else {
        rise = 221 * (1 - CM.easeInQuad(CM.remap(t, CMTime.coinPeak, land)))
    }
    return CloverCoinPose(angle: angle, roll: roll, scale: scale, face: face, depth: depth, extent: extent, rise: rise)
}

/// `aspect` is the screen's height over its shorter side.
nonisolated func drawCloverCoin(_ g: GraphicsContext, t: Double, ambient: Double, podium: Bool = true, aspect: Double) {
    let land = CMTime.coinLand
    let pose = cloverCoinPose(t, aspectHeight: aspect, podium: podium)
    let face = pose.face
    let depth = pose.depth
    let direction: Double = sin(2 * pose.angle) >= 0 ? 1 : -1
    let y = Choreo.ground - 8 - pose.extent - pose.rise
    var c = g
    c.translateBy(x: 0, y: y)
    c.rotate(by: .radians(pose.roll))
    c.scaleBy(x: pose.scale, y: pose.scale)
    let front = -direction * depth / 2
    let radius = face * 100
    // The side wall joins two elliptical rims along their common tangents.
    let side = Path(ellipseIn: CGRect(x: front - radius, y: -100, width: radius * 2, height: 200))
        .union(Path(ellipseIn: CGRect(x: -front - radius, y: -100, width: radius * 2, height: 200)))
        .union(Path(CGRect(x: -depth / 2, y: -100, width: depth, height: 200)))
    c.fill(side, with: Draw.vertical([forest, ARGB(0xFF47B900), ARGB(0xFF087735), forest], -100, 100))
    let wall = Draw.clipped(c, side)
    for i in 0...14 {
        let a = Double.pi * (Double(i) / 14 - 0.5)
        let x = direction * radius * cos(a)
        let v = 100 * sin(a)
        Draw.line(wall, forest, CGPoint(x: x + front, y: v), CGPoint(x: x - front, y: v), width: 2.4)
    }
    var f = c
    f.translateBy(x: front, y: 0)
    f.scaleBy(x: face, y: 1)
    let o = CGPoint.zero
    Draw.circle(f, forest, 100, o)
    Draw.circle(f, Draw.horizontal([ice, lime, ARGB(0xFF18CD19), forest], -100, 107), 97, o)
    Draw.circle(f, Draw.horizontal([lime, ARGB(0xFF45ED05), ARGB(0xFF00A637)], -90, 95), 92, o)
    Draw.circle(f, ARGB(0xFF087128), 81, o)
    Draw.circle(f, Draw.radial([ARGB(0xFFBDFF00), ARGB(0xFF62EF00), ARGB(0xFF06AF36)], center: CGPoint(x: -42, y: -28), radius: 135), 77, o)
    let emblem = Draw.rotated(f, degrees: -49, pivot: o)
    // The stem and four lobes sit above a dark, offset bevel.
    var stem = Path()
    stem.move(to: .zero)
    stem.addCurve(to: CGPoint(x: -14, y: 65), control1: CGPoint(x: -9, y: 27), control2: CGPoint(x: -27, y: 49))
    stem.addQuadCurve(to: CGPoint(x: 1, y: 60), control: CGPoint(x: -5, y: 71))
    stem.addCurve(to: .zero, control1: CGPoint(x: -16, y: 47), control2: CGPoint(x: 1, y: 22))
    emblem.stroke(stem, with: .color(forest.color), lineWidth: 4)
    emblem.fill(stem, with: .color(lime.color))
    for i in 0...3 {
        let lobe = Draw.rotated(emblem, degrees: 45 + 90 * Double(i), pivot: o)
        Draw.translated(lobe, 0, 4).fill(leaf, with: .color(ARGB(0xFF288E13).color))
        lobe.fill(leaf, with: Draw.vertical([ARGB(0xFFE6FF49), lime], -54, 0))
        lobe.stroke(leaf, with: .color(ARGB(0xFF54AD0C).color), lineWidth: 1.8)
        Draw.circle(lobe, ice.alpha(0.88), 3.4, CGPoint(x: -15, y: -44))
    }
    let sheen = -152 + 306 * CM.remap(t, land + 0.04, land + 0.48)
    let glass = Draw.rotated(Draw.clipped(f, Path(ellipseIn: CGRect(x: -96, y: -96, width: 192, height: 192))), degrees: 13, pivot: o)
    for (x, width) in [(-42.0, 10.0), (-24, 3), (sheen, 18)] {
        Draw.line(glass, ARGB.white.alpha(0.44), CGPoint(x: x, y: -110), CGPoint(x: x, y: 110), width: width)
    }
    let shine = CM.easeOutBack(CM.remap(t, land + 0.08, land + 0.37))
    guard shine > 0 else { return }
    let stars: [(Double, Double, Double)] = [(-111, -66, 17), (-83, -93, 9), (102, 54, 13)]
    let settled = t >= land + 0.37
    for (idx, spec) in stars.enumerated() {
        let (x, v, r) = spec
        let twinkle = settled ? 0.72 + 0.28 * sin(ambient * 4.5 + Double(idx) * 2.1) : 1
        let s = Draw.translated(g, x, y + v)
        let h = r * shine * twinkle
        var star = Path()
        star.move(to: CGPoint(x: 0, y: -h))
        star.addQuadCurve(to: CGPoint(x: h * 0.75, y: 0), control: CGPoint(x: 2, y: -2))
        star.addQuadCurve(to: CGPoint(x: 0, y: h), control: CGPoint(x: 2, y: 2))
        star.addQuadCurve(to: CGPoint(x: -h * 0.75, y: 0), control: CGPoint(x: -2, y: 2))
        star.addQuadCurve(to: CGPoint(x: 0, y: -h), control: CGPoint(x: -2, y: -2))
        s.fill(star, with: .color(ARGB.white.color))
    }
}
