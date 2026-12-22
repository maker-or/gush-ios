import AVFoundation
import SwiftUI

struct WelcomeFilm: View {
    let showPoster: Bool
    let onContinue: () -> Void

    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityDimFlashingLights) private var dimFlashes
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver

    @State private var player: AVPlayer?
    @State private var finished = false
    @State private var showingPrivacy = false
    @State private var acceptedPrivacy = false

    private var bypassFilm: Bool { showPoster || reduceMotion || dimFlashes || voiceOver }

    var body: some View {
        Group {
            if finished || bypassFilm {
                welcomePage(isPoster: true)
            } else {
                ZStack {
                    Color.white.ignoresSafeArea()
                    if let player {
                        MovieSurface(player: player)
                            .ignoresSafeArea()
                            .accessibilityHidden(true)
                            .onReceive(NotificationCenter.default.publisher(
                                for: AVPlayerItem.didPlayToEndTimeNotification, object: player.currentItem
                            )) { _ in finish() }
                            .onReceive(NotificationCenter.default.publisher(
                                for: AVPlayerItem.failedToPlayToEndTimeNotification, object: player.currentItem
                            )) { _ in finish() }
                    } else {
                        welcomePage(isPoster: false)
                    }
                }
                .overlay(alignment: .topTrailing) {
                    Button(action: finish) {
                        Text("skip")
                            .font(.subheadline.bold())
                            .foregroundStyle(player == nil ? Color.black : .white)
                            .padding(.horizontal, 17)
                            .frame(minHeight: 44)
                            .background(.black.opacity(player == nil ? 0.05 : 0.62), in: Capsule())
                            .contentShape(Capsule())
                    }
                    .padding(.trailing, 14)
                    .padding(.top, 4)
                }
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { player?.play() } else { player?.pause() }
        }
        .onChange(of: bypassFilm) { _, bypass in
            if bypass { finish() }
        }
        .onDisappear { player?.pause() }
        .sheet(isPresented: $showingPrivacy, onDismiss: {
            if acceptedPrivacy { onContinue() }
        }) {
            PrivacySheet {
                acceptedPrivacy = true
                showingPrivacy = false
            }
            .presentationDetents([.height(375), .large])
            .presentationDragIndicator(.visible)
        }
    }

    private func welcomePage(isPoster: Bool) -> some View {
        VStack(spacing: 18) {
            StickerFan(isPoster: isPoster, animated: !bypassFilm)
                .padding(.top, isPoster ? 0 : 48)
            VStack(spacing: -4) {
                Text(isPoster ? "for the days" : "do you")
                Text(isPoster ? "you’ll want back." : "remember?")
                    .foregroundStyle(Color(red: 0.96, green: 0.32, blue: 0.03))
            }
            .font(.system(size: 46, weight: .black, design: .rounded))
            .lineLimit(1)
            .minimumScaleFactor(0.55)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)

            Spacer(minLength: 0)
            if isPoster {
                Text("gush · a sticker journal you talk to")
                    .font(.system(.headline, design: .rounded))
                    .multilineTextAlignment(.center)
            } else {
                Label("quick cuts and sound", systemImage: "speaker.wave.2.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            Button {
                if isPoster { showingPrivacy = true } else { play() }
            } label: {
                Text(isPoster ? "let's begin" : "tap to continue")
                    .font(.system(.title3, design: .rounded, weight: .bold))
                    .frame(maxWidth: .infinity, minHeight: 62)
                    .background {
                        Capsule()
                            .fill(Color(red: 0.77, green: 1, blue: 0.81)
                                .shadow(.inner(color: .green.opacity(0.55), radius: 6, y: -3)))
                    }
                    .contentShape(Capsule())
            }
            .padding(.bottom, 12)
        }
        .foregroundStyle(Gush.ink)
        .frame(maxWidth: 480)
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white.ignoresSafeArea())
    }

    private func play() {
        guard let url = Bundle.main.url(forResource: "Welcome", withExtension: "mp4") else {
            finish()
            return
        }
        let movie = AVPlayer(url: url)
        player = movie
        movie.play()
    }

    private func finish() {
        player?.pause()
        player = nil
        finished = true
    }
}

private struct MovieSurface: UIViewRepresentable {
    final class Surface: UIView {
        override class var layerClass: AnyClass { AVPlayerLayer.self }
        var movieLayer: AVPlayerLayer { layer as! AVPlayerLayer }

        override func layoutSubviews() {
            super.layoutSubviews()
            // Fill phone screens without cropping type. Keep the original framing on wide displays.
            movieLayer.videoGravity = bounds.width < bounds.height * 0.6 ? .resize : .resizeAspect
        }
    }

    let player: AVPlayer

    func makeUIView(context: Context) -> Surface { Surface() }

    func updateUIView(_ view: Surface, context: Context) {
        view.movieLayer.player = player
    }
}

/// Sample artwork uses the same materials as a saved moment.
private struct StickerFan: View {
    let isPoster: Bool
    let animated: Bool
    @State private var placed = 0

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let side = min(size.width, size.height)
            ZStack {
                sticker(.knit("warm|hugs"), side * 0.42, -12, index: 0)
                    .position(x: size.width / 2 - side * 0.23, y: size.height / 2 - side * 0.09)
                sticker(.pastel("best day|ever"), side * 0.54, 13, index: 1)
                    .position(x: size.width / 2 + side * 0.19, y: size.height / 2 - side * 0.16)
                sticker(isPoster ? .crayon("ice|cream") : .crayon("sun's|out"),
                        side * 0.56, -18, index: 2)
                    .position(x: size.width / 2 + side * 0.05, y: size.height / 2 + side * 0.17)
            }
        }
        .accessibilityHidden(true)
        .task {
            guard animated else { return }
            for index in 1...3 {
                do { try await Task.sleep(for: .milliseconds(125)) } catch { return }
                withAnimation(.spring(duration: 0.38, bounce: 0.35)) { placed = index }
            }
        }
    }

    private func sticker(_ kind: StickerKind, _ width: CGFloat, _ angle: Double, index: Int) -> some View {
        let visible = !animated || placed > index
        return StickerThumbnail(kind: kind, width: max(1, width), fitSquare: true)
            .rotationEffect(.degrees(visible ? angle : angle - 20))
            .scaleEffect(visible ? 1 : 0.4)
            .opacity(visible ? 1 : 0)
    }
}
