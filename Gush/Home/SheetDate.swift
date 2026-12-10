import SwiftUI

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
