import Observation
import SwiftUI

/**
 * One sticker, drawn live with Metal: the words become a height map (built once, off the main
 * thread, then kept) and a shader (StickerShaders.metal) lights it as hard candy, glass and chrome,
 * puffy vinyl, chrome foil or sour gummy, with a soft shadow under it. `width` sets its size; its
 * height follows from the map's shape. The light leans with `tilt` on top of each material's
 * resting lean (the website's).
 */

enum Flavour: String, CaseIterable {
    case cherry, lime, grape, blueRaspberry, lemon

    var deep: SIMD3<Float> {
        switch self {
        case .cherry: [0.56, 0.015, 0.035]
        case .lime: [0.08, 0.4, 0.03]
        case .grape: [0.32, 0.04, 0.52]
        case .blueRaspberry: [0.02, 0.2, 0.66]
        case .lemon: [0.72, 0.48, 0]
        }
    }

    var bright: SIMD3<Float> {
        switch self {
        case .cherry: [1, 0.3, 0.24]
        case .lime: [0.62, 1, 0.3]
        case .grape: [0.8, 0.48, 1]
        case .blueRaspberry: [0.4, 0.8, 1]
        case .lemon: [1, 0.96, 0.42]
        }
    }

    var shadow: Color {
        switch self {
        case .cherry: Color(red: 120 / 255, green: 10 / 255, blue: 10 / 255).opacity(0.32)
        case .lime: Color(red: 20 / 255, green: 80 / 255, blue: 10 / 255).opacity(0.32)
        case .grape: Color(red: 60 / 255, green: 10 / 255, blue: 90 / 255).opacity(0.34)
        case .blueRaspberry: Color(red: 10 / 255, green: 30 / 255, blue: 110 / 255).opacity(0.34)
        case .lemon: Color(red: 110 / 255, green: 80 / 255, blue: 0).opacity(0.3)
        }
    }
}

/** What a sticker is: its material and words. */
enum StickerKind: Hashable {
    case candy(String, Flavour)
    case glass(String)
    case vinyl(String)
    case chrome(block: String, script: String)
    case gummy(String)

    var key: String {
        switch self {
        case let .candy(words, _): "candy:\(words)"
        case let .glass(words): "glass:\(words)"
        case let .vinyl(words): "vinyl:\(words)"
        case let .chrome(block, script): "chrome:\(block)|\(script)"
        case let .gummy(words): "gummy:\(words)"
        }
    }

    /** The map's frame before it's built (cropping makes the real one a little tighter). */
    var frame: CGSize {
        switch self {
        case .candy: StickerMaps.candy
        case .glass: StickerMaps.glass
        case .chrome: StickerMaps.chrome
        case let .vinyl(words): StickerMaps.vinylSize(words)
        case let .gummy(words): StickerMaps.gummySize(words)
        }
    }

    /** Where the light rests on each material (the site's resting tilt). */
    var restingTilt: SIMD2<Float> {
        switch self {
        case .candy, .glass, .gummy: [0.3, -0.3]
        case .vinyl: [0.25, -0.25]
        case .chrome: [0.3, -0.25]
        }
    }

    var shadow: Color? {
        switch self {
        case let .candy(_, flavour): flavour.shadow
        case .glass: Color(red: 10 / 255, green: 30 / 255, blue: 70 / 255).opacity(0.4)
        case .vinyl: Color(red: 120 / 255, green: 40 / 255, blue: 0).opacity(0.35)
        case .chrome: Color(red: 10 / 255, green: 20 / 255, blue: 40 / 255).opacity(0.4)
        // gummy sits on the page lit only by its own glow
        case .gummy: nil
        }
    }

    nonisolated func build() -> StickerMap {
        switch self {
        case let .candy(words, _): StickerMaps.candy(words)
        case let .glass(words): StickerMaps.glass(words)
        case let .vinyl(words): StickerMaps.vinyl(words)
        case let .chrome(block, script): StickerMaps.chrome(block: block, script: script)
        case let .gummy(words): StickerMaps.gummy(words)
        }
    }
}

/** The built maps, kept for the life of the app; each is built once, in the background. */
@Observable
final class StickerArt {
    static let shared = StickerArt()

