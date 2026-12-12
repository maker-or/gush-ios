import CoreGraphics
import CoreText
import SwiftUI
import Synchronization

/**
 * The disc sticker ("WEIRD HUH?"): a round paper sticker with a hole punched in the middle, the
 * words drawn all the way round it in fat marker capitals, their feet at the hole and their heads
 * at the rim, so each letter fans out into a wedge. The ink is hatched like a felt-tip filling it
 * in, the paper has a fine grain. Colours come from the theme (StickerTheme.disc).
 */
nonisolated enum DiscArt {
    // @unchecked Sendable: every path stored here is a frozen copy, never mutated after build
    struct Layout: @unchecked Sendable {
        /** the letters, already bent round the disc, in a 100 × 100 box */
        let letters: CGPath
    }

    static let box: CGFloat = 100
    static let radius: CGFloat = 49
    static let hole: CGFloat = 11
    private static let inner: CGFloat = 16
    private static let outer: CGFloat = 46
    /** how much of the way round the words go */
    private static let sweep: CGFloat = 0.97 * 2 * .pi
    /** where the first letter starts: nine o'clock, reading clockwise */
    private static let start: CGFloat = .pi * 0.98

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
            .init(kCTKernAttributeName as String): 1.5,
        ])
        let line = CTLineCreateWithAttributedString(attributed)
        let total = max(1, CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil)))

        // the letters laid out flat: x along the line, y down from the capitals' tops
        let flat = CGMutablePath()
        for run in (CTLineGetGlyphRuns(line) as? [CTRun]) ?? [] {
            let count = CTRunGetGlyphCount(run)
            var glyphs = [CGGlyph](repeating: 0, count: count)
            var points = [CGPoint](repeating: .zero, count: count)
            CTRunGetGlyphs(run, CFRange(location: 0, length: count), &glyphs)
            CTRunGetPositions(run, CFRange(location: 0, length: count), &points)
            for g in 0..<count {
                guard let glyph = CTFontCreatePathForGlyph(font, glyphs[g], nil) else { continue }
                flat.addPath(glyph, transform: CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: points[g].x, ty: cap))
            }
        }

        // bend: along the line goes round the disc, down the letter goes in towards the hole
        let c = box / 2
        func bend(_ p: CGPoint) -> CGPoint {
            let angle = start + p.x / total * sweep
            let depth = min(max(p.y / cap, -0.1), 1.15)
            let r = outer - depth * (outer - inner)
            return CGPoint(x: c + r * cos(angle), y: c + r * sin(angle))
        }
        let bent = CGMutablePath()
        var current = CGPoint.zero
        let steps = 10
        flat.applyWithBlock { element in
            let e = element.pointee
            switch e.type {
            case .moveToPoint:
                current = e.points[0]
                bent.move(to: bend(current))
            case .addLineToPoint:
                let to = e.points[0]
                for i in 1...steps {
                    let t = CGFloat(i) / CGFloat(steps)
                    bent.addLine(to: bend(CGPoint(x: current.x + (to.x - current.x) * t, y: current.y + (to.y - current.y) * t)))
                }
                current = to
            case .addQuadCurveToPoint:
                let c1 = e.points[0], to = e.points[1]
                for i in 1...steps {
                    let t = CGFloat(i) / CGFloat(steps), u = 1 - t
                    bent.addLine(to: bend(CGPoint(x: u * u * current.x + 2 * u * t * c1.x + t * t * to.x,
                                                  y: u * u * current.y + 2 * u * t * c1.y + t * t * to.y)))
                }
                current = to
            case .addCurveToPoint:
                let c1 = e.points[0], c2 = e.points[1], to = e.points[2]
                for i in 1...steps {
                    let t = CGFloat(i) / CGFloat(steps), u = 1 - t
                    let a = u * u * u, b = 3 * u * u * t, d = 3 * u * t * t, f = t * t * t
                    bent.addLine(to: bend(CGPoint(x: a * current.x + b * c1.x + d * c2.x + f * to.x,
                                                  y: a * current.y + b * c1.y + d * c2.y + f * to.y)))
                }
                current = to
            case .closeSubpath:
                bent.closeSubpath()
            @unknown default:
                break
            }
        }
        return Layout(letters: bent.frozen())
    }
}

struct DiscSticker: View {
    let words: String
    let width: CGFloat

    var body: some View {
        let layout = DiscArt.layout(words)
        let colours = StickerTheme.current.disc
        let paper = Self.color(colours.paper), ink = Self.color(colours.ink)
        Canvas { gc, size in
            let k = size.width / DiscArt.box
            gc.scaleBy(x: k, y: k)
            let c = DiscArt.box / 2
            let disc = Path(ellipseIn: CGRect(x: c - DiscArt.radius, y: c - DiscArt.radius,
                                              width: DiscArt.radius * 2, height: DiscArt.radius * 2))
            let hole = Path(ellipseIn: CGRect(x: c - DiscArt.hole, y: c - DiscArt.hole,
                                              width: DiscArt.hole * 2, height: DiscArt.hole * 2))
            var paperShape = disc
            paperShape.addPath(hole)

            // the paper, with its hole punched through
            gc.fill(paperShape, with: .color(paper), style: FillStyle(eoFill: true))
            // a fine grain in the paper
            var grain = Path()
            var seed: UInt32 = 11
            for _ in 0..<900 {
                seed = 1_664_525 &* seed &+ 1_013_904_223
                let x = CGFloat(seed % 1000) / 10
                seed = 1_664_525 &* seed &+ 1_013_904_223
                let y = CGFloat(seed % 1000) / 10
                grain.addEllipse(in: CGRect(x: x, y: y, width: 0.35, height: 0.35))
            }
            var grained = gc
            grained.clip(to: paperShape, style: FillStyle(eoFill: true))
            grained.fill(grain, with: .color(ink.opacity(0.08)))

            // the letters, filled in with a felt tip: solid ink, then lighter hatching over it
            let letters = Path(layout.letters)
            gc.fill(letters, with: .color(ink))
            var hatched = gc
            hatched.clip(to: letters)
            var strokes = Path()
            var s: UInt32 = 5
            var x: CGFloat = -100
            while x < 100 {
                s = 1_664_525 &* s &+ 1_013_904_223
                let wobble = CGFloat(s % 100) / 100
                strokes.move(to: CGPoint(x: x, y: 0))
                strokes.addLine(to: CGPoint(x: x + 100, y: 100 - wobble * 6))
                x += 0.9 + wobble * 0.6
            }
            hatched.stroke(strokes, with: .color(paper.opacity(0.16)), lineWidth: 0.25)
            // the felt tip's own outline round each letter
            gc.stroke(letters, with: .color(ink), lineWidth: 0.6)
        }
        .frame(width: width, height: width)
        .accessibilityLabel(words.lowercased())
    }

    static func color(_ v: SIMD3<Float>) -> Color { Color(red: Double(v.x), green: Double(v.y), blue: Double(v.z)) }
}
