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
nonisolated struct TalkArch: Shape {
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
 * Home's smile-shaped Talk button and the tall glass pill used during onboarding.
 * Adapts its tint and glass treatment to the theme. Hold it and a warm grey rises
 * from the bottom while the pill squishes down like jelly; full, it pops back and starts listening.
 * A quick tap wobbles it and lifts a little grey, a nudge to keep holding. VoiceOver starts
 * talking on a plain double-tap.
 */
struct TalkPill: View {
    @Binding var pressing: Bool
    var surface: HomeSurface = .white
    var accessibilityID = "holdToTalk"
    var compact = false
    var onTalk: () -> Void = {}
    @State private var progress: CGFloat = 0
    @State private var finished = 0
    /** bumped on a tap too short to count: wobbles the pill */
    @State private var nudges = 0
    @State private var pressedAt: ContinuousClock.Instant?
    @State private var fillReset: Task<Void, Never>?

    static let width: CGFloat = 114
    static let height: CGFloat = 172
    var body: some View {
        TalkPillGlass(surface: surface, progress: progress, isSmiling: compact)
        .frame(width: compact ? nil : Self.width, height: compact ? 96 : Self.height)
        .frame(maxWidth: compact ? 360 : nil)
        .overlay {
            if compact {
                Text("Hold to Talk")
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .foregroundStyle(progress > 0.5 ? .white : TalkPillGlass.smileInk)
                    .offset(y: 17)
                    .allowsHitTesting(false)
            }
        }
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
        .contentShape(compact ? AnyShape(TalkArch()) : AnyShape(Capsule()))
        .onLongPressGesture(minimumDuration: TalkButton.holdSeconds, maximumDistance: 60) {
            completeHold()
        } onPressingChanged: { down in
            pressing = down
            if down {
                fillReset?.cancel()
                pressedAt = .now
                // Only a recognised hold can fill the last sliver or open the recorder.
                withAnimation(.linear(duration: TalkButton.holdSeconds)) { progress = 0.98 }
            } else if let start = pressedAt {
                pressedAt = nil
                if start.duration(to: .now) < .milliseconds(350) {
                    nudge()
                } else {
                    withAnimation(.easeOut(duration: 0.22)) { progress = 0 }
                }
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
        .accessibilityIdentifier(accessibilityID)
        .accessibilityAddTraits(.isButton)
        // VoiceOver: a plain double-tap starts, no holding.
        .accessibilityAction { completeHold() }
    }

    private func completeHold() {
        pressedAt = nil
        pressing = false
        progress = 1
        finished += 1
        // The visual feedback does not gate presentation.
        onTalk()
        resetFill(after: .milliseconds(350))
    }

    /** Lift a little grey and let it fall, with a wobble: this one wants holding. */
    private func nudge() {
        nudges += 1
        withAnimation(.spring(duration: 0.22)) { progress = 0.28 }
        resetFill(after: .milliseconds(220))
    }

    private func resetFill(after delay: Duration) {
        fillReset?.cancel()
        fillReset = Task { @MainActor in
            do { try await Task.sleep(for: delay) } catch { return }
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.35)) { progress = 0 }
            fillReset = nil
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
nonisolated struct DomeShape: Shape {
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
