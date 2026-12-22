import CoreText
import SwiftUI

/**
 * The crayon sticker ("love you"): fat round lowercase letters coloured in with wax crayons, each
 * letter its own colour, tumbling down the sticker at a slant so they lean on and overlap each other.
 * Where two letters cross, the waxes mix like real crayon (red over lime goes olive). Each line of
 * words (split at "|", or else at spaces) starts a little lower and further right than the last.
 * Colours come from the theme (StickerTheme.crayon).
 */
nonisolated enum CrayonArt {
    // @unchecked Sendable: every path stored here is a frozen copy, never mutated after build
    struct Letter: @unchecked Sendable {
        let shape: CGPath
        /** where the letter sits, to turn its scribbles about */
        let centre: CGPoint
        /** which way the crayon was going when it was coloured in */
        let hatch: CGFloat
        let colour: Int
    }

    // @unchecked Sendable: every path stored here is a frozen copy, never mutated after build
    struct Layout: @unchecked Sendable {
        let letters: [Letter]
        let all: CGPath
        let border: CGPath
        /** the paper's tooth, showing through the wax */
        let grain: CGPath
        let size: CGSize
    }

    static let fontSize: CGFloat = 100
    /** how far the cut stands off the letters */
    private static let margin: CGFloat = 11
    /** how far down each line slants, in radians */
    private static let slant: CGFloat = 0.38
    /** how much of each letter's width the next one covers */
    private static let overlap: CGFloat = 0.24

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
        // a stable seed: String.hashValue changes every launch, and a sticker must never re-tumble
        var seed = words.unicodeScalars.reduce(UInt32(2_166_136_261)) { ($0 ^ $1.value) &* 16_777_619 }
        func random() -> CGFloat {
            seed = 1_664_525 &* seed &+ 1_013_904_223
            return CGFloat(seed >> 8) / CGFloat(1 << 24)
        }

        let along = CGPoint(x: cos(slant), y: sin(slant))
        var letters: [(path: CGPath, centre: CGPoint, hatch: CGFloat, colour: Int)] = []
        let all = CGMutablePath()
        var colour = 0

        for (row, line) in lines(words).enumerated() {
            // each line starts under the last one's second letter
            let origin = CGPoint(x: CGFloat(row) * fontSize * 0.34, y: CGFloat(row) * fontSize * 0.9)
            var cursor: CGFloat = 0
            var previous: CGFloat?
            for character in line {
                let utf16 = Array(String(character).utf16)
                var glyphs = [CGGlyph](repeating: 0, count: utf16.count)
                guard CTFontGetGlyphsForCharacters(font, utf16, &glyphs, utf16.count),
                      let raw = CTFontCreatePathForGlyph(font, glyphs[0], nil) else { continue }
                var advance = CGSize.zero
                CTFontGetAdvancesForGlyphs(font, .horizontal, glyphs, &advance, 1)

                // font space is y-up: flip it, then turn the letter about its own middle
                var flip = CGAffineTransform(scaleX: 1, y: -1)
                guard let upright = raw.copy(using: &flip) else { continue }
                let box = upright.boundingBoxOfPath
                let width = max(box.width, advance.width * 0.5)
                // the next letter lands on the last by a share of the narrower one, so an "i" never vanishes
                if let previous { cursor += (previous + width) / 2 - overlap * min(previous, width) }
                previous = width
                let wobble = (random() - 0.5) * fontSize * 0.12
                let centre = CGPoint(x: origin.x + along.x * cursor - along.y * wobble,
                                     y: origin.y + along.y * cursor + along.x * wobble)
                let turn = slant * 0.5 + (random() - 0.5) * 1.05
                var place = CGAffineTransform(translationX: -box.midX, y: -box.midY)
                    .concatenating(CGAffineTransform(rotationAngle: turn))
                    .concatenating(CGAffineTransform(translationX: centre.x, y: centre.y))
                guard let placed = upright.copy(using: &place) else { continue }

                letters.append((placed, centre, random() * .pi, colour))
                all.addPath(placed)
                colour += 1
            }
        }

        // the cut: every letter grown by the margin, round at the corners, filled solid
        let grown = all.copy(strokingWithWidth: margin * 2, lineCap: .round, lineJoin: .round, miterLimit: 1)
        let border = grown.union(all)
        let box = border.isEmpty ? CGRect(x: 0, y: 0, width: 1, height: 1) : border.boundingBoxOfPath
        var shift = CGAffineTransform(translationX: -box.minX, y: -box.minY)
        let size = CGSize(width: max(1, box.width), height: max(1, box.height))
        return Layout(
            letters: letters.map {
                Letter(shape: $0.path.copy(using: &shift) ?? $0.path.frozen(),
                       centre: $0.centre.applying(shift), hatch: $0.hatch, colour: $0.colour)
            },
            all: all.copy(using: &shift) ?? all.frozen(),
            border: border.copy(using: &shift) ?? border.frozen(),
            grain: grain(size, seed: seed),
            size: size
        )
    }

    /** Little flecks where the wax skipped over the paper's tooth, scattered over the whole sticker. */
    private static func grain(_ size: CGSize, seed: UInt32) -> CGPath {
        let path = CGMutablePath()
        var s = seed
        let count = Int(size.width * size.height / 14)
        for _ in 0..<count {
            s = 1_664_525 &* s &+ 1_013_904_223
            let x = CGFloat(s % 10_000) / 10_000 * size.width
            s = 1_664_525 &* s &+ 1_013_904_223
            let y = CGFloat(s % 10_000) / 10_000 * size.height
            s = 1_664_525 &* s &+ 1_013_904_223
            // flecks are dragged along with the crayon: longer than they are tall
            let long = 0.6 + CGFloat(s % 100) / 100 * 1.6
            path.addEllipse(in: CGRect(x: x, y: y, width: long, height: 0.55))
        }
        return path.frozen()
    }
}

