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
    /** the pastel sticker: the paper, the letters' black, and the doodles' colours in turn */
    let pastel: (paper: SIMD3<Float>, ink: SIMD3<Float>, doodles: [SIMD3<Float>])
    /** the crayon sticker: the paper, and the waxes its letters take in turn */
    let crayon: (paper: SIMD3<Float>, waxes: [SIMD3<Float>])
    /**
     * the knitted sticker: the letters' wool and the swatch's. Read while the sticker is knitted off
     * the main thread, so it's a plain constant rather than part of `current`.
     */
    nonisolated static let knit: (yarn: SIMD3<Float>, ground: SIMD3<Float>) = (yarn: [0.94, 0.62, 0.78], ground: [0.2, 0.42, 0.22])
    /** each material's own shadow, nil for the theme's one shadow (the gummy has none either way) */
    var shadows: [String: (SIMD3<Float>, Double)] = [:]

    static let current = original

    /**
     * Original: each material in its own colours, the way the stickers were first made: cherry
     * candy, silver chrome with black ink, a yellow and tangerine label, and a black and red die-cut
     * on white. No violet: that's the app's own colour, so the stickers stay clear of it.
     */
    static let original = StickerTheme(
        tones: baseTones,
        candy: Pair(deep: [0.55, 0.02, 0.08], bright: [1.0, 0.45, 0.42]),
        foil: [0.94, 0.95, 0.98],
        ink: [0.035, 0.035, 0.035],
        shadow: [0.04, 0.08, 0.16],
        label: (backing: [1.0, 0.86, 0.12], outline: [1.0, 0.42, 0.08], letters: [1.0, 1.0, 1.0]),
        pixel: (fill: [0.86, 0.89, 0.0], ink: [0.02, 0.02, 0.02], border: [0.05, 0.63, 0.57]),
        arcade: (top: [1.0, 0.84, 0.3], bottom: [0.96, 0.47, 0.16], outline: [0.13, 0.14, 0.27], stripeA: [0.88, 0.38, 0.14]),
        texts: (theirs: [0.9, 0.9, 0.92], theirsText: [0.0, 0.0, 0.0], mine: [0.04, 0.5, 1.0], mineText: [1.0, 1.0, 1.0], border: [1.0, 1.0, 1.0]),
        collage: (
            scraps: [[0.93, 0.16, 0.48], [0.13, 0.45, 0.78], [0.98, 0.78, 0.13], [0.24, 0.72, 0.29],
                     [0.98, 0.6, 0.7], [0.89, 0.15, 0.13], [0.1, 0.55, 0.45], [0.04, 0.74, 0.86],
                     [0.98, 0.45, 0.1], [0.83, 0.9, 0.12]],
            letters: [[0.99, 0.86, 0.12], [0.36, 0.83, 0.92], [0.06, 0.06, 0.07], [1.0, 1.0, 1.0],
                      [0.98, 0.58, 0.13], [0.62, 0.9, 0.24], [0.93, 0.2, 0.47]],
            paper: [0.98, 0.95, 0.86],
            edge: [0.07, 0.07, 0.08]
        ),
        badge: (ground: [0.89, 0.25, 0.27], grid: [0.99, 0.86, 0.1], ink: [0.2, 0.2, 0.21], letters: [1.0, 1.0, 1.0]),
        disc: (paper: [0.97, 0.87, 0.15], ink: [0.17, 0.14, 0.07]),
        diecut: (border: [1.0, 1.0, 1.0], letters: [0.07, 0.07, 0.08], heart: [0.9, 0.08, 0.13]),
        // black pastel, and orange, pink, blue, yellow, lilac and mint doodles
        pastel: (paper: [1.0, 1.0, 1.0], ink: [0.07, 0.07, 0.08],
                 doodles: [[1.0, 0.5, 0.18], [0.98, 0.36, 0.7], [0.1, 0.66, 0.95], [0.97, 0.84, 0.25],
                           [0.66, 0.55, 0.98], [0.12, 0.76, 0.55]]),
        // a box of crayons: red, lime, yellow, pink, blue, orange, green
        crayon: (paper: [1.0, 0.995, 0.98],
                 waxes: [[0.9, 0.14, 0.22], [0.6, 0.84, 0.08], [1.0, 0.85, 0.1], [0.96, 0.45, 0.7],
                         [0.1, 0.58, 0.86], [1.0, 0.5, 0.14], [0.12, 0.62, 0.3]]),
        shadows: [
            "candy": ([90 / 255, 8 / 255, 16 / 255], 0.34),
            "chrome": ([10 / 255, 20 / 255, 40 / 255], 0.4),
        ]
    )

    /** the stickers' base tones: a bluish white (#EAF2FA), its blue, and a night navy for depth */
    static let baseTones = Tones.from([0.918, 0.949, 0.98], hue: [0.36, 0.5, 0.68], night: [0.05, 0.13, 0.25])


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
        case .crayon:
            return crayon.waxes.map(c)
        case .pastel:
            return ([pastel.ink] + pastel.doodles).map(c)
        case .knit:
            let wool = Self.knit
            return [wool.yarn, wool.yarn, wool.yarn * 0.8, wool.ground, wool.yarn].map(c)
        }
    }
}
