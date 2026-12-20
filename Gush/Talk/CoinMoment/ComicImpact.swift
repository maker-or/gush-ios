import SwiftUI

/// After the strike the rays settle along the bottom, framing the daily progress.
nonisolated struct ComicImpact {
    let t: Double
    let motion: Bool

    private var age: Double { t - CMTime.impact }
    private var settle: Double {
        CM.easeInOutCubic(CM.remap(t, CMTime.pourEnd, CMTime.cheer + 0.1))
    }
    private var clock: Double { motion ? min(t, CMTime.cheer + 0.1) - CMTime.impact : 0.28 }
    private let yellow = ComicBeamPalette.blast.body

    func draw(_ g: GraphicsContext, size: CGSize, shake: CGPoint, headY: Double) {
        guard headY > 0, size.width > 0, size.height > 0 else { return }
        let w = size.width, h = size.height
        let sx = w / 800
        let sy = min(h, w * 1.7) / 800
        let sky = Draw.scaled(g, sx, h / 800, pivot: .zero)
        let falling = age < 0
        if falling {
            if motion { background(Draw.translated(sky, 0, 800 * headY / h - 980)) }
        } else {
            background(sky)
        }

        let zoom = motion ? CM.easeOutCubic(CM.remap(age, 0, 0.115)) : 1
        let contact = falling ? headY : CM.lerp(headY, h * 0.94, zoom) + shake.y
        var stage = Draw.translated(g, w * 0.5 + shake.x, contact)
        stage.scaleBy(x: sx, y: sy)
        let height = contact / sy
        let pulse = 1 + 0.028 * sin(clock * 47) + 0.017 * sin(clock * 71)
        let cutoff = CM.easeInQuad(CM.remap(t, CMTime.pourEnd, CMTime.cheer))
        let top = -(height + 100) * (1 - cutoff)
        if falling {
            drawComicBeam(stage, top: top, width: pulse, falling: true, palette: .blast)
            return
        }

        let grow = motion ? CM.easeOutBack(CM.remap(age, 0, 0.16), 1.4) : 1
        let spread = 0.56 + grow * 0.44
        let burst = Draw.scaled(stage, spread, spread * (1 - 0.60 * settle), pivot: .zero)
        smoke(burst)
        rays(burst, white: false)
        drawComicBeam(stage, top: top, width: pulse * (1 - cutoff), falling: false, palette: .blast)
        rays(burst, white: true)
        if settle < 1 { sparks(stage, height: height) }
        rim(stage)
    }

    private func background(_ c: GraphicsContext) {
        let red = Draw.vertical([ARGB(0xFFF12426), ARGB(0xFFCE0C1C)], 0, 800)
        let dark = Draw.vertical([ARGB(0xFFC00004), ARGB(0xFF730016)], 0, 520)
        c.fill(Path(CGRect(x: 0, y: -10, width: 800, height: 812)), with: red)
        for side in [-1.0, 1.0] {
            let x = side < 0 ? 175.0 : 606.0
            let d = side * sin(clock * 11) * 15
            var stripe = Path()
            stripe.move(to: CGPoint(x: x - 86, y: -10))
            stripe.addLine(to: CGPoint(x: x - 47, y: -10))
            stripe.addLine(to: CGPoint(x: x - 19, y: 246 + d))
            stripe.addCurve(to: CGPoint(x: x + 19, y: 246 + d),
                            control1: CGPoint(x: x - 16, y: 294 + d),
                            control2: CGPoint(x: x + 19, y: 294 + d))
            stripe.addLine(to: CGPoint(x: x + 20, y: -10))
            stripe.addLine(to: CGPoint(x: x + 86, y: -10))
            stripe.addLine(to: CGPoint(x: x + 78, y: 646))
            stripe.addCurve(to: CGPoint(x: x - 28, y: 646),
                            control1: CGPoint(x: x + 78, y: 735),
                            control2: CGPoint(x: x - 22, y: 735))
            stripe.closeSubpath()
            let lane = side < 0 ? c : Draw.scaled(c, -1, 1.12, pivot: CGPoint(x: x, y: 0))
            lane.fill(stripe, with: dark)
        }
        if settle > 0 {
            c.fill(Path(CGRect(x: 0, y: 0, width: 800, height: 800)),
                   with: .color(ARGB(0xFF690014).alpha(0.38 * settle).color))
        }
        if age < 0 {
            for i in 0..<10 {
                let tail = 60 + 120 * CM.hash(Double(i), 32)
                let rect = CGRect(x: Double(i) * 80, y: 762, width: 80, height: 38 + tail)
                c.fill(Path(roundedRect: rect, cornerRadius: 40), with: red)
            }
        }
    }

    private func smoke(_ g: GraphicsContext) {
        let gold = Draw.vertical([ARGB(0xFFFFDF00), ARGB(0xFFFFA900)], -330, -20)
        let lobes = [(-420.0, -90.0, 80.0), (-305, -151, 115), (-144, -202, 118),
                     (-30, -163, 116), (98, -169, 102), (216, -188, 101), (307, -84, 92), (420, -61, 87)]
        for (i, lobe) in lobes.enumerated() {
            let (x, y, radius) = lobe
            let roll = clock * 17 + Double(i) * 2.4
            let center = CGPoint(x: x + 7 * sin(roll), y: y + 10 * cos(roll))
            Draw.circle(g, gold, radius + 5 * sin(roll * 0.7), center)
        }
    }

    // Coordinates are relative to the contact point. Each tip flexes on
    // its own beat while the inside corners stay anchored to the beam.
    private static let outer = [
        (-470.0, -10.0), (-475, -210), (-312, -155), (-420, -375), (-266, -205),
        (-310, -380), (-151, -178), (-128, -124), (-76, -193), (56, -139),
        (120, -134), (327, -312), (250, -178), (394, -260), (248, -86),
        (453, -168), (450, 5), (0, 14)
    ]
    private static let inner = [
        (-426.0, -3.0), (-440, -83), (-173, -31), (-441, -195), (-128, -55),
        (-176, -120), (-104, -61), (-175, -249), (-30, -54), (31, -56),
        (157, -178), (96, -73), (193, -139), (112, -43), (188, -70),
        (152, -42), (436, -101), (413, 8), (0, 12)
    ]

    private func rays(_ g: GraphicsContext, white: Bool) {
        let points = white ? Self.inner : Self.outer
        var p = Path()
        for (i, point) in points.enumerated() {
            let (x, y) = point
            let phase = clock * (white ? 36 : 25) + Double(i) * 1.9
            let stretch = 1 + (y < -100 ? 0.07 : 0.025) * sin(phase)
            let vertex = CGPoint(x: x * (1 + 0.022 * cos(phase)), y: y * stretch)
            if i == 0 { p.move(to: vertex) } else { p.addLine(to: vertex) }
        }
        p.closeSubpath()
        g.fill(p, with: white ? .color(.white) : Draw.vertical([yellow, ARGB(0xFFFFE600)], -320, 0))
    }

    private func sparks(_ g: GraphicsContext, height: Double) {
        for i in 0..<5 {
            let index = Double(i)
            let u = CM.mod(clock * 2.4 + index / 5, 1)
            let side = i.isMultiple(of: 2) ? -1.0 : 1.0
            let reach = 90 + 130 * CM.hash(index, 6)
            let x = side * (72 + reach * u)
            let y = -height * (0.20 + 0.95 * u - 0.10 * u * u)
            let r = (14 + 9 * CM.hash(index, 4)) * min(1, u * 6, (1 - u) * 8) * (1 - settle)
            var spark = Draw.translated(g, x, y)
            spark.rotate(by: .radians(side * atan2(reach, height * 0.76)))
            spark.fill(Path(ellipseIn: CGRect(x: -r, y: -r * 3.7, width: 2 * r, height: 7.4 * r)),
                       with: .color(yellow.color))
        }
    }

    private func rim(_ g: GraphicsContext) {
        for (depth, color) in [(0.0, 0xFF70BCFF as UInt32), (32, 0xFF244694)] {
            var p = Path()
            p.move(to: CGPoint(x: -440, y: depth - 130))
            p.addQuadCurve(to: CGPoint(x: 440, y: depth - 130), control: CGPoint(x: 0, y: depth + 130))
            p.addLine(to: CGPoint(x: 440, y: 1600))
            p.addLine(to: CGPoint(x: -440, y: 1600))
            p.closeSubpath()
            g.fill(p, with: .color(ARGB(color).color))
        }
    }
}
