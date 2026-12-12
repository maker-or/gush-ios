import CoreGraphics
import CoreText
import SwiftUI
import Synchronization

/**
 * The pixel comic sticker ("OOPS!"): fat rounded capitals tipped up to the right, filled bright,
 * ringed in black with a deep black drop behind them, then a thick coloured border and a thin black
 * edge round the whole cut. Drawn as vectors, then rasterised small and blown up with no smoothing,
 * so every edge is chunky pixels. Colours come from the theme (StickerTheme.pixel).
 */
nonisolated enum PixelArt {
    // @unchecked Sendable: every path stored here is a frozen copy, never mutated after build
    struct Layout: @unchecked Sendable {
        let letters: CGPath
        let outlined: CGPath
        let drop: CGPath
        let border: CGPath
        let edge: CGPath
        let size: CGSize
    }

    static let fontSize: CGFloat = 100
    /** the pixels across the whole sticker: fewer is chunkier */
    static let pixelsAcross: CGFloat = 118
    private static let outline: CGFloat = 7
    private static let dropDepth: CGFloat = 12
    private static let margin: CGFloat = 13
    private static let edgeWidth: CGFloat = 5
    private static let tilt: CGFloat = -10 * .pi / 180

    private static let layouts = Mutex<[String: Layout]>([:])
    private static let images = Mutex<[String: CGImage]>([:])

    static func layout(_ words: String) -> Layout {
        if let hit = layouts.withLock({ $0[words] }) { return hit }
        // built outside the lock; a concurrent caller may build too, and the first stored wins
        let made = build(words)
        return layouts.withLock { dict in
            if let hit = dict[words] { return hit }
            dict[words] = made
            return made
        }
    }

    private static func build(_ words: String) -> Layout {
        let font = CTFontCreateWithName("ArialRoundedMTBold" as CFString, fontSize, nil)
        let cap = CTFontGetCapHeight(font)
        let attributed = NSAttributedString(string: words.uppercased(), attributes: [.init(kCTFontAttributeName as String): font])
        let line = CTLineCreateWithAttributedString(attributed)
        let letters = CGMutablePath()
        // tip the word up to the right
        let turn = CGAffineTransform(rotationAngle: tilt)
        for run in (CTLineGetGlyphRuns(line) as? [CTRun]) ?? [] {
            let count = CTRunGetGlyphCount(run)
            var glyphs = [CGGlyph](repeating: 0, count: count)
            var points = [CGPoint](repeating: .zero, count: count)
            CTRunGetGlyphs(run, CFRange(location: 0, length: count), &glyphs)
            CTRunGetPositions(run, CFRange(location: 0, length: count), &points)
            for g in 0..<count {
                guard let glyph = CTFontCreatePathForGlyph(font, glyphs[g], nil) else { continue }
                let place = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: points[g].x, ty: cap).concatenating(turn)
                letters.addPath(glyph, transform: place)
            }
        }
        func grow(_ p: CGPath, _ by: CGFloat) -> CGPath {
            p.copy(strokingWithWidth: by * 2, lineCap: .round, lineJoin: .round, miterLimit: 1).union(p)
        }
        let outlined = grow(letters, outline)
        // the drop: the outlined letters pushed down and to the right, every step of the way
        var drop = outlined
        for step in stride(from: CGFloat(2), through: dropDepth, by: 2) {
            var shift = CGAffineTransform(translationX: step * 0.55, y: step)
            if let moved = outlined.copy(using: &shift) { drop = drop.union(moved) }
        }
        let border = grow(drop, margin)
        let edge = grow(border, edgeWidth)
        let box = edge.boundingBoxOfPath
        var home = CGAffineTransform(translationX: -box.minX, y: -box.minY)
        func moved(_ p: CGPath) -> CGPath { p.copy(using: &home) ?? p.frozen() }
        return Layout(letters: moved(letters), outlined: moved(outlined), drop: moved(drop),
                      border: moved(border), edge: moved(edge), size: box.size)
    }

    /** The sticker as a small pixel image, drawn once per wording and colours. */
    static func image(_ words: String, fill: SIMD3<Float>, ink: SIMD3<Float>, border: SIMD3<Float>) -> CGImage? {
        let key = "\(words)|\(fill)|\(ink)|\(border)"
        if let hit = images.withLock({ $0[key] }) { return hit }
        let l = layout(words)
        let scale = pixelsAcross / l.size.width
        let w = Int(pixelsAcross.rounded(.up)), h = Int((l.size.height * scale).rounded(.up))
        guard let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        // hard pixel edges, y down like the paths
        ctx.setShouldAntialias(false)
        ctx.interpolationQuality = .none
        ctx.translateBy(x: 0, y: CGFloat(h))
        ctx.scaleBy(x: scale, y: -scale)
        func paint(_ p: CGPath, _ c: SIMD3<Float>) {
            ctx.addPath(p)
            ctx.setFillColor(red: CGFloat(c.x), green: CGFloat(c.y), blue: CGFloat(c.z), alpha: 1)
            ctx.fillPath()
        }
        paint(l.edge, ink)
        paint(l.border, border)
        paint(l.drop, ink)
        paint(l.outlined, ink)
        // the letters' insides (the hole in an O) show the border colour through them
        ctx.addPath(l.letters)
        ctx.setFillColor(red: CGFloat(fill.x), green: CGFloat(fill.y), blue: CGFloat(fill.z), alpha: 1)
        ctx.fillPath(using: .evenOdd)
        guard let made = ctx.makeImage() else { return nil }
        return images.withLock { dict in
            if let hit = dict[key] { return hit }
            dict[key] = made
            return made
        }
    }
}

struct PixelSticker: View {
    let words: String
    let width: CGFloat

    var body: some View {
        let layout = PixelArt.layout(words)
        let c = StickerTheme.current.pixel
        Group {
            if let image = PixelArt.image(words, fill: c.fill, ink: c.ink, border: c.border) {
                Image(decorative: image, scale: 1)
                    .interpolation(.none)
                    .resizable()
            }
        }
        .frame(width: width, height: width * layout.size.height / layout.size.width)
        .accessibilityLabel(words.lowercased())
    }
}
