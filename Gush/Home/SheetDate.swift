import SwiftUI

/**
 * Today's date at the top of Home, in chunky rounded numbers: month in green, day in pink with
 * the weekday tucked under it, year in blue ("12 8 26" / "mon"). Always today; it doesn't scroll.
 * VoiceOver reads the full date.
 */
struct SheetDate: View {
    /** height of the numbers, in points */
    let size: CGFloat
    private var date: Date { .now }

    init(size: CGFloat) { self.size = size }
    init(sheetWidth: CGFloat) { size = sheetWidth * 0.24 }
    static let monthColor = Color(red: 0x1E / 255, green: 0x9C / 255, blue: 0x0C / 255)
    static let dayColor = Color(red: 0xFF / 255, green: 0x72 / 255, blue: 0xD6 / 255)
    static let yearColor = Gush.accent

    var body: some View {
        let calendar = Calendar.current
        let month = calendar.component(.month, from: date)
        let day = calendar.component(.day, from: date)
        let year = calendar.component(.year, from: date) % 100

        HStack(alignment: .firstTextBaseline, spacing: size * 0.12) {
            number(month, size: size).foregroundStyle(Self.monthColor)
            VStack(spacing: -size * 0.26) {
                number(day, size: size)
                Text(date.formatted(.dateTime.weekday(.abbreviated)).lowercased())
                    .font(.system(size: size * 0.32, weight: .heavy, design: .rounded))
                    .tracking(-size * 0.32 * 0.03)
            }
            .foregroundStyle(Self.dayColor)
            number(year, size: size, minimumDigits: 2).foregroundStyle(Self.yearColor)
        }
        .lineLimit(1)
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier("sheetDate")
        .accessibilityLabel(date.formatted(date: .long, time: .omitted))
        .accessibilityAddTraits(.isHeader)
    }

    private func number(_ value: Int, size: CGFloat, minimumDigits: Int = 1) -> some View {
        Text(String(format: "%0\(minimumDigits)d", value))
            .font(.system(size: size, weight: .black, design: .rounded))
            .tracking(-size * 0.05)
    }
}

/**
 * Today's date in Home's top bar: the day, an apostrophe, then the month in lowercase ("12’nov"),
 * in one chunky rounded line. VoiceOver reads the full date.
 */
struct HomeDate: View {
    let size: CGFloat
    private var date: Date { .now }

    var body: some View {
        let day = Calendar.current.component(.day, from: date)
        let month = date.formatted(.dateTime.month(.abbreviated)).lowercased()
        Text("\(day)’\(month)")
            .font(.system(size: size, weight: .black, design: .rounded))
            .tracking(-size * 0.05)
            .foregroundStyle(Gush.ink)
            .lineLimit(1)
            .fixedSize()
            .accessibilityElement(children: .ignore)
            .accessibilityIdentifier("sheetDate")
            .accessibilityLabel(date.formatted(date: .long, time: .omitted))
            .accessibilityAddTraits(.isHeader)
    }
}
