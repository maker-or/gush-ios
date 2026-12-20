import SwiftUI

nonisolated struct ComicBeamPalette {
    let edge, body, light, halo, core: ARGB

    static let blast = ComicBeamPalette(edge: ARGB(0xFFFFDF00), body: ARGB(0xFFFFF800),
                                       light: ARGB(0xFFFFFB60), halo: ARGB(0xFFFFFCC2), core: .white)
    static let lake = ComicBeamPalette(edge: ARGB(0xFF068CE1), body: ARGB(0xFF1FBBFA),
                                      light: ARGB(0xFF61D2FF), halo: ARGB(0xFFA3E4FF), core: ARGB(0xFFE7F9FF))
}

/// One set of nested silhouettes from the first point of light to the last
/// sliver at the end of the blast. The origin is the leading tip or the contact point.
nonisolated func drawComicBeam(_ g: GraphicsContext, top: Double, width: Double,
                               falling: Bool, palette: ComicBeamPalette) {
    guard top < 0, width > 0 else { return }
    let c = Draw.scaled(g, width, 1, pivot: .zero)
    let point = falling ? min(156, -top * 0.45) : 0
    let bevel = min(80, -top * 0.24)
    func band(_ neck: Double, _ base: Double, _ paint: ARGB) {
        let foot = falling ? neck : base
        let inset = (69 - neck) / 69
        let shoulder = top + bevel
        let controlY = CM.lerp(shoulder, -point, 0.74)
        var p = Path()
        p.move(to: CGPoint(x: 0, y: top + bevel * inset))
        p.addLine(to: CGPoint(x: -neck, y: shoulder))
        p.addQuadCurve(to: CGPoint(x: -foot, y: -point), control: CGPoint(x: -neck, y: controlY))
        if falling {
            p.addLine(to: CGPoint(x: 0, y: -point * inset))
        }
        p.addLine(to: CGPoint(x: foot, y: -point))
        p.addQuadCurve(to: CGPoint(x: neck, y: shoulder), control: CGPoint(x: neck, y: controlY))
        p.closeSubpath()
        c.fill(p, with: .color(paint.color))
    }
    band(69, 139, palette.edge)
    band(60, 101, palette.body)
    band(39, 44, palette.halo)
    band(27, 28, palette.core)
}
