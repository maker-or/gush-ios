import SwiftUI

nonisolated enum ChestCard {
    static func rounded(_ points: [CGPoint], radius: Double) -> Path {
        let path = CGMutablePath()
        let last = points[points.count - 1]
        path.move(to: CGPoint(x: (last.x + points[0].x) / 2, y: (last.y + points[0].y) / 2))
        for i in points.indices {
            path.addArc(tangent1End: points[i], tangent2End: points[(i + 1) % points.count], radius: radius)
        }
        path.closeSubpath()
        return Path(path)
    }

    // Outline in the reference card's 668 × 662 coordinate space. The lower
    // edge is a little wider than the top and both edges stay horizontal.
    private static let outline = Path { path in
        path.move(to: CGPoint(x: 224, y: 0))
        path.addLine(to: CGPoint(x: 583, y: 0))
        path.addCurve(to: CGPoint(x: 661, y: 94),
                      control1: CGPoint(x: 670, y: 0), control2: CGPoint(x: 677, y: 18))
        path.addLine(to: CGPoint(x: 544, y: 595))
        path.addCurve(to: CGPoint(x: 470, y: 662),
                      control1: CGPoint(x: 530, y: 653), control2: CGPoint(x: 526, y: 662))
        path.addLine(to: CGPoint(x: 80, y: 662))
        path.addCurve(to: CGPoint(x: 8, y: 569),
                      control1: CGPoint(x: -1, y: 662), control2: CGPoint(x: -12, y: 650))
        path.addLine(to: CGPoint(x: 151, y: 58))
        path.addCurve(to: CGPoint(x: 224, y: 0),
                      control1: CGPoint(x: 166, y: 4), control2: CGPoint(x: 172, y: 0))
        path.closeSubpath()
    }

    // Use the same artwork inside the chest and beneath the interactive sticker.
    static func draw(_ context: GraphicsContext, width: Double, rise: Double = 1) {
        var card = context
        card.rotate(by: .degrees((rise - 1) * 5.5))
        card.scaleBy(x: cos((1 - rise) * 1.28), y: 1)
        card.scaleBy(x: width / 668, y: width / 668)
        card.translateBy(x: -334, y: -331)
        card.fill(outline, with: .color(Color(white: 0.735)))
        card.translateBy(x: 18.7, y: 18.5)
        card.scaleBy(x: 0.944, y: 0.944)
        card.fill(outline, with: .color(Color(white: 0.525)))
    }
}

/// The backing paper emerges from the chest and settles into the normal peel position.
nonisolated struct ChestCardEntrance {
    let pose: ChestMotion.Pose
    let reduced: Bool

    var opacity: Double { reduced ? pose.exit : (pose.rise >= 0.24 ? 1 : 0) }

    func transform(in bounds: CGRect, target: CGPoint, side: CGFloat) -> (scale: Double, center: CGPoint) {
        guard !reduced, pose.exit < 1 else { return (1, target) }
        let width = min(bounds.width, bounds.height) * 0.56
        let scale = width * (1 - 0.48 * pose.exit) / 1000
        let startWidth = 540 * (0.42 + 0.58 * pose.rise) * scale
        let drop = width * 0.95 * pose.exit * pose.exit
        let openDrop = CM.clamp01(pose.lid / 1.82) * 26
        let startY = bounds.midY + drop + (openDrop + 69 - pose.rise * 640) * scale
        let t = CM.remap(pose.rise, 0.24, 0.68)
        let blend = pose.exit * t * t * (3 - 2 * t)
        return (CM.lerp(startWidth / side, 1, blend),
                CGPoint(x: CM.lerp(bounds.midX, target.x, blend), y: CM.lerp(startY, target.y, blend)))
    }
}
