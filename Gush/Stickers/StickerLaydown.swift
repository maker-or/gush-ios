import OSLog
import SwiftUI

private let laydownLog = Logger(subsystem: "dev.pipper.gush", category: "StickerLaydown")

/// The same far-corner-first drop for peeled stickers and stickers moved on Home.
enum StickerLaydown {
    static let liftTime = 0.3
    static let dropTime = 0.16
    static let maxCarry: CGFloat = 40

    struct Pose {
        var base: CGFloat
        var contact: CGFloat
        var angle: CGFloat
        var radius: CGFloat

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
        case .label, .disc, .collage: (0.53, 0.72)
        }
    }

    static func layTime(_ kind: StickerKind) -> Double { material(kind).duration * 1.6 }

    static func span(_ size: CGSize) -> CGFloat { max(1, (size.width + size.height) / sqrt(2)) }

    static func held(span: CGFloat) -> Pose {
        Pose(base: span * 0.2, contact: 0, angle: 0.06, radius: span * 1.5)
    }

    static func settling(from: Pose, elapsed: TimeInterval, span: CGFloat, kind: StickerKind) -> Pose {
        let radius = span * (0.06 + 0.2 * (1 - material(kind).flex))
        let height = from.base + span * sin(from.angle)
        let touchAngle = asin(min(height / span, 0.9))
        let elapsed = max(0, elapsed)
        if elapsed < dropTime {
            let t = elapsed / dropTime
            let ease = t * t
            return Pose(base: from.base * (1 - ease), contact: from.contact * (1 - t),
                        angle: from.angle + (touchAngle - from.angle) * ease,
                        radius: from.radius + (radius - from.radius) * t)
        }
        let t = min((elapsed - dropTime) / layTime(kind), 1)
        let ease = t * t * (2.2 - 1.2 * t)
        let contact = span * ease
        let left = span - contact
        let endHeight = height * pow(1 - ease, 0.35)
        let angle = left > 0.5 ? min(asin(min(endHeight / left, 1)), 1.05) : 0
        return Pose(base: 0, contact: contact, angle: angle, radius: radius)
    }

    static func carry(from translation: CGSize, to prediction: CGSize) -> CGSize {
        let x = (prediction.width - translation.width) * 0.3
        let y = (prediction.height - translation.height) * 0.3
        let ratio = min(1, maxCarry / max(1, hypot(x, y)))
        return CGSize(width: x * ratio, height: y * ratio)
    }

    static func prewarm() async {
        do {
            try await ShaderLibrary.laySticker(.float2(100, 100), .float(0), .float(0), .float(100),
                                               .float(0), .float(1), .float(0), .color(.black)).compile(as: .layerEffect)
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
        let inset = span * 0.42
        let shadow = switch kind {
        case .candy, .chrome: kind.shadow ?? StickerTheme.current.shadowColor(0.28)
        default: StickerTheme.current.shadowColor(0.28)
        }
        content
            .padding(inset)
            .layerEffect(
                ShaderLibrary.laySticker(
                    .float2(size.width, size.height), .float(Float(inset)),
                    .float(Float(pose.base)), .float(Float(pose.contact)), .float(Float(pose.angle)),
                    .float(Float(pose.radius)), .float(Float(0.75 / span)), .color(shadowed ? shadow : .clear)
                ),
                maxSampleOffset: CGSize(width: inset, height: inset)
            )
            .padding(-inset)
    }
}
