import SwiftUI

/** The gems' colours: white gold while the day's still going, then a deeper shade once it's done. */
nonisolated enum TicketTokens {
    static let paperGems = [0xE6D09C, 0xD9BF84, 0xEBDBB3, 0xDEC690].map(color)
    static let goldGems = [0x9C8CE3, 0xB7A0EE, 0x8676D6, 0xAB9BE8].map(color)

    /** The Gem in socket `index`, `golden` of the way from the day's colour (0) to the finished one (1). */
    static func gem(at index: Int, golden: Double) -> Color {
        let i = index % paperGems.count
        return paperGems[i].mix(with: goldGems[i], by: golden)
    }

    static func color(_ hex: Int) -> Color {
        Color(.sRGB, red: Double((hex >> 16) & 255) / 255, green: Double((hex >> 8) & 255) / 255,
              blue: Double(hex & 255) / 255)
    }
}
