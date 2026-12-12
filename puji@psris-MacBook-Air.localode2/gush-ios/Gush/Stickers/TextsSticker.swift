import CoreText
import SwiftUI
import Synchronization

/**
 * The texts sticker ("lol i failed | lol me too"): a little conversation in message bubbles, the
 * first one in from the left in grey, the reply out on the right in blue, each with its tail, set
 * one under the other and cut out together with a white border. Messages are split at "|" and
 * alternate sides. Colours come from the theme (StickerTheme.texts).
 */
nonisolated enum TextsArt {
    // @unchecked Sendable: every path stored here is a frozen copy, never mutated after build
    struct Bubble: @unchecked Sendable {
        let shape: CGPath
        let words: CGPath
        let mine: Bool
    }

    // @unchecked Sendable: every path stored here is a frozen copy, never mutated after build
    struct Layout: @unchecked Sendable {
        let bubbles: [Bubble]
        let border: CGPath
        let size: CGSize
    }

    private static let fontSize: CGFloat = 60
    private static let padX: CGFloat = 30
    private static let padY: CGFloat = 20
    private static let gap: CGFloat = 16
    private static let margin: CGFloat = 16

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

    private static func build(_ text: String) -> Layout {
        let font = CTFontCreateUIFontForLanguage(.system, fontSize, nil) ?? CTFontCreateWithName("Helvetica" as CFString, fontSize, nil)
        let ascent = CTFontGetAscent(font), descent = CTFontGetDescent(font)
        let lineHeight = ascent + descent
        let messages = text.split(separator: "|").map { $0.trimmingCharacters(in: .whitespaces) }

        var bubbles: [Bubble] = []
        var y: CGFloat = 0
        var firstWidth: CGFloat = 0
        for (i, message) in messages.enumerated() {
            let mine = i % 2 == 1
            let line = CTLineCreateWithAttributedString(NSAttributedString(string: message, attributes: [.init(kCTFontAttributeName as String): font]))
            let width = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
            let h = lineHeight + padY * 2
            let w = width + padX * 2
            if i == 0 { firstWidth = w }
            // replies sit in under the message they answer, stepped across
            let x = mine ? firstWidth * 0.42 : 0
            let rect = CGRect(x: x, y: y, width: w, height: h)

            let body = CGPath(roundedRect: rect, cornerWidth: h * 0.48, cornerHeight: h * 0.48, transform: nil)
            let tail = CGMutablePath()
            if mine {
                tail.move(to: CGPoint(x: rect.maxX - h * 0.5, y: rect.maxY - h * 0.25))
                tail.addQuadCurve(to: CGPoint(x: rect.maxX + h * 0.16, y: rect.maxY + h * 0.02), control: CGPoint(x: rect.maxX - h * 0.05, y: rect.maxY))
                tail.addQuadCurve(to: CGPoint(x: rect.maxX - h * 0.42, y: rect.maxY - h * 0.02), control: CGPoint(x: rect.maxX - h * 0.15, y: rect.maxY + h * 0.06))
            } else {
                tail.move(to: CGPoint(x: rect.minX + h * 0.5, y: rect.maxY - h * 0.25))
                tail.addQuadCurve(to: CGPoint(x: rect.minX - h * 0.16, y: rect.maxY + h * 0.02), control: CGPoint(x: rect.minX + h * 0.05, y: rect.maxY))
                tail.addQuadCurve(to: CGPoint(x: rect.minX + h * 0.42, y: rect.maxY - h * 0.02), control: CGPoint(x: rect.minX + h * 0.15, y: rect.maxY + h * 0.06))
            }
            tail.closeSubpath()
            let shape = body.union(tail)

            // the words, on the bubble's middle line
            let words = CGMutablePath()
            for run in (CTLineGetGlyphRuns(line) as? [CTRun]) ?? [] {
                let count = CTRunGetGlyphCount(run)
                var glyphs = [CGGlyph](repeating: 0, count: count)
                var points = [CGPoint](repeating: .zero, count: count)
                CTRunGetGlyphs(run, CFRange(location: 0, length: count), &glyphs)
                CTRunGetPositions(run, CFRange(location: 0, length: count), &points)
                for g in 0..<count {
                    guard let glyph = CTFontCreatePathForGlyph(font, glyphs[g], nil) else { continue }
                    words.addPath(glyph, transform: CGAffineTransform(a: 1, b: 0, c: 0, d: -1,
                                                                     tx: rect.minX + padX + points[g].x,
                                                                     ty: rect.minY + padY + ascent))
                }
            }
            bubbles.append(Bubble(shape: shape, words: words, mine: mine))
            y += h + gap
        }
        let all = CGMutablePath()
        for b in bubbles { all.addPath(b.shape) }
        let border = all.copy(strokingWithWidth: margin * 2, lineCap: .round, lineJoin: .round, miterLimit: 1).union(all)
        let box = border.boundingBoxOfPath
        var home = CGAffineTransform(translationX: -box.minX, y: -box.minY)
        return Layout(
            bubbles: bubbles.map { Bubble(shape: $0.shape.copy(using: &home) ?? $0.shape.frozen(), words: $0.words.copy(using: &home) ?? $0.words.frozen(), mine: $0.mine) },
            border: border.copy(using: &home) ?? border.frozen(),
            size: box.size
        )
    }
}

struct TextsSticker: View {
    let words: String
    let width: CGFloat

    var body: some View {
        let layout = TextsArt.layout(words)
        let c = StickerTheme.current.texts
        Canvas { gc, _ in
            let k = width / layout.size.width
            gc.scaleBy(x: k, y: k)
            let border = Path(layout.border)
            gc.fill(border, with: .color(Self.color(c.border)))
            gc.stroke(border, with: .color(.black.opacity(0.08)), lineWidth: 1.5 / k)
            for b in layout.bubbles {
                gc.fill(Path(b.shape), with: .color(Self.color(b.mine ? c.mine : c.theirs)))
                gc.fill(Path(b.words), with: .color(Self.color(b.mine ? c.mineText : c.theirsText)))
            }
        }
        .frame(width: width, height: width * layout.size.height / layout.size.width)
        .accessibilityLabel(words.replacingOccurrences(of: "|", with: ", "))
    }

    static func color(_ v: SIMD3<Float>) -> Color { Color(red: Double(v.x), green: Double(v.y), blue: Double(v.z)) }
}
