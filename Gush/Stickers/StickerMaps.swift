import CoreGraphics
import CoreText
import Foundation

/**
 * The height maps behind the shiny stickers, built on the phone from any words. The same builders
 * as the website's, the Expo app's (src/lib/stickers/maps.ts) and gush-android's (Maps.kt), drawn
 * with Core Graphics and Core Text, at half the website's resolution (every pixel size is scaled
 * by S).
 *
 * Each map is one opaque RGBA image the Metal shaders (StickerShaders.metal) read to light it:
 *   candy   R height   G where there is candy     B tiny air bubbles
 *   chrome  R height   G where there is sticker   B black ink
 *   blank   R unused   G where the blank is       B its outline
 */
nonisolated struct StickerMap: Sendable {
    let w: Int
    let h: Int
    /** RGBA, row by row from the top; alpha is always 255 */
    let pixels: [UInt8]

    func image() -> CGImage? {
        guard let provider = CGDataProvider(data: Data(pixels) as CFData) else { return nil }
        return CGImage(
            width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
            provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent
        )
    }
}

nonisolated enum StickerMaps {
    static let S: CGFloat = 0.5
    static let candy = CGSize(width: 1400 * S, height: 620 * S)
    static let chrome = CGSize(width: 1400 * S, height: 900 * S)

    // MARK: - helpers

    private static func smoothstep(_ e0: Float, _ e1: Float, _ x: Float) -> Float {
        let t = min(1, max(0, (x - e0) / (e1 - e0)))
        return t * t * (3 - 2 * t)
    }

    /** A Park–Miller random stream, the same numbers as the website's for the same seed. */
    private struct Random {
        var s: Int
        mutating func next() -> Float {
            s = (s * 16807) % 2147483647
            return Float(Double(s) / 2147483647)
        }
    }

    /** Fast blur: three box blurs in a row approximate a gaussian of about `r` pixels. */
    private static func blur(_ src: [Float], _ w: Int, _ h: Int, _ r: CGFloat) throws -> [Float] {
        try Task.checkCancellation()
        var a = src
        var b = [Float](repeating: 0, count: src.count)
        let radius = min((w - 1) / 2, max(1, Int((r * 0.9).rounded())))
        let n = Float(radius * 2 + 1)
        try a.withUnsafeMutableBufferPointer { a in
            try b.withUnsafeMutableBufferPointer { b in
                for _ in 0..<3 {
                    // A cancelled export shares this builder with the next visible sticker.
                    try Task.checkCancellation()
                    for y in 0..<h {
                        let row = y * w
                        var sum: Float = 0
                        for x in -radius...radius { sum += a[row + min(w - 1, max(0, x))] }
                        // The bulk of the row has both edges inside the image.
                        let end = w - radius - 1
                        for x in 0..<radius {
                            b[row + x] = sum / n
                            sum += a[row + x + radius + 1] - a[row]
                        }
                        for x in radius..<end {
                            b[row + x] = sum / n
                            sum += a[row + x + radius + 1] - a[row + x - radius]
                        }
                        for x in end..<w {
                            b[row + x] = sum / n
                            sum += a[row + w - 1] - a[row + x - radius]
                        }
                    }
                    // Slide all columns together. Both edge rows are contiguous reads, and
                    // each column still accumulates in exactly the same order.
                    withUnsafeTemporaryAllocation(of: Float.self, capacity: w) { sums in
                        sums.initialize(repeating: 0)
                        for y in -radius...radius {
                            let row = min(h - 1, max(0, y)) * w
                            for x in 0..<w { sums[x] += b[row + x] }
                        }
                        for y in 0..<h {
                            let row = y * w
                            let add = min(h - 1, y + radius + 1) * w
                            let remove = max(0, y - radius) * w
                            for x in 0..<w {
                                a[row + x] = sums[x] / n
                                sums[x] += b[add + x] - b[remove + x]
                            }
                        }
                    }
                }
            }
        }
        return a
    }

    /** Paint something white on a clear w × h surface (y down) and hand back its coverage, 0–1 per pixel. */
    private static func coverage(_ w: Int, _ h: Int, _ paint: (CGContext) -> Void) -> [Float] {
        var bytes = [UInt8](repeating: 0, count: w * h)
        bytes.withUnsafeMutableBytes { buffer in
            guard let ctx = CGContext(
                data: buffer.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w,
                space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue
            ) else { return }
            ctx.translateBy(x: 0, y: CGFloat(h))
            ctx.scaleBy(x: 1, y: -1)
            ctx.setShouldAntialias(true)
            ctx.setFillColor(gray: 1, alpha: 1)
            ctx.setStrokeColor(gray: 1, alpha: 1)
            ctx.setLineJoin(.round)
            ctx.setLineCap(.round)
            paint(ctx)
        }
        return bytes.map { Float($0) / 255 }
    }

    /** Words as outlines: baseline at y = 0, starting at x = 0, y down. */
    private struct Words {
        let path: CGPath
        let width: CGFloat
        let ascent: CGFloat
        let descent: CGFloat
    }

    private static func words(_ text: String, _ face: StickerFace, _ size: CGFloat) -> Words {
        let font = StickerFonts.font(face, size: size)
        let line = CTLineCreateWithAttributedString(
            NSAttributedString(string: text, attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font])
        )
        var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
        let width = CGFloat(CTLineGetTypographicBounds(line, &ascent, &descent, &leading))
        let path = CGMutablePath()
        for run in (CTLineGetGlyphRuns(line) as? [CTRun]) ?? [] {
            let attributes = CTRunGetAttributes(run) as NSDictionary
            // CTFont has no meaningful `as?` (CF downcasts are always-succeed errors in Swift 6): check the type ID, then downcast
            guard let rawFont = attributes[kCTFontAttributeName as String],
                  CFGetTypeID(rawFont as CFTypeRef) == CTFontGetTypeID() else { continue }
            let runFont = unsafeDowncast(rawFont as AnyObject, to: CTFont.self)
            let count = CTRunGetGlyphCount(run)
            var glyphs = [CGGlyph](repeating: 0, count: count)
            var positions = [CGPoint](repeating: .zero, count: count)
            CTRunGetGlyphs(run, CFRange(location: 0, length: 0), &glyphs)
            CTRunGetPositions(run, CFRange(location: 0, length: 0), &positions)
            for i in 0..<count {
                // glyphs are drawn y up; flip each into the y-down map
                var t = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: positions[i].x, ty: -positions[i].y)
                if let glyph = CTFontCreatePathForGlyph(runFont, glyphs[i], &t) { path.addPath(glyph) }
            }
        }
        return Words(path: path, width: width, ascent: ascent, descent: descent)
    }

    private static func width(_ text: String, _ face: StickerFace, _ size: CGFloat) -> CGFloat {
        words(text, face, size).width
    }

    /** Fill a shape, with an extra round-joined stroke round it first when `stroke` > 0. */
    private static func draw(_ c: CGContext, _ path: CGPath, stroke: CGFloat) {
        if stroke > 0 {
            c.addPath(path)
            c.setLineWidth(stroke)
            c.strokePath()
        }
        c.addPath(path)
        c.fillPath()
    }

    /** Words centred on (0, 0), like a canvas with textAlign center and textBaseline middle. */
    private static func centred(_ c: CGContext, _ shape: Words, stroke: CGFloat) {
        c.saveGState()
        c.translateBy(x: -shape.width / 2, y: (shape.ascent - shape.descent) / 2)
        draw(c, shape.path, stroke: stroke)
        c.restoreGState()
    }

    private static func degrees(_ d: CGFloat) -> CGFloat { d * .pi / 180 }

    /** Everything the outside can't reach becomes solid, so the slab is always one piece. */
    private static func fillHoles(_ slab: inout [Float], _ w: Int, _ h: Int) throws {
        try Task.checkCancellation()
        var outside = [Bool](repeating: false, count: w * h)
        var stack: [Int] = []
        stack.reserveCapacity(w * h / 4)
        func push(_ i: Int) {
            if !outside[i] && slab[i] < 0.5 {
                outside[i] = true
                stack.append(i)
            }
        }
        for x in 0..<w {
            push(x)
            push((h - 1) * w + x)
        }
        for y in 0..<h {
            push(y * w)
            push(y * w + w - 1)
        }
        while let i = stack.popLast() {
            if i.isMultiple(of: 8192) { try Task.checkCancellation() }
            let x = i % w
            if x > 0 { push(i - 1) }
            if x < w - 1 { push(i + 1) }
            if i >= w { push(i - w) }
            if i < w * (h - 1) { push(i + w) }
        }
        for i in 0..<slab.count where !outside[i] { slab[i] = max(slab[i], 1) }
    }

    /** Trim the empty frame round the sticker (keeping a little room for its shadow and gloss). */
    private static func crop(_ map: StickerMap) -> StickerMap {
        let (w, h, px) = (map.w, map.h, map.pixels)
        var x0 = w, y0 = h, x1 = -1, y1 = -1
        for y in 0..<h {
            for x in 0..<w where px[(y * w + x) * 4 + 1] > 4 {
                x0 = min(x0, x); x1 = max(x1, x)
                y0 = min(y0, y); y1 = max(y1, y)
            }
        }
        if x1 < 0 { return map }
        let m = Int((Double(min(w, h)) * 0.03).rounded()) + 2
        x0 = max(0, x0 - m); y0 = max(0, y0 - m)
        x1 = min(w - 1, x1 + m); y1 = min(h - 1, y1 + m)
        let cw = x1 - x0 + 1, ch = y1 - y0 + 1
        var out = [UInt8](repeating: 0, count: cw * ch * 4)
        for y in 0..<ch {
            let from = ((y + y0) * w + x0) * 4
            out.replaceSubrange(y * cw * 4..<(y + 1) * cw * 4, with: px[from..<from + cw * 4])
        }
        return StickerMap(w: cw, h: ch, pixels: out)
    }

    private static func byte(_ v: Float) -> UInt8 { UInt8(max(0, min(255, v * 255))) }

    private static func noise(_ count: Int, seed: Int) -> [Float] {
        var random = Random(s: seed)
        return (0..<count).map { _ in random.next() - 0.5 }
    }

    // MARK: - candy

    /** A hard-candy lollipop: a rounded slab with the script words raised on it, rising to the right. */
    static func candy(_ text: String, seed: Int = 23) throws -> StickerMap {
        try Task.checkCancellation()
        let w = Int(candy.width), h = Int(candy.height)
        let measured = words(text, .candy, 300)
        let fontSize = min(420 * S, (300 * (CGFloat(w) * 0.74)) / max(1, measured.width), candyFitsHeight(measured, h))
        let script = words(text, .candy, fontSize)
        let paint = { (stroke: CGFloat) in
            coverage(w, h) { c in
                c.translateBy(x: CGFloat(w) / 2, y: CGFloat(h) / 2 + fontSize * 0.08)
                c.rotate(by: degrees(-8))
                centred(c, script, stroke: stroke)
            }
        }
        let letters = paint(0)
        let pad = (fontSize * 0.17).rounded()
        let grown = try blur(paint(pad * 2), w, h, 10 * S)
        var slab = grown.map { smoothstep(0.45, 0.55, $0) }
        try fillHoles(&slab, w, h)
        let rim = paint(max(1, (fontSize * 0.045).rounded()))

        let dome = try blur(slab, w, h, 20 * S)
        let raised = try blur(letters, w, h, 2 * S)
        let groove = try blur(rim, w, h, 2 * S)
        let edge = try blur(slab, w, h, 1)

        var bubbles = [Float](repeating: 0, count: w * h)
        var random = Random(s: seed)
        for _ in 0..<200 {
            let cx = CGFloat(random.next()) * CGFloat(w)
            let cy = CGFloat(random.next()) * CGFloat(h)
            if slab[Int(cy) * w + Int(cx)] < 1 { continue }
            let r = (1.2 + CGFloat(random.next() * random.next()) * 4.5) * S + 0.4
            for y in Int(floor(cy - r - 1))...Int(cy + r + 1) {
                for x in Int(floor(cx - r - 1))...Int(cx + r + 1) {
                    if x < 0 || y < 0 || x >= w || y >= h { continue }
                    let v = Float(min(1, r + 0.5 - hypot(CGFloat(x) - cx, CGFloat(y) - cy)))
                    bubbles[y * w + x] = max(bubbles[y * w + x], v)
                }
            }
        }

        var pixels = [UInt8](repeating: 255, count: w * h * 4)
        for i in 0..<w * h {
            if i.isMultiple(of: 8192) { try Task.checkCancellation() }
            let height = smoothstep(0, 0.6, dome[i]) * 0.65 + raised[i] * 0.5 - (groove[i] - raised[i] * 0.9) * 0.32
            pixels[i * 4] = byte(height / 1.15)
            pixels[i * 4 + 1] = byte(edge[i])
            pixels[i * 4 + 2] = byte(bubbles[i])
        }
        return crop(StickerMap(w: w, h: h, pixels: pixels))
    }

    /**
     * The biggest size whose words, with their slab round them, stay inside the candy's frame. Width
     * alone sets the size for most words, but one tall letter ("j", "f") would run off the bottom.
     */
    private static func candyFitsHeight(_ shape: Words, _ h: Int) -> CGFloat {
        let box = shape.path.boundingBoxOfPath
        let shift = (shape.ascent - shape.descent) / 2
        // the furthest the letters reach from the middle, per point of size (drawn 0.08 low)
        let reach = max(-(box.minY + shift) / 300 - 0.08, (box.maxY + shift) / 300 + 0.08)
        let tilt = degrees(8)
        let tall = reach * cos(tilt) + box.width / 600 * sin(tilt)
        // the slab grows 0.17 of the size round the letters, and its soft edge needs a little more
        return (CGFloat(h) / 2 - 12 * S) / (tall + 0.19)
    }

    // MARK: - chrome

    /**
     * A chrome die-cut sticker, like the website's "COMING Soon": a heavy block word on top and a
     * flowing script word under it, both silver foil with thick black outlines and a black drop, two
     * sparkle stars, all on a silver foil border cut round the lot.
     */
    static func chrome(block: String, script: String) throws -> StickerMap {
        try Task.checkCancellation()
        // sizes come from the sticker's frame; it's drawn with room all round so a long descender
        // ("try") or a wide word isn't cut off at the frame's edge (the crop trims the room off again)
        let W = chrome.width, H = chrome.height
        let room = (H * 0.2).rounded()
        let w = Int(W + room * 2), h = Int(H + room * 2)
        let top = block.uppercased()
        let blockSize = min(H * 0.4, (300 * (W * 0.76)) / max(1, width(top.isEmpty ? " " : top, .block, 300)))
        let scriptSize = min(H * 0.42, (300 * (W * 0.62)) / max(1, width(script.isEmpty ? " " : script, .candy, 300)))
        let outline = max(blockSize, scriptSize) * 0.11
        let heading = words(top, .block, blockSize)
        let subtitle = words(script, .candy, scriptSize)

        // everything, drawn with an extra stroke round it (0 = just the fills)
        let art = { (stroke: CGFloat, dx: CGFloat, dy: CGFloat) throws in
            try Task.checkCancellation()
            return coverage(w, h) { c in
                c.translateBy(x: room + W / 2 + dx, y: room + H / 2 + dy)
                c.rotate(by: degrees(-7))
                c.saveGState()
                c.translateBy(x: 0, y: -H * 0.17)
                if !top.isEmpty { centred(c, heading, stroke: stroke) }
                c.restoreGState()
                c.saveGState()
                c.translateBy(x: W * 0.06, y: H * 0.2)
                if !script.isEmpty { centred(c, subtitle, stroke: stroke) }
                c.restoreGState()
                // two sparkles to the left of the script
                func star(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) {
                    let p = CGMutablePath()
                    p.move(to: CGPoint(x: x, y: y - r))
                    p.addQuadCurve(to: CGPoint(x: x + r, y: y), control: CGPoint(x: x, y: y))
                    p.addQuadCurve(to: CGPoint(x: x, y: y + r), control: CGPoint(x: x, y: y))
                    p.addQuadCurve(to: CGPoint(x: x - r, y: y), control: CGPoint(x: x, y: y))
                    p.addQuadCurve(to: CGPoint(x: x, y: y - r), control: CGPoint(x: x, y: y))
                    p.closeSubpath()
                    draw(c, p, stroke: stroke)
                }
                star(-W * 0.36, H * 0.1, H * 0.1)
                star(-W * 0.31, H * 0.27, H * 0.055)
            }
        }

        let letters = try art(0, 0, 0)
        let inked = try art(outline * 2, 0, 0)
        let drop = try art(outline * 2, outline * 0.35, outline * 0.5)
        let border = try blur(art(outline * 2 + H * 0.09, 0, 0), w, h, 6 * S)
        var slab = (0..<w * h).map { smoothstep(0.42, 0.55, max(border[$0], inked[$0], drop[$0])) }
        try fillHoles(&slab, w, h)

        let raised = try blur(letters, w, h, 3 * S)
        let rim = try blur(inked, w, h, 2 * S)
        let dome = try blur(slab, w, h, 10 * S)
        let edge = try blur(slab, w, h, 1)
        let crinkle = try blur(noise(w * h, seed: 5), w, h, 6 * S)

        var pixels = [UInt8](repeating: 255, count: w * h * 4)
        for i in 0..<w * h {
            if i.isMultiple(of: 8192) { try Task.checkCancellation() }
            let ink = min(1, max(0, max(inked[i], drop[i]) - letters[i]))
            let height = smoothstep(0, 0.5, dome[i]) * 0.35 + rim[i] * 0.25 + raised[i] * 0.4 + crinkle[i] * 0.12 * slab[i]
            pixels[i * 4] = byte(height)
            pixels[i * 4 + 1] = byte(edge[i])
            pixels[i * 4 + 2] = byte(ink)
        }
        return crop(StickerMap(w: w, h: h, pixels: pixels))
    }

    // MARK: - blank

    /**
     * A sticker not earned yet: just its outer shape, traced loosely round the whole thing like a
     * die-cut blank, so the words inside can't be read. Built from the real sticker's map.
     */
    static func blank(_ map: StickerMap) throws -> StickerMap {
        try Task.checkCancellation()
        let pad = Int((Double(min(map.w, map.h)) * 0.08).rounded()) + 4
        let w = map.w + pad * 2, h = map.h + pad * 2
        var cover = [Float](repeating: 0, count: w * h)
        for y in 0..<map.h {
            for x in 0..<map.w { cover[(y + pad) * w + x + pad] = Float(map.pixels[(y * map.w + x) * 4 + 1]) / 255 }
        }
        // a wide blur with a low cut-off swells the shape and rounds it off, closing every gap between letters
        var soft = try blur(cover, w, h, CGFloat(pad) * 0.85)
        // and any hole left inside (a letter's counter) is filled, so no outline traces a letter
        var solid = soft.map { $0 > 0.13 ? Float(1) : 0 }
        try fillHoles(&solid, w, h)
        for i in 0..<solid.count where solid[i] >= 1 && soft[i] <= 0.13 { soft[i] = 1 }
        var pixels = [UInt8](repeating: 255, count: w * h * 4)
        for i in 0..<w * h {
            if i.isMultiple(of: 8192) { try Task.checkCancellation() }
            let shape = smoothstep(0.1, 0.16, soft[i])
            let rim = shape - smoothstep(0.17, 0.3, soft[i])
            pixels[i * 4] = 0
            pixels[i * 4 + 1] = byte(shape)
            pixels[i * 4 + 2] = byte(max(0, rim))
        }
        return StickerMap(w: w, h: h, pixels: pixels)
    }
}
