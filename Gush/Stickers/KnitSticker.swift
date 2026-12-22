import CoreGraphics
import CoreText
import SwiftUI

/**
 * The knitted sticker ("WARM HUGS"): a swatch of green knitting with chunky capitals knitted into
 * it in pink wool, every letter built from real stockinette stitches, the little V's of yarn in
 * columns. The pink stands a touch proud of the green and its edges are fuzzy with loose hairs.
 * Words are split into lines at "|" (or else at spaces). Colours come from the theme
 * (StickerTheme.knit).
 */
nonisolated enum KnitArt {
    // @unchecked Sendable: the image is immutable once drawn
    struct Layout: @unchecked Sendable {
        let image: CGImage?
        let size: CGSize
    }

    /** rows of stitches a capital stands */
    private static let capRows = 9
    /** rows between one line of words and the next */
    private static let lineGap = 3
    /** stitches of plain green round the words */
    private static let margin = 5
    /** the swatch is nearly square, a little taller than it is wide */
    private static let tallness: CGFloat = 1.1
    /** a stitch is a little wider than it is tall */
    private static let stitchAspect: CGFloat = 1.1
    /** pixels per stitch row in the drawn image */
    private static let rowPixels: CGFloat = 22

    static let cache = StickerCache<String, Layout>()

    static func layout(_ words: String) -> Layout {
        cache.value(for: words, build: build)
    }

    static func lines(_ words: String) -> [String] {
        let separator: Character = words.contains("|") ? "|" : " "
        return words.uppercased().split(separator: separator)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    // MARK: - Which stitches are pink

    private struct Chart {
        let columns: Int
        let rows: Int
        /** true where the stitch is knitted in the letters' wool */
        let ink: [Bool]
        /** true where the swatch has a stitch at all (its corners are rounded off) */
        let fabric: [Bool]

        func isInk(_ c: Int, _ r: Int) -> Bool {
            c >= 0 && r >= 0 && c < columns && r < rows && ink[r * columns + c]
        }
    }

    private static func chart(_ words: String) -> Chart {
        // wide and round, so the counters stay open at a dozen stitches tall
        let font = CTFontCreateWithName("AvenirNext-Heavy" as CFString, 100, nil)
        let cap = CTFontGetCapHeight(font)
        let rowHeight = cap / CGFloat(capRows)
        let columnWidth = rowHeight * stitchAspect

        // each line's letters, laid out flat, y down from the capitals' tops
        var shapes: [(path: CGPath, width: CGFloat)] = []
        for line in lines(words) {
            let attributed = NSAttributedString(string: line, attributes: [
                .init(kCTFontAttributeName as String): font,
                .init(kCTKernAttributeName as String): rowHeight * 1.4,
            ])
            let ctLine = CTLineCreateWithAttributedString(attributed)
            let path = CGMutablePath()
            for run in (CTLineGetGlyphRuns(ctLine) as? [CTRun]) ?? [] {
                let count = CTRunGetGlyphCount(run)
                var glyphs = [CGGlyph](repeating: 0, count: count)
                var points = [CGPoint](repeating: .zero, count: count)
                CTRunGetGlyphs(run, CFRange(location: 0, length: count), &glyphs)
                CTRunGetPositions(run, CFRange(location: 0, length: count), &points)
                for g in 0..<count {
                    guard let glyph = CTFontCreatePathForGlyph(font, glyphs[g], nil) else { continue }
                    path.addPath(glyph, transform: CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: points[g].x, ty: cap))
                }
            }
            let box = path.boundingBoxOfPath
            var shift = CGAffineTransform(translationX: -box.minX, y: 0)
            shapes.append((path.copy(using: &shift) ?? path, box.isNull ? 0 : box.width))
        }

        let widest = shapes.map(\.width).max() ?? 0
        let wordColumns = max(1, Int((widest / columnWidth).rounded(.up)))
        // the swatch's shape is set by the widest line; the letters then grow taller to fill it
        // (tall knitted capitals, up to twice their own height), the rest of the room left as green
        let lineCount = max(1, shapes.count)
        let gaps = (lineCount - 1) * lineGap
        var columns = wordColumns + margin * 2
        var rows = Int((CGFloat(columns) * stitchAspect * tallness).rounded(.up))
        let room = (rows - margin * 2 - gaps) / lineCount
        let letterRows = min(capRows * 2, max(capRows, room))
        let wordRows = lineCount * letterRows + gaps
        if wordRows + margin * 2 > rows {
            // many lines: the swatch grows taller, and wider to keep its shape
            rows = wordRows + margin * 2
            columns = max(columns, Int((CGFloat(rows) / stitchAspect / tallness).rounded(.up)))
        }
        let stretch = CGFloat(capRows) / CGFloat(letterRows)
        let left = (columns - wordColumns) / 2
        let above = (rows - wordRows) / 2
        var ink = [Bool](repeating: false, count: columns * rows)

        for (i, shape) in shapes.enumerated() {
            // centred, snapped to whole stitches so every line sits on the same columns
            let lead = ((CGFloat(wordColumns) * columnWidth - shape.width) / 2 / columnWidth).rounded() * columnWidth
            let top = above + i * (letterRows + lineGap)
            for r in 0..<letterRows {
                for c in 0..<wordColumns {
                    // five looks at the stitch: it's pink if most of it is inside a letter
                    let x = CGFloat(c) * columnWidth - lead, y = CGFloat(r) * rowHeight * stretch
                    let looks = [(0.5, 0.5), (0.25, 0.25), (0.75, 0.25), (0.25, 0.75), (0.75, 0.75)]
                    let inside = looks.filter { dx, dy in
                        shape.path.contains(CGPoint(x: x + dx * columnWidth, y: y + dy * rowHeight * stretch))
                    }.count
                    if inside >= 3 { ink[(top + r) * columns + left + c] = true }
                }
            }
        }

        // the swatch's corners rounded off by a couple of stitches
        var fabric = [Bool](repeating: true, count: columns * rows)
        let round = 3.2
        for r in 0..<rows {
            for c in 0..<columns {
                let dx = max(0, round - (Double(c) + 0.5), (Double(c) + 0.5) - (Double(columns) - round))
                let dy = max(0, round - (Double(r) + 0.5), (Double(r) + 0.5) - (Double(rows) - round))
                if dx > 0 && dy > 0 && dx * dx + dy * dy > round * round { fabric[r * columns + c] = false }
            }
        }
        return Chart(columns: columns, rows: rows, ink: ink, fabric: fabric)
    }

    // MARK: - Knitting it

    private static func build(_ words: String) -> Layout {
        let chart = chart(words)
        // Older two-line stickers can have much longer words. Bound the cached
        // bitmap without trimming the caption or changing the stitch layout.
        let h = min(rowPixels, 1152 / (CGFloat(chart.rows) + 0.4))
        let w = h * stitchAspect
        let size = CGSize(width: CGFloat(chart.columns) * w, height: CGFloat(chart.rows) * h + h * 0.4)
        let colours = StickerTheme.knit
        guard let gc = CGContext(data: nil, width: Int(size.width), height: Int(size.height), bitsPerComponent: 8,
                                 bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                 bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return Layout(image: nil, size: size) }
        // y down, like the chart
        gc.translateBy(x: 0, y: size.height)
        gc.scaleBy(x: 1, y: -1)

        var seed = words.unicodeScalars.reduce(UInt32(2_166_136_261)) { ($0 ^ $1.value) &* 16_777_619 }
        func random() -> CGFloat {
            seed = 1_664_525 &* seed &+ 1_013_904_223
            return CGFloat(seed >> 8) / CGFloat(1 << 24)
        }

        // the fabric's depth, so no daylight shows between the stitches
        func fill(_ colour: SIMD3<Float>, where wanted: (Int, Int) -> Bool) {
            gc.setFillColor(CGColor(srgbRed: CGFloat(colour.x), green: CGFloat(colour.y), blue: CGFloat(colour.z), alpha: 1))
            for r in 0..<chart.rows {
                for c in 0..<chart.columns where wanted(c, r) {
                    gc.fill(CGRect(x: CGFloat(c) * w - 0.5, y: CGFloat(r) * h + h * 0.2, width: w + 1, height: h + 0.5))
                }
            }
        }
        fill(colours.ground * 0.45) { c, r in chart.fabric[r * chart.columns + c] }
        // the green swatch first, then the pink knitted over it, lifted off it by its own shadow
        knit(gc, chart, w: w, h: h, yarn: colours.ground, random: random) { c, r in chart.fabric[r * chart.columns + c] && !chart.isInk(c, r) }
        gc.saveGState()
        gc.setShadow(offset: CGSize(width: 0, height: h * 0.18), blur: h * 0.45,
                     color: CGColor(srgbRed: 0.02, green: 0.1, blue: 0.04, alpha: 0.55))
        gc.beginTransparencyLayer(auxiliaryInfo: nil)
        fill(colours.yarn * 0.6) { c, r in chart.isInk(c, r) }
        knit(gc, chart, w: w, h: h, yarn: colours.yarn, random: random) { c, r in chart.isInk(c, r) }
        fuzz(gc, chart, w: w, h: h, yarn: colours.yarn, random: random)
        gc.endTransparencyLayer()
        gc.restoreGState()

        return Layout(image: gc.makeImage(), size: size)
    }

    /** One V per stitch where `wanted`, a row at a time from the top, each row tucked under the one below. */
    private static func knit(_ gc: CGContext, _ chart: Chart, w: CGFloat, h: CGFloat, yarn: SIMD3<Float>,
                             random: () -> CGFloat, wanted: (Int, Int) -> Bool) {
        for r in 0..<chart.rows {
            for c in 0..<chart.columns where wanted(c, r) {
                let shade = 0.92 + random() * 0.14 // no two stitches quite the same
                let x = CGFloat(c) * w + w / 2 + (random() - 0.5) * w * 0.06
                let y = CGFloat(r) * h + h * 0.62
                for side in [-1.0, 1.0] as [CGFloat] {
                    leg(gc, at: CGPoint(x: x + side * w * 0.22, y: y), angle: -side * 0.48,
                        w: w * 0.6, h: h * 1.45, yarn: yarn * Float(shade), random: random)
                }
            }
        }
    }

    /** One leg of a stitch: a plump twist of yarn, darker where it dips into the fabric. */
    private static func leg(_ gc: CGContext, at centre: CGPoint, angle: CGFloat, w: CGFloat, h: CGFloat,
                            yarn: SIMD3<Float>, random: () -> CGFloat) {
        func colour(_ v: SIMD3<Float>, _ a: CGFloat = 1) -> CGColor {
            CGColor(srgbRed: CGFloat(min(1, v.x)), green: CGFloat(min(1, v.y)), blue: CGFloat(min(1, v.z)), alpha: a)
        }
        gc.saveGState()
        gc.translateBy(x: centre.x, y: centre.y)
        gc.rotate(by: angle)
        let body = CGRect(x: -w / 2, y: -h / 2, width: w, height: h)
        gc.setFillColor(colour(yarn * 0.62))
        gc.fillEllipse(in: body)
        gc.setFillColor(colour(yarn * 0.86))
        gc.fillEllipse(in: body.insetBy(dx: w * 0.1, dy: h * 0.07))
        gc.setFillColor(colour(yarn))
        gc.fillEllipse(in: CGRect(x: -w * 0.3, y: -h * 0.4, width: w * 0.56, height: h * 0.62))
        // light catching the top of the twist
        gc.setFillColor(colour(yarn * 1.12 + SIMD3(repeating: 0.06), 0.7))
        gc.fillEllipse(in: CGRect(x: -w * 0.16, y: -h * 0.32, width: w * 0.26, height: h * 0.3))
        // the plies twisting round each other
        gc.addEllipse(in: body)
        gc.clip()
        gc.setStrokeColor(colour(yarn * 0.55, 0.45))
        gc.setLineWidth(max(0.6, w * 0.07))
        gc.setLineCap(.round)
        for k in 0..<4 {
            let y = -h * 0.42 + CGFloat(k) * h * 0.27 + (random() - 0.5) * h * 0.05
            gc.move(to: CGPoint(x: -w * 0.5, y: y))
            gc.addLine(to: CGPoint(x: w * 0.5, y: y + h * 0.16))
        }
        gc.strokePath()
        gc.restoreGState()
    }

    /** Loose hairs of wool standing off the letters' edges, and a few lying across them. */
    private static func fuzz(_ gc: CGContext, _ chart: Chart, w: CGFloat, h: CGFloat, yarn: SIMD3<Float>,
                             random: () -> CGFloat) {
        gc.saveGState()
        gc.setLineCap(.round)
        for r in 0..<chart.rows {
            for c in 0..<chart.columns where chart.isInk(c, r) {
                let edges = [(-1, 0), (1, 0), (0, -1), (0, 1)].filter { !chart.isInk(c + $0.0, r + $0.1) }
                let hairs = edges.isEmpty ? (random() < 0.35 ? 1 : 0) : 3 + edges.count * 2
                for _ in 0..<hairs {
                    let start = CGPoint(x: (CGFloat(c) + random()) * w, y: (CGFloat(r) + random()) * h)
                    let out: CGPoint
                    if !edges.isEmpty {
                        let edge = edges[min(edges.count - 1, Int(random() * CGFloat(edges.count)))]
                        out = CGPoint(x: CGFloat(edge.0) + (random() - 0.5) * 1.2, y: CGFloat(edge.1) + (random() - 0.5) * 1.2)
                    } else {
                        let a = random() * .pi * 2
                        out = CGPoint(x: cos(a), y: sin(a))
                    }
                    let length = h * (0.4 + random() * 0.8)
                    let end = CGPoint(x: start.x + out.x * length, y: start.y + out.y * length)
                    let bend = CGPoint(x: (start.x + end.x) / 2 + (random() - 0.5) * h * 0.4,
                                       y: (start.y + end.y) / 2 + (random() - 0.5) * h * 0.4)
                    let light = yarn * Float(0.95 + random() * 0.2)
                    gc.setStrokeColor(CGColor(srgbRed: CGFloat(min(1, light.x)), green: CGFloat(min(1, light.y)),
                                              blue: CGFloat(min(1, light.z)), alpha: 0.7 + random() * 0.3))
                    gc.setLineWidth(h * (0.04 + random() * 0.04))
                    gc.move(to: start)
                    gc.addQuadCurve(to: end, control: bend)
                    gc.strokePath()
                }
            }
        }
        gc.restoreGState()
    }
}

struct KnitSticker: View {
    let words: String
    let width: CGFloat

    var body: some View {
        let layout = KnitArt.layout(words)
        let height = width * layout.size.height / layout.size.width
        Group {
            if let image = layout.image {
                Image(decorative: image, scale: 1).resizable().interpolation(.high)
            } else {
                Color.clear
            }
        }
        .frame(width: width, height: height)
        .accessibilityLabel(KnitArt.lines(words).joined(separator: " ").lowercased())
    }
}
