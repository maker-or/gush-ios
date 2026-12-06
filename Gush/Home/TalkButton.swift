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

/**
 * Home's talk button: a tall pill, two panes of glass, one laid on the other, nothing written on it.
 * Adapts its tint and glass treatment to the active home surface. Hold it and a warm grey rises
 * from the bottom while the pill squishes down like jelly; full, it pops back and starts listening.
 * A quick tap wobbles it and lifts a little grey, a nudge to keep holding. VoiceOver starts
 * talking on a plain double-tap.
 */
struct TalkPill: View {
    @Binding var pressing: Bool
    var surface: HomeSurface = .dusk
    var matColor: Int = MatColor.green
    var onTalk: () -> Void = {}
    @State private var progress: CGFloat = 0
    @State private var finished = 0
    /** bumped on a tap too short to count: wobbles the pill */
    @State private var nudges = 0
    @State private var pressedAt: Date?

    /** the colour that rises as you hold: a warm stone grey from the cream wall, lighter at the top */
    private var fill: LinearGradient {
        LinearGradient(colors: [Color(red: 0.44, green: 0.42, blue: 0.39), Color(red: 0.62, green: 0.60, blue: 0.56)],
                       startPoint: .bottom, endPoint: .top)
    }

    static let width: CGFloat = 114
    static let height: CGFloat = 172

    /** the blue used on the dusk and sky surfaces */
    static let blue = Color(red: 0.36, green: 0.53, blue: 0.70)

    private var isWall: Bool { surface == .wall }

    private var tintColor: Color {
        switch surface {
        case .wall: Color(red: 0.86, green: 0.84, blue: 0.80)
        case .dusk, .sky: Self.blue
        case .mat: MatColor.color(matColor)
        }
    }

