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
                poster
            } else {
                ZStack {
                    Color.black.ignoresSafeArea()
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
                        invitation
                    }
                }
                .overlay(alignment: .topTrailing) {
                    Button(action: finish) {
                        Text("skip")
                            .font(.subheadline.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 17)
                            .frame(minHeight: 44)
                            .background(.black.opacity(0.62), in: Capsule())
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

    private var invitation: some View {
        Text("do you remember?")
            .font(.title2.bold())
            .tracking(-0.7)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .bottom) {
                VStack(spacing: 15) {
                    Label("flashing images and sound", systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(.white.opacity(0.7))
                    Button(action: play) {
                        Text("tap to continue")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 28)
                            .frame(minHeight: 56)
                            .background(.white.opacity(0.16), in: Capsule())
                            .contentShape(Capsule())
                    }
                }
                .padding(.bottom, 30)
            }
    }

    private var poster: some View {
        VStack(spacing: 16) {
            WelcomeHeadline(animated: !bypassFilm)
                .padding(.top, 12)
            Text("a voice journal by gush")
                .font(.headline)
                .foregroundStyle(.black)
            Button { showingPrivacy = true } label: {
                Text("let's begin")
                    .font(.headline)
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(.white, in: Capsule())
            }
            .padding(.bottom, 12)
        }
        .frame(maxWidth: 560)
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 1, green: 0.482, blue: 0.776).ignoresSafeArea())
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

private struct WelcomeHeadline: View {
    let animated: Bool
    @State private var visibleRows = 1
    private let rows = ["FOR THE", "DAYS", "YOU’LL WANT", "BACK."]

    var body: some View {
        Canvas { context, size in
            let rowHeight = size.height / CGFloat(rows.count)
            let font = StickerFonts.font(.block, size: 100)
            context.withCGContext { cg in
                for (index, text) in rows.prefix(animated ? visibleRows : rows.count).enumerated() {
                    let line = CTLineCreateWithAttributedString(NSAttributedString(
                        string: text, attributes: [.font: font, .foregroundColor: UIColor.black]
                    ))
                    // Stretch each row by its ink bounds so every word meets the same margins.
                    let bounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
                    cg.saveGState()
                    cg.translateBy(x: 0, y: rowHeight * CGFloat(index + 1) - 6)
                    cg.scaleBy(x: size.width / bounds.width, y: -max(1, rowHeight - 6) / bounds.height)
                    cg.textPosition = CGPoint(x: -bounds.minX, y: -bounds.minY)
                    CTLineDraw(line, cg)
                    cg.restoreGState()
                }
            }
        }
        .accessibilityElement()
        .accessibilityLabel("for the days you'll want back.")
        .task {
            guard animated else { return }
            for count in 2...rows.count {
                do { try await Task.sleep(for: .milliseconds(250)) } catch { return }
                visibleRows = count
            }
        }
    }
}
