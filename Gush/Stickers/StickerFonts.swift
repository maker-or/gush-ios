import CoreText
import Foundation

/**
 * The stickers' own faces, the same as the website's: Yellowtail (candy script), Chicle (glass),
 * Bagel Fat One (vinyl), Anton (chrome's block word) and Damion (sour gummy). They're loaded
 * straight from the bundled files, so the map builders can use them off the main thread.
 */
nonisolated enum StickerFace: String, CaseIterable, Sendable {
    case candy = "Yellowtail-Regular"
    case glass = "Chicle-Regular"
    case vinyl = "BagelFatOne-Regular"
    case block = "Anton-Regular"
    case gummy = "Damion-Regular"
}

nonisolated enum StickerFonts {
    private nonisolated(unsafe) static let descriptors: [StickerFace: CTFontDescriptor] = {
        var out: [StickerFace: CTFontDescriptor] = [:]
        for face in StickerFace.allCases {
            guard let url = Bundle.main.url(forResource: face.rawValue, withExtension: "ttf"),
                  let found = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor],
                  let first = found.first
            else { continue }
            out[face] = first
        }
        return out
    }()

    /** Load the faces once, early, so the first stickers don't wait on them. */
    static func register() {
        _ = descriptors
    }

    static func font(_ face: StickerFace, size: CGFloat) -> CTFont {
        if let descriptor = descriptors[face] {
            return CTFontCreateWithFontDescriptor(descriptor, size, nil)
        }
        return CTFontCreateUIFontForLanguage(.system, size, nil)!
    }
}
