import SwiftUI

enum TicketFont {
    static func hero(size: CGFloat) -> Font { .system(size: size, weight: .bold, design: .rounded) }
    static func status(size: CGFloat) -> Font { .system(size: size, weight: .bold) }
    static func caption(size: CGFloat) -> Font { .system(size: size, design: .serif).italic() }
    static func finePrint(size: CGFloat) -> Font { .system(size: size, design: .monospaced) }
}

nonisolated enum TicketTokens {
    static let width: CGFloat = 280
    static let height: CGFloat = 400 // portrait, like a posted ticket stub
    static let edgeAmplitude: CGFloat = 2.2
    static let edgeWavelength: CGFloat = 133
    static let edgeSample: CGFloat = 2
    static let bleed: CGFloat = 12
    static let reliefOffset: CGFloat = 0.9
    static let borderInset: CGFloat = 12
    static let borderRadius: CGFloat = 16
    static let hairline: CGFloat = 0.8

    static let topGlobe = CGPoint(x: 140, y: 36)
    static let topGlobeRadius: CGFloat = 12
    static let sideGlobeRadius: CGFloat = 10
    static let miniGlobeRadius: CGFloat = 62
    static let miniGlobeStrokeScale: CGFloat = 7
    static let globeRadiusRatio: CGFloat = 0.52
    static let longitudeRadiusRatio: CGFloat = 0.45
    static let globeFrameStroke: CGFloat = 1.3
    static let globeOutlineStroke: CGFloat = 1.2
    static let globeGridStroke: CGFloat = 0.9
    static let sideColumns: [CGFloat] = [34, 246]
    static let sideLineOffset: CGFloat = 13
    static let sideLineRange: ClosedRange<CGFloat> = 26...374
    static let sideLineAmplitude: CGFloat = 2
    static let sideLinePeriodScale: CGFloat = 5
    static let sideDotYs = Array(stride(from: 30, through: 86, by: 8)) + Array(stride(from: 314, through: 370, by: 8))
    static let sideDotRadius: CGFloat = 1.3

    static let statusBaseline: CGFloat = 62
    static let statusSize: CGFloat = 10
    static let statusTracking: CGFloat = 4.5
    static let emptyDateBaseline: CGFloat = 126
    static let dateBaseline: CGFloat = 138 // in the ticket's upper portion: the lower part tucks behind Home's sheet
    static let emptyDateSize: CGFloat = 70
    static let dateSize: CGFloat = 52
    static let dateTracking: CGFloat = -1.5
    static let captionBaseline: CGFloat = 142
    static let captionSize: CGFloat = 12
    static let emptyCounterY: CGFloat = 160
    static let counterY: CGFloat = 168
    static let counterRadius: CGFloat = 5.8
    static let counterStroke: CGFloat = 1
    static let counterMaxSpacing: CGFloat = 19
    static let counterSpan: CGFloat = 150
    static let finePrintBaseline: CGFloat = 194
    static let finePrintSize: CGFloat = 5.6
    static let finePrintTracking: CGFloat = 1.2
    static let inkColumnWidth: CGFloat = 220
    static let stripGap: CGFloat = 2

    static let paper = color(0xF6F2E8)
    static let paperInk = color(0x8C8676)
    static let goldInk = color(0x3A2F63)
    static let relief = color(0xFFF6D8)
    static let goldColors = [0xF0E1F9, 0xD4B7F1, 0xBDB2E9, 0xA698E7, 0x9082DF, 0x7E6FD0].map(color) // holographic lavender, sampled from reference art
    static let goldLocations: [CGFloat] = [0, 0.22, 0.42, 0.62, 0.82, 1]
    static let gold = LinearGradient(
        stops: zip(goldColors, goldLocations).map { .init(color: $0, location: $1) },
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let goldStain = color(0x7A6FB0)
    /** Gems take the ticket's colour: white gold on the paper, then the foil's own lavender once the day is done */
    static let paperGems = [0xE6D09C, 0xD9BF84, 0xEBDBB3, 0xDEC690].map(color)
    static let goldGems = [0x9C8CE3, 0xB7A0EE, 0x8676D6, 0xAB9BE8].map(color)

    /** The Gem in socket `index`, `golden` of the way from paper (0) to foil (1). */
    static func gem(at index: Int, golden: Double) -> Color {
        let i = index % paperGems.count
        return paperGems[i].mix(with: goldGems[i], by: golden)
    }
    static let paperStain = color(0x807561)

    static let contactShadow = color(0x4A3210).opacity(0.30)
    static let goldShadow = color(0x6E639E).opacity(0.32)
    static let paperShadow = color(0x4B3F7A).opacity(0.22)
    static let contactBlur: CGFloat = 1.4
    static let contactY: CGFloat = 2
    static let ambientBlur: CGFloat = 12
    static let ambientY: CGFloat = 16
    static let compactShadowScale: CGFloat = 0.63

    static let glow = color(0xE9E2FF).opacity(0.8)
    static let glowSize = CGSize(width: 460, height: 600)
    static let underglow = color(0xE3B8F2).opacity(0.55)
    static let underglowSize = CGSize(width: 340, height: 52)
    static let underglowBlur: CGFloat = 14
    static let underglowOffset: CGFloat = 21
    static let sky = [0xA99BE3, 0xC3B5F0, 0xE2CDF0, 0xF5DDE8].map(color)
    static let demoInk = color(0x32284D)

    static let maximumTilt = 8.0
    static let glowPeriod = 4.0
    static let edgeElevation = Float(32 * Double.pi / 180)

    static func color(_ hex: Int) -> Color {
        Color(.sRGB, red: Double((hex >> 16) & 255) / 255, green: Double((hex >> 8) & 255) / 255,
              blue: Double(hex & 255) / 255)
    }
}
