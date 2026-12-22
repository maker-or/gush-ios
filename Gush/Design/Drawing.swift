import SwiftUI

/*
 * Easing, colours and drawing helpers shared by the sealed screen, the chest and the bolt.
 */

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
    static func hash(_ a: Double, _ b: Double) -> Double {
        let s = sin(a * 127.1 + b * 311.7) * 43758.5453
        return s - floor(s)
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
}
