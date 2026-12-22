import SwiftUI

nonisolated struct ChestScene {
    let motion: ChestMotion
    let origin: CGPoint

    func draw(_ context: GraphicsContext, size: CGSize) {
        let p = motion.pose
        let reduced = motion.reduced
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let edge = min(size.width, size.height)
        let width = edge * 0.56
        let t = reduced ? 1 : p.travel
        let u = 1 - t
        let controlX = (origin.x + center.x) / 2 + size.width * 0.10
        let controlY = min(origin.y, center.y) - size.height * 0.11
        let x = u * u * origin.x + 2 * u * t * controlX + t * t * center.x
        let y = u * u * origin.y + 2 * u * t * controlY + t * t * center.y
        let exit = reduced ? 0 : p.exit
        let drop = width * 0.95 * exit * exit
        let openDrop = CM.clamp01(p.lid / 1.82) * 26
        let actualWidth = CM.lerp(ChestRenderer.homeWidth, width, p.scale) * (1 - 0.48 * exit)
        context.drawLayer { layer in
            var sky = layer
            sky.opacity = p.travel
            let sunlight = ShaderLibrary.chestSunlight(
                .float2(size), .float(Float(motion.ambient)), .float(Float(p.glow)))
            sky.fill(Path(CGRect(origin: .zero, size: size)), with: .style(sunlight))
            ChestSky.wallpaper(sky, size: size, time: motion.ambient, glow: p.glow)
            sky.translateBy(x: center.x, y: center.y)
            floor(sky, p, width)
            if p.ring > 0 && p.ring < 1 {
                let r = width * (0.48 + 0.88 * p.ring)
                let path = Path(ellipseIn: CGRect(x: -r, y: -width * 0.06 - r, width: r * 2, height: r * 2))
                sky.stroke(
                    path, with: .color(ARGB(0xffff_c83d).alpha(0.55 * pow(1 - p.ring, 2)).color),
                    lineWidth: 9 * (1 - p.ring) + 2)
            }
            if p.exit < 1 {
                var chest = layer
                chest.opacity = reduced ? p.travel * (1 - p.exit) : 1 - exit * exit
                chest.translateBy(x: x, y: y + drop + openDrop * actualWidth / 1000)
                chest.drawLayer { g in
                    ChestRenderer(p, time: motion.ambient, flat: t == 0).draw(g, width: actualWidth)
                }
            }
            ChestSky.particles(sky, p, width: width, dust: motion.dust)
            if p.focus > 0 {
                layer.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.white.opacity(p.focus * 0.24)))
            }
        }
    }

    private func floor(_ g: GraphicsContext, _ p: ChestMotion.Pose, _ w: Double) {
        func shadow(_ y: Double, _ width: Double, _ height: Double, _ colors: [ARGB]) {
            var c = g
            c.translateBy(x: 0, y: y)
            c.scaleBy(x: width * 0.58, y: height * 0.58)
            Draw.circle(c, Draw.radial(colors, center: .zero, radius: 1), 1, .zero)
        }
        let a = 1 - p.exit * p.exit
        shadow(
            0.46 * w, w * (1.36 - 0.24 * p.jump) * (1 - 0.18 * p.squash), 0.36 * w,
            [ARGB(0xff7d_b4f0).alpha(a * 0.28), ARGB(0xffba_d9ff).alpha(a * 0.16), ARGB(0x00ba_d9ff)])
        if p.exit > 0.05 {
            let bob = sin(motion.ambient * 2.1)
            let opacity = p.exit * (0.20 - 0.03 * bob)
            shadow(
                0.72 * w, w * (0.94 - 0.06 * bob), 0.22 * w,
                [ARGB(0xff0b_2c5c).alpha(opacity), ARGB(0xff2f_6db8).alpha(opacity * 0.45), ARGB(0x002f_6db8)])
        }
    }
}
