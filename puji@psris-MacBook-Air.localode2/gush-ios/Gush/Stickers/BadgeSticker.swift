import CoreText
import SwiftUI
import Synchronization

/**
 * The globe badge sticker: a round globe, its grid of meridians and parallels in bright lines on a
 * bold ground, ringed in dark, with a slanted banner thrown across it carrying the words in heavy
 * italic capitals, a thin light rule inside the banner's edge and a little depth on its lower side.
 * A badge in the spirit of 90s TV-station stickers, carrying the user's own words. Colours come from
 * the theme (StickerTheme.badge).
 */
nonisolated enum BadgeArt {
    // @unchecked Sendable: every path stored here is a frozen copy, never mutated after build
    struct Layout: @unchecked Sendable {
        let words: CGPath
    }

    static let size = CGSize(width: 120, height: 92)
    static let centre = CGPoint(x: 60, y: 46)
    static let radius: CGFloat = 38
    /** the banner: a slanted strip across the globe */
    static let banner = CGRect(x: 3, y: 31, width: 114, height: 28)
    static let slant: CGFloat = -5 * .pi / 180

    private static let cache = Mutex<[String: Layout]>([:])

    static func layout(_ words: String) -> Layout {
        if let hit = cache.withLock({ $0[words] }) { return hit }
        // built outside the lock; a concurrent caller may build too, and the first stored wins
        let made = build(words)
        return cache.withLock { dict in
            if let hit = dict[words] { return hit }
            dict[words] = made
            return made
        }
    }

    private static func build(_ words: String) -> Layout {
        let font = StickerFonts.font(.block, size: 100)
        let cap = CTFontGetCapHeight(font)
        let attributed = NSAttributedString(string: words.uppercased(), attributes: [
            .init(kCTFontAttributeName as String): font,
            .init(kCTKernAttributeName as String): 4,
        ])
        let line = CTLineCreateWithAttributedString(attributed)
        let flat = CGMutablePath()
        // heavy italic: the capitals leaned forward
        let lean = CGAffineTransform(a: 1, b: 0, c: -0.22, d: 1, tx: 0, ty: 0)
        for run in (CTLineGetGlyphRuns(line) as? [CTRun]) ?? [] {
            let count = CTRunGetGlyphCount(run)
            var glyphs = [CGGlyph](repeating: 0, count: count)
            var points = [CGPoint](repeating: .zero, count: count)
            CTRunGetGlyphs(run, CFRange(location: 0, length: count), &glyphs)
            CTRunGetPositions(run, CFRange(location: 0, length: count), &points)
            for g in 0..<count {
                guard let glyph = CTFontCreatePathForGlyph(font, glyphs[g], nil) else { continue }
                let t = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: points[g].x, ty: cap).concatenating(lean)
                flat.addPath(glyph, transform: t)
            }
        }
        // fit the words into the banner, centred
        let box = flat.boundingBoxOfPath
        let room = CGSize(width: banner.width * 0.8, height: banner.height * 0.66)
        let k = min(room.width / box.width, room.height / box.height)
        let fit = CGAffineTransform(translationX: -box.midX, y: -box.midY)
            .concatenating(CGAffineTransform(scaleX: k, y: k))
            .concatenating(CGAffineTransform(rotationAngle: slant))
            .concatenating(CGAffineTransform(translationX: banner.midX, y: banner.midY))
        var t = fit
        return Layout(words: flat.copy(using: &t) ?? flat.frozen())
    }

    /** the banner as a slanted parallelogram, its ends cut on an angle */
    static func bannerPath(inset: CGFloat = 0, drop: CGFloat = 0) -> Path {
        let r = banner.insetBy(dx: inset, dy: inset)
        let cut: CGFloat = 5
        var p = Path()
        p.move(to: CGPoint(x: r.minX + cut, y: r.minY + drop))
        p.addLine(to: CGPoint(x: r.maxX, y: r.minY + drop))
        p.addLine(to: CGPoint(x: r.maxX - cut, y: r.maxY + drop))
        p.addLine(to: CGPoint(x: r.minX, y: r.maxY + drop))
        p.closeSubpath()
        let turn = CGAffineTransform(translationX: -banner.midX, y: -banner.midY)
            .concatenating(CGAffineTransform(rotationAngle: slant))
            .concatenating(CGAffineTransform(translationX: banner.midX, y: banner.midY))
        return p.applying(turn)
    }
}

struct BadgeSticker: View {
    let words: String
    let width: CGFloat

    var body: some View {
        let layout = BadgeArt.layout(words)
        let c = StickerTheme.current.badge
        let ground = Self.color(c.ground), grid = Self.color(c.grid), ink = Self.color(c.ink), letters = Self.color(c.letters)
        Canvas { gc, size in
            let k = size.width / BadgeArt.size.width
            gc.scaleBy(x: k, y: k)
            let o = BadgeArt.centre, r = BadgeArt.radius
            let globe = Path(ellipseIn: CGRect(x: o.x - r, y: o.y - r, width: r * 2, height: r * 2))

            // the globe: ground, then its grid, tipped a little
            gc.fill(globe, with: .color(ground))
            var lines = gc
            lines.clip(to: globe)
            lines.translateBy(x: o.x, y: o.y)
            lines.rotate(by: .degrees(-18))
            var grid1 = Path()
            for f in [-0.75, -0.4, 0.0, 0.4, 0.75] as [CGFloat] {
                // meridians: ellipses narrowing towards the edge
                let rx = r * abs(f) == 0 ? 0.01 : r * abs(f)
                grid1.addEllipse(in: CGRect(x: -rx, y: -r * 1.05, width: rx * 2, height: r * 2.1))
            }
            grid1.move(to: CGPoint(x: 0, y: -r * 1.1)); grid1.addLine(to: CGPoint(x: 0, y: r * 1.1))
            for y in [-0.66, -0.33, 0.0, 0.33, 0.66] as [CGFloat] {
                // parallels: gentle arcs
                grid1.move(to: CGPoint(x: -r * 1.1, y: y * r))
                grid1.addQuadCurve(to: CGPoint(x: r * 1.1, y: y * r), control: CGPoint(x: 0, y: y * r + r * 0.22))
            }
            lines.stroke(grid1, with: .color(grid), lineWidth: 3)
            // the dark ring round it
            gc.stroke(globe, with: .color(ink), lineWidth: 5)

            // the banner, with a little depth under it, a light rule inside, and the words
            gc.fill(BadgeArt.bannerPath(drop: 3), with: .color(ink.opacity(0.75)))
            gc.fill(BadgeArt.bannerPath(), with: .color(ink))
            gc.stroke(BadgeArt.bannerPath(inset: 3), with: .color(letters), lineWidth: 1.4)
            gc.fill(Path(layout.words), with: .color(letters))
        }
        .frame(width: width, height: width * BadgeArt.size.height / BadgeArt.size.width)
        .accessibilityLabel(words.lowercased())
    }

    static func color(_ v: SIMD3<Float>) -> Color { Color(red: Double(v.x), green: Double(v.y), blue: Double(v.z)) }
}