struct CrayonSticker: View {
    let words: String
    let width: CGFloat

    var body: some View {
        let layout = CrayonArt.layout(words)
        let theme = StickerTheme.current.crayon
        let paper = Self.color(theme.paper)
        let scale = width / layout.size.width
        Canvas { gc, _ in
            gc.scaleBy(x: scale, y: scale)
            gc.fill(Path(layout.border), with: .color(paper))

            for (i, letter) in layout.letters.enumerated() {
                let shape = Path(letter.shape)
                let ink = Self.color(theme.waxes[letter.colour % max(1, theme.waxes.count)])
                // multiply: overlapping waxes mix and darken, like crayon layered on crayon
                var wax = gc
                wax.blendMode = .multiply
                wax.fill(shape, with: .color(ink.opacity(0.5)))

                // coloured in back and forth, then a lighter pass across the first
                var scribbled = wax
                scribbled.clip(to: shape)
                scribbled.translateBy(x: letter.centre.x, y: letter.centre.y)
                scribbled.rotate(by: .radians(letter.hatch))
                scribbled.stroke(Self.scribble, with: .color(ink.opacity(0.5)), lineWidth: 1.3)
                scribbled.rotate(by: .degrees(68))
                scribbled.stroke(Self.scribble, with: .color(ink.opacity(0.25)), lineWidth: 1.1)

                // the edge, gone over unevenly
                wax.stroke(shape, with: .color(ink.opacity(0.55)),
                           style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round,
                                              dash: [7, 1.5, 11, 2.5, 4, 1.2], dashPhase: CGFloat(i) * 9))
            }

            // the paper's tooth showing through all the wax
            var tooth = gc
            tooth.clip(to: Path(layout.all))
            tooth.fill(Path(layout.grain), with: .color(paper.opacity(0.7)))
        }
        .frame(width: width, height: width * layout.size.height / layout.size.width)
        .accessibilityLabel(CrayonArt.lines(words).joined(separator: " "))
    }

    /** Crayon going back and forth across a letter, a little uneven each time. */
    private static let scribble: Path = {
        var path = Path()
        var s: UInt32 = 7
        let reach: CGFloat = 80
        var y = -reach
        var right = true
        path.move(to: CGPoint(x: -reach, y: y))
        while y < reach {
            s = 1_664_525 &* s &+ 1_013_904_223
            let jitter = CGFloat(s % 100) / 100
            y += 0.7 + jitter * 1.2
            path.addLine(to: CGPoint(x: right ? reach : -reach, y: y + (jitter - 0.5) * 4))
            right.toggle()
        }
        return path
    }()

    static func color(_ v: SIMD3<Float>) -> Color { Color(red: Double(v.x), green: Double(v.y), blue: Double(v.z)) }
}
