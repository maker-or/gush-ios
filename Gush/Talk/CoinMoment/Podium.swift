import SwiftUI

/*
 * The two-tier pink podium and its sky, ported from `android-exploration/.../coin/Podium.kt`.
 * Drawn in screen points (not design space); the beam, coin and clouds use the centre of the
 * podium's top as their ground.
 */

nonisolated let podiumY = 0.68

nonisolated func sceneTop(_ height: Double, podium: Bool) -> Double {
    podium ? Choreo.ground - 8 - height * podiumY : -height / 2
}

private nonisolated func tier(_ g: GraphicsContext, center: Double, y: Double, width: Double, height: Double, upper: Bool) {
    let left = center - width / 2
    let ry = width * 0.092
    // the front of the tier: down the left, round the bottom of the lower face, up the right
    var body = Path()
    body.move(to: CGPoint(x: left, y: y))
    body.addLine(to: CGPoint(x: left, y: y + height))
    let steps = 48
    for i in 0...steps {
        let a = Double.pi - Double.pi * Double(i) / Double(steps) // 180° → 0°, through the bottom
        body.addLine(to: CGPoint(x: center + cos(a) * width / 2, y: y + height + sin(a) * ry))
    }
    body.addLine(to: CGPoint(x: left + width, y: y))
    body.closeSubpath()
    g.fill(body, with: .color(ARGB(0xFFCA0056).color))
    let inside = Draw.clipped(g, body)
    let gleam = ARGB(0xFFFF4388)
    func shine(_ x: Double, _ band: Double) {
        let a = left + x * width
        let b = a + band * width
        let bottom = y + height + ry
        let slant = (bottom - y) * 0.35
        var p = Path()
        p.move(to: CGPoint(x: a, y: y))
        p.addLine(to: CGPoint(x: b, y: y))
        p.addLine(to: CGPoint(x: b - slant, y: bottom))
        p.addLine(to: CGPoint(x: a - slant, y: bottom))
        p.closeSubpath()
        inside.fill(p, with: .color(gleam.color))
    }
    shine(0.28, 0.015)
    shine(0.31, 0.116)
    shine(0.448, 0.018)
    shine(0.59, 0.045)
    shine(0.666, 0.245)
    let face = CGRect(x: left, y: y - ry, width: width, height: ry * 2)
    g.fill(Path(ellipseIn: face.offsetBy(dx: 0, dy: 2)), with: .color(ARGB(0xFFFF9BC2).color))
    g.fill(Path(ellipseIn: face), with: .color(ARGB(0xFFFF4287).color))
    if upper {
        g.fill(Path(ellipseIn: CGRect(x: face.minX + width * 0.109, y: face.minY + ry * 0.29, width: width * 0.782, height: ry * 1.37)),
               with: .color(ARGB(0xFFFF96BB).color))
    }
}

/// The sky, the podium and the coin's shadow on it. `size` is the whole screen.
nonisolated func drawPodium(_ g: GraphicsContext, size: CGSize, t: Double, shake: CGPoint = .zero) {
    let w = Double(size.width), h = Double(size.height)
    let minDim = min(w, h)
    let cx = w / 2
    let y = h * podiumY
    let top = CGPoint(x: cx, y: y)
    // Split the extra height between the two tiers to keep the base in place.
    let step = min(w * 0.135, h * 0.09) + h * 0.015
    let base = y + step
    g.fill(Path(CGRect(origin: .zero, size: size)),
           with: Draw.vertical([(0, .white), (0.4, ARGB(0xFFE1F4FF)), (1, ARGB(0xFF83CAFA))], 0, h))
    let s = Draw.translated(g, shake.x, shake.y)
    let shadow = CGPoint(x: cx, y: base + step + w * 0.018)
    let floor = Draw.scaled(s, 1, 0.23, pivot: shadow)
    let radius = w * 0.47
    Draw.circle(floor, Draw.radial([(0, ARGB(0x554764AD)), (0.73, ARGB(0x454764AD)), (1, ARGB(0x004764AD))],
                                   center: shadow, radius: radius), radius, shadow)
    tier(s, center: cx, y: base, width: w * 0.81, height: step, upper: false)
    s.fill(Path(ellipseIn: CGRect(x: w * 0.18, y: base - w * 0.079, width: w * 0.64, height: w * 0.124)), with: .color(ARGB(0xFF890044).color))
    tier(s, center: cx, y: y, width: w * 0.60, height: step - w * 0.022, upper: true)
    guard t >= CMTime.pourEnd else { return }
    let pose = cloverCoinPose(t, aspectHeight: h / minDim)
    guard pose.rise < 320 else { return }
    let unit = minDim / beamDesign
    let hNorm = min(1.45, max(0, pose.rise / 221))
    let hClamped = min(1, max(0, pose.rise / 221))
    let hEase = 1 - (1 - hClamped) * (1 - hClamped)
    // Closer to the podium -> larger surface area; higher in the air -> smaller, fainter umbra.
    let areaScale = CM.lerp(1, 0.36, hEase) * (1 - 0.35 * CM.remap(pose.rise, 221, 320))
    let heightFade = CM.lerp(1, 0.30, hEase) * (1 - CM.remap(pose.rise, 221, 320))
    // 3D projection of the spinning, tilting coin onto the podium plane.
    let projHalfW = pose.scale * (hypot(pose.face * 100 * cos(pose.roll), 100 * sin(pose.roll)) + 0.5 * pose.depth * abs(cos(pose.roll)))
    let flatness = abs(sin(pose.angle))
    let depthBase = CM.lerp(6.8, 17.5, flatness) * pose.scale
    let spinDensity = CM.lerp(0.80, 1, 0.55 * pose.face + 0.45 * flatness)
    let penAlpha = heightFade * spinDensity
    if penAlpha > 0.005 {
        let c = CGPoint(x: top.x + 9 * hNorm * unit, y: top.y + (1.2 + 1.4 * hNorm) * unit)
        let rx = max(1, projHalfW * 1.02 * areaScale * unit)
        let ry = max(1, depthBase * areaScale * unit)
        let tone = ARGB(0xFF4D0024)
        Draw.circle(Draw.scaled(s, 1, ry / rx, pivot: c),
                    Draw.radial([(0, tone.alpha(0.36 * penAlpha)), (0.55, tone.alpha(0.17 * penAlpha)), (1, .transparent)], center: c, radius: rx),
                    rx, c)
    }
    let contact = (1 - CM.easeOutCubic(min(1, max(0, pose.rise / 85)))) * spinDensity
    if contact > 0.005 {
        let c = CGPoint(x: top.x + 2 * hNorm * unit, y: top.y + 0.8 * unit)
        let crx = max(1, projHalfW * 0.78 * areaScale * unit)
        let cry = max(1, depthBase * 0.58 * areaScale * unit)
        let tone = ARGB(0xFF290012)
        Draw.circle(Draw.scaled(s, 1, cry / crx, pivot: c),
                    Draw.radial([(0, tone.alpha(0.38 * contact)), (0.58, tone.alpha(0.15 * contact)), (1, .transparent)], center: c, radius: crx),
                    crx, c)
    }
}
