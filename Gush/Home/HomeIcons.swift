import SwiftUI

/**
 * Gush's own icons for Home's two corners, drawn on a 24-point grid in the ink colour with a round
 * stroke, rather than SF Symbols. Built from the app's own things: a sticker coming off its sheet,
 * and a little face sticker for you.
 */
enum HomeIcon {
    /** a sticker lying over another, its corner peeled back */
    case stickers
    /** you: a round face sticker, smiling */
    case me
}

struct HomeIconView: View {
    let icon: HomeIcon
    var size: CGFloat = 28
    var color: Color = Gush.text

    var body: some View {
        Canvas { gc, canvas in
            let u = canvas.width / 24
            func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * u, y: y * u) }
            let line = StrokeStyle(lineWidth: 1.9 * u, lineCap: .round, lineJoin: .round)
            switch icon {
            case .stickers:
                // the sticker underneath, peeking out up and to the left
                var back = Path()
                back.addRoundedRect(in: CGRect(origin: pt(3, 3), size: CGSize(width: 13 * u, height: 13 * u)),
                                    cornerSize: CGSize(width: 3.6 * u, height: 3.6 * u), style: .continuous)
                // the top sticker, its bottom-right corner turned back
                var top = Path()
                top.move(to: pt(11.6, 7.5))
                top.addLine(to: pt(17.4, 7.5))
                top.addQuadCurve(to: pt(21, 11.1), control: pt(21, 7.5))
                top.addLine(to: pt(21, 15.6))
                top.addLine(to: pt(15.6, 21))
                top.addLine(to: pt(11.1, 21))
                top.addQuadCurve(to: pt(7.5, 17.4), control: pt(7.5, 21))
                top.addLine(to: pt(7.5, 11.1))
                top.addQuadCurve(to: pt(11.1, 7.5), control: pt(7.5, 7.5))
                top.closeSubpath()
                // the back sticker's lines stop where the top one covers it
                var under = gc
                under.clip(to: top.strokedPath(StrokeStyle(lineWidth: 3 * u)).union(top), options: .inverse)
                under.stroke(back, with: .color(color.opacity(0.55)), style: line)
                gc.stroke(top, with: .color(color), style: line)
                // the turned-back corner
                var flap = Path()
                flap.move(to: pt(21, 15.6))
                flap.addLine(to: pt(16.4, 15.9))
                flap.addLine(to: pt(15.6, 21))
                gc.stroke(flap, with: .color(color), style: line)
            case .me:
                // a round face sticker with a die-cut edge
                let face = Path(ellipseIn: CGRect(origin: pt(3, 3), size: CGSize(width: 18 * u, height: 18 * u)))
                gc.stroke(face, with: .color(color), style: line)
                // eyes
                for x in [9.2, 14.8] as [CGFloat] {
                    gc.fill(Path(ellipseIn: CGRect(x: (x - 1.15) * u, y: 8.6 * u, width: 2.3 * u, height: 2.9 * u)), with: .color(color))
                }
                // smile
                var smile = Path()
                smile.move(to: pt(8.4, 14.2))
                smile.addQuadCurve(to: pt(15.6, 14.2), control: pt(12, 18.2))
                gc.stroke(smile, with: .color(color), style: line)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
