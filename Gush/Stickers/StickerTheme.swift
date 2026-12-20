import SwiftUI

/// Shared by the live artwork, Messages exports, shadows and confetti.
struct StickerTheme {
    let shadow: SIMD3<Float>
    /** the pastel sticker: the paper, the letters' black, and the doodles' colours in turn */
    let pastel: (paper: SIMD3<Float>, ink: SIMD3<Float>, doodles: [SIMD3<Float>])
    /** the crayon sticker: the paper, and the waxes its letters take in turn */
    let crayon: (paper: SIMD3<Float>, waxes: [SIMD3<Float>])
    /**
     * the knitted sticker: the letters' wool and the swatch's. Read while the sticker is knitted off
     * the main thread, so it's a plain constant rather than part of `current`.
     */
    nonisolated static let knit: (yarn: SIMD3<Float>, ground: SIMD3<Float>) = (yarn: [0.94, 0.62, 0.78], ground: [0.2, 0.42, 0.22])

    static let current = StickerTheme(
        shadow: [0.04, 0.08, 0.16],
        // black pastel, and orange, pink, blue, yellow, lilac and mint doodles
        pastel: (paper: [1.0, 1.0, 1.0], ink: [0.07, 0.07, 0.08],
                 doodles: [[1.0, 0.5, 0.18], [0.98, 0.36, 0.7], [0.1, 0.66, 0.95], [0.97, 0.84, 0.25],
                           [0.66, 0.55, 0.98], [0.12, 0.76, 0.55]]),
        // a box of crayons: red, lime, yellow, pink, blue, orange, green
        crayon: (paper: [1.0, 0.995, 0.98],
                 waxes: [[0.9, 0.14, 0.22], [0.6, 0.84, 0.08], [1.0, 0.85, 0.1], [0.96, 0.45, 0.7],
                         [0.1, 0.58, 0.86], [1.0, 0.5, 0.14], [0.12, 0.62, 0.3]])
    )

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
        switch kind {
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
