import SwiftUI

/**
 * The look: native iOS, always light, on one dusk-blue gradient (GushBackground) everywhere. SF
 * Rounded for headlines, the system font for everything else, Liquid Glass for controls, orange
 * for the one thing to press, deep night navy for words. The shiny Metal stickers bring the colour.
 */
enum Gush {
    /** the gradient's middle, for anywhere that needs one flat colour */
    static let page = Color(red: 155 / 255, green: 181 / 255, blue: 206 / 255)
    /** a card on the gradient: frosted white */
    static let card = Color.white.opacity(0.42)
    /** words: deep night navy */
    static let text = Color(red: 0x04 / 255, green: 0x1A / 255, blue: 0x2E / 255)
    /** the gradient's stops, top to bottom */
    static let skyTop = Color(red: 93 / 255, green: 131 / 255, blue: 164 / 255)
    static let skyMiddle = Color(red: 155 / 255, green: 181 / 255, blue: 206 / 255)
    static let skyBottom = Color(red: 217 / 255, green: 233 / 255, blue: 243 / 255)
    static let yellow = Color(red: 1, green: 0.949, blue: 0)
    static let orange = Color(red: 1, green: 0.416, blue: 0.141)
    static let ink = Color(red: 0.078, green: 0.078, blue: 0.078)
}

/** The one background: dusk blue at the top falling to nearly white at the bottom, edge to edge. */
struct GushBackground: View {
    var body: some View {
        LinearGradient(
            stops: [
                .init(color: Gush.skyTop, location: 0),
                .init(color: Gush.skyMiddle, location: 0.5),
                .init(color: Gush.skyBottom, location: 1),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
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

/** The one thing to press on a screen: an orange Liquid Glass capsule. */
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
        .tint(Gush.orange)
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
