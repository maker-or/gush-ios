import SwiftUI

/// Shared by the live artwork, Messages exports, shadows and confetti.
struct StickerTheme {
    /** a material's two ends: deep where it turns from the light, bright where it faces it */
    struct Pair {
        let deep: SIMD3<Float>
        let bright: SIMD3<Float>
    }

    /** the four colours everything is made from */
    struct Tones {
        let base: SIMD3<Float>
        let light: SIMD3<Float>
        let mid: SIMD3<Float>
        let dark: SIMD3<Float>

        /**
         * The three tones from a base: light toward white, mid toward the base's own blue, dark a
         * deep night version of it. A recipe applied once, when the theme is written down.
         */
        static func from(_ base: SIMD3<Float>, hue: SIMD3<Float>, night: SIMD3<Float>) -> Tones {
            func mix(_ a: SIMD3<Float>, _ b: SIMD3<Float>, _ t: Float) -> SIMD3<Float> { a + (b - a) * t }
            return Tones(base: base, light: mix(base, [1, 1, 1], 0.55), mid: mix(base, hue, 0.55), dark: mix(base, night, 0.8))
        }
    }

    let tones: Tones
    /** hard candy */
    let candy: Pair
    /** the colour chrome foil is silvered with, and its ink */
    let foil: SIMD3<Float>
    let ink: SIMD3<Float>
    /** every sticker's shadow on the surface */
    let shadow: SIMD3<Float>
    /** the printed label: its backing, the ring round each letter, and the letters */
    let label: (backing: SIMD3<Float>, outline: SIMD3<Float>, letters: SIMD3<Float>)
    /** the pixel comic sticker: its letters, its black (outline, drop, edge) and its border */
    let pixel: (fill: SIMD3<Float>, ink: SIMD3<Float>, border: SIMD3<Float>)
    /** the arcade sticker: letters' top and bottom, the dark outline, the block's lighter stripe */
    let arcade: (top: SIMD3<Float>, bottom: SIMD3<Float>, outline: SIMD3<Float>, stripeA: SIMD3<Float>)
    /** the texts sticker: their bubble and words, my bubble and words, the cut border */
    let texts: (theirs: SIMD3<Float>, theirsText: SIMD3<Float>, mine: SIMD3<Float>, mineText: SIMD3<Float>, border: SIMD3<Float>)
    /** the cut-out collage: the scraps' colours, the letters' colours, the backing and its edge */
    let collage: (scraps: [SIMD3<Float>], letters: [SIMD3<Float>], paper: SIMD3<Float>, edge: SIMD3<Float>)
    /** the globe badge: the globe's ground, its grid, the dark ring and banner, the words */
    let badge: (ground: SIMD3<Float>, grid: SIMD3<Float>, ink: SIMD3<Float>, letters: SIMD3<Float>)
    /** the disc sticker: its paper and its ink */
    let disc: (paper: SIMD3<Float>, ink: SIMD3<Float>)
    /** the die-cut sticker: its cut border, its letters and its heart */
    let diecut: (border: SIMD3<Float>, letters: SIMD3<Float>, heart: SIMD3<Float>)
    /** each material's own shadow, nil for the theme's one shadow (the gummy has none either way) */
    var shadows: [String: (SIMD3<Float>, Double)] = [:]

    static let current = lavenderHaze

    /** Home's lavender paper, with warm highlights and plum ink across the collection. */
    static let lavenderHaze: StickerTheme = {
        let plum: SIMD3<Float> = [0.20, 0.13, 0.32]
        let cream: SIMD3<Float> = [1, 0.98, 0.92]
        let butter: SIMD3<Float> = [1, 0.88, 0.55]
        let mint: SIMD3<Float> = [0.59, 0.94, 0.82]
        let iris: SIMD3<Float> = [0.37, 0.29, 0.73]
        return StickerTheme(
            tones: Tones.from([0.94, 0.93, 0.97], hue: iris, night: plum),
            candy: Pair(deep: [0.29, 0.12, 0.61], bright: [0.91, 0.67, 1]),
            foil: [0.91, 0.88, 1], ink: [0.13, 0.08, 0.23],
            shadow: [0.20, 0.14, 0.37],
            label: (backing: [1, 0.72, 0.55], outline: [0.64, 0.19, 0.34], letters: cream),
            pixel: (fill: mint, ink: plum, border: [0.55, 0.47, 0.90]),
            arcade: (top: butter, bottom: [1, 0.54, 0.60], outline: plum, stripeA: [0.57, 0.36, 0.75]),
            texts: (theirs: [0.88, 0.85, 0.98], theirsText: plum, mine: iris, mineText: [1, 1, 1], border: [1, 0.99, 1]),
            // The letter index advances by three, so even scraps get light ink and odd scraps get dark.
            collage: (
                scraps: [[0.65, 0.18, 0.39], mint, iris, butter, [0.16, 0.39, 0.43],
                         [1, 0.75, 0.80], plum, [0.81, 0.75, 1], [0.29, 0.32, 0.66], [1, 0.76, 0.58]],
                letters: [plum, cream, [0.29, 0.14, 0.37], [1, 0.94, 0.73]],
                paper: cream, edge: plum
            ),
            badge: (ground: [0.28, 0.60, 0.65], grid: [0.79, 1, 0.90], ink: [0.16, 0.17, 0.37], letters: cream),
            disc: (paper: butter, ink: [0.33, 0.16, 0.32]),
            diecut: (border: cream, letters: plum, heart: [0.91, 0.21, 0.39]),
            shadows: [
                "candy": ([0.30, 0.12, 0.53], 0.34),
                "chrome": ([0.16, 0.13, 0.31], 0.4),
            ]
        )
    }()

