import SwiftUI

/// The compact timer above the sticker panel. Tapping it opens the tray.
struct StickerPocket: View {
    let slots: [DaySlot]
    let isFront: Bool
    let onTap: () -> Void

    @State private var pop = 0
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let states = slots.map { StickerWaitState(slot: $0, now: timeline.date) }
            let readyCount = states.count(where: \.isReady)
            let countdown = states.first { $0.dialTime != nil }
            let status = [readyCount > 0 ? "\(readyCount) ready to peel" : nil,
                          countdown?.status].compactMap { $0 }.joined(separator: ", ")
            Button(action: onTap) {
                readout(countdown: countdown?.dialTime, hasReady: readyCount > 0)
                    .keyframeAnimator(initialValue: 1.0, trigger: pop) { chips, scale in
                        chips.scaleEffect(scale)
                    } keyframes: { _ in
                        SpringKeyframe(1.1, duration: 0.18, spring: .snappy)
                        SpringKeyframe(1.0, duration: 0.45, spring: .bouncy)
                    }
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("pendingStickerQueue")
            .accessibilityLabel("Sticker tray")
            .accessibilityValue("\(slots.count) \(slots.count == 1 ? "sticker" : "stickers"), \(status.isEmpty ? "making your sticker…" : status)")
            .accessibilityHint("Shows pending and ready stickers")
            .onChange(of: readyCount) { before, after in
                guard after > before,
                      slots.contains(where: { slot in
                          guard let until = slot.until else { return false }
                          return (0...1.75).contains(Date.now.timeIntervalSince(until))
                      }),
                      isFront, scenePhase == .active, !reduceMotion else { return }
                pop += 1
            }
        }
        .sensoryFeedback(.impact(flexibility: .soft, intensity: 0.6), trigger: pop)
    }

    private func readout(countdown: String?, hasReady: Bool) -> some View {
        let peelInk = Color(light: Color(red: 0.13, green: 0.40, blue: 0.26),
                            dark: Color(red: 0.57, green: 0.80, blue: 0.64))
        return HStack(spacing: 4) {
            HStack(spacing: 8) {
                Text(countdown ?? (hasReady ? "0:00" : "–:––"))
                    .monospacedDigit()
                    .accessibilityIdentifier("stickerQueueTime")
                if hasReady {
                    Text("Peel").foregroundStyle(peelInk)
                }
            }
            .padding(.horizontal, 12)
            .frame(minWidth: 60, minHeight: 28)
            .glassEffect(.regular.interactive(), in: .capsule)

            if slots.count > 1 {
                Text("+\(slots.count - 1)")
                    .monospacedDigit()
                    .padding(.horizontal, 6)
                    .frame(minWidth: 28, minHeight: 28)
                    .glassEffect(.regular.interactive(), in: .capsule)
            }
        }
        .font(.system(size: 13, weight: .semibold, design: .rounded))
        .foregroundStyle(Gush.ink)
    }
}

struct StickerWaitState {
    private let remaining: TimeInterval?
    private let total: TimeInterval

    init(slot: DaySlot, now: Date) {
        remaining = slot.until?.timeIntervalSince(now)
        if let until = slot.until, let kept = slot.keptAt {
            total = max(1, until.timeIntervalSince(kept))
        } else {
            total = GushStore.prototypeWait
        }
    }

    var isReady: Bool { remaining.map { $0 <= 0 } ?? false }
    var progress: CGFloat? { remaining.map { CGFloat(1 - min(max($0 / total, 0), 1)) } }

    var dialTime: String? {
        guard let remaining, remaining > 0 else { return nil }
        let seconds = Int(remaining.rounded(.up))
        if seconds >= 3600 { return "\((seconds + 3599) / 3600)h" }
        if seconds >= 300 { return "\((seconds + 59) / 60)m" }
        return VoiceRecording.clock(TimeInterval(seconds))
    }

    var status: String {
        if isReady { return "ready to peel" }
        guard let remaining else { return "making your sticker…" }
        let seconds = max(1, Int(remaining.rounded(.up)))
        if seconds >= 3600 { return "\(seconds / 3600)h \(seconds % 3600 / 60)m left" }
        if seconds >= 60 { return "\(seconds / 60)m \(seconds % 60)s left" }
        return "\(seconds)s left"
    }
}

struct StickerTimerGlass: View {
    let state: StickerWaitState
    let diameter: CGFloat
    var surface: HomeSurface = .white
    var showsReadout = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let progress = state.progress ?? 0
        let scale = diameter / TalkPill.width
        let dark = surface == .dark
        TalkPillGlass(surface: surface, progress: 0, scale: scale)
            .frame(width: diameter, height: diameter)
            .overlay { rim(progress: progress, scale: scale, dark: dark) }
            .overlay { readout.foregroundStyle(dark ? .white : Gush.ink) }
            .accessibilityHidden(true)
    }

    private func rim(progress: CGFloat, scale: CGFloat, dark: Bool) -> some View {
        // Center the track between the inner pane and the outside edge of the glass.
        let inset = TalkPillGlass.paneInset * scale / 2
        let width = 4.6 * scale
        let stone = dark ? Color(red: 0.90, green: 0.87, blue: 0.79) : Color(red: 0.46, green: 0.42, blue: 0.36)
        let tip = dark ? .white : Color(red: 0.72, green: 0.66, blue: 0.55)
        return ZStack {
            Circle().stroke(stone.opacity(0.18), lineWidth: width)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(AngularGradient(colors: [stone.opacity(0.7), stone, tip], center: .center,
                                        startAngle: .zero, endAngle: .degrees(Double(max(0.001, progress)) * 360)),
                        style: StrokeStyle(lineWidth: width, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .padding(inset)
        .animation(reduceMotion ? nil : .linear(duration: 0.95), value: progress)
        .allowsHitTesting(false)
    }

    @ViewBuilder private var readout: some View {
        if state.isReady && showsReadout {
            Text("peel")
                .font(.system(size: diameter * 0.25, weight: .semibold, design: .rounded))
        } else if showsReadout, let time = state.dialTime {
            Text(time)
                .font(.system(size: diameter * 0.29, weight: .semibold, design: .rounded))
                .monospacedDigit()
        } else {
            Image(systemName: state.isReady ? "sparkle" : "hourglass")
                .font(.system(size: diameter * 0.28, weight: .medium))
        }
    }
}
