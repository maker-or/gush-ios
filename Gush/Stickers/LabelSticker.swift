import CoreText
import SwiftUI

/**
 * The printed label sticker: chunky block capitals in white, each letter ringed in a thick bright
 * outline, on a flat die-cut backing that steps in and out with the lines ("search your | city").
 * Flat print, no gloss: the opposite of the shiny materials. Lines break at "|". Colours come from
 * the theme (StickerTheme.label).
 */
nonisolated enum LabelArt {
    /** the letters and backing at a fixed size, laid out once per wording and kept */
    struct Layout: @unchecked Sendable {
        let letters: CGPath
        let backing: CGPath
        let size: CGSize
    }

    static let fontSize: CGFloat = 100
    /** how thick each letter's ring is, at that size */
    static let ring: CGFloat = 9
    private static let padX: CGFloat = 26
    private static let padY: CGFloat = 20
    private static let lineGap: CGFloat = -4

    private nonisolated(unsafe) static var cache: [String: Layout] = [:]
    private static let lock = NSLock()

    static func layout(_ words: String) -> Layout {
        lock.lock(); defer { lock.unlock() }
        if let hit = cache[words] { return hit }
        let made = build(words)
        cache[words] = made
        return made
    }

    private static func build(_ words: String) -> Layout {
        let font = StickerFonts.font(.block, size: fontSize)
        let cap = CTFontGetCapHeight(font)
        let rows = words.uppercased().split(separator: "|", omittingEmptySubsequences: false).map(String.init)

        // each row's letters, at the origin, with its width
        var rowPaths: [(CGPath, CGFloat)] = []
        for row in rows {
            let attributed = NSAttributedString(string: row, attributes: [.init(kCTFontAttributeName as String): font])
            let line = CTLineCreateWithAttributedString(attributed)
            let path = CGMutablePath()
            for run in (CTLineGetGlyphRuns(line) as? [CTRun]) ?? [] {
                let count = CTRunGetGlyphCount(run)
                var glyphs = [CGGlyph](repeating: 0, count: count)
                var points = [CGPoint](repeating: .zero, count: count)
                CTRunGetGlyphs(run, CFRange(location: 0, length: count), &glyphs)
                CTRunGetPositions(run, CFRange(location: 0, length: count), &points)
                for i in 0..<count {
                    guard let glyph = CTFontCreatePathForGlyph(font, glyphs[i], nil) else { continue }
                    // flip to y-down, cap tops at 0
                    let t = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: points[i].x, ty: cap)
                    path.addPath(glyph, transform: t)
                }
            }
            let width = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
            rowPaths.append((path, width))
        }

        let widest = rowPaths.map(\.1).max() ?? 0
        let rowHeight = cap + padY * 2
        let letters = CGMutablePath()
        var backing = Path()
        var y: CGFloat = 0
        for (i, (path, width)) in rowPaths.enumerated() {
            // rows sit centred, each on its own block of backing; the blocks join into one die-cut
            let x = (widest - width) / 2 + padX
            letters.addPath(path, transform: CGAffineTransform(translationX: x, y: y + padY))
            let block = Path(roundedRect: CGRect(x: x - padX, y: y, width: width + padX * 2, height: rowHeight),
                             cornerRadius: 7)
            backing = i == 0 ? block : backing.union(block)
            y += rowHeight + lineGap
        }
        let size = CGSize(width: widest + padX * 2, height: y - lineGap)
        return Layout(letters: letters, backing: backing.cgPath, size: size)
    }
}

struct LabelSticker: View {
    let words: String
    let width: CGFloat

    var body: some View {
        let layout = LabelArt.layout(words)
        let scale = width / layout.size.width
        let theme = StickerTheme.current.label
        Canvas { gc, _ in
            gc.scaleBy(x: scale, y: scale)
            let backing = Path(layout.backing)
            let letters = Path(layout.letters)
            gc.fill(backing, with: .color(Self.color(theme.backing)))
            // a hairline of the outline colour round the backing, like a print edge
            gc.stroke(backing, with: .color(Self.color(theme.outline).opacity(0.35)), lineWidth: 2)
            gc.stroke(letters, with: .color(Self.color(theme.outline)),
                      style: StrokeStyle(lineWidth: LabelArt.ring * 2, lineCap: .square, lineJoin: .miter, miterLimit: 3))
            gc.fill(letters, with: .color(Self.color(theme.letters)))
        }
        .frame(width: width, height: width * layout.size.height / layout.size.width)
        .accessibilityLabel(words.replacingOccurrences(of: "|", with: " "))
    }

    static func color(_ v: SIMD3<Float>) -> Color { Color(red: Double(v.x), green: Double(v.y), blue: Double(v.z)) }
}
