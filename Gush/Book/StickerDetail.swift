import SwiftUI

/**
 * One sticker, big: tip it with your finger and the light moves across it. What it is and when,
 * your words on a cream note, and the recording to hear again (a pretend player: the bars dance
 * while it "plays"). Share it, or swipe down to go back.
 */
struct StickerDetail: View {
    let sticker: BookSticker
    @Environment(\.dismiss) private var dismiss
    @State private var tip: CGSize = .zero
    @State private var playing = false
    @State private var played = 0.0

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                CloseButton { dismiss() }
                Spacer()
                ShareLink(item: "\(StickerName.words(sticker.kind)), said out loud on gush") {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 17, weight: .bold))
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
                .accessibilityLabel("Share this sticker")
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)

            Spacer(minLength: 0)
            StickerView(kind: sticker.kind, width: 320, tilt: SIMD2(Float(tip.width / 90), Float(tip.height / 90)))
                .rotation3DEffect(.degrees(Double(tip.width) / 7), axis: (x: 0, y: 1, z: 0))
                .rotation3DEffect(.degrees(Double(-tip.height) / 7), axis: (x: 1, y: 0, z: 0))
                .gesture(
                    DragGesture()
                        .onChanged { tip = CGSize(width: max(-110, min(110, $0.translation.width)), height: max(-110, min(110, $0.translation.height))) }
                        .onEnded { _ in withAnimation(.spring(duration: 0.6, bounce: 0.5)) { tip = .zero } }
                )
                .frame(height: 260)
            Text(StickerName.words(sticker.kind))
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .padding(.top, 12)
            Text("\(StickerName.of(sticker.kind)) · \(sticker.time)")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
                .padding(.top, 2)
            Note(text: sticker.said)
                .padding(.horizontal, 28)
                .padding(.top, 22)
            Spacer(minLength: 0)
            player
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
        }
    }

    /** The recording: a play button and the voice's bars, filling as it plays. */
    private var player: some View {
        HStack(spacing: 14) {
            Button {
                playing.toggle()
                Sound.tick.play(volume: 0.4)
            } label: {
                Image(systemName: playing ? "pause.fill" : "play.fill")
                    .font(.system(size: 20, weight: .bold))
                    .frame(width: 34, height: 34)
            }
            .buttonStyle(.glassProminent)
            .buttonBorderShape(.circle)
            .tint(Gush.orange)
            .accessibilityLabel(playing ? "Pause" : "Play what you said")

            TimelineView(.animation(paused: !playing)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                HStack(alignment: .center, spacing: 3) {
                    ForEach(0..<34, id: \.self) { i in
                        let base = 0.25 + 0.75 * abs(sin(Double(i) * 1.7) * cos(Double(i) * 0.6))
                        let live = playing ? 0.75 + 0.25 * sin(t * 8 + Double(i)) : 1
                        Capsule()
                            .fill(Double(i) / 34 < played ? Gush.orange : Color.white.opacity(0.35))
                            .frame(width: 3, height: 34 * base * live)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: 40)
                .onChange(of: timeline.date) {
                    guard playing else { return }
                    played += 1 / (60 * 8)
                    if played >= 1 { played = 0; playing = false }
                }
            }
            Text("0:08")
                .font(.footnote.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .background(Gush.card, in: .capsule)
    }
}
