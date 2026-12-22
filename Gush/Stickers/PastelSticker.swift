import CoreText
import SwiftUI

/**
 * The pastel sticker ("fact check"): fat round lowercase letters scrubbed on in black oil pastel,
 * each one bouncing up or down and leaning its own way, grainy where the paper's tooth shows
 * through. Little pastel doodles are scattered round the words: stars, sparkles, a spiral and a
 * curl, each in its own bright colour. Words split into lines at "|" (or else at spaces).
 * Colours come from the theme (StickerTheme.pastel).
 */
nonisolated enum PastelArt {
    // @unchecked Sendable: every path stored here is a frozen copy, never mutated after build
    struct Doodle: @unchecked Sendable {
        let shape: CGPath
        let colour: Int
    }

    // @unchecked Sendable: every path stored here is a frozen copy, never mutated after build
    struct Layout: @unchecked Sendable {
        let letters: CGPath
        let doodles: [Doodle]
        /** letters and doodles together, for the grain */
        let all: CGPath
        let border: CGPath
        let grain: CGPath
        let size: CGSize
    }

    static let fontSize: CGFloat = 100
    private static let margin: CGFloat = 10
    /** lines overlap a little, like the words were written close */
    private static let lineHeight: CGFloat = 0.86

    static let cache = StickerCache<String, Layout>()

    static func layout(_ words: String) -> Layout {
        cache.value(for: words, build: build)
    }

    static func lines(_ words: String) -> [String] {
        let separator: Character = words.contains("|") ? "|" : " "
        return words.lowercased().split(separator: separator)
            .map { $0.filter { !$0.isWhitespace && $0 != "|" } }
            .filter { !$0.isEmpty }
    }

    private static func build(_ words: String) -> Layout {
        let font = CTFontCreateWithName("AvenirNext-Heavy" as CFString, fontSize, nil)
        var seed = words.unicodeScalars.reduce(UInt32(2_166_136_261)) { ($0 ^ $1.value) &* 16_777_619 }
        func random() -> CGFloat {
            seed = 1_664_525 &* seed &+ 1_013_904_223
            return CGFloat(seed >> 8) / CGFloat(1 << 24)
        }

        // each line's letters, bouncing and leaning, then the lines centred under each other
        var rows: [(path: CGMutablePath, width: CGFloat)] = []
        for line in lines(words) {
            let path = CGMutablePath()
            var x: CGFloat = 0
            for character in line {
                let utf16 = Array(String(character).utf16)
                var glyphs = [CGGlyph](repeating: 0, count: utf16.count)
                guard CTFontGetGlyphsForCharacters(font, utf16, &glyphs, utf16.count),
                      let raw = CTFontCreatePathForGlyph(font, glyphs[0], nil) else { continue }
                var advance = CGSize.zero
                CTFontGetAdvancesForGlyphs(font, .horizontal, glyphs, &advance, 1)
                var flip = CGAffineTransform(scaleX: 1, y: -1)
                guard let upright = raw.copy(using: &flip) else { continue }
                let box = upright.boundingBoxOfPath
                let scale = 0.9 + random() * 0.2
                let bounce = (random() - 0.5) * fontSize * 0.16
                let lean = (random() - 0.5) * 0.5
                // about the letter's middle, sitting on the baseline at x
                var place = CGAffineTransform(translationX: -box.midX, y: -box.midY)
                    .concatenating(CGAffineTransform(scaleX: scale, y: scale))
                    .concatenating(CGAffineTransform(rotationAngle: lean))
                    .concatenating(CGAffineTransform(translationX: x + box.midX * scale, y: box.midY + bounce))
                if let placed = upright.copy(using: &place) { path.addPath(placed) }
                x += advance.width * scale * 0.9
            }
            rows.append((path, x))
        }
        let widest = rows.map(\.width).max() ?? 0
        let letters = CGMutablePath()
        for (i, line) in rows.enumerated() {
            // each line a little off centre, alternately, like they were written freehand
            let nudge = (i % 2 == 0 ? 1 : -1) * fontSize * 0.12 * (rows.count > 1 ? 1 : 0)
            letters.addPath(line.path, transform: CGAffineTransform(
                translationX: (widest - line.width) / 2 + nudge, y: CGFloat(i) * fontSize * lineHeight))
        }

        // doodles round the words: at its corners, in the gaps between lines, and one on the words
        let box = letters.isEmpty ? CGRect(x: 0, y: 0, width: fontSize, height: fontSize) : letters.boundingBoxOfPath
        let s = fontSize
        let spots: [(x: CGFloat, y: CGFloat, size: CGFloat, make: (CGFloat) -> CGPath)] = [
            (0.03, 0.3, 0.42, star),
            (0.97, 0.03, 0.46, sparkle),
            (0.46, 0.56, 0.3, spiral),
            (0.8, 0.46, 0.36, curl),
            (0.1, 0.82, 0.38, sparkle),
            (0.68, 0.9, 0.38, star),
        ]
        var doodles: [Doodle] = []
        let all = CGMutablePath()
        all.addPath(letters)
        // a short word keeps only the doodles at its corners, so it isn't buried
        let letterCount = lines(words).reduce(0) { $0 + $1.count }
        let placed = letterCount >= 6 ? Array(spots.enumerated()) : spots.enumerated().filter { [0, 1, 5].contains($0.offset) }
        for (i, spot) in placed {
            let size = s * spot.size * (0.9 + random() * 0.2)
            let centre = CGPoint(x: box.minX + box.width * (spot.x + (random() - 0.5) * 0.04),
                                 y: box.minY + box.height * (spot.y + (random() - 0.5) * 0.06))
            var place = CGAffineTransform(rotationAngle: (random() - 0.5) * 0.8)
                .concatenating(CGAffineTransform(translationX: centre.x, y: centre.y))
            guard let shape = spot.make(size).copy(using: &place) else { continue }
            doodles.append(Doodle(shape: shape, colour: i))
            all.addPath(shape)
        }

        let grown = all.copy(strokingWithWidth: margin * 2, lineCap: .round, lineJoin: .round, miterLimit: 1)
        let border = grown.union(all)
        let outer = border.isEmpty ? CGRect(x: 0, y: 0, width: 1, height: 1) : border.boundingBoxOfPath
        var shift = CGAffineTransform(translationX: -outer.minX, y: -outer.minY)
        let size = CGSize(width: max(1, outer.width), height: max(1, outer.height))
        return Layout(
            letters: letters.copy(using: &shift) ?? letters.frozen(),
            doodles: doodles.map { Doodle(shape: $0.shape.copy(using: &shift) ?? $0.shape.frozen(), colour: $0.colour) },
            all: all.copy(using: &shift) ?? all.frozen(),
            border: border.copy(using: &shift) ?? border.frozen(),
            grain: grain(size, seed: seed),
            size: size
        )
    }

    // MARK: - Doodles, each about `size` across and centred on the origin

    /** a chubby five-pointed star */
    private static func star(_ size: CGFloat) -> CGPath {
        let path = CGMutablePath()
        for k in 0..<10 {
            let r = k % 2 == 0 ? size / 2 : size * 0.24
            let a = -CGFloat.pi / 2 + CGFloat(k) * .pi / 5
            let p = CGPoint(x: r * cos(a), y: r * sin(a))
            if k == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        path.closeSubpath()
        // rounded, like it was drawn with a blunt stick
        return path.copy(strokingWithWidth: size * 0.1, lineCap: .round, lineJoin: .round, miterLimit: 1).union(path)
    }

    /** a four-pointed sparkle with curved-in sides */
    private static func sparkle(_ size: CGFloat) -> CGPath {
        let path = CGMutablePath()
        let r = size / 2
        let tips = (0..<4).map { k -> CGPoint in
            let a = -CGFloat.pi / 2 + CGFloat(k) * .pi / 2
            return CGPoint(x: r * cos(a), y: r * sin(a))
        }
        path.move(to: tips[0])
        for k in 1...4 {
            let tip = tips[k % 4]
            path.addQuadCurve(to: tip, control: CGPoint(x: (tips[k - 1].x + tip.x) * 0.08, y: (tips[k - 1].y + tip.y) * 0.08))
        }
        path.closeSubpath()
        return path.copy(strokingWithWidth: size * 0.08, lineCap: .round, lineJoin: .round, miterLimit: 1).union(path)
    }

    /** a spiral drawn in one stroke from the middle out */
    private static func spiral(_ size: CGFloat) -> CGPath {
        let line = CGMutablePath()
        let turns: CGFloat = 1.75
        let steps = 80
        for k in 0...steps {
            let t = CGFloat(k) / CGFloat(steps)
            let a = t * turns * 2 * .pi
            let r = size * 0.04 + t * size * 0.46
            let p = CGPoint(x: r * cos(a), y: r * sin(a))
            if k == 0 { line.move(to: p) } else { line.addLine(to: p) }
        }
        return line.copy(strokingWithWidth: size * 0.11, lineCap: .round, lineJoin: .round, miterLimit: 1).normalized()
    }

    /** a wavy squiggle, a quick wiggle of the stick */
    private static func curl(_ size: CGFloat) -> CGPath {
        let line = CGMutablePath()
        let steps = 60
        for k in 0...steps {
            let t = CGFloat(k) / CGFloat(steps)
            let p = CGPoint(x: (t - 0.5) * size, y: sin(t * 3 * .pi) * size * 0.17)
            if k == 0 { line.move(to: p) } else { line.addLine(to: p) }
        }
        return line.copy(strokingWithWidth: size * 0.13, lineCap: .round, lineJoin: .round, miterLimit: 1).normalized()
    }

    /** the paper's tooth: dense little flecks where the pastel skipped */
    private static func grain(_ size: CGSize, seed: UInt32) -> CGPath {
        let path = CGMutablePath()
        var s = seed
        let count = Int(size.width * size.height / 9)
        for _ in 0..<count {
            s = 1_664_525 &* s &+ 1_013_904_223
            let x = CGFloat(s % 10_000) / 10_000 * size.width
            s = 1_664_525 &* s &+ 1_013_904_223
            let y = CGFloat(s % 10_000) / 10_000 * size.height
            s = 1_664_525 &* s &+ 1_013_904_223
            let d = 0.3 + CGFloat(s % 100) / 100 * 0.6
            path.addEllipse(in: CGRect(x: x, y: y, width: d, height: d * 0.8))
        }
        return path.frozen()
    }
}

struct PastelSticker: View {
    let words: String
    let width: CGFloat

    var body: some View {
        let layout = PastelArt.layout(words)
        let theme = StickerTheme.current.pastel
        let paper = Self.color(theme.paper)
        let scale = width / layout.size.width
        Canvas { gc, _ in
            gc.scaleBy(x: scale, y: scale)
            gc.fill(Path(layout.border), with: .color(paper))

            Self.scrub(gc, Path(layout.letters), Self.color(theme.ink), turn: 0.5)
            for (i, doodle) in layout.doodles.enumerated() {
                let colour = Self.color(theme.doodles[doodle.colour % max(1, theme.doodles.count)])
                Self.scrub(gc, Path(doodle.shape), colour, turn: CGFloat(i) * 1.1)
            }

            // the paper's tooth showing through every bit of pastel
            var tooth = gc
            tooth.clip(to: Path(layout.all))
            tooth.fill(Path(layout.grain), with: .color(paper.opacity(0.42)))
        }
        .frame(width: width, height: width * layout.size.height / layout.size.width)
        .accessibilityLabel(PastelArt.lines(words).joined(separator: " "))
    }

    /** Pastel scrubbed into a shape: a solid lay, strokes over it, and a crumbly edge. */
    private static func scrub(_ gc: GraphicsContext, _ shape: Path, _ ink: Color, turn: CGFloat) {
        gc.fill(shape, with: .color(ink.opacity(0.95)))
        var strokes = gc
        strokes.clip(to: shape)
        strokes.rotate(by: .radians(turn))
        strokes.stroke(scribble, with: .color(Color.white.opacity(0.09)), lineWidth: 0.9)
        // the edge crumbles where the stick wore down
        gc.stroke(shape, with: .color(ink.opacity(0.7)),
                  style: StrokeStyle(lineWidth: 3.2, lineCap: .round, dash: [0.6, 1.4, 1.1, 0.9, 0.4, 1.8]))
        gc.stroke(shape, with: .color(ink.opacity(0.22)),
                  style: StrokeStyle(lineWidth: 3.8, lineCap: .round, dash: [0.3, 2.6, 0.5, 3.1], dashPhase: 1.3))
    }

    private static let scribble: Path = {
        var path = Path()
        var s: UInt32 = 13
        var y: CGFloat = -900
        while y < 900 {
            s = 1_664_525 &* s &+ 1_013_904_223
            let jitter = CGFloat(s % 100) / 100
            path.move(to: CGPoint(x: -900, y: y))
            path.addLine(to: CGPoint(x: 900, y: y + (jitter - 0.5) * 6))
            y += 1.6 + jitter * 1.6
        }
        return path
    }()

    static func color(_ v: SIMD3<Float>) -> Color { Color(red: Double(v.x), green: Double(v.y), blue: Double(v.z)) }
}
