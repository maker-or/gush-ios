import AVFoundation
import SwiftUI

/**
 * The look: native iOS on a dark page. SF Rounded for headlines, the system font for everything
 * else, Liquid Glass for controls, orange for the one thing to press. The shiny Metal stickers
 * bring all the colour.
 */
enum Gush {
    static let page = Color(white: 0.085)
    static let card = Color(white: 0.13)
    static let yellow = Color(red: 1, green: 0.949, blue: 0)
    static let orange = Color(red: 1, green: 0.416, blue: 0.141)
    static let ink = Color(red: 0.078, green: 0.078, blue: 0.078)
}


/**
 * The little sounds: a pop when a sticker is stuck down, a tick for small steps, a chime when a
 * sticker opens, a soft thump when one is sealed. They follow the silent switch.
 */
enum Sound: String {
    case pop, tick, chime, seal

    private static var players: [Sound: AVAudioPlayer] = [:]
    private static var ready = false

    func play(volume: Float = 0.7) {
        load()
        guard let player = Self.players[self] else { return }
        player.volume = volume
        player.currentTime = 0
        player.play()
    }

    /**
     * Load these ahead of time. The first play of each sound otherwise sets up audio and reads its
     * file right then, which stalls drawing for a moment: call this before an animation that plays them.
     */
    static func prepare(_ sounds: [Sound]) {
        sounds.forEach { $0.load() }
    }

    static func restoreAmbientSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setActive(false, options: .notifyOthersOnDeactivation)
        try? session.setCategory(.ambient, options: .mixWithOthers)
    }

    private func load() {
        if !Self.ready {
            try? AVAudioSession.sharedInstance().setCategory(.ambient, options: .mixWithOthers)
            Self.ready = true
        }
        if Self.players[self] == nil, let url = Bundle.main.url(forResource: rawValue, withExtension: "wav") {
            Self.players[self] = try? AVAudioPlayer(contentsOf: url)
            Self.players[self]?.prepareToPlay()
        }
    }
}


/** A screen's headline: SF Rounded, bold, white. */
struct Headline: View {
    let text: String
    var size: CGFloat = 34

    var body: some View {
        Text(text)
            .font(.system(size: size, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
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
            Sound.tick.play(volume: 0.4)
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
            .foregroundStyle(.white.opacity(0.85))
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
