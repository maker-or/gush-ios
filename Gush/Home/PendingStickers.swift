import SwiftUI

struct PendingStickers: View {
    @Environment(GushStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var opening = false
    let onOpen: (DaySlot) -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("sticker tray")
                    .font(.system(.title2, design: .rounded, weight: .bold))
                    .tracking(-0.6)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                CloseButton { dismiss() }
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 8)

            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                // An overdue model job may precede an already finished sticker.
                let slots = store.waiting
                let ready = slots.filter { ($0.until ?? .distantFuture) <= timeline.date }
                let upcoming = slots.filter { ($0.until ?? .distantFuture) > timeline.date }
                let nextTimer = upcoming.first { ($0.countdownDeadline ?? .distantPast) > timeline.date }?.id
                GeometryReader { geometry in
                    let paired = geometry.size.width >= 580 && !typeSize.isAccessibilitySize
                        && !ready.isEmpty && !upcoming.isEmpty
                    let groups = paired ? AnyLayout(HStackLayout(alignment: .top, spacing: 0))
                                        : AnyLayout(VStackLayout(alignment: .leading, spacing: 18))
                    ScrollView {
                        groups {
                            if !ready.isEmpty {
                                readyGroup(ready, paired: paired)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            if !upcoming.isEmpty {
                                VStack(alignment: .leading, spacing: 4) {
                                    heading("Coming up", count: upcoming.count)
                                    ForEach(upcoming) { slot in
                                        waitingRow(slot, now: timeline.date, isNext: slot.id == nextTimer)
                                            .padding(.horizontal, 20)
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        .padding(.top, 6)
                        .padding(.bottom, 24)
                        .animation(reduceMotion ? nil : .snappy, value: ready.count)
                    }
                }
                .onChange(of: ready.count) { before, after in
                    guard after > before, !opening else { return }
                    AccessibilityNotification.Announcement(
                        after - before == 1 ? "A sticker is ready to peel" : "\(after - before) stickers are ready to peel"
                    ).post()
                }
            }
        }
        .foregroundStyle(Gush.ink)
        .presentationBackground(.white)
        .presentationDragIndicator(.visible)
    }

    private func readyGroup(_ ready: [DaySlot], paired: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            heading("Ready to peel", count: ready.count)
            if ready.count > 1 && !paired && !typeSize.isAccessibilitySize {
                ScrollView(.horizontal) {
                    HStack(spacing: 12) {
                        ForEach(ready) { slot in
                            readyCard(slot)
                                .containerRelativeFrame(.horizontal) { width, _ in max(160, (width - 42) / 2) }
                        }
                    }
                    .scrollTargetLayout()
                }
                .contentMargins(.horizontal, 20, for: .scrollContent)
                .scrollTargetBehavior(.viewAligned)
                .scrollIndicators(.hidden)
            } else {
                ForEach(ready) { slot in
                    readyCard(slot).padding(.horizontal, 20)
                }
            }
        }
    }

    private func heading(_ title: String, count: Int) -> some View {
        HStack(spacing: 8) {
            Text(title)
            Text(count, format: .number)
                .font(.caption.bold())
                .foregroundStyle(Gush.peelInk)
                .padding(.horizontal, 7)
                .frame(minHeight: 20)
                .background(Gush.glassViolet.opacity(0.13), in: .capsule)
                .monospacedDigit()
        }
        .font(.system(.headline, design: .rounded))
        .padding(.horizontal, 20)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func readyCard(_ slot: DaySlot) -> some View {
        Button {
            guard !opening else { return }
            opening = true
            onOpen(slot)
        } label: {
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 4) {
                        Text(slot.date.map(day) ?? "Today")
                        Spacer(minLength: 0)
                        if let recording = slot.recording {
                            Image(systemName: "waveform")
                                .accessibilityHidden(true)
                            Text(duration(recording))
                        }
                    }
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Gush.ink.opacity(0.68))
                    if let date = slot.date {
                        Text(date, style: .time)
                            .font(.system(.title2, design: .rounded, weight: .bold))
                            .minimumScaleFactor(0.8)
                    } else {
                        Text("Voice note").font(.headline)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .background(.white.opacity(0.9))

                HStack(spacing: 6) {
                    Text("Peel")
                    Image(systemName: "arrow.up.right").font(.caption.bold())
                }
                .font(.system(.subheadline, design: .rounded, weight: .bold))
                .foregroundStyle(Gush.peelInk)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(Color(red: 0.87, green: 0.83, blue: 1).opacity(0.85))
                .overlay(alignment: .top) { perforation }
            }
            .compositingGroup()
            .clipShape(.rect(cornerRadius: 18))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("readyStickerRow")
        .accessibilityHint("Reveals this sticker")
    }

    private var perforation: some View {
        HStack(spacing: 3) {
            Circle().frame(width: 12).blendMode(.destinationOut)
            Rectangle()
                .stroke(Gush.glassViolet.opacity(0.46), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                .frame(height: 1)
                .clipped()
            Circle().frame(width: 12).blendMode(.destinationOut)
        }
        .padding(.horizontal, -6)
        .frame(height: 12)
        .offset(y: -6)
        .allowsHitTesting(false)
    }

    private func duration(_ recording: VoiceRecording) -> String {
        VoiceRecording.clock(max(1, recording.duration.rounded()))
    }

    private func day(_ date: Date) -> String {
        if Calendar.current.isDateInToday(date) { return "Today" }
        if Calendar.current.isDateInYesterday(date) { return "Yesterday" }
        if Calendar.current.isDateInTomorrow(date) { return "Tomorrow" }
        return date.formatted(.dateTime.month(.abbreviated).day())
    }

    private func waitingRow(_ slot: DaySlot, now: Date, isNext: Bool) -> some View {
        let state = StickerWaitState(slot: slot, now: now)
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading)) : AnyLayout(HStackLayout())
        return VStack(alignment: .leading, spacing: 8) {
            layout {
                if let until = slot.countdownDeadline, until > now {
                    if isNext, let time = state.dialTime {
                        Text("\(time) left")
                            .font(.system(.title3, design: .rounded, weight: .bold))
                            .monospacedDigit()
                            .foregroundStyle(Gush.peelInk)
                        if !typeSize.isAccessibilitySize { Spacer() }
                    }
                    Text("Peel at \(until, style: .time)")
                    if !Calendar.current.isDateInToday(until) { Text(day(until)) }
                } else {
                    ProgressView().controlSize(.small)
                    Text(slot.peelAt == nil ? "Making your sticker…" : "Finishing your sticker…")
                }
            }
            .font(.subheadline.weight(.semibold))
            if let progress = state.progress {
                unlockScale(progress)
            }
            if let recording = slot.recording {
                Text("\(day(recording.recordedAt)) at \(recording.recordedAt, style: .time) · \(duration(recording))")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 8)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("waitingStickerRow")
    }

    private func unlockScale(_ progress: CGFloat) -> some View {
        GeometryReader { geometry in
            let width = max(0, geometry.size.width - 16)
            let count = max(1, Int(width / 6))
            ZStack(alignment: .leading) {
                Canvas { context, _ in
                    for tick in 0...count {
                        let fraction = CGFloat(tick) / CGFloat(count)
                        let height: CGFloat = tick.isMultiple(of: 5) ? 14 : 8
                        let rect = CGRect(x: 7 + width * fraction, y: 10 - height / 2, width: 2, height: height)
                        let color = fraction <= progress ? Gush.glassViolet : Gush.ink.opacity(0.15)
                        context.fill(Path(roundedRect: rect, cornerRadius: 1), with: .color(color))
                    }
                }
                Image(systemName: "sparkle")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Gush.glassViolet)
                    .frame(width: 16, height: 20)
                    .background(.white, in: .circle)
                    .offset(x: width * progress)
                    .animation(reduceMotion ? nil : .linear(duration: 0.9), value: progress)
            }
        }
        .frame(height: 20)
        .accessibilityHidden(true)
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
