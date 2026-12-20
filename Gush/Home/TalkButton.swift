import SwiftUI

/**
 * The mic button, the same on Home and in the welcome, so the control people learn first is the
 * one they use every day. Hold it and a grey fills it from the side while it squishes down like
 * jelly; full, it pops back and starts listening.
 * A quick tap wobbles it and lifts a little grey, a nudge to keep holding. VoiceOver starts
 * talking on a plain double-tap.
 */
struct TalkPill: View {
    static let holdSeconds = 1.1

    @Binding var pressing: Bool
    var accessibilityID = "holdToTalk"
    var onTalk: () -> Void = {}
    /** draws the button instead of the glass or candy pill, from how far the hold has filled (0…1).
        It comes after `onTalk` so a trailing closure still means `onTalk`. */
    var customFace: ((CGFloat) -> AnyView)? = nil
    @State private var progress: CGFloat = 0
    @State private var finished = 0
    /** bumped on a tap too short to count: wobbles the pill */
    @State private var nudges = 0
    @State private var pressedAt: ContinuousClock.Instant?
    @State private var fillReset: Task<Void, Never>?
    @State private var warmup: Task<Void, Never>?

    static let micSize = CGSize(width: 96, height: 84)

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
                // Past a tap, switch the microphone on during the hold. A plain tap
                // never does, so it can't pause someone's music.
                warmup?.cancel()
                warmup = Task {
                    do { try await Task.sleep(for: .milliseconds(350)) } catch { return }
                    guard !Task.isCancelled else { return }
                    MicWarmup.begin()
                }
            } else if let start = pressedAt {
                pressedAt = nil
                warmup?.cancel()
                warmup = nil
                MicWarmup.end()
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
        if let customFace {
            customFace(progress)
        } else {
            pillFace
        }
    }

    private var pillFace: some View {
        micGlass
            .background { Capsule().fill(Gush.glassViolet) }
            .overlay {
                Image(systemName: "mic.fill")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.white)
            }
            .frame(width: Self.micSize.width, height: Self.micSize.height)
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
        // Talk takes over the warmed session (or warms it itself, after a VoiceOver start).
        warmup?.cancel()
        warmup = nil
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
