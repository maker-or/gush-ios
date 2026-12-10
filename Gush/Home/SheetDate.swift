import SwiftUI

/**
 * Today's date in Home's top bar: the day, an apostrophe, then the month in lowercase ("12’nov"),
 * in one chunky rounded line. VoiceOver reads the full date.
 */
private struct HomeDate: View {
    let size: CGFloat
    var date: Date = .now

    var body: some View {
        let day = Calendar.current.component(.day, from: date)
        let month = date.formatted(.dateTime.month(.abbreviated)).lowercased()
        Text("\(day)’\(month)")
            .font(.system(size: size, weight: .black, design: .rounded))
            .tracking(-size * 0.05)
            .foregroundStyle(Gush.ink)
            .lineLimit(1)
    }
}

struct HomeDateTicket: View {
    let date: Date
    let isStamped: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let paper = Color(light: Color(red: 0.99, green: 0.98, blue: 0.96),
                              dark: Color(red: 0.18, green: 0.19, blue: 0.22))
    private let relief = Color(light: Color(red: 0.72, green: 0.73, blue: 0.76),
                               dark: Color(red: 0.50, green: 0.54, blue: 0.62))
    private let stampInk = Color(light: Color(red: 0.13, green: 0.40, blue: 0.26),
                                 dark: Color(red: 0.57, green: 0.80, blue: 0.64))

    var body: some View {
        VStack(spacing: 2) {
            HomeDate(size: 53, date: date)
                .minimumScaleFactor(0.55)
                .shadow(color: .white.opacity(0.20), radius: 0, y: 1)
            voiceMark
        }
        .padding(.horizontal, 36)
        .frame(maxWidth: 304)
        .frame(height: 148)
        .background { ticketPaper }
        .overlay(alignment: .bottomTrailing) {
            if isStamped {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(stampInk)
                    .rotationEffect(.degrees(-10))
                    .padding(.trailing, 17)
                    .padding(.bottom, 10)
                    .transition(reduceMotion ? .opacity : .scale(scale: 1.25).combined(with: .opacity))
            }
        }
        .animation(reduceMotion ? nil : .spring(duration: 0.32), value: isStamped)
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier("sheetDate")
        .accessibilityLabel(date.formatted(date: .long, time: .omitted))
        .accessibilityValue(isStamped ? "Moment saved today" : "No moment saved today")
        .accessibilityAddTraits(.isHeader)
    }

    private var ticketPaper: some View {
        let shape = DateTicketShape()
        return shape
            .fill(.linearGradient(colors: [paper, relief.opacity(0.23), paper],
                                  startPoint: .topLeading, endPoint: .bottomTrailing))
            .background(paper, in: shape)
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(relief.opacity(0.48), lineWidth: 1)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 13)
            }
            .overlay {
                HStack {
                    perforation
                    Spacer(minLength: 0)
                    perforation
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 24)
            }
            .overlay { shape.strokeBorder(relief.opacity(0.43), lineWidth: 1) }
            .shadow(color: .black.opacity(0.13), radius: 11, y: 5)
    }

    private var perforation: some View {
        let height: CGFloat = 100
        return Path { path in
            path.move(to: CGPoint(x: 1, y: 0))
            path.addLine(to: CGPoint(x: 1, y: height))
        }
        .stroke(relief.opacity(0.55), style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [0.5, 4]))
        .frame(width: 2, height: height)
        .accessibilityHidden(true)
    }

    /** Four short waveforms pressed into the paper, one for each planned check-in. */
    private var voiceMark: some View {
        let waveforms: [[CGFloat]] = [[3, 8, 12, 5, 3], [4, 8, 5, 10, 3],
                                     [3, 12, 7, 10, 4], [3, 6, 10, 6, 3]]
        return HStack(spacing: 6) {
            ForEach(waveforms.indices, id: \.self) { index in
                let bars = waveforms[index]
                HStack(spacing: 2) {
                    ForEach(bars.indices, id: \.self) { bar in
                        Capsule()
                            .fill(relief)
                            .frame(width: 2, height: bars[bar])
                    }
                }
            }
        }
        .frame(height: 14)
        .accessibilityHidden(true)
    }
}

private nonisolated struct DateTicketShape: InsettableShape {
    var insetAmount: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let bounds = rect.insetBy(dx: insetAmount, dy: insetAmount)
        let corner: CGFloat = 9
        let top = bounds.minY + corner
        let bottom = bounds.maxY - corner
        let scallops = 7
        let pitch = (bottom - top) / CGFloat(scallops)

        return Path { path in
            path.move(to: CGPoint(x: bounds.minX + corner, y: bounds.minY))
            path.addLine(to: CGPoint(x: bounds.maxX - corner, y: bounds.minY))
            path.addQuadCurve(to: CGPoint(x: bounds.maxX, y: top),
                              control: CGPoint(x: bounds.maxX, y: bounds.minY))
            for index in 0..<scallops {
                let start = top + CGFloat(index) * pitch
                path.addQuadCurve(to: CGPoint(x: bounds.maxX, y: start + pitch),
                                  control: CGPoint(x: bounds.maxX - 12, y: start + pitch / 2))
            }
            path.addQuadCurve(to: CGPoint(x: bounds.maxX - corner, y: bounds.maxY),
                              control: CGPoint(x: bounds.maxX, y: bounds.maxY))
            path.addLine(to: CGPoint(x: bounds.minX + corner, y: bounds.maxY))
            path.addQuadCurve(to: CGPoint(x: bounds.minX, y: bottom),
                              control: CGPoint(x: bounds.minX, y: bounds.maxY))
            for index in 0..<scallops {
                let start = bottom - CGFloat(index) * pitch
                path.addQuadCurve(to: CGPoint(x: bounds.minX, y: start - pitch),
                                  control: CGPoint(x: bounds.minX + 12, y: start - pitch / 2))
            }
            path.addQuadCurve(to: CGPoint(x: bounds.minX + corner, y: bounds.minY),
                              control: CGPoint(x: bounds.minX, y: bounds.minY))
            path.closeSubpath()
        }
    }

    func inset(by amount: CGFloat) -> Self {
        var shape = self
        shape.insetAmount += amount
        return shape
    }
}
