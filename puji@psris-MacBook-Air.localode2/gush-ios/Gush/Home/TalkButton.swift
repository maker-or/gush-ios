import SwiftUI

/**
 * Home's round mic button and the tall glass pill used during onboarding.
 * Hold it and a warm grey rises
 * from the bottom while the pill squishes down like jelly; full, it pops back and starts listening.
 * A quick tap wobbles it and lifts a little grey, a nudge to keep holding. VoiceOver starts
 * talking on a plain double-tap.
 */
struct TalkPill: View {
    enum Style {
        /** the tall glass pill in the welcome */
        case glass
        /** Home's: an icon and no words */
        case mic
    }

    static let holdSeconds = 1.1

    @Binding var pressing: Bool
    var accessibilityID = "holdToTalk"
    var style: Style = .glass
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
        face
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
        .onLongPressGesture(minimumDuration: Self.holdSeconds, maximumDistance: 60) {
            completeHold()
        } onPressingChanged: { down in
            pressing = down
            if down {
                fillReset?.cancel()
                pressedAt = .now
                // Only a recognised hold can fill the last sliver or open the recorder.
                withAnimation(.linear(duration: Self.holdSeconds)) { progress = 0.98 }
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

    @ViewBuilder private var face: some View {
        switch style {
        case .glass:
            TalkPillGlass(progress: progress)
                .frame(width: Self.width, height: Self.height)
        case .mic:
            micGlass
                .background { Capsule().fill(Color(red: 0x7E / 255, green: 0x6F / 255, blue: 0xD0 / 255)) }
                .overlay {
                    Image(systemName: "mic.fill")
                        .font(.title3.weight(.medium))
                        .foregroundStyle(.white)
                }
                .frame(width: 96, height: 84)
        }
    }

    private var micGlass: some View {
        Color.clear
            .glassEffect(.regular.interactive(), in: .capsule)
            .overlay {
                GeometryReader { geometry in
                    Rectangle()
                        .fill(.primary.opacity(0.16))
                        .frame(width: geometry.size.width * progress)
                }
                .clipShape(.capsule)
                .allowsHitTesting(false)
            }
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
