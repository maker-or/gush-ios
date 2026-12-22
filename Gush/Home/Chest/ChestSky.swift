import SwiftUI

nonisolated enum ChestSky {
    private enum Mark { case wave, arch, doubleArch, ring, spiral, hook, pill, oval, dot }

    private static let marks: [(Mark, Double, Double, Double, Double, Double, ARGB, ARGB, Double, Double)] = [
        (.oval, 0.14, 0.09, 54, 11, -22, ARGB(0xffbf_e2ff), ARGB(0xff0a_54c2), 0.34, 0.4),
        (.wave, 0.36, 0.06, 66, 10, 16, ARGB(0xffe6_f4ff), ARGB(0xffbf_e2ff), 0.30, 1.3),
        (.doubleArch, 0.62, 0.08, 62, 9.5, 152, ARGB(0xff0a_54c2), ARGB(0xffbf_e2ff), 0.28, 2.2),
        (.spiral, 0.86, 0.09, 54, 9.5, -14, ARGB(0xffe6_f4ff), ARGB(0xffe6_f4ff), 0.32, 3.1),
        (.pill, 0.05, 0.18, 36, 9.5, -52, ARGB(0xffe6_f4ff), ARGB(0xffe6_f4ff), 0.28, 4.0),
        (.dot, 0.26, 0.13, 14, 0, 0, ARGB(0xff0a_54c2), ARGB(0xff0a_54c2), 0.28, 0.8),
        (.ring, 0.49, 0.13, 42, 9.5, 0, ARGB(0xff0a_54c2), ARGB(0xffe6_f4ff), 0.28, 1.9),
        (.pill, 0.74, 0.14, 34, 9, 38, ARGB(0xffe6_f4ff), ARGB(0xffe6_f4ff), 0.30, 2.7),
        (.hook, 0.96, 0.18, 52, 10, -18, ARGB(0xff0a_54c2), ARGB(0xff0a_54c2), 0.26, 3.6),
        (.wave, 0.10, 0.26, 64, 10.5, 78, ARGB(0xff0a_54c2), ARGB(0xff0a_54c2), 0.24, 1.1),
        (.hook, 0.24, 0.22, 48, 9.5, 26, ARGB(0xffe6_f4ff), ARGB(0xffe6_f4ff), 0.30, 2.4),
        (.arch, 0.38, 0.21, 48, 9.5, -32, ARGB(0xff0a_54c2), ARGB(0xff0a_54c2), 0.24, 3.2),
        (.spiral, 0.59, 0.22, 44, 8.5, 24, ARGB(0xffe6_f4ff), ARGB(0xffe6_f4ff), 0.26, 0.5),
        (.wave, 0.78, 0.24, 62, 10, -66, ARGB(0xff0a_54c2), ARGB(0xff0a_54c2), 0.25, 4.4),
        (.ring, 0.90, 0.28, 46, 10, 0, ARGB(0xffe6_f4ff), ARGB(0xff0a_54c2), 0.29, 1.6),
        (.dot, 0.32, 0.29, 12, 0, 0, ARGB(0xffe6_f4ff), ARGB(0xffe6_f4ff), 0.30, 5.1),
        (.dot, 0.68, 0.28, 13, 0, 0, ARGB(0xff0a_54c2), ARGB(0xff0a_54c2), 0.24, 2.0),
        (.doubleArch, 0.08, 0.37, 58, 9.5, -18, ARGB(0xff2f_8fee), ARGB(0xffe6_f4ff), 0.28, 0.9),
        (.pill, 0.21, 0.35, 32, 8.5, 42, ARGB(0xff0a_54c2), ARGB(0xff0a_54c2), 0.22, 3.3),
        (.oval, 0.88, 0.39, 50, 9.5, 28, ARGB(0xff2f_8fee), ARGB(0xffe6_f4ff), 0.25, 4.6),
        (.hook, 0.78, 0.35, 46, 8.5, 148, ARGB(0xff0a_54c2), ARGB(0xff0a_54c2), 0.21, 1.8),
        (.pill, 0.14, 0.46, 34, 8, -28, ARGB(0xff2f_8fee), ARGB(0xff2f_8fee), 0.24, 2.9),
        (.ring, 0.85, 0.48, 34, 7.5, 0, ARGB(0xff2f_8fee), ARGB(0xffe6_f4ff), 0.22, 5.4),
        (.dot, 0.04, 0.44, 11, 0, 0, ARGB(0xff0a_54c2), ARGB(0xff0a_54c2), 0.20, 0.2),
        (.dot, 0.95, 0.45, 10, 0, 0, ARGB(0xff0a_54c2), ARGB(0xff0a_54c2), 0.18, 3.9),
        (.wave, 0.92, 0.03, 52, 9, 24, ARGB(0xffbf_e2ff), ARGB(0xffbf_e2ff), 0.26, 1.4),
        (.pill, 0.47, 0.03, 30, 8.5, -12, ARGB(0xff0a_54c2), ARGB(0xff0a_54c2), 0.25, 4.2),
        (.arch, 0.22, 0.02, 44, 9, 168, ARGB(0xff0a_54c2), ARGB(0xff0a_54c2), 0.24, 2.6),
    ]

    private static let stars: [(Double, Double, Double, Double, Double)] = [
        (0.08, 0.05, 1.8, 0.3, 0.72),
        (0.16, 0.12, 3.0, 1.9, 0.90),
        (0.24, 0.03, 2.1, 3.4, 0.85),
        (0.32, 0.17, 1.5, 0.8, 0.65),
        (0.41, 0.07, 2.2, 2.7, 0.78),
        (0.49, 0.14, 1.4, 4.1, 0.60),
        (0.58, 0.06, 2.4, 1.2, 0.80),
        (0.67, 0.18, 1.7, 3.8, 0.68),
        (0.75, 0.09, 2.8, 0.5, 0.88),
        (0.84, 0.04, 1.6, 2.3, 0.70),
        (0.91, 0.14, 2.6, 4.9, 0.84),
        (0.12, 0.25, 1.5, 2.1, 0.58),
        (0.28, 0.24, 2.3, 5.2, 0.74),
        (0.45, 0.22, 1.6, 0.9, 0.62),
        (0.62, 0.26, 2.0, 3.0, 0.70),
        (0.79, 0.23, 1.4, 1.6, 0.56),
        (0.94, 0.27, 1.9, 4.4, 0.66),
        (0.05, 0.34, 1.3, 3.7, 0.48),
        (0.21, 0.33, 1.5, 1.1, 0.50),
        (0.72, 0.34, 1.6, 2.5, 0.52),
        (0.87, 0.36, 1.3, 5.6, 0.44),
    ]

    private static let sparks: [(Double, Double, Double, Double, Double, Bool, Bool)] = [
        (-132, 0.92, 10, 0.55, 55, true, false),
        (-112, 1.18, 7, 0.48, -70, true, true),
        (-96, 1.32, 11, 0.42, 40, true, false),
        (-80, 1.26, 8, 0.45, -50, true, true),
        (-64, 1.05, 9, 0.56, 65, true, false),
        (-46, 0.85, 6.5, 0.62, -45, true, true),
        (-148, 0.72, 5, 0.65, 0, false, true),
        (-122, 0.80, 4.5, 0.52, 0, false, false),
        (-88, 1.05, 5.5, 0.36, 0, false, true),
        (-68, 0.90, 4.5, 0.48, 0, false, false),
        (-34, 0.74, 5, 0.66, 0, false, true),
        (-102, 0.72, 4, 0.40, 0, false, false),
    ]

    private static let motes: [(Double, Double, Double, Double, Double)] = [
        (-0.32, 0.05, 0.24, 0.05, 3.2),
        (-0.18, 0.42, 0.30, 0.04, 2.4),
        (-0.04, 0.73, 0.22, 0.06, 3.6),
        (0.11, 0.20, 0.28, 0.05, 2.6),
        (0.27, 0.56, 0.25, 0.04, 3.0),
        (0.39, 0.88, 0.20, 0.05, 2.2),
        (-0.24, 0.64, 0.34, 0.03, 2.0),
        (0.06, 0.92, 0.27, 0.04, 2.8),
        (0.21, 0.14, 0.31, 0.03, 2.1),
        (-0.09, 0.35, 0.21, 0.05, 2.5),
    ]

    static func wallpaper(_ g: GraphicsContext, size: CGSize, time: Double, glow: Double) {
        for (kind, x, y, width, stroke, rotation, color, accent, opacity, phase) in marks {
            let dx = (x - 0.5) * size.width
            let dy = (y - 0.5) * size.height
            let push = glow * 14 / max(1, hypot(dx, dy))
            let r = width * 0.5 * (1 + 0.03 * sin(time * 1.4 + phase))
            var c = g
            c.opacity *= opacity * CM.clamp01((0.55 - y) / 0.2) * (1 + 0.24 * glow)
            c.translateBy(
                x: x * size.width + dx * push + sin(time * 0.72 + phase * 1.3) * 3.5,
                y: y * size.height + dy * push + cos(time * 0.61 + phase) * 4.5)
            c.rotate(by: .degrees(rotation + 5.5 * sin(time * 0.55 + phase * 0.9)))
            c.scaleBy(x: r, y: r)
            func point(_ a: Double, _ b: Double) -> CGPoint { CGPoint(x: a, y: b) }
            func line(_ path: Path, _ ink: ARGB, _ w: Double) {
                c.stroke(
                    path, with: .color(ink.color), style: .init(lineWidth: w / r, lineCap: .round, lineJoin: .round))
            }
            var p = Path()
            switch kind {
            case .wave:
                p.move(to: point(-1, 0))
                p.addCurve(to: point(0.42, -0.12), control1: point(-0.45, -0.68), control2: point(-0.05, 0.68))
                p.addQuadCurve(to: point(1, 0.15), control: point(0.72, -0.52))
            case .arch, .doubleArch:
                func arch(_ x: Double, _ y: Double) -> Path {
                    var a = Path()
                    a.move(to: point(-x, 0.62))
                    a.addLine(to: point(-x, -0.15))
                    a.addCurve(to: point(x, -0.15), control1: point(-x, -y), control2: point(x, -y))
                    a.addLine(to: point(x, 0.62))
                    return a
                }
                p = arch(0.76, 0.92)
                if kind == .doubleArch { line(arch(0.34, 0.48), accent, stroke * 0.78) }
            case .ring:
                p.addEllipse(in: CGRect(x: -0.78, y: -0.78, width: 1.56, height: 1.56))
                Draw.circle(c, accent, 0.30, .zero)
            case .spiral:
                for i in 0...28 {
                    let u = Double(i) / 28
                    let a = u * 3.3 * Double.pi
                    let radius = 0.16 + 0.78 * u
                    let pos = point(cos(a) * radius, sin(a) * radius)
                    if i == 0 { p.move(to: pos) } else { p.addLine(to: pos) }
                }
            case .hook:
                p.move(to: point(-0.35, -0.72))
                p.addCurve(to: point(0, 0.18), control1: point(0.72, -0.85), control2: point(0.85, 0.12))
                p.addCurve(to: point(0.05, 0.82), control1: point(-0.55, 0.22), control2: point(-0.52, 0.78))
            case .pill:
                p.move(to: point(-0.85, 0))
                p.addLine(to: point(0.85, 0))
            case .oval:
                p.addEllipse(in: CGRect(x: -0.775, y: -0.52, width: 1.55, height: 1.04))
                Draw.line(c, accent, point(-0.32, 0), point(0.32, 0), width: stroke * 0.82 / r, cap: .round)
            case .dot:
                Draw.circle(c, color, 1, .zero)
                continue
            }
            line(p, color, stroke)
        }
        for (x, y, r, phase, alpha) in stars {
            let light = 0.58 + 0.42 * sin(time * 2.2 + phase)
            Draw.circle(
                g, ARGB.white.alpha(light * alpha), r * (0.85 + 0.25 * light),
                CGPoint(x: size.width * x, y: size.height * y + sin(time * 1.1 + phase * 1.4) * 2.2))
        }
    }

    static func particles(_ g: GraphicsContext, _ p: ChestMotion.Pose, width: Double, dust: Double) {
        func sparkle(_ x: Double, _ y: Double, _ r: Double, _ angle: Double, _ color: ARGB) {
            var c = g
            c.translateBy(x: x, y: y)
            c.rotate(by: .degrees(angle))
            var path = Path()
            path.move(to: CGPoint(x: r, y: 0))
            for i in 1...4 {
                let a = Double(i) * Double.pi / 2
                path.addQuadCurve(to: CGPoint(x: r * cos(a), y: r * sin(a)), control: .zero)
            }
            c.fill(path, with: .color(color.color))
        }
        let l = p.landing
        if l < 1 {
            for i in 0..<6 {
                let a = (Double(i) - 0.5) * Double.pi / 3
                let d = width * (0.42 + 0.26 * l)
                sparkle(d * cos(a), d * sin(a), 6 * (1 - 0.6 * l), 0, ARGB(0xffff_b830).alpha(0.85 * (1 - l)))
            }
        }
        let b = p.burst
        if b > 0 && b < 1 {
            for (deg, speed, r, gravity, spin, star, gold) in sparks {
                let a = deg * Double.pi / 180
                let d = width * 0.88 * speed * b
                let x = cos(a) * d
                let y = sin(a) * d + width * (gravity * b * b - 0.10)
                let color = ARGB(gold ? 0xffff_b52e : 0xffff_f8db).alpha(1 - b * b)
                if star {
                    sparkle(x, y, r * (0.45 + 0.65 * (1 - 0.7 * b)), spin * b, color)
                } else {
                    Draw.circle(g, color, r * (1 - 0.65 * b), CGPoint(x: x, y: y))
                }
            }
        }
        if p.glow > 0.25 {
            for (x, phase, speed, sway, r) in motes {
                let u = (phase + dust * speed).truncatingRemainder(dividingBy: 1)
                let fade = sin(u * Double.pi)
                let mx = x * (0.62 + 0.58 * u) + sin(dust * 1.7 + phase * 11) * sway
                Draw.circle(
                    g, ARGB(0xffff_fae0).alpha(fade * 0.85 * (p.glow - 0.25) / 0.75), r * (0.7 + 0.5 * fade),
                    CGPoint(x: width * mx, y: width * (-0.14 - 1.08 * u)))
            }
        }
    }
}