    var body: some View {
        let inset: CGFloat = 7
        Group {
            if isWall {
                // Native Liquid Glass pill on the whitewashed wall: warm stone frosted panes
                ZStack {
                    Capsule()
                        .fill(tintColor.opacity(0.26))
                        .glassEffect(.regular, in: .capsule)
                    ZStack(alignment: .bottom) {
                        Capsule()
                            .fill(Color.white.opacity(0.45))
                            .overlay {
                                Capsule().strokeBorder(
                                    LinearGradient(
                                        colors: [.white.opacity(0.95), Color.black.opacity(0.08)],
                                        startPoint: .top, endPoint: .bottom
                                    ),
                                    lineWidth: 1
                                )
                            }
                        GeometryReader { geo in
                            Rectangle()
                                .fill(fill)
                                .frame(height: geo.size.height * progress)
                                .frame(maxHeight: .infinity, alignment: .bottom)
                        }
                        .clipShape(Capsule())
                    }
                    .shadow(color: .black.opacity(0.08), radius: 6, y: 3)
                    .padding(inset)
                }
            } else {
                ZStack {
                    // the back pane: wide, faint
                    pane(tint: 0.24, rim: 0.55)
                    // the front pane, laid on top of it: deeper, and lit from above
                    ZStack(alignment: .bottom) {
                        pane(tint: 0.42, rim: 0.72)
                        GeometryReader { geo in
                            Rectangle()
                                .fill(fill)
                                .frame(height: geo.size.height * progress)
                                .frame(maxHeight: .infinity, alignment: .bottom)
                        }
                        .clipShape(Capsule())
                    }
                    .shadow(color: tintColor.opacity(0.32), radius: 8, y: 4)
                    .padding(inset)
                }
            }
        }
        .frame(width: Self.width, height: Self.height)
        // pressed like jelly: wider and shorter the longer you hold, sitting on its base
        .scaleEffect(x: 1 + 0.08 * progress, y: 1 - 0.08 * progress, anchor: .bottom)
        // full: it springs back up past where it was, then settles
        .keyframeAnimator(initialValue: CGFloat(1), trigger: finished) { view, scale in
            view.scaleEffect(scale, anchor: .bottom)
        } keyframes: { _ in
            SpringKeyframe(1.1, duration: 0.18, spring: .snappy)
            SpringKeyframe(1, duration: 0.45, spring: .bouncy)
        }
        // a tap too short to count: a little wobble, as if it wants to be held
        .keyframeAnimator(initialValue: 0.0, trigger: nudges) { view, angle in
            view.rotationEffect(.degrees(angle), anchor: .bottom)
        } keyframes: { _ in
            KeyframeTrack {
                CubicKeyframe(-5, duration: 0.08)
                CubicKeyframe(4, duration: 0.1)
                CubicKeyframe(-2, duration: 0.1)
                CubicKeyframe(0, duration: 0.12)
            }
        }
        .contentShape(Capsule())
        .onLongPressGesture(minimumDuration: TalkButton.holdSeconds, maximumDistance: 60) {
            // full to the very top before anything moves on: no sliver left empty
            withAnimation(.linear(duration: 0.05)) { progress = 1 }
            finished += 1
            pressing = false
            pressedAt = nil
            // let them see it full and feel the pop, then open talking
            Task {
                try? await Task.sleep(for: .seconds(0.28))
                onTalk()
                try? await Task.sleep(for: .seconds(0.5))
                withAnimation(.easeOut(duration: 0.4)) { progress = 0 }
            }
        } onPressingChanged: { down in
            pressing = down
            if down {
                pressedAt = .now
                // the fill reaches the top a beat before the hold counts, so it's always full first
                withAnimation(.linear(duration: TalkButton.holdSeconds * 0.9)) { progress = 1 }
            } else if progress < 1 {
                let quick = pressedAt.map { Date.now.timeIntervalSince($0) < 0.35 } ?? false
                pressedAt = nil
                if quick { nudge() } else { withAnimation(.easeOut(duration: 0.22)) { progress = 0 } }
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: pressing) { _, down in down }
        .sensoryFeedback(.success, trigger: finished)
        .sensoryFeedback(.impact(flexibility: .soft, intensity: 0.6), trigger: nudges)
        // `-holdPreview`: freeze it part-way through a hold, for screenshots
        .onAppear {
            if ProcessInfo.processInfo.arguments.contains("-holdPreview") { progress = 0.6 }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Talk")
        .accessibilityAddTraits(.isButton)
        // VoiceOver: a plain double-tap starts, no holding
        .accessibilityAction {
            finished += 1
            onTalk()
        }
    }

    /** Lift a little grey and let it fall, with a wobble: this one wants holding. */
    private func nudge() {
        nudges += 1
        withAnimation(.spring(duration: 0.22)) { progress = 0.28 }
        Task {
            try? await Task.sleep(for: .seconds(0.22))
            withAnimation(.easeOut(duration: 0.35)) { progress = 0 }
        }
    }

    /** one pane of glass: frosted, washed with the surface tint, a bright rim catching the light at the top */
    private func pane(tint: Double, rim: Double) -> some View {
        ZStack {
            Capsule().fill(.ultraThinMaterial)
            Capsule().fill(tintColor.opacity(tint))
            Capsule().fill(LinearGradient(colors: [.white.opacity(0.28), .clear, .clear],
                                          startPoint: .top, endPoint: .bottom))
            Capsule().strokeBorder(
                LinearGradient(colors: [.white.opacity(rim), .white.opacity(0.08), .white.opacity(rim * 0.45)],
                               startPoint: .top, endPoint: .bottom),
                lineWidth: 1.2)
        }
    }
}

/**
 * Home's talk button: a dome rising from the bottom of the screen, one flat slate blue, nothing
 * written on it. Hold it and it fills from the bottom; full, and it starts listening.
 */
struct TalkDome: View {
    @Binding var pressing: Bool
    var onTalk: () -> Void = {}
    @State private var progress: CGFloat = 0
    @State private var finished = 0

    static let width: CGFloat = 200
    static let height: CGFloat = 122
    static let slate = Color(red: 104 / 255, green: 136 / 255, blue: 164 / 255)

    var body: some View {
        ZStack(alignment: .bottom) {
            DomeShape().fill(Self.slate)
            GeometryReader { geo in
                Rectangle()
                    .fill(.white.opacity(0.28))
                    .frame(height: geo.size.height * progress)
                    .frame(maxHeight: .infinity, alignment: .bottom)
            }
            .clipShape(DomeShape())
        }
        .frame(width: Self.width, height: Self.height)
        .scaleEffect(pressing ? 0.97 : 1, anchor: .bottom)
        .contentShape(DomeShape())
        .onLongPressGesture(minimumDuration: TalkButton.holdSeconds, maximumDistance: 60) {
            finished += 1
            withAnimation(.easeOut(duration: 0.4).delay(0.25)) { progress = 0 }
            pressing = false
            onTalk()
        } onPressingChanged: { down in
            pressing = down
            if down {
                withAnimation(.linear(duration: TalkButton.holdSeconds)) { progress = 1 }
            } else if progress < 1 {
                withAnimation(.easeOut(duration: 0.22)) { progress = 0 }
            }
        }
        .animation(.spring(duration: 0.3, bounce: 0.4), value: pressing)
        .sensoryFeedback(.impact(weight: .light), trigger: pressing) { _, down in down }
        .sensoryFeedback(.success, trigger: finished)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Hold to talk")
        .accessibilityHint("Keep holding until it fills to start recording")
        .accessibilityAddTraits(.isButton)
    }
}

/** A half circle on top of a short base with rounded bottom corners. */
struct DomeShape: Shape {
    func path(in rect: CGRect) -> Path {
        let r = rect.width / 2
        let corner = min(rect.width * 0.11, max(0, rect.height - r))
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY + r))
        p.addArc(center: CGPoint(x: rect.midX, y: rect.minY + r), radius: r,
                 startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - corner))
        p.addQuadCurve(to: CGPoint(x: rect.maxX - corner, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX + corner, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - corner), control: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}
