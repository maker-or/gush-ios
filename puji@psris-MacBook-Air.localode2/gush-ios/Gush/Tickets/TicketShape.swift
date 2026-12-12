import SwiftUI

nonisolated struct TicketShape: Shape {
    /// The artwork host includes room for the edge to travel beyond the nominal rectangle.
    var bleed: CGFloat = 0

    // perfect rectangle: straight edges and square corners, with slight rounded
    // postage-stamp scallops along them (whole cycles per edge, zero offset at corners)
    private static let outline = Path { path in
        let width = TicketTokens.width
        let height = TicketTokens.height
        let sample = TicketTokens.edgeSample
        func offset(_ t: CGFloat, cycles: CGFloat) -> CGFloat {
            TicketTokens.edgeAmplitude * sin(2 * .pi * cycles * t)
        }

        path.move(to: .zero)
        for x in stride(from: sample, through: width, by: sample) {
            path.addLine(to: CGPoint(x: x, y: offset(x / width, cycles: 10)))
        }
        for y in stride(from: sample, through: height, by: sample) {
            path.addLine(to: CGPoint(x: width + offset(y / height, cycles: 14), y: y))
        }
        for x in stride(from: width - sample, through: 0, by: -sample) {
            path.addLine(to: CGPoint(x: x, y: height + offset(1 - x / width, cycles: 10)))
        }
        for y in stride(from: height - sample, through: 0, by: -sample) {
            path.addLine(to: CGPoint(x: offset(1 - y / height, cycles: 14), y: y))
        }
        path.closeSubpath()
    }

    func path(in rect: CGRect) -> Path {
        let bounds = rect.insetBy(dx: bleed, dy: bleed)
        let scale = min(bounds.width / TicketTokens.width, bounds.height / TicketTokens.height)
        guard scale > 0 else { return Path() }
        return Self.outline.applying(CGAffineTransform(
            a: scale, b: 0, c: 0, d: scale,
            tx: bounds.midX - TicketTokens.width * scale / 2,
            ty: bounds.midY - TicketTokens.height * scale / 2
        ))
    }
}

nonisolated struct TicketHexagon: Shape {
    func path(in rect: CGRect) -> Path {
        let radius = min(rect.width, rect.height) / 2
        return Path { path in
            path.move(to: CGPoint(x: rect.midX, y: rect.midY - radius))
            for vertex in 1..<6 {
                let angle = CGFloat(vertex) * .pi / 3
                path.addLine(to: CGPoint(x: rect.midX + radius * sin(angle),
                                         y: rect.midY - radius * cos(angle)))
            }
            path.closeSubpath()
        }
    }
}
