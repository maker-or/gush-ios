import OSLog
import SwiftUI

private nonisolated let laydownLog = Logger(subsystem: "dev.pipper.gush", category: "StickerLaydown")

/// The same far-corner-first drop for peeled stickers and stickers moved on Home.
enum StickerLaydown {
    static let liftTime = 0.34
    static let dropTime = 0.24
    static let maxCarry: CGFloat = 40

    struct Pose {
        var base: CGFloat
        var contact: CGFloat
        var angle: CGFloat
        var radius: CGFloat

        // Project the midpoint along the same arc and tangent as laySticker.
        func centreShift(span: CGFloat) -> CGFloat {
            let middle = span * 0.5
            let phi = min(angle, middle / radius)
            let projected = radius * sin(phi) + (middle - radius * phi) * cos(phi)
            return (middle - projected) / sqrt(2)
        }

        func mix(_ other: Pose, _ k: CGFloat) -> Pose {
            Pose(base: base + (other.base - base) * k, contact: contact + (other.contact - contact) * k,
                 angle: angle + (other.angle - angle) * k, radius: radius + (other.radius - radius) * k)
        }
    }

    private static func material(_ kind: StickerKind) -> (duration: Double, flex: CGFloat) {
        switch kind {
        case .candy: (0.34, 0.34)
        case .chrome: (0.38, 0.67)
        case .diecut, .texts: (0.46, 0.58)
        case .pixel, .badge, .arcade: (0.41, 0.46)
        case .label, .disc, .collage, .crayon, .knit, .pastel: (0.53, 0.72)
        }
    }

    static func layTime(_ kind: StickerKind) -> Double { material(kind).duration }

    static func span(_ size: CGSize) -> CGFloat { max(1, (size.width + size.height) / sqrt(2)) }

    static func smooth(_ value: CGFloat) -> CGFloat {
        let t = min(max(value, 0), 1)
        return t * t * (3 - 2 * t)
    }

    static func held(span: CGFloat) -> Pose {
        Pose(base: span * 0.2, contact: 0, angle: 0.06, radius: span * 1.5)
    }

    static func settling(from: Pose, elapsed: TimeInterval, span: CGFloat, kind: StickerKind) -> Pose {
        let radius = span * (0.06 + 0.2 * (1 - material(kind).flex))
        // The hand keeps the trailing edge up as the leading edge drops.
        let height = min(span * 0.75, from.base * 1.65 + (span - from.contact) * sin(from.angle))
        let touchAngle = asin(height / span)
        let elapsed = max(0, elapsed)
        if elapsed < dropTime {
            let t = elapsed / dropTime
            let ease = t * t
            return Pose(base: from.base * (1 - ease), contact: from.contact * (1 - t),
                        angle: from.angle + (touchAngle - from.angle) * ease,
                        radius: from.radius + (radius - from.radius) * t)
        }
        let t = min((elapsed - dropTime) / layTime(kind), 1)
        let ease = smooth(t)
        let contact = span * ease
        let left = span - contact
        let endHeight = height * pow(1 - ease, 0.65)
        let angle = left > 0.5 ? min(asin(min(endHeight / left, 1)), 0.82) : 0
        return Pose(base: 0, contact: contact, angle: angle, radius: radius)
    }

    static func carry(from translation: CGSize, to prediction: CGSize) -> CGSize {
        let x = (prediction.width - translation.width) * 0.3
        let y = (prediction.height - translation.height) * 0.3
        let ratio = min(1, maxCarry / max(1, hypot(x, y)))
        return CGSize(width: x * ratio, height: y * ratio)
    }

    static func prewarm() async { await compilation.value }

    private static let compilation = Task {
        do {
            try await ShaderLibrary.laySticker(.float2(100, 100), .float(0), .float(1), .float(10))
                .compile(as: .layerEffect)
        } catch {
            laydownLog.error("laySticker shader failed to compile: \(error.localizedDescription, privacy: .public)")
        }
    }
}

struct StickerLaydownEffect: ViewModifier {
    let kind: StickerKind
    let size: CGSize
    let pose: StickerLaydown.Pose
    var shadowed = true

    func body(content: Content) -> some View {
        let span = StickerLaydown.span(size)
        let lift = max(0, pose.base / span)
        let loose = max(0, 1 - pose.contact / span)
        let shadow = switch kind {
        case .candy, .chrome: kind.shadow ?? StickerTheme.current.shadowColor(0.28)
        default: StickerTheme.current.shadowColor(0.28)
        }
        // The projection shifts pixels toward the top left. Allow the
        // printed edge to travel beyond its original rectangular bounds.
        // Maximum texture displacement occurs at the free end of the arc.
        // A nearly flat held sticker needs only a couple of points of extra texture.
        let flap = max(0, span - pose.contact)
        let arc = min(pose.angle, flap / pose.radius)
        let projected = pose.radius * sin(arc) + (flap - pose.radius * arc) * cos(arc)
        let read = max(0, ((flap - projected) / sqrt(2)).rounded(.up))
        let margin = min(read, span * (pose.angle > 0.9 ? 0.72 : 0.15))
        content
            .padding([.top, .leading], margin)
            .layerEffect(
                ShaderLibrary.laySticker(.float2(size.width + margin, size.height + margin),
                                         .float(Float(pose.contact + margin * sqrt(2))),
                                         .float(Float(pose.angle)), .float(Float(pose.radius))),
                maxSampleOffset: CGSize(width: read, height: read),
                isEnabled: pose.contact < span && pose.angle > 0.001
            )
            .padding([.top, .leading], -margin)
            .scaleEffect(1 + 0.55 * lift)
            .shadow(color: shadowed ? shadow : .clear,
                    radius: size.height * 0.03 + span * (lift * 0.18 + loose * 0.012),
                    x: span * lift * 0.08, y: size.height * 0.04 + span * (lift * 0.42 + loose * 0.018))
    }
}
