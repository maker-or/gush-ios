import SwiftUI

/**
 * The colours every sticker material is lit in, set by the app's theme. We make the stickers and
 * we make the themes, so they're designed together: each theme fixes, ahead of time, the colours
 * of hard candy, chrome foil, the printed label and the die-cut, so a sticker always belongs on
 * the background it's stuck to. Nothing is worked out on the fly from the background; a theme is
 * a hand-picked palette.
 *
 * A theme starts from one base colour, the background's, and derives three tones from it, fixed
 * when the theme is defined: light (where a material faces the light), mid (its body in shade) and
 * dark (real depth: the turned-away side, ink, the ring round a label's letters, the shadow). Every
 * material is coloured from those four. One theme for now, Dusk, on the bluish-white page.
 */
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

    static let current = original

    /**
     * Original: each material in its own colours, the way the stickers were first made: grape
     * candy, silver chrome with black ink, a yellow and tangerine label, and a black and red die-cut
     * on white.
     */
    static let original = StickerTheme(
        tones: duskTones,
        candy: Pair(deep: [0.32, 0.04, 0.52], bright: [0.8, 0.48, 1]),
        foil: [0.94, 0.95, 0.98],
        ink: [0.035, 0.035, 0.035],
        shadow: [0.04, 0.08, 0.16],
        label: (backing: [1.0, 0.86, 0.12], outline: [1.0, 0.42, 0.08], letters: [1.0, 1.0, 1.0]),
        pixel: (fill: [0.86, 0.89, 0.0], ink: [0.02, 0.02, 0.02], border: [0.05, 0.63, 0.57]),
        arcade: (top: [1.0, 0.84, 0.3], bottom: [0.96, 0.47, 0.16], outline: [0.13, 0.14, 0.27], stripeA: [0.88, 0.38, 0.14]),
        texts: (theirs: [0.9, 0.9, 0.92], theirsText: [0.0, 0.0, 0.0], mine: [0.04, 0.5, 1.0], mineText: [1.0, 1.0, 1.0], border: [1.0, 1.0, 1.0]),
        collage: (
            scraps: [[0.93, 0.16, 0.48], [0.13, 0.45, 0.78], [0.98, 0.78, 0.13], [0.24, 0.72, 0.29],
                     [0.48, 0.33, 0.62], [0.89, 0.15, 0.13], [0.68, 0.18, 0.55], [0.04, 0.74, 0.86],
                     [0.98, 0.45, 0.1], [0.83, 0.9, 0.12]],
            letters: [[0.99, 0.86, 0.12], [0.36, 0.83, 0.92], [0.06, 0.06, 0.07], [1.0, 1.0, 1.0],
                      [0.98, 0.58, 0.13], [0.62, 0.9, 0.24], [0.93, 0.2, 0.47]],
            paper: [0.98, 0.95, 0.86],
            edge: [0.07, 0.07, 0.08]
        ),
        badge: (ground: [0.89, 0.25, 0.27], grid: [0.99, 0.86, 0.1], ink: [0.2, 0.2, 0.21], letters: [1.0, 1.0, 1.0]),
        disc: (paper: [0.97, 0.87, 0.15], ink: [0.17, 0.14, 0.07]),
        diecut: (border: [1.0, 1.0, 1.0], letters: [0.07, 0.07, 0.08], heart: [0.9, 0.08, 0.13]),
        shadows: [
            "candy": ([60 / 255, 10 / 255, 90 / 255], 0.34),
            "chrome": ([10 / 255, 20 / 255, 40 / 255], 0.4),
        ]
    )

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
