import CoreText
import Foundation

/// The recording animation uses Anton for its headline.
nonisolated enum StickerFace: String, CaseIterable, Sendable {
    case block = "Anton-Regular"
}

nonisolated enum StickerFonts {
    // unsafe only because CTFontDescriptor isn't Sendable: the dictionary is built once
    // (static-let initialization is thread-safe) and never mutated afterwards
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

    /** Load the bundled face before the recording animation starts. */
    static func register() {
        _ = descriptors
    }

    static func font(_ face: StickerFace, size: CGFloat) -> CTFont {
        if let descriptor = descriptors[face] {
            return CTFontCreateWithFontDescriptor(descriptor, size, nil)
        }
        // a bundled face failed to load: degrade to a system font rather than crash
        if let system = CTFontCreateUIFontForLanguage(.system, size, nil) { return system }
        return CTFontCreateWithName("Helvetica" as CFString, size, nil)
    }
}

nonisolated extension CGPath {
    /** An immutable copy of this path, for sharing across threads in the sticker caches. */
    func frozen() -> CGPath {
        if let copied = copy(using: nil) { return copied }
        var identity = CGAffineTransform.identity
        return CGPath(rect: .null, transform: &identity)
    }
}
