import SwiftUI

/**
 * Gush's one violet, lightest to deepest: the ticket's holographic foil. Every violet in the app is
 * one of these, so the ticket, the buttons and the pills read as the same colour.
 */
nonisolated enum Violet {
    static let ramp = [0xF0E1F9, 0xD4B7F1, 0xBDB2E9, 0xA698E7, 0x9082DF, 0x7E6FD0].map(hex)
    static let lightest = ramp[0]
    static let light = ramp[1]
    static let mid = ramp[3]
    static let deep = ramp[5]
    /** words and outlines on violet */
    static let ink = hex(0x3A2F63)

    static func hex(_ value: Int) -> Color {
        Color(.sRGB, red: Double((value >> 16) & 255) / 255, green: Double((value >> 8) & 255) / 255,
              blue: Double(value & 255) / 255)
    }
}

/**
 * The look: native iOS, always light (Info.plist's UIUserInterfaceStyle keeps it so). SF Rounded for headlines, the system font for everything
 * else, Liquid Glass for controls, the date's blue for the one thing to press. The shiny Metal stickers
 * bring the colour.
 */
enum Gush {
    /** a flat page colour, for lab screens */
    static let page = Color.white
    /** a card on the page */
    static let card = Color.white.opacity(0.42)
    /** a raised surface on the page: rows, sheets, selected options */
    static let raised = Color.white
    /** words on screens with their own palette (Talk, Reveal) */
    static let text = Color(red: 0x04 / 255, green: 0x1A / 255, blue: 0x2E / 255)
    static let glassViolet = Violet.deep
    static let peelInk = Violet.ink
    static let yellow = Color(red: 1, green: 0.949, blue: 0)
    /** the accent: the date's blue, for the one thing to press, toggles and links */
    static let accent = Color(red: 0x14 / 255, green: 0x86 / 255, blue: 0xC8 / 255)
    /** words and ink: near-black */
    static let ink = Color(red: 0.078, green: 0.078, blue: 0.078)
    /** what sits on an ink fill: the page turned over */
    static let onInk = Color.white
}

/** A screen's headline: SF Rounded, bold, navy. */
struct Headline: View {
    let text: String
    var size: CGFloat = 34

    var body: some View {
        Text(text)
            .font(.system(size: size, weight: .bold, design: .rounded))
            .foregroundStyle(Gush.text)
            .multilineTextAlignment(.center)
            .accessibilityAddTraits(.isHeader)
    }
}

/** The one thing to press on a screen: an accent-blue Liquid Glass capsule. */
struct PrimaryButton: View {
    let title: String
    var systemImage: String?
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            Group {
                if let systemImage {
                    Label(title, systemImage: systemImage)
                } else {
                    Text(title)
                }
            }
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
        .buttonStyle(.glassProminent)
        .tint(Gush.accent)
        .controlSize(.large)
        .sensoryFeedback(.impact(weight: .light), trigger: title)
    }
}

/** A quieter second choice under the primary one ("I already have an account", "not now"). */
struct QuietButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(title, action: action)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Gush.text.opacity(0.75))
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
    }
}

/** The ✕ in a corner: always a way back. */
struct CloseButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 17, weight: .bold))
                .frame(width: 30, height: 30)
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .accessibilityLabel("Close")
    }
}
