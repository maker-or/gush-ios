import SwiftUI

/**
 * "Hold to talk" along the bottom: a Liquid Glass capsule bent into an arch, like gush-android's.
 * While you hold it a lighter glass sweeps across from the left; when it reaches the right edge,
 * talking starts. Let go early and it drains back. `pressing` lets the caller respond to the hold.
 */
struct TalkButton: View {
    @Binding var pressing: Bool
    var onTalk: () -> Void = {}
    @State private var progress: CGFloat = 0
    @State private var finished = 0

    static let holdSeconds = 1.1

    var body: some View {
        ZStack {
            GeometryReader { geo in
                Rectangle()
                    .fill(.primary.opacity(0.16))
                    .frame(width: geo.size.width * progress)
            }
            .clipShape(TalkArch())
            .allowsHitTesting(false)

            Label(pressing ? "Keep holding…" : "Hold to talk", systemImage: "mic.fill")
                .font(.headline)
                .contentTransition(.opacity)
                .offset(y: 9)
        }
        .frame(height: 86)
        .glassEffect(.regular.interactive(), in: TalkArch())
        .contentShape(TalkArch())
        .onLongPressGesture(minimumDuration: Self.holdSeconds, maximumDistance: 60) {
            finished += 1
            withAnimation(.easeOut(duration: 0.4).delay(0.25)) { progress = 0 }
            pressing = false
            onTalk()
        } onPressingChanged: { down in
            pressing = down
            if down {
                withAnimation(.linear(duration: Self.holdSeconds)) { progress = 1 }
            } else if progress < 1 {
                withAnimation(.easeOut(duration: 0.22)) { progress = 0 }
            }
        }
        .animation(.snappy, value: pressing)
        .sensoryFeedback(.impact(weight: .light), trigger: pressing) { _, down in down }
        .sensoryFeedback(.success, trigger: finished)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Hold to talk")
        .accessibilityHint("Keep holding until it fills to start recording")
        .accessibilityAddTraits(.isButton)
    }
}

/** A thick capsule curved down in the middle: a round-capped stroke along a gentle curve. */
struct TalkArch: Shape {
    func path(in rect: CGRect) -> Path {
        let lift = rect.height * 0.36
        let thickness = rect.height - lift
        let radius = thickness / 2
        let endY = rect.minY + radius
        var centre = Path()
        centre.move(to: CGPoint(x: rect.minX + radius, y: endY))
        centre.addQuadCurve(to: CGPoint(x: rect.maxX - radius, y: endY), control: CGPoint(x: rect.midX, y: endY + 2 * lift))
        return centre.strokedPath(StrokeStyle(lineWidth: thickness, lineCap: .round))
    }
}
