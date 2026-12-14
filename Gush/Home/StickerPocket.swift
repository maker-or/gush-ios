import SwiftUI

/// The timer travels with the sticker sheet. Tapping it opens the tray.
struct StickerPocket: View {
    let slots: [DaySlot]
    let isFront: Bool
    let onTap: () -> Void

    @State private var pop = 0
    @State private var previewID: Int?
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            // The store orders pending stickers by deadline, including those still being generated.
            let readyCount = slots.count { ($0.until ?? .distantFuture) <= timeline.date }
            let timers = slots.filter { ($0.countdownDeadline ?? .distantPast) > timeline.date }
            let primary = readyCount == 0 ? timers.first : nil
            let preview = timers.first { $0.id == previewID }
            let current = preview ?? primary
            let next = timers.firstIndex { $0.id == current?.id }.map { $0 + 1 } ?? 0
            let hasNext = next < timers.count
            let countdown = current.map { StickerWaitState(slot: $0, now: timeline.date) }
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
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("pendingStickerQueue")
            .accessibilityLabel("Sticker tray")
            .accessibilityValue("\(slots.count) \(slots.count == 1 ? "sticker" : "stickers"), \(status.isEmpty ? "making your sticker…" : status)")
            .accessibilityHint(hasNext ? "Swipe up for the next countdown, or tap to open the tray" : "Opens the sticker tray")
            .accessibilityActions {
                if hasNext {
                    Button("Next countdown") { previewID = timers[next].id }
                }
            }
            .highPriorityGesture(
                DragGesture(minimumDistance: 12)
                    .onEnded { drag in
                        let delta = drag.translation
                        guard abs(delta.height) > abs(delta.width) else { return }
                        if delta.height < 0, hasNext { previewID = timers[next].id }
                        else if delta.height > 0 { previewID = nil }
                    }
            )
            .animation(reduceMotion ? nil : .snappy(duration: 0.2), value: previewID)
            .task(id: previewID) {
                guard previewID != nil else { return }
                do { try await Task.sleep(for: .seconds(3)) } catch { return }
                previewID = nil
            }
            .onChange(of: isFront) { _, front in if !front { previewID = nil } }
            .onChange(of: readyCount) { before, after in
                if after > before { previewID = nil }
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
        let showingPeel = countdown == nil && hasReady
        // our puffy look, with main's large-text fallback: an icon when the words don't fit
        return HStack(spacing: typeSize.isAccessibilitySize ? 6 : 0) {
            ViewThatFits(in: .horizontal) {
                Text(countdown ?? (hasReady ? "Peel" : "Making…"))
                    .font(Puffy.chunky(countdown == nil && !hasReady ? 19 : 24))
                    .monospacedDigit()
                    .contentTransition(reduceMotion ? .identity : .numericText(countsDown: true))
                    .accessibilityIdentifier("stickerQueueTime")
                Image(systemName: showingPeel ? "rectangle.stack" : countdown == nil ? "sparkles" : "timer")
                    .font(.system(size: 20, weight: .bold))
            }
            .foregroundStyle(showingPeel ? .white : Gush.ink)
            .padding(.horizontal, 16)
            .frame(minWidth: 76, minHeight: 44)
            .background {
                if showingPeel {
                    Capsule()
                        .fill(LinearGradient(colors: [Puffy.orbTop, Puffy.orbMid, Puffy.orbDeep],
                                             startPoint: .top, endPoint: .bottom))
                        .overlay(alignment: .top) {
                            Capsule().fill(.white.opacity(0.45)).frame(height: 7)
                                .padding(.horizontal, 12).padding(.top, 4)
                        }
                        .shadow(color: Puffy.orbDeep.opacity(0.35), radius: 6, y: 4)
                } else {
                    PuffySurface(shape: Capsule())
                }
            }
            if slots.count > 1 {
                Text("+\(slots.count - 1)")
                    .font(Puffy.chunky(17))
                    .monospacedDigit()
                    .fixedSize()
                    .accessibilityIdentifier("stickerQueueExtra")
                    .padding(.horizontal, 3)
                    .frame(minWidth: 34, minHeight: 34)
                    .background { PuffySurface(shape: Capsule()) }
                    .frame(minWidth: 44, minHeight: 44)
                    .padding(.leading, 4)
            }
        }
        .foregroundStyle(Gush.ink)
        .contentShape(Rectangle())
    }
}

struct StickerWaitState {
    private let remaining: TimeInterval?
    private let total: TimeInterval

    init(slot: DaySlot, now: Date) {
        let deadline = slot.countdownDeadline
        remaining = slot.isGenerating && (deadline ?? .distantPast) <= now ? nil : deadline?.timeIntervalSince(now)
        if let until = deadline, let kept = slot.keptAt {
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
