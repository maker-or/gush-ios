import SwiftUI

struct GlobeMark: View {
    let radius: CGFloat
    var scale: CGFloat = 1
    var strokeScale: CGFloat = 1

    var body: some View {
        let globe = radius * TicketTokens.globeRadiusRatio * scale
        let stroke = scale * strokeScale
        ZStack {
            TicketHexagon().stroke(lineWidth: TicketTokens.globeFrameStroke * stroke)
            Circle()
                .stroke(lineWidth: TicketTokens.globeOutlineStroke * stroke)
                .frame(width: 2 * globe, height: 2 * globe)
            Ellipse()
                .stroke(lineWidth: TicketTokens.globeGridStroke * stroke)
                .frame(width: 2 * TicketTokens.longitudeRadiusRatio * globe, height: 2 * globe)
            Path { path in
                for fraction in [-0.5, 0, 0.5] {
                    let y = globe * fraction
                    let halfChord = sqrt(globe * globe - y * y)
                    path.move(to: CGPoint(x: globe - halfChord, y: globe + y))
                    path.addLine(to: CGPoint(x: globe + halfChord, y: globe + y))
                }
            }
            .stroke(lineWidth: TicketTokens.globeGridStroke * stroke)
            .frame(width: 2 * globe, height: 2 * globe)
        }
        .frame(width: 2 * radius * scale, height: 2 * radius * scale)
        .accessibilityHidden(true)
    }
}
