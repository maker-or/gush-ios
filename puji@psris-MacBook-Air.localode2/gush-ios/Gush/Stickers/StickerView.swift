import Observation
import SwiftUI

/**
 * One sticker, drawn live with Metal: the words become a height map (built once, off the main
 * thread, then kept) and a shader (StickerShaders.metal) lights it as hard candy, glass and chrome,
 * puffy vinyl, chrome foil or sour gummy, with a soft shadow under it. `width` sets its size; its
 * height follows from the map's shape. The light leans with `tilt` on top of each material's
 * resting lean (the website's).
 */

/** What a sticker is: its material and words. */
enum StickerKind: Hashable, Codable {
    case candy(String)
    case chrome(block: String, script: String)
    /** the printed label: block capitals, lines broken at "|" (LabelSticker) */
    case label(String)
    /** bold slab-serif words cut out with a thick border, "♥" for a heart (DieCutSticker) */
    case diecut(String)
    /** fat pixel comic capitals with a drop and a border ("OOPS!") (PixelSticker) */
    case pixel(String)
    /** words fanned round a punched paper disc in felt-tip capitals ("WEIRD HUH?") (DiscSticker) */
    case disc(String)
    /** a globe badge with a slanted banner of heavy italic words (BadgeSticker) */
    case badge(String)
    /** letters cut from magazines, each on its own torn scrap ("FOREVER YOUNG") (CollageSticker) */
    case collage(String)
    /** a little text conversation in message bubbles, messages split at "|" (TextsSticker) */
    case texts(String)
    /** words in a 5 × 5 pixel font on a striped block, like an arcade title (ArcadeSticker) */
    case arcade(String)

    var key: String {
        switch self {
        case let .candy(words): "candy:\(words)"
        case let .chrome(block, script): "chrome:\(block)|\(script)"
        case let .label(words): "label:\(words)"
        case let .diecut(words): "diecut:\(words)"
        case let .pixel(words): "pixel:\(words)"
        case let .disc(words): "disc:\(words)"
        case let .badge(words): "badge:\(words)"
        case let .collage(words): "collage:\(words)"
        case let .texts(words): "texts:\(words)"
        case let .arcade(words): "arcade:\(words)"
        }
    }

    /** The map's frame before it's built (cropping makes the real one a little tighter). */
    var frame: CGSize {
        switch self {
        case .candy: StickerMaps.candy
        case .chrome: StickerMaps.chrome
        case let .label(words): LabelArt.layout(words).size
        case let .diecut(words): DieCutArt.layout(words).size
        case let .pixel(words): PixelArt.layout(words).size
        case .disc: CGSize(width: 1, height: 1)
        case .badge: BadgeArt.size
        case let .collage(words): CollageArt.layout(words).size
        case let .texts(words): TextsArt.layout(words).size
        case let .arcade(words):
            CGSize(width: ArcadeArt.layout(words).columns, height: ArcadeArt.layout(words).rows)
        }
    }

    /** Where the light rests on each material (the site's resting tilt). */
    var restingTilt: SIMD2<Float> {
        switch self {
        case .candy: [0.3, -0.3]
        case .chrome: [0.3, -0.25]
        case .label, .diecut, .pixel, .disc, .badge, .collage, .texts, .arcade: [0.2, -0.2]
        }
    }

    /** its shadow on the surface: always the theme's shade (the gummy glows on its own) */
    var shadow: Color? {
        switch self {
        default:
            let material = String(key.prefix { $0 != ":" })
            if let (c, a) = StickerTheme.current.shadows[material] {
                return Color(red: Double(c.x), green: Double(c.y), blue: Double(c.z)).opacity(a)
            }
            return StickerTheme.current.shadowColor(0.36)
        }
    }

    nonisolated func build() -> StickerMap {
        switch self {
        case let .candy(words): StickerMaps.candy(words)
        case let .chrome(block, script): StickerMaps.chrome(block: block, script: script)
        // drawn as vectors, not lit from a map: a one-pixel stand-in keeps the cache happy
        case .label, .diecut, .pixel, .disc, .badge, .collage, .texts, .arcade: StickerMap(w: 1, h: 1, pixels: [0, 0, 0, 255])
        }
    }
}

