import SwiftUI

/**
 * The big date top left of the sheet ("26" over "NOV"). Swipe it up or down to roll through the
 * days: the digits roll one by one (numeric text transitions) with a tick for each day. VoiceOver
 * reads the full date and can step it with swipe up and down.
 */
struct SheetDate: View {
    let sheetWidth: CGFloat
    @State private var offset = 0
    @State private var dragged = 0

    private let step: CGFloat = 36 // points of drag per day

    private var date: Date {
        Calendar.current.date(byAdding: .day, value: offset + dragged, to: .now) ?? .now
    }

    var body: some View {
        let daySize = min(sheetWidth * 0.25, 108)
        let day = Calendar.current.component(.day, from: date)
        VStack(alignment: .leading, spacing: -daySize * 0.12) {
            Text(day, format: .number)
                .font(.system(size: daySize, weight: .regular, design: .rounded))
                .monospacedDigit()
                .tracking(-daySize * 0.05)
                .contentTransition(.numericText(value: Double(offset + dragged)))
            Text(date.formatted(.dateTime.month(.abbreviated)).lowercased())
                .font(.system(size: daySize * 0.36, weight: .regular, design: .rounded))
                .tracking(-1)
                .contentTransition(.numericText(value: Double(offset + dragged)))
        }
        .lineLimit(1)
        .fixedSize()
        .contentShape(.rect)
        .gesture(
            DragGesture(minimumDistance: 4)
                .onChanged { value in
                    // dragging up goes forward a day, down goes back
                    let days = Int((-value.translation.height / step).rounded(.towardZero))
                    if days != dragged {
                        withAnimation(.snappy(duration: 0.22)) { dragged = days }
                    }
                }
                .onEnded { _ in
                    offset += dragged
                    dragged = 0
                }
        )
        .sensoryFeedback(.selection, trigger: offset + dragged)
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier("sheetDate")
        .accessibilityLabel(date.formatted(date: .long, time: .omitted))
        .accessibilityAddTraits(.isHeader)
        .accessibilityAdjustableAction { direction in
            withAnimation(.snappy) {
                switch direction {
                case .increment: offset += 1
                case .decrement: offset -= 1
                @unknown default: break
                }
            }
        }
    }
}
