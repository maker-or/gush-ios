import SwiftUI

/**
 * The big date in the middle of the sheet ("26" over "nov"), in glass. Swipe it up or down to roll through the
 * days: the digits roll one by one (numeric text transitions) with a tick for each day. VoiceOver
 * reads the full date and can step it with swipe up and down.
 */
struct SheetDate: View {
    let sheetWidth: CGFloat
    var ink: Color = Color(red: 0x04 / 255, green: 0x1A / 255, blue: 0x2E / 255)
    var opacity: Double = 0.50
    @State private var offset = 0
    @State private var dragged = 0

    private let step: CGFloat = 36 // points of drag per day

    private var date: Date {
        Calendar.current.date(byAdding: .day, value: offset + dragged, to: .now) ?? .now
    }

    var body: some View {
        let daySize = sheetWidth * 0.36
        let rim = max(1, daySize * 0.01)
        // the date in glass: the surface behind shows blurred through the letters, a milky sheen
        // over them, soft light catching their edges
        glyphs(daySize).foregroundStyle(.white)
            .opacity(0)
            .background {
                Rectangle().fill(.ultraThinMaterial)
                    .mask { glyphs(daySize).foregroundStyle(.white) }
            }
            .overlay { glyphs(daySize).foregroundStyle(ink) }
            .overlay { edge(daySize, color: .white.opacity(0.18), dx: rim, dy: rim * 1.2) }
            .overlay { edge(daySize, color: .black.opacity(0.10), dx: -rim, dy: -rim * 1.2) }
            .compositingGroup()
            .opacity(opacity)
            .contentShape(.rect)
            .gesture(dragDays)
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

    /** A thin edge of the letters: what's left of them once a copy nudged by (dx, dy) is cut away. */
    private func edge(_ daySize: CGFloat, color: Color, dx: CGFloat, dy: CGFloat) -> some View {
        glyphs(daySize).foregroundStyle(color)
            .mask {
                ZStack {
                    glyphs(daySize).foregroundStyle(.white)
                    glyphs(daySize).foregroundStyle(.white).offset(x: dx, y: dy).blendMode(.destinationOut)
                }
                .compositingGroup()
            }
    }

    private func glyphs(_ daySize: CGFloat) -> some View {
        let day = Calendar.current.component(.day, from: date)
        let monthSize = daySize * 0.62
        return VStack(alignment: .center, spacing: -daySize * 0.3) {
            Text(day, format: .number)
                .font(.system(size: daySize, weight: .regular))
                .monospacedDigit()
                .tracking(-daySize * 0.045)
                .contentTransition(.numericText(value: Double(offset + dragged)))
            Text(date.formatted(.dateTime.month(.abbreviated)).lowercased())
                .font(.system(size: monthSize, weight: .medium))
                .tracking(-monthSize * 0.05)
                .contentTransition(.numericText(value: Double(offset + dragged)))
        }
        .lineLimit(1)
        .fixedSize()
    }

    private var dragDays: some Gesture {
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
    }
}
