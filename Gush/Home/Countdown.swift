import SwiftUI

/**
 * While something's waiting: a big countdown at the top of home, in place of the big date (which
 * shrinks to a line above it), ticking every second. It's for the soonest one; "+1" says another is
 * waiting behind it.
 *
 * At zero it becomes "open it". If you're looking at home right then, it bursts: confetti across the
 * whole screen (`celebrate`) and the button springs in. If you weren't (away, locked, somewhere else
 * in the app), there's no catch-up: home is simply ready, and the button gives one small pop as you
 * arrive.
 */
struct Countdown: View {
    /** waiting stickers, soonest first; never empty */
    let waiting: [DaySlot]
    /** home is what's on screen (nothing covering it) */
    let isFront: Bool
    let ink: Color
    let width: CGFloat
    @Binding var celebrate: Int
    let onOpen: (DaySlot) -> Void

    @State private var pop = 0
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var next: DaySlot { waiting[0] }
    private var until: Date { next.until ?? .now }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let left = until.timeIntervalSince(timeline.date)
            let ready = left <= 0
            VStack(spacing: 4) {
                Text(Date.now.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()).lowercased())
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(ink.opacity(0.5))
                    .accessibilityAddTraits(.isHeader)

                ZStack {
                    if ready {
                        openButton
                            .transition(reduceMotion ? .opacity : .scale(scale: 0.4).combined(with: .opacity))
                    } else {
                        digits(left)
                            .transition(reduceMotion ? .opacity : .scale(scale: 1.4).combined(with: .opacity))
                    }
                }
                .frame(height: width * 0.3)
                .animation(.spring(duration: 0.5, bounce: 0.45), value: ready)

                if waiting.count > 1 {
                    Text("+\(waiting.count - 1)")
                        .font(.system(size: 15, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(ink.opacity(0.55))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(ink.opacity(0.07), in: Capsule())
                        .accessibilityLabel("\(waiting.count - 1) more waiting")
                }
            }
        }
        // zero, seen: only if home is in front, the app is open, and it's happening right now. It
        // starts over whenever either changes, so it always goes by how things are at zero.
        .task(id: Watch(id: next.id, front: isFront, active: scenePhase == .active)) {
            let left = until.timeIntervalSinceNow
            guard left > 0, isFront, scenePhase == .active else { return }
            try? await Task.sleep(for: .seconds(left))
            guard !Task.isCancelled, isFront, scenePhase == .active, until.timeIntervalSinceNow > -1.5 else { return }
            if !reduceMotion { celebrate += 1 }
        }
        // ready already, arriving: one small pop, no replay
        .onAppear { popIfReady() }
        .onChange(of: isFront) { _, front in if front { popIfReady() } }
        .onChange(of: scenePhase) { _, phase in if phase == .active { popIfReady() } }
        .sensoryFeedback(.success, trigger: celebrate)
    }

    private struct Watch: Equatable {
        let id: Int
        let front: Bool
        let active: Bool
    }

    private func popIfReady() {
        guard until <= .now, !reduceMotion else { return }
        pop += 1
    }

    private func digits(_ left: TimeInterval) -> some View {
        let total = Int(left.rounded(.up))
        let h = total / 3600, m = total / 60 % 60, s = total % 60
        let text = h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
        let size = width * 0.25
        return Text(text)
            .font(.system(size: size, weight: .bold))
            .monospacedDigit()
            .tracking(-size * 0.04)
            .foregroundStyle(ink)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .contentTransition(reduceMotion ? .identity : .numericText(countsDown: true))
            .animation(.snappy(duration: 0.35), value: text)
            .padding(.horizontal, 20)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Ready in \(Duration.seconds(max(60, left)).formatted(.units(allowed: [.hours, .minutes], width: .wide)))")
            .accessibilityAddTraits(.updatesFrequently)
    }

    private var openButton: some View {
        Button { onOpen(next) } label: {
            Text("open it")
                .font(.system(size: width * 0.075, weight: .bold))
                .tracking(-0.4)
                .foregroundStyle(.white)
                .frame(width: min(width * 0.62, 260), height: width * 0.17)
                .background(Gush.ink, in: Capsule())
        }
        .buttonStyle(.plain)
        .keyframeAnimator(initialValue: 1.0, trigger: pop) { view, scale in
            view.scaleEffect(scale)
        } keyframes: { _ in
            SpringKeyframe(1.12, duration: 0.18, spring: .snappy)
            SpringKeyframe(1.0, duration: 0.45, spring: .bouncy)
        }
        .accessibilityLabel("Open it")
    }
}
