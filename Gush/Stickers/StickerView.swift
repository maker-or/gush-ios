import Observation
import SwiftUI

/** What a sticker is: its material and words. */
nonisolated enum StickerKind: Hashable, Codable, Sendable {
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
        case .candy: return StickerMaps.candy
        case .chrome: return StickerMaps.chrome
        case let .label(words): return LabelArt.layout(words).size
        case let .diecut(words): return DieCutArt.layout(words).size
        case let .pixel(words): return PixelArt.layout(words).size
        case .disc: return CGSize(width: 1, height: 1)
        case .badge: return BadgeArt.size
        case let .collage(words): return CollageArt.layout(words).size
        case let .texts(words): return TextsArt.layout(words).size
        case let .arcade(words):
            let layout = ArcadeArt.layout(words)
            return CGSize(width: layout.columns, height: layout.rows)
        }
    }

    /// A cache miss can involve thousands of Core Graphics path operations.
    /// Lazy grids can show their fixed cell while that work runs off the main actor.
    var layoutIsReady: Bool {
        if StickerLook.toy { return true } // the toy look lays out as it draws
        return switch self {
        case .candy, .chrome: true
        case let .label(words): LabelArt.cache[words] != nil
        case let .diecut(words): DieCutArt.cache[words] != nil
        case let .pixel(words): PixelArt.cache[words] != nil
        case let .disc(words): DiscArt.cache[words] != nil
        case let .badge(words): BadgeArt.cache[words] != nil
        case let .collage(words): CollageArt.cache[words] != nil
        case let .texts(words): TextsArt.cache[words] != nil
        case let .arcade(words): ArcadeArt.cache[words] != nil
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
    @MainActor var shadow: Color? {
        switch self {
        default:
            let material = String(key.prefix { $0 != ":" })
            if let (c, a) = StickerTheme.current.shadows[material] {
                return Color(red: Double(c.x), green: Double(c.y), blue: Double(c.z)).opacity(a)
            }
            return StickerTheme.current.shadowColor(0.36)
        }
    }

    var usesMetal: Bool {
        if StickerLook.toy { return false }
        return switch self {
        case .candy, .chrome: true
        default: false
        }
    }
}

/**
 * A cell observes just its own image. The cache can shed old maps under memory pressure.
 * A single builder bounds the large temporary buffers used for the blurs and flood fill.
 */
final class StickerArt {
    static let shared = StickerArt()

    @Observable final class Entry {
        let kind: StickerKind
        let blank: Bool
        fileprivate(set) var image: CGImage?

        init(kind: StickerKind, blank: Bool) {
            self.kind = kind
            self.blank = blank
        }

        var aspect: CGFloat {
            if let image { return CGFloat(image.width) / CGFloat(image.height) }
            let frame = kind.frame
            return frame.width / frame.height
        }
    }

    private let cache = NSCache<NSString, Entry>()
    private let builds = SerialWork()
    private let layouts = LayoutWorker()

    /// A newly visible month can request the same print in dozens of cells at once.
    /// Recheck on the worker so each wording is traced once and stale work is skipped.
    private actor LayoutWorker {
        func prepare(_ kind: StickerKind) {
            guard !Task.isCancelled, !kind.layoutIsReady else { return }
            switch kind {
            case let .disc(words): _ = DiscArt.layout(words)
            case let .badge(words): _ = BadgeArt.layout(words)
            default: _ = kind.frame
            }
        }
    }

    private init() {
        cache.countLimit = 48
        cache.totalCostLimit = 24 * 1024 * 1024
    }

    func prepare(_ kind: StickerKind) async {
        if kind.usesMetal {
            await load(kind)
        } else if !kind.layoutIsReady {
            await layouts.prepare(kind)
        }
    }

    func entry(_ kind: StickerKind, blank: Bool = false) -> Entry? {
        guard kind.usesMetal else { return nil }
        let key = ((blank ? "blank:" : "") + kind.key) as NSString
        if let hit = cache.object(forKey: key) { return hit }
        let entry = Entry(kind: kind, blank: blank)
        cache.setObject(entry, forKey: key)
        return entry
    }

    func aspect(_ kind: StickerKind, blank: Bool = false) -> CGFloat {
        if StickerLook.toy { return ToyArt.aspect(kind, blank: blank) }
        if let entry = entry(kind, blank: blank) { return entry.aspect }
        let frame = kind.frame
        return frame.width / frame.height
    }

    /// Recheck after waiting. Another view (or Messages) may have finished this exact map,
    /// or the requesting cell may have scrolled away before any CPU work was needed.
    @discardableResult
    func load(_ kind: StickerKind, blank: Bool = false) async -> CGImage? {
        guard let entry = entry(kind, blank: blank) else { return nil }
        return await load(entry)
    }

    @discardableResult
    func load(_ entry: Entry) async -> CGImage? {
        if let image = entry.image { return image }
        return await builds.run {
            guard !Task.isCancelled else { return nil }
            if let image = entry.image { return image }
            let kind = entry.kind, blank = entry.blank
            let work: PerformanceReport.Work = if case .chrome = kind { .chromeMap } else { .candyMap }
            let start = ContinuousClock.now
            let built: CGImage?
            do { built = try await Self.make(kind, blank: blank) }
            catch { return nil } // Cancelled builds have no finished map to cache or measure.
            Performance.finish(work, since: start, failed: built == nil)
            guard let image = built else { return nil }
            entry.image = image
            let key = ((blank ? "blank:" : "") + kind.key) as NSString
            cache.setObject(entry, forKey: key, cost: image.bytesPerRow * image.height)
            return image
        }
    }

    @concurrent private static func make(_ kind: StickerKind, blank: Bool) async throws -> CGImage? {
        let map: StickerMap
        switch kind {
        case let .candy(words): map = try StickerMaps.candy(words)
        case let .chrome(block, script): map = try StickerMaps.chrome(block: block, script: script)
        default: return nil
        }
        return (blank ? try StickerMaps.blank(map) : map).image()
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
    /** Only lit materials observe the sensor, never the enclosing grid or moment sheet. */
    var lighting: Tilt?

    var body: some View {
        if StickerLook.toy {
            let height = width / ToyArt.aspect(kind, blank: blank != nil)
            ToySticker(kind: kind, width: width, lean: lighting?.lean ?? tilt, blank: blank)
                .shadow(
                    color: shade(.black.opacity(0.16 + Double(lift) * 0.12)),
                    radius: height * (0.03 + 0.06 * lift),
                    y: height * (0.05 + 0.08 * lift)
                )
                .frame(width: width, height: height)
        } else if let entry = StickerArt.shared.entry(kind, blank: blank != nil) {
            litSticker(entry)
        } else if blank == nil {
            let height = width / StickerArt.shared.aspect(kind)
            let opacity: Double = if case .label = kind { 0.3 } else { 0.28 }
            printed
                .shadow(
                    color: shade(StickerTheme.current.shadowColor(opacity + Double(lift) * 0.12)),
                    radius: height * (0.03 + 0.06 * lift),
                    y: height * (0.04 + 0.08 * lift)
                )
                .frame(width: width, height: height)
        }
    }

    @ViewBuilder private var printed: some View {
        switch kind {
        case let .arcade(words): ArcadeSticker(words: words, width: width)
        case let .texts(words): TextsSticker(words: words, width: width)
        case let .collage(words): CollageSticker(words: words, width: width)
        case let .badge(words): BadgeSticker(words: words, width: width)
        case let .disc(words): DiscSticker(words: words, width: width)
        case let .pixel(words): PixelSticker(words: words, width: width)
        case let .diecut(words): DieCutSticker(words: words, width: width, shadedEdge: shadowed)
        case let .label(words): LabelSticker(words: words, width: width)
        case .candy, .chrome: EmptyView()
        }
    }

    private func litSticker(_ entry: StickerArt.Entry) -> some View {
        let height = width / entry.aspect
        return Group {
            if let blank, let image = entry.image {
                Rectangle()
                    .colorEffect(ShaderLibrary.blank(
                        .float2(width, height), .image(Image(decorative: image, scale: 1)), .float(Float(blank.fill)),
                        .float(blank.ready ? 1 : 0)
                    ))
                    .compositingGroup()
                    .shadow(
                        color: shade(.black.opacity((blank.ready ? 0.25 : 0.14) + Double(lift) * 0.14)),
                        radius: height * (0.025 + 0.045 * lift),
                        y: height * (0.025 + 0.055 * lift)
                    )
                    .transition(.opacity)
            } else if let image = entry.image {
                Rectangle()
                    .colorEffect(shader(Image(decorative: image, scale: 1), CGSize(width: width, height: height)))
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
        .animation(.smooth(duration: 0.35), value: entry.image != nil)
        .animation(.smooth(duration: 0.6), value: blank)
        .task(id: ObjectIdentifier(entry)) {
            if entry.image == nil { await StickerArt.shared.load(entry) }
        }
    }

    private var theme: StickerTheme { .current }
    private func shade(_ color: Color) -> Color { shadowed ? color : .clear }
    private static func f3(_ v: SIMD3<Float>) -> Shader.Argument { .float3(v.x, v.y, v.z) }
    private static func pair(_ p: StickerTheme.Pair) -> [Shader.Argument] { [f3(p.deep), f3(p.bright)] }

    private func shader(_ image: Image, _ size: CGSize) -> Shader {
        let lean = kind.restingTilt + (lighting?.lean ?? tilt) * 0.6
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

/// Home and the archive already reserve their cells before any artwork arrives.
struct StickerThumbnail: View {
    let kind: StickerKind
    let width: CGFloat
    var fitSquare = false
    var shadowed = true
    var lighting: Tilt?
    @State private var prepared: StickerKind?

    var body: some View {
        if prepared == kind || kind.layoutIsReady {
            let fitted = fitSquare ? width * min(1, StickerArt.shared.aspect(kind)) : width
            StickerView(kind: kind, width: fitted, shadowed: shadowed, lighting: lighting)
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
