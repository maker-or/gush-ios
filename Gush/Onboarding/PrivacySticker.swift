import SwiftUI

/// A locked note in ink, with the privacy sheet as the paper.
struct PrivacySticker: View {
    var body: some View {
        Canvas { context, size in
            var ink = context
            ink.scaleBy(x: size.width / 144, y: size.height / 104)
            let pen = StrokeStyle(lineWidth: 1.65, lineCap: .round, lineJoin: .round)

            let note = Path { path in
                path.move(to: CGPoint(x: 39, y: 23))
                path.addQuadCurve(to: CGPoint(x: 76, y: 14), control: CGPoint(x: 56, y: 18))
                path.addLine(to: CGPoint(x: 90, y: 24))
                path.addQuadCurve(to: CGPoint(x: 101, y: 70), control: CGPoint(x: 97, y: 46))
                path.addQuadCurve(to: CGPoint(x: 97, y: 77), control: CGPoint(x: 103, y: 75))
                path.addQuadCurve(to: CGPoint(x: 53, y: 87), control: CGPoint(x: 75, y: 83))
                path.addQuadCurve(to: CGPoint(x: 47, y: 83), control: CGPoint(x: 48, y: 88))
                path.addQuadCurve(to: CGPoint(x: 34, y: 30), control: CGPoint(x: 40, y: 54))
                path.addQuadCurve(to: CGPoint(x: 39, y: 23), control: CGPoint(x: 33, y: 25))
                path.closeSubpath()
                path.move(to: CGPoint(x: 76, y: 15))
                path.addQuadCurve(to: CGPoint(x: 79, y: 27), control: CGPoint(x: 77, y: 22))
                path.addQuadCurve(to: CGPoint(x: 89, y: 24), control: CGPoint(x: 84, y: 25))
            }
            ink.stroke(note, with: .color(Gush.ink), style: pen)

            let handwriting = Path { path in
                path.move(to: CGPoint(x: 45, y: 36))
                path.addQuadCurve(to: CGPoint(x: 73, y: 30), control: CGPoint(x: 58, y: 34))
                path.move(to: CGPoint(x: 47, y: 43))
                path.addQuadCurve(to: CGPoint(x: 76, y: 36), control: CGPoint(x: 58, y: 41))
                path.move(to: CGPoint(x: 49, y: 50))
                path.addQuadCurve(to: CGPoint(x: 67, y: 46), control: CGPoint(x: 59, y: 47))
            }
            ink.stroke(handwriting, with: .color(Gush.ink), style: StrokeStyle(lineWidth: 1.1, lineCap: .round))

            let shackle = Path { path in
                path.move(to: CGPoint(x: 81, y: 61))
                path.addQuadCurve(to: CGPoint(x: 96, y: 39), control: CGPoint(x: 81, y: 38))
                path.addQuadCurve(to: CGPoint(x: 109, y: 61), control: CGPoint(x: 110, y: 40))
            }
            ink.fill(shackle, with: .color(OnboardingPaper.color))
            ink.stroke(shackle, with: .color(OnboardingPaper.color), style: StrokeStyle(lineWidth: 5.9, lineCap: .round))
            ink.stroke(shackle, with: .color(Gush.ink), style: pen)

            let lock = Path { path in
                path.move(to: CGPoint(x: 78, y: 58))
                path.addQuadCurve(to: CGPoint(x: 111, y: 58), control: CGPoint(x: 94, y: 56))
                path.addQuadCurve(to: CGPoint(x: 117, y: 64), control: CGPoint(x: 117, y: 58))
                path.addQuadCurve(to: CGPoint(x: 116, y: 86), control: CGPoint(x: 118, y: 73))
                path.addQuadCurve(to: CGPoint(x: 110, y: 91), control: CGPoint(x: 115, y: 91))
                path.addQuadCurve(to: CGPoint(x: 79, y: 90), control: CGPoint(x: 92, y: 93))
                path.addQuadCurve(to: CGPoint(x: 73, y: 84), control: CGPoint(x: 73, y: 90))
                path.addQuadCurve(to: CGPoint(x: 73, y: 64), control: CGPoint(x: 72, y: 74))
                path.addQuadCurve(to: CGPoint(x: 78, y: 58), control: CGPoint(x: 73, y: 59))
                path.closeSubpath()
            }
            ink.fill(lock, with: .color(OnboardingPaper.color))
            ink.stroke(lock, with: .color(Gush.ink), style: pen)
            ink.fill(Path(ellipseIn: CGRect(x: 92, y: 68, width: 6, height: 6)), with: .color(Gush.ink))
            let keyholeStem = Path { path in
                path.move(to: CGPoint(x: 95, y: 72))
                path.addQuadCurve(to: CGPoint(x: 94.5, y: 79), control: CGPoint(x: 95, y: 76))
            }
            ink.stroke(keyholeStem, with: .color(Gush.ink), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }
        .frame(width: 144, height: 104)
        .accessibilityHidden(true)
    }
}
