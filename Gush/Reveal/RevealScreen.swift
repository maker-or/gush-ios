import SwiftUI

/**
 * Opening a sticker: the peak of the day. Tapped on home once its two hours are up.
 *
 * The chrome cover sits in the middle for a beat, swells, and bursts in a flash: the real sticker
 * pops out with a wobble, confetti flies, a chime plays. "you got" over it, what it is and when
 * you said it under it, and your words in a card. Drag the sticker to tip it in
 * the light. One thing to do next: "keep it", which sticks it on your sheet.
 */
struct RevealScreen: View {
    let slot: DaySlot
    let onKeep: () -> Void

    @State private var opened = false
    @State private var burst = 0
    @State private var flash = 0.0
    @State private var swell = false
    @State private var tip: CGSize = .zero
    @State private var shown = false

    var body: some View {
        GeometryReader { geo in
            let width = min(geo.size.width * 0.8, 340)
            ZStack {
                Gush.page.ignoresSafeArea()

                // the flash: a soft burst of light behind the sticker
                Circle()
                    .fill(RadialGradient(colors: [.white.opacity(0.9), .white.opacity(0)], center: .center, startRadius: 0, endRadius: 260))
                    .frame(width: 520, height: 520)
                    .scaleEffect(0.5 + flash * 0.9)
                    .opacity(flash)
                    .position(x: geo.size.width / 2, y: geo.size.height * 0.42)
                    .allowsHitTesting(false)

                VStack(spacing: 0) {
                    Headline(text: "you got", size: 36)
                        .opacity(shown ? 1 : 0)
                        .offset(y: shown ? 0 : 14)
                        .padding(.top, 60)
                    Spacer(minLength: 0)
                    sticker(width: width)
                        .frame(height: geo.size.height * 0.36)
                    Text(StickerName.of(slot.kind))
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .opacity(shown ? 1 : 0)
                        .padding(.top, 18)
                    Text("from \(slot.moment)")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(.white.opacity(0.75))
                        .opacity(shown ? 1 : 0)
                        .padding(.top, 2)
                    if !slot.said.isEmpty {
                        Note(text: slot.said)
                            .padding(.horizontal, 32)
                            .padding(.top, 20)
                            .opacity(shown ? 1 : 0)
                            .offset(y: shown ? 0 : 20)
                    }
                    Spacer(minLength: 0)
                    PrimaryButton(title: "keep it", systemImage: "hand.thumbsup.fill") {
                        Sound.pop.play()
                        onKeep()
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 20)
                    .opacity(shown ? 1 : 0)
                }

                Confetti(trigger: burst, origin: UnitPoint(x: 0.5, y: 0.42))
            }
        }
        .task { await play() }
        .sensoryFeedback(.success, trigger: opened)
    }

    @ViewBuilder
    private func sticker(width: CGFloat) -> some View {
        let lean = SIMD2<Float>(Float(tip.width / 120), Float(tip.height / 120))
        Group {
            if opened {
                StickerView(kind: slot.kind, width: width, tilt: lean * 1.6)
                    .transition(.scale(scale: 0.3).combined(with: .opacity))
            } else {
                ComingSoonSticker(width: width * 0.84)
                    .scaleEffect(swell ? 1.12 : 1)
                    .transition(.scale(scale: 1.4).combined(with: .opacity))
            }
        }
        .rotation3DEffect(.degrees(Double(tip.width) / 8), axis: (x: 0, y: 1, z: 0))
        .rotation3DEffect(.degrees(Double(-tip.height) / 8), axis: (x: 1, y: 0, z: 0))
        .keyframeAnimator(initialValue: 0.0, trigger: opened) { content, angle in
            content.rotationEffect(.degrees(angle))
        } keyframes: { _ in
            KeyframeTrack {
                SpringKeyframe(-9, duration: 0.14)
                SpringKeyframe(7, duration: 0.16)
                SpringKeyframe(0, duration: 0.6, spring: .bouncy)
            }
        }
        .gesture(
            DragGesture()
                .onChanged { tip = CGSize(width: max(-120, min(120, $0.translation.width)), height: max(-120, min(120, $0.translation.height))) }
                .onEnded { _ in withAnimation(.spring(duration: 0.6, bounce: 0.5)) { tip = .zero } }
        )
        .accessibilityLabel(StickerName.of(slot.kind))
    }

    private func play() async {
        try? await Task.sleep(for: .seconds(0.45))
        withAnimation(.easeInOut(duration: 0.5)) { swell = true }
        try? await Task.sleep(for: .seconds(0.5))
        Sound.chime.play()
        withAnimation(.easeOut(duration: 0.15)) { flash = 1 }
        withAnimation(.spring(duration: 0.55, bounce: 0.5)) { opened = true }
        burst += 1
        withAnimation(.easeOut(duration: 0.9).delay(0.15)) { flash = 0 }
        try? await Task.sleep(for: .seconds(0.45))
        withAnimation(.smooth(duration: 0.5)) { shown = true }
    }
}

/** What you said, in a quiet card under the sticker. */
struct Note: View {
    let text: String

    var body: some View {
        Text("“\(text)”")
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(.white.opacity(0.9))
            .multilineTextAlignment(.leading)
            .lineSpacing(3)
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Gush.card, in: .rect(cornerRadius: 20))
    }
}

/** What a sticker is called, the way the app says it. */
enum StickerName {
    static func of(_ kind: StickerKind) -> String {
        switch kind {
        case let .candy(_, flavour): "\(flavour.spoken) candy"
        case .glass: "glass and chrome"
        case .vinyl: "puffy vinyl"
        case .chrome: "chrome foil"
        case .gummy: "sour gummy"
        }
    }

    /** The words on it. */
    static func words(_ kind: StickerKind) -> String {
        switch kind {
        case let .candy(w, _), let .glass(w), let .vinyl(w), let .gummy(w): w.lowercased()
        case let .chrome(block, script): "\(block) \(script)"
        }
    }
}

extension Flavour {
    var spoken: String { self == .blueRaspberry ? "blue raspberry" : rawValue }
}
