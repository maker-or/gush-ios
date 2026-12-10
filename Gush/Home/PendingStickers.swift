import SwiftUI

struct PendingStickers: View {
    @Environment(GushStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let surface: HomeSurface
    let onOpen: (DaySlot) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            header
            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(store.waiting) { slot in
                            let state = StickerWaitState(slot: slot, now: timeline.date)
                            if state.isReady {
                                Button { onOpen(slot) } label: { row(slot, state: state) }
                                    .buttonStyle(.plain)
                                    .accessibilityIdentifier("readyStickerRow")
                                    .accessibilityHint("Reveals this sticker")
                            } else {
                                row(slot, state: state)
                                    .accessibilityIdentifier("waitingStickerRow")
                            }
                        }
                    }
                    .padding(.bottom, 14)
                }
                .scrollIndicators(.hidden)
            }
        }
        .padding(.horizontal, 23)
        .padding(.top, 27)
        .presentationBackground(OnboardingPaper.color)
        .presentationDragIndicator(.visible)
        .gushTheme()
    }

    private var header: some View {
        HStack(alignment: .center) {
            Text("sticker tray")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .tracking(-1.5)
                .foregroundStyle(Gush.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            CloseButton { dismiss() }
        }
    }

    private func row(_ slot: DaySlot, state: StickerWaitState) -> some View {
        let clay = Color(light: Color(red: 0.65, green: 0.28, blue: 0.15), dark: Color(red: 1, green: 0.62, blue: 0.45))
        return HStack(spacing: 14) {
            StickerTimerGlass(state: state, diameter: 34, surface: surface, showsReadout: false)
            VStack(alignment: .leading, spacing: 4) {
                Text(slot.date?.formatted(date: .omitted, time: .shortened) ?? slot.moment)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(Gush.ink.opacity(0.6))
                Text(state.status)
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(state.isReady ? clay : Gush.ink)
            }
            Spacer(minLength: 0)
            if state.isReady {
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(clay)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(Gush.raised.opacity(0.6), in: .rect(cornerRadius: 15))
        .overlay { RoundedRectangle(cornerRadius: 15).strokeBorder(Gush.ink.opacity(0.08)) }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
