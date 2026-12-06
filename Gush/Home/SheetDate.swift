import SwiftUI

/**
 * The big date in the middle of the sheet ("26" over "nov"), in glass. Always today; it doesn't
 * scroll. VoiceOver reads the full date.
 */
struct SheetDate: View {
    let sheetWidth: CGFloat
    var ink: Color = Color(red: 0x04 / 255, green: 0x1A / 255, blue: 0x2E / 255)
    var opacity: Double = 0.50
    private var date: Date { .now }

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
            .accessibilityElement(children: .ignore)
            .accessibilityIdentifier("sheetDate")
            .accessibilityLabel(date.formatted(date: .long, time: .omitted))
            .accessibilityAddTraits(.isHeader)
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
            Text(date.formatted(.dateTime.month(.abbreviated)).lowercased())
                .font(.system(size: monthSize, weight: .medium))
                .tracking(-monthSize * 0.05)
        }
        .lineLimit(1)
        .fixedSize()
    }
}
