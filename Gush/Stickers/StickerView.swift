import StickerLabCore
import SwiftUI

nonisolated enum StickerKind: Hashable, Codable, Sendable {
    case crayon(String)
    case knit(String)
    case pastel(String)

    init(material: StickerLabCore.Material, words: String) {
        switch material {
        case .crayon: self = .crayon(words)
        case .knit: self = .knit(words)
        case .pastel: self = .pastel(words)
        }
    }

    var material: StickerLabCore.Material {
        switch self {
        case .crayon: .crayon
        case .knit: .knit
        case .pastel: .pastel
        }
    }

    var key: String {
        switch self {
        case let .crayon(words), let .knit(words), let .pastel(words): "\(material.rawValue):\(words)"
        }
    }

    // Read the original Swift enum payloads in journal.json. Synthesized
    // encoding writes only the three current cases on the next journal save.
    private enum StoredKind: String, CodingKey {
        case crayon, knit, pastel
        case candy, chrome, label, diecut, pixel, disc, badge, collage, texts, arcade
    }

    private enum Field: String, CodingKey { case _0, block, script }

    init(from decoder: Decoder) throws {
        let object = try decoder.container(keyedBy: StoredKind.self)
        guard object.allKeys.count == 1, let kind = object.allKeys.first else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                                                    debugDescription: "Expected one sticker design"))
        }
        let fields = try object.nestedContainer(keyedBy: Field.self, forKey: kind)
        switch kind {
        case .chrome:
            let lines = try [fields.decode(String.self, forKey: .block), fields.decode(String.self, forKey: .script)]
            self = .knit(lines.filter { !$0.isEmpty }.joined(separator: "|"))
        case .knit:
            self = .knit(try fields.decode(String.self, forKey: ._0))
        case .crayon, .candy, .pixel, .collage, .arcade:
            self = .crayon(try fields.decode(String.self, forKey: ._0))
        case .pastel, .label, .diecut, .disc, .badge, .texts:
            self = .pastel(try fields.decode(String.self, forKey: ._0))
        }
    }

    var frame: CGSize {
        switch self {
        case let .crayon(words): CrayonArt.layout(words).size
        case let .knit(words): KnitArt.layout(words).size
        case let .pastel(words): PastelArt.layout(words).size
        }
    }

    var layoutIsReady: Bool {
        switch self {
        case let .crayon(words): CrayonArt.cache[words] != nil
        case let .knit(words): KnitArt.cache[words] != nil
        case let .pastel(words): PastelArt.cache[words] != nil
        }
    }
}

final class StickerArt {
    static let shared = StickerArt()
    private let layouts = LayoutWorker()

    // A newly visible month can request the same print in dozens of cells.
    private actor LayoutWorker {
        func prepare(_ kind: StickerKind) {
            guard !Task.isCancelled, !kind.layoutIsReady else { return }
            _ = kind.frame
        }
    }

    func prepare(_ kind: StickerKind) async {
        if !kind.layoutIsReady { await layouts.prepare(kind) }
    }

    func aspect(_ kind: StickerKind) -> CGFloat {
        let frame = kind.frame
        return frame.width / frame.height
    }
}

struct StickerView: View {
    let kind: StickerKind
    let width: CGFloat
    var lift: CGFloat = 0
    var shadowed = true

    var body: some View {
        let height = width / StickerArt.shared.aspect(kind)
        printed
            .shadow(color: shadowed ? StickerTheme.current.shadowColor(0.28 + Double(lift) * 0.12) : .clear,
                    radius: height * (0.03 + 0.06 * lift), y: height * (0.04 + 0.08 * lift))
            .frame(width: width, height: height)
    }

    @ViewBuilder private var printed: some View {
        switch kind {
        case let .crayon(words): CrayonSticker(words: words, width: width)
        case let .knit(words): KnitSticker(words: words, width: width)
        case let .pastel(words): PastelSticker(words: words, width: width)
        }
    }
}

struct StickerThumbnail: View {
    let kind: StickerKind
    let width: CGFloat
    var fitSquare = false
    var shadowed = true
    @State private var prepared: StickerKind?

    var body: some View {
        if prepared == kind || kind.layoutIsReady {
            let fitted = fitSquare ? width * min(1, StickerArt.shared.aspect(kind)) : width
            StickerView(kind: kind, width: fitted, shadowed: shadowed)
        } else {
            Color.clear
                .task(id: kind) {
                    await StickerArt.shared.prepare(kind)
                    if !Task.isCancelled { prepared = kind }
                }
        }
    }
}

/**
 * A real paint roller, lying sideways so it rolls up and down the screen, for pasting a sticker
 * down: white fuzzy cover, metal frame, black handle trailing below. `spin` turns its nap.
 */
struct PasteRoller: View {
    static let aspect: CGFloat = 1.22 // width / height
    /** where the roller cover's middle sits in the view, as fractions: lay it on a sticker by this point */
    static let rollerCentre = UnitPoint(x: 0.444, y: 0.244)
    /** the cover's length as a fraction of the view's width */
    static let rollerLength: CGFloat = 0.8

    let height: CGFloat
    var spin: Double = 0
    var tilt: SIMD2<Float> = .zero

    var body: some View {
        let size = CGSize(width: height * Self.aspect, height: height)
        Rectangle()
            .colorEffect(ShaderLibrary.pasteRoller(.float2(size), .float2(tilt.x, tilt.y), .float(Float(spin))))
            .frame(width: size.width, height: size.height)
    }
}
