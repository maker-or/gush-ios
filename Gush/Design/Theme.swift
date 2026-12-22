import SwiftUI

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
    static let yellow = Color(red: 1, green: 0.949, blue: 0)
    /** the accent: the date's blue, for the one thing to press, toggles and links */
    static let accent = Color(red: 0x14 / 255, green: 0x86 / 255, blue: 0xC8 / 255)
    /** words and ink: near-black */
    static let ink = Color(red: 0.078, green: 0.078, blue: 0.078)
    /** what sits on an ink fill: the page turned over */
    static let onInk = Color.white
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
