import CoreText
import SwiftUI
import Synchronization

/**
 * The die-cut sticker: bold slab-serif words and a heart ("I ♥ ME"), printed flat and cut out
 * with a thick, even border that follows every letter's outline. "♥" in the words becomes the
 * heart. Colours come from the theme (StickerTheme.diecut).
 */
nonisolated enum DieCutArt {
    // @unchecked Sendable: every path stored here is a frozen copy, never mutated after build
    struct Layout: @unchecked Sendable {
        let letters: CGPath
        let heart: CGPath
        let border: CGPath
        let size: CGSize
    }

    static let fontSize: CGFloat = 100
    /** how far the cut stands off the print, at that size */
    static let margin: CGFloat = 16
    private static let gap: CGFloat = 10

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
        let font = CTFontCreateWithName("AmericanTypewriter-Bold" as CFString, fontSize, nil)
        let cap = CTFontGetCapHeight(font)
        let letters = CGMutablePath()
        let hearts = CGMutablePath()
        var x: CGFloat = 0

        let parts = words.uppercased().split(separator: "♥", omittingEmptySubsequences: false).map(String.init)
        for (i, part) in parts.enumerated() {
            let text = part.trimmingCharacters(in: .whitespaces)
            if !text.isEmpty {
                let attributed = NSAttributedString(string: text, attributes: [.init(kCTFontAttributeName as String): font])
                let line = CTLineCreateWithAttributedString(attributed)
                for run in (CTLineGetGlyphRuns(line) as? [CTRun]) ?? [] {
                    let count = CTRunGetGlyphCount(run)
                    var glyphs = [CGGlyph](repeating: 0, count: count)
                    var points = [CGPoint](repeating: .zero, count: count)
                    CTRunGetGlyphs(run, CFRange(location: 0, length: count), &glyphs)
                    CTRunGetPositions(run, CFRange(location: 0, length: count), &points)
                    for g in 0..<count {
                        guard let glyph = CTFontCreatePathForGlyph(font, glyphs[g], nil) else { continue }
                        letters.addPath(glyph, transform: CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: x + points[g].x, ty: cap))
                    }
                }
                x += CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
            }
            if i < parts.count - 1 {
                // the heart: a little bigger than the capitals, sitting on their baseline
                let side = cap * 1.18
                x += gap
                hearts.addPath(heart(in: CGRect(x: x, y: cap - side * 0.98, width: side, height: side)))
                x += side + gap
            }
        }

        let print = CGMutablePath()
        print.addPath(letters)
        print.addPath(hearts)
        // the cut: the print grown by the margin all round, with round corners, filled solid
        let grown = print.copy(strokingWithWidth: margin * 2, lineCap: .round, lineJoin: .round, miterLimit: 1)
        let border = grown.union(print)
        let box = border.boundingBoxOfPath
        var shift = CGAffineTransform(translationX: -box.minX, y: -box.minY)
        return Layout(
            letters: letters.copy(using: &shift) ?? letters.frozen(),
            heart: hearts.copy(using: &shift) ?? hearts.frozen(),
            border: border.copy(using: &shift) ?? border.frozen(),
            size: box.size
        )
    }

    /** A plump heart filling `rect`. */
    private static func heart(in rect: CGRect) -> CGPath {
        let w = rect.width, h = rect.height
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * w, y: rect.minY + y * h) }
        let path = CGMutablePath()
        path.move(to: p(0.5, 0.97))
        path.addCurve(to: p(0.02, 0.33), control1: p(0.3, 0.8), control2: p(0.02, 0.6))
        path.addCurve(to: p(0.5, 0.18), control1: p(0.02, 0.02), control2: p(0.4, -0.02))
        path.addCurve(to: p(0.98, 0.33), control1: p(0.6, -0.02), control2: p(0.98, 0.02))
        path.addCurve(to: p(0.5, 0.97), control1: p(0.98, 0.6), control2: p(0.7, 0.8))
        path.closeSubpath()
        return path
    }
}

struct DieCutSticker: View {
    let words: String
    let width: CGFloat
    var shadedEdge = true

    var body: some View {
        let layout = DieCutArt.layout(words)
        let scale = width / layout.size.width
        let colours = StickerTheme.current.diecut
        Canvas { gc, _ in
            gc.scaleBy(x: scale, y: scale)
            let border = Path(layout.border)
            gc.fill(border, with: .color(Self.color(colours.border)))
            if shadedEdge {
                gc.stroke(border, with: .color(.black.opacity(0.1)), lineWidth: 1.5 / scale)
            }
            gc.fill(Path(layout.letters), with: .color(Self.color(colours.letters)))
            gc.fill(Path(layout.heart), with: .color(Self.color(colours.heart)))
        }
        .frame(width: width, height: width * layout.size.height / layout.size.width)
        .accessibilityLabel(words.replacingOccurrences(of: "♥", with: " love "))
    }

    static func color(_ v: SIMD3<Float>) -> Color { Color(red: Double(v.x), green: Double(v.y), blue: Double(v.z)) }
}
