import SwiftUI

/// The lock is drawn face-on in artwork coordinates, then placed on the chest by ChestRenderer.
nonisolated enum ChestLock {
    private static func pt(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x, y: y) }
    private static let center = pt(410, 515)

    private static let plate: Path = {
        var p = Path()
        p.move(to: pt(410, 80))
        p.addCurve(to: pt(620, 100), control1: pt(486, 80), control2: pt(572, 88))
        p.addQuadCurve(to: pt(650, 126), control: pt(640, 104))
        p.addCurve(to: pt(805, 641), control1: pt(738, 271), control2: pt(792, 482))
        p.addQuadCurve(to: pt(799, 691), control: pt(809, 675))
        p.addCurve(to: pt(617, 932), control1: pt(753, 781), control2: pt(674, 879))
        p.addQuadCurve(to: pt(582, 944), control: pt(604, 945))
        p.addQuadCurve(to: pt(238, 944), control: pt(410, 954))
        p.addQuadCurve(to: pt(203, 932), control: pt(216, 945))
        p.addCurve(to: pt(21, 691), control1: pt(146, 879), control2: pt(67, 781))
        p.addQuadCurve(to: pt(15, 641), control: pt(11, 675))
        p.addCurve(to: pt(170, 126), control1: pt(28, 482), control2: pt(82, 271))
        p.addQuadCurve(to: pt(200, 100), control: pt(180, 104))
        p.addCurve(to: pt(410, 80), control1: pt(248, 88), control2: pt(334, 80))
        p.closeSubpath()
        return p
    }()

    private static let keyhole: Path = {
        var p = Path()
        p.move(to: pt(359, 534))
        p.addCurve(to: pt(410, 281), control1: pt(215, 475), control2: pt(263, 281))
        p.addCurve(to: pt(461, 534), control1: pt(557, 281), control2: pt(605, 475))
        p.addLine(to: pt(516, 713))
        p.addQuadCurve(to: pt(492, 744), control: pt(525, 744))
        p.addLine(to: pt(328, 744))
        p.addQuadCurve(to: pt(304, 713), control: pt(295, 744))
        p.closeSubpath()
        return p
    }()

    static func draw(_ g: GraphicsContext, depth: CGSize, width: Double, shadowOffset: CGSize = .zero) {
        let detailed = width > 60
        var shadow = Draw.translated(g, depth.width + shadowOffset.width + 18, depth.height + shadowOffset.height + 26)
        if detailed { shadow.addFilter(.blur(radius: width * 0.022)) }
        shadow.fill(plate, with: .color(ARGB(0x773B1002).color))
        if depth != .zero {
            Draw.translated(g, depth.width, depth.height)
                .fill(plate, with: Draw.vertical([ARGB(0xFFFFD41A), ARGB(0xFFAC4900)], 80, 950))
        }
        // The crown catches the key light. The lower and right bevels turn into amber.
        g.fill(plate, with: Draw.vertical([
            (0, ARGB(0xFFD78F07)), (0.06, ARGB(0xFFFFDE18)), (0.11, ARGB(0xFFFFEA38)),
            (0.39, ARGB(0xFFF6BF13)), (1, ARGB(0xFFBA5902))
        ], 80, 950))
        let inside = Draw.clipped(g, plate)
        inside.fill(plate, with: Draw.horizontal([ARGB(0x00AC4700), ARGB(0x99AC4700)], 620, 809))
        var face = Draw.scaled(Draw.translated(inside, 0, 41), 0.956, 0.902, pivot: center)
        if detailed { face.addFilter(.blur(radius: width * 0.009)) }
        face.stroke(plate, with: Draw.vertical([ARGB(0xFFFFF04A), ARGB(0x00FFDA25)], 167, 535), lineWidth: 25)
        face.fill(plate, with: Draw.vertical([ARGB(0xFFE4AC0D), ARGB(0xFFE6A00D), ARGB(0xFFCF7006)], 80, 950))
        let glow = pt(290, 310)
        face.fill(plate, with: Draw.radial([ARGB(0x62FFF347), ARGB(0x00FFF347)], center: glow, radius: 470))

        // Light catches the lower lip and the upper wall casts a shadow into the cut.
        Draw.translated(g, 0, 5).stroke(keyhole, with: .color(ARGB(0xFFFFE653).color), lineWidth: 6)
        g.fill(keyhole, with: Draw.vertical([ARGB(0xFF532209), ARGB(0xFF7D360D), ARGB(0xFF9C4D10)], 260, 810))
        if detailed {
            var cut = Draw.clipped(g, keyhole)
            Draw.translated(cut, 2, 8).stroke(keyhole, with: .color(ARGB(0x50651E07).color),
                                             style: StrokeStyle(lineWidth: 16, lineJoin: .round))
            cut.addFilter(.blur(radius: width * 0.011))
            let bevel = StrokeStyle(lineWidth: 33, lineJoin: .round)
            Draw.translated(cut, 0, -14).stroke(keyhole, with: .color(ARGB(0x5AFFB729).color), style: bevel)
            Draw.translated(cut, 6, 16).stroke(keyhole, with: .color(ARGB(0x80651E07).color), style: bevel)
        }
    }
}