/** A counting semaphore as an actor: at most `limit` holders at once, the rest queue in order. */
private actor BuildGate {
    private let limit: Int
    private var running = 0
    private var waiters: [CheckedContinuation<Void, Never>] = []

    init(limit: Int) { self.limit = limit }

    func acquire() async {
        if running < limit, waiters.isEmpty { running += 1; return }
        await withCheckedContinuation { waiters.append($0) } // slot transfers on release; count unchanged
    }

    func release() {
        if waiters.isEmpty { running -= 1 } else { waiters.removeFirst().resume() }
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

    /** at most this many height maps building at once, however fast the grid scrolls */
    private static let buildGate = BuildGate(limit: 3)

    @concurrent private static func make(_ kind: StickerKind, blank: Bool) async -> Built? {
        let sticker = kind.build()
        let map = blank ? StickerMaps.blank(sticker) : sticker
        guard let image = map.image() else { return nil }
        return Built(image: Image(decorative: image, scale: 1), aspect: CGFloat(map.w) / CGFloat(map.h))
    }

    func request(_ kind: StickerKind, blank: Bool = false) {
        let key = Self.key(kind, blank: blank)
        guard built[key] == nil, !building.contains(key) else { return }
        building.insert(key)
        Task {
            await Self.buildGate.acquire()
            let made = await Self.make(kind, blank: blank)
            await Self.buildGate.release()
            // cleanup runs on every path: a failed build must not wedge this sticker forever
            if let made { built[key] = made }
            building.remove(key)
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
    /** false to leave its shadow off, for a view that casts one itself */
    var shadowed = true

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
                        color: shade(.black.opacity((blank.ready ? 0.25 : 0.14) + Double(lift) * 0.14)),
                        radius: height * (0.025 + 0.045 * lift),
                        y: height * (0.025 + 0.055 * lift)
                    )
                    .transition(.opacity)
            } else if !isBlank, case let .arcade(words) = kind {
                ArcadeSticker(words: words, width: width)
                    .shadow(
                        color: shade(StickerTheme.current.shadowColor(0.28 + Double(lift) * 0.12)),
                        radius: height * (0.03 + 0.06 * lift),
                        y: height * (0.04 + 0.08 * lift)
                    )
            } else if !isBlank, case let .texts(words) = kind {
                TextsSticker(words: words, width: width)
                    .shadow(
                        color: shade(StickerTheme.current.shadowColor(0.28 + Double(lift) * 0.12)),
                        radius: height * (0.03 + 0.06 * lift),
                        y: height * (0.04 + 0.08 * lift)
                    )
            } else if !isBlank, case let .collage(words) = kind {
                CollageSticker(words: words, width: width)
                    .shadow(
                        color: shade(StickerTheme.current.shadowColor(0.28 + Double(lift) * 0.12)),
                        radius: height * (0.03 + 0.06 * lift),
                        y: height * (0.04 + 0.08 * lift)
                    )
            } else if !isBlank, case let .badge(words) = kind {
                BadgeSticker(words: words, width: width)
                    .shadow(
                        color: shade(StickerTheme.current.shadowColor(0.28 + Double(lift) * 0.12)),
                        radius: height * (0.03 + 0.06 * lift),
                        y: height * (0.04 + 0.08 * lift)
                    )
            } else if !isBlank, case let .disc(words) = kind {
                DiscSticker(words: words, width: width)
                    .shadow(
                        color: shade(StickerTheme.current.shadowColor(0.28 + Double(lift) * 0.12)),
                        radius: height * (0.03 + 0.06 * lift),
                        y: height * (0.04 + 0.08 * lift)
                    )
            } else if !isBlank, case let .pixel(words) = kind {
                PixelSticker(words: words, width: width)
                    .shadow(
                        color: shade(StickerTheme.current.shadowColor(0.28 + Double(lift) * 0.12)),
                        radius: height * (0.03 + 0.06 * lift),
                        y: height * (0.04 + 0.08 * lift)
                    )
            } else if !isBlank, case let .diecut(words) = kind {
                DieCutSticker(words: words, width: width, shadedEdge: shadowed)
                    .shadow(
                        color: shade(StickerTheme.current.shadowColor(0.28 + Double(lift) * 0.12)),
                        radius: height * (0.03 + 0.06 * lift),
                        y: height * (0.04 + 0.08 * lift)
                    )
            } else if !isBlank, case let .label(words) = kind {
                LabelSticker(words: words, width: width)
                    .shadow(
                        color: shade(StickerTheme.current.shadowColor(0.3 + Double(lift) * 0.12)),
                        radius: height * (0.03 + 0.06 * lift),
                        y: height * (0.04 + 0.08 * lift)
                    )
            } else if !isBlank, let built = art.image(kind) {
                Rectangle()
                    .colorEffect(shader(built.image, CGSize(width: width, height: height)))
                    .compositingGroup()
                    .shadow(
                        color: shade((kind.shadow ?? .black.opacity(0.25 * lift)).opacity(1 + Double(lift) * 0.4)),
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

    private var theme: StickerTheme { .current }
    private func shade(_ color: Color) -> Color { shadowed ? color : .clear }
    private static func f3(_ v: SIMD3<Float>) -> Shader.Argument { .float3(v.x, v.y, v.z) }
    private static func pair(_ p: StickerTheme.Pair) -> [Shader.Argument] { [f3(p.deep), f3(p.bright)] }

    private func shader(_ image: Image, _ size: CGSize) -> Shader {
        let lean = kind.restingTilt + tilt * 0.6
        let common: [Shader.Argument] = [.float2(size), .image(image), .float2(lean.x, lean.y)]
        switch kind {
        case .candy:
            return Shader(function: ShaderLibrary.candy, arguments: common + Self.pair(theme.candy))
        case .chrome:
            return Shader(function: ShaderLibrary.chrome, arguments: common + [Self.f3(theme.foil), Self.f3(theme.ink)])
        case .label, .diecut, .pixel, .disc, .badge, .collage, .texts, .arcade:
            // never reached: these draw themselves
            return Shader(function: ShaderLibrary.candy, arguments: common + Self.pair(theme.candy))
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