    /** Dusk: the page's bluish white (#EAF2FA), its blue, and a night navy for depth. */
    static let duskTones = Tones.from([0.918, 0.949, 0.98], hue: [0.36, 0.5, 0.68], night: [0.05, 0.13, 0.25])

    static let dusk: StickerTheme = {
        let t = duskTones
        return StickerTheme(
            tones: t,
            candy: Pair(deep: t.dark, bright: t.light),
            foil: t.light,
            ink: t.dark,
            shadow: t.dark,
            label: (backing: t.base, outline: t.dark, letters: t.base),
            pixel: (fill: t.light, ink: t.dark, border: t.mid),
            arcade: (top: t.light, bottom: t.base, outline: t.dark, stripeA: t.mid),
            texts: (theirs: t.base, theirsText: t.dark, mine: t.mid, mineText: t.light, border: t.light),
            collage: (scraps: [t.mid, t.base, t.dark, t.light], letters: [t.dark, t.light, t.mid], paper: t.light, edge: t.dark),
            badge: (ground: t.mid, grid: t.light, ink: t.dark, letters: t.light),
            disc: (paper: t.light, ink: t.dark),
            diecut: (border: t.light, letters: t.dark, heart: t.mid)
        )
    }()

    func shadowColor(_ opacity: Double) -> Color {
        Color(red: Double(shadow.x), green: Double(shadow.y), blue: Double(shadow.z)).opacity(opacity)
    }
}

extension StickerTheme {
    /**
     * The confetti a sticker bursts with as it's stuck down: bits of its own colours in this theme,
     * the ones it's mostly made of coming up more often, and last its brightest, for the sparkles.
     */
    func confetti(for kind: StickerKind) -> [Color] {
        func c(_ v: SIMD3<Float>) -> Color { Color(red: Double(v.x), green: Double(v.y), blue: Double(v.z)) }
        func mix(_ a: SIMD3<Float>, _ b: SIMD3<Float>, _ t: Float) -> SIMD3<Float> { a + (b - a) * t }
        switch kind {
        case .candy:
            return [candy.deep, mix(candy.deep, candy.bright, 0.5), mix(candy.deep, candy.bright, 0.5), candy.bright].map(c)
        case .chrome:
            // silver in a few lights, and its ink
            return [foil * 0.55, foil * 0.72, foil * 0.72, foil * 0.86, ink, foil].map(c)
        case .label:
            return [label.backing, label.backing, label.outline, label.outline, label.letters, label.outline].map(c)
        case .diecut:
            return [diecut.heart, diecut.heart, diecut.letters, diecut.border, diecut.heart].map(c)
        case .pixel:
            return [pixel.fill, pixel.fill, pixel.border, pixel.border, pixel.ink, pixel.fill].map(c)
        case .disc:
            return [disc.paper, disc.paper, disc.ink, disc.paper].map(c)
        case .badge:
            return [badge.ground, badge.ground, badge.grid, badge.grid, badge.ink, badge.letters, badge.grid].map(c)
        case .collage:
            return (collage.scraps + collage.letters + [collage.scraps[0]]).map(c)
        case .texts:
            return [texts.mine, texts.mine, texts.mine, texts.theirs, texts.border, texts.mine].map(c)
        case .arcade:
            return [arcade.top, arcade.bottom, arcade.bottom, arcade.stripeA, arcade.outline, arcade.top].map(c)
        }
    }
}