    struct Built {
        let image: Image
        /** width / height of the cropped map */
        let aspect: CGFloat
    }

    private(set) var built: [String: Built] = [:]
    @ObservationIgnored private var building: Set<String> = []

    static func key(_ kind: StickerKind, blank: Bool) -> String { kind.key + (blank ? ":blank" : "") }

    func request(_ kind: StickerKind, blank: Bool = false) {
        let key = Self.key(kind, blank: blank)
        guard built[key] == nil, !building.contains(key) else { return }
        building.insert(key)
        Task.detached(priority: .userInitiated) {
            let sticker = kind.build()
            let map = blank ? StickerMaps.blank(sticker) : sticker
            guard let image = map.image() else { return }
            let aspect = CGFloat(map.w) / CGFloat(map.h)
            await MainActor.run {
                self.built[key] = Built(image: Image(decorative: image, scale: 1), aspect: aspect)
                self.building.remove(key)
            }
        }
    }

    func aspect(_ kind: StickerKind, blank: Bool = false) -> CGFloat {
        built[Self.key(kind, blank: blank)]?.aspect ?? built[kind.key]?.aspect ?? kind.frame.width / kind.frame.height
    }

    func image(_ kind: StickerKind, blank: Bool = false) -> Built? {
        built[Self.key(kind, blank: blank)]
    }
}

/** A sticker backing, with printed progress while sealed and warm paper once ready. */
struct BlankLook: Equatable {
    var fill: Double = 0
    var ready = false
}

struct StickerView: View {
    let kind: StickerKind
    let width: CGFloat
    var tilt: SIMD2<Float> = .zero
    /** how high it's lifted off the page (0 resting, 1 held): the shadow grows and softens */
    var lift: CGFloat = 0
    /** set for a sticker that isn't open yet: only its shape shows, never its words */
    var blank: BlankLook?

    private var art: StickerArt { .shared }

    var body: some View {
        let isBlank = blank != nil
        let height = width / art.aspect(kind, blank: isBlank)
        Group {
            if let blank, let built = art.image(kind, blank: true) {
                Rectangle()
                    .colorEffect(ShaderLibrary.blank(
                        .float2(width, height), .image(built.image), .float(Float(blank.fill)),
                        .float(blank.ready ? 1 : 0)
                    ))
                    .compositingGroup()
                    .shadow(
                        color: .black.opacity((blank.ready ? 0.25 : 0.14) + Double(lift) * 0.14),
                        radius: height * (0.025 + 0.045 * lift),
                        y: height * (0.025 + 0.055 * lift)
                    )
                    .transition(.opacity)
            } else if !isBlank, let built = art.image(kind) {
                Rectangle()
                    .colorEffect(shader(built.image, CGSize(width: width, height: height)))
                    .compositingGroup()
                    .shadow(
                        color: (kind.shadow ?? .black.opacity(0.25 * lift)).opacity(1 + Double(lift) * 0.4),
                        radius: height * (0.045 + 0.06 * lift),
                        y: height * (0.04 + 0.08 * lift)
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
            } else {
                Color.clear
            }
        }
        .frame(width: width, height: height)
        .animation(.smooth(duration: 0.35), value: art.image(kind, blank: isBlank) != nil)
        .animation(.smooth(duration: 0.6), value: blank)
        .onAppear { art.request(kind, blank: isBlank) }
        .onChange(of: isBlank) { _, now in art.request(kind, blank: now) }
    }

    private func shader(_ image: Image, _ size: CGSize) -> Shader {
        let lean = kind.restingTilt + tilt * 0.6
        let common: [Shader.Argument] = [.float2(size), .image(image), .float2(lean.x, lean.y)]
        switch kind {
        case let .candy(_, flavour):
            let d = flavour.deep, b = flavour.bright
            return Shader(function: ShaderLibrary.candy, arguments: common + [.float3(d.x, d.y, d.z), .float3(b.x, b.y, b.z)])
        case .glass: return Shader(function: ShaderLibrary.glass, arguments: common)
        case .vinyl: return Shader(function: ShaderLibrary.vinyl, arguments: common)
        case .chrome: return Shader(function: ShaderLibrary.chrome, arguments: common)
        case .gummy: return Shader(function: ShaderLibrary.gummy, arguments: common)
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
