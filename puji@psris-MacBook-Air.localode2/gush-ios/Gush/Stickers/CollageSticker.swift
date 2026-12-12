import CoreText
import SwiftUI
import Synchronization

/**
 * The cut-out collage sticker ("FOREVER YOUNG"): every letter snipped from a different magazine,
 * each on its own torn scrap of coloured paper, in its own typeface and case, tipped a little this
 * way or that, all pasted down together on a cream backing with a dark edge round the whole cut.
 * Lines break at "|". Colours come from the theme (StickerTheme.collage).
 */
nonisolated enum CollageArt {
    // @unchecked Sendable: every path stored here is a frozen copy, never mutated after build
    struct Piece: @unchecked Sendable {
        let scrap: CGPath
        let letter: CGPath
        /** which scrap colour and letter colour, from the theme's lists */
        let index: Int
    }

    // @unchecked Sendable: every path stored here is a frozen copy, never mutated after build
    struct Layout: @unchecked Sendable {
        let pieces: [Piece]
        let backing: CGPath
        let edge: CGPath
        let size: CGSize
    }

    /** the magazines: a different face for each letter, round and round */
    private static let faces = [
        "ArialRoundedMTBold", "AmericanTypewriter-Bold", "Futura-CondensedExtraBold", "Georgia-Bold",
        "MarkerFelt-Wide", "AvenirNext-Heavy", "Copperplate-Bold", "ChalkboardSE-Bold", "Didot-Bold",
        "Baskerville-BoldItalic",
    ]
    private static let size: CGFloat = 100
    private static let pad: CGFloat = 13
    private static let lineHeight: CGFloat = 150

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
        var seed: UInt32 = 2_024
        func random() -> CGFloat {
            seed = 1_664_525 &* seed &+ 1_013_904_223
            return CGFloat(seed >> 8) / CGFloat(1 << 24)
        }

        var pieces: [Piece] = []
        var index = 0
        let rows = words.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
        var rowWidths: [CGFloat] = []
        var rowPieces: [[Piece]] = []
        for row in rows {
            var x: CGFloat = 0
            var these: [Piece] = []
            for ch in row {
                if ch == " " { x += size * 0.35; continue }
                let font = CTFontCreateWithName(faces[index % faces.count] as CFString, size * (0.92 + random() * 0.2), nil)
                // upper or lower case, whichever the cutting gave
                let text = random() < 0.55 ? String(ch).uppercased() : String(ch).lowercased()
                var chars = Array(text.utf16)
                var glyphs = [CGGlyph](repeating: 0, count: chars.count)
                CTFontGetGlyphsForCharacters(font, &chars, &glyphs, chars.count)
                guard let raw = CTFontCreatePathForGlyph(font, glyphs[0], nil) else { continue }
                var flip = CGAffineTransform(scaleX: 1, y: -1)
                guard let glyph = raw.copy(using: &flip) else { continue }
                let bounds = glyph.boundingBoxOfPath
                // the scrap: a rough torn polygon round the letter
                let r = bounds.insetBy(dx: -pad - random() * 6, dy: -pad - random() * 6)
                let corners: [CGPoint] = [
                    CGPoint(x: r.minX, y: r.minY), CGPoint(x: r.midX, y: r.minY), CGPoint(x: r.maxX, y: r.minY),
                    CGPoint(x: r.maxX, y: r.midY), CGPoint(x: r.maxX, y: r.maxY), CGPoint(x: r.midX, y: r.maxY),
                    CGPoint(x: r.minX, y: r.maxY), CGPoint(x: r.minX, y: r.midY),
                ]
                let scrap = CGMutablePath()
                for (i, p) in corners.enumerated() {
                    let q = CGPoint(x: p.x + (random() - 0.5) * 14, y: p.y + (random() - 0.5) * 14)
                    if i == 0 { scrap.move(to: q) } else { scrap.addLine(to: q) }
                }
                scrap.closeSubpath()
                // tip it, then set it along the row, overlapping its neighbour a little
                let angle = (random() - 0.5) * 0.3
                let place = CGAffineTransform(translationX: -r.midX, y: -r.midY)
                    .concatenating(CGAffineTransform(rotationAngle: angle))
                    .concatenating(CGAffineTransform(translationX: x + r.width / 2, y: (random() - 0.5) * 16))
                var t = place
                guard let s = scrap.copy(using: &t), let g = glyph.copy(using: &t) else { continue }
                these.append(Piece(scrap: s, letter: g, index: index))
                x += r.width - 6
                index += 1
            }
            rowWidths.append(x)
            rowPieces.append(these)
        }
        // centre the rows on each other and stack them
        let widest = rowWidths.max() ?? 0
        for (i, row) in rowPieces.enumerated() {
            var t = CGAffineTransform(translationX: (widest - rowWidths[i]) / 2, y: CGFloat(i) * lineHeight)
            for p in row {
                pieces.append(Piece(scrap: p.scrap.copy(using: &t) ?? p.scrap, letter: p.letter.copy(using: &t) ?? p.letter, index: p.index))
            }
        }
        let all = CGMutablePath()
        for p in pieces { all.addPath(p.scrap) }
        func grow(_ p: CGPath, _ by: CGFloat) -> CGPath {
            p.copy(strokingWithWidth: by * 2, lineCap: .round, lineJoin: .round, miterLimit: 1).union(p)
        }
        let backing = grow(all, 9)
        let edge = grow(backing, 5)
        let box = edge.boundingBoxOfPath
        var home = CGAffineTransform(translationX: -box.minX, y: -box.minY)
        return Layout(
            pieces: pieces.map { Piece(scrap: $0.scrap.copy(using: &home) ?? $0.scrap.frozen(), letter: $0.letter.copy(using: &home) ?? $0.letter.frozen(), index: $0.index) },
            backing: backing.copy(using: &home) ?? backing.frozen(),
            edge: edge.copy(using: &home) ?? edge.frozen(),
            size: box.size
        )
    }
}

struct CollageSticker: View {
    let words: String
    let width: CGFloat

    var body: some View {
        let layout = CollageArt.layout(words)
        let c = StickerTheme.current.collage
        Canvas { gc, _ in
            let k = width / layout.size.width
            gc.scaleBy(x: k, y: k)
            gc.fill(Path(layout.edge), with: .color(Self.color(c.edge)))
            gc.fill(Path(layout.backing), with: .color(Self.color(c.paper)))
            for piece in layout.pieces {
                let scrap = Path(piece.scrap)
                gc.fill(scrap, with: .color(Self.color(c.scraps[piece.index % c.scraps.count])))
                let letter = Path(piece.letter)
                // a little printed drop under each letter, like it was cut from a glossy page
                var dropped = gc
                dropped.translateBy(x: 3, y: 3)
                dropped.fill(letter, with: .color(.black.opacity(0.28)))
                gc.fill(letter, with: .color(Self.color(c.letters[(piece.index * 3 + 1) % c.letters.count])))
            }
        }
        .frame(width: width, height: width * layout.size.height / layout.size.width)
        .accessibilityLabel(words.replacingOccurrences(of: "|", with: " ").lowercased())
    }

    static func color(_ v: SIMD3<Float>) -> Color { Color(red: Double(v.x), green: Double(v.y), blue: Double(v.z)) }
}
