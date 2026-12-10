import SwiftUI

/**
 * The look: native iOS on one of three themes the person picks (White, Dark or Sky). Every screen,
 * from the welcome to profile, follows it. SF Rounded for headlines, the system font for everything
 * else, Liquid Glass for controls, the date's blue for the one thing to press. The shiny Metal stickers
 * bring the colour. Colours here flip with the theme's light or dark appearance.
 */
enum Gush {
    /** a flat page colour, for lab screens */
    static let page = Color(light: .white, dark: .black)
    /** a card on the page */
    static let card = Color(light: .white.opacity(0.42), dark: .white.opacity(0.10))
    /** a raised surface on the page: rows, sheets, selected options */
    static let raised = Color(light: .white, dark: Color(white: 0.12))
    /** words on screens with their own palette (Talk, Reveal) */
    static let text = Color(light: Color(red: 0x04 / 255, green: 0x1A / 255, blue: 0x2E / 255), dark: Color(white: 0.96))
    static let yellow = Color(red: 1, green: 0.949, blue: 0)
    /** the accent: the date's blue, for the one thing to press, toggles and links */
    static let accent = Color(red: 0x14 / 255, green: 0x86 / 255, blue: 0xC8 / 255)
    /** words and ink: near-black on light themes, near-white on dark */
    static let ink = Color(light: Color(red: 0.078, green: 0.078, blue: 0.078), dark: Color(white: 0.96))
    /** what sits on an ink fill: the page turned over */
    static let onInk = Color(light: .white, dark: .black)
}

extension Color {
    /** One colour for light appearance and another for dark, resolved by the theme in effect. */
    init(light: Color, dark: Color) {
        self.init(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }
}

/** Applies the person's chosen theme (White, Dark or Sky) to a screen and everything it presents. */
private struct GushThemeModifier: ViewModifier {
    @AppStorage(HomeSurface.storageKey) private var surface: HomeSurface = .white

    func body(content: Content) -> some View {
        content.preferredColorScheme(surface.colorScheme)
    }
}

extension View {
    /** Follow the chosen theme's light or dark appearance. */
    func gushTheme() -> some View { modifier(GushThemeModifier()) }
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
