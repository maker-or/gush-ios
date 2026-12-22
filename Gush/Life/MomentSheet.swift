import SwiftUI
import UniformTypeIdentifiers

/// Share only the artwork. The share sheet never receives a LifeMoment or a recording URL.
nonisolated private struct SharedSticker: Transferable {
    let kind: StickerKind

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { sticker in
            guard let png = await MessagesStickerPublisher.render(sticker.kind) else {
                throw CocoaError(.fileWriteUnknown)
            }
            return png
        }
        .suggestedFileName("Gush.png")
    }
}

/// Keep one player alive through a pose change. A larger window gives the artwork and
/// transcript a page each, while a phone-sized sheet still lifts the sticker onto its edge.
struct MomentPresentation: View {
    let moment: LifeMoment
    let id: Int
    let lift: Namespace.ID
    var allowsPlayback = true
    let onClose: () -> Void
    @Environment(\.horizontalSizeClass) private var widthClass
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geo in
            let bounds = CGRect(origin: .zero, size: geo.size)
            // Below the fold, the sheet needs room for a line of words and the play button.
            let panes = geo.journalPanes(widthClass).flatMap { $0.axis == .vertical && $0.second.height < 240 ? nil : $0 }
            let artwork = panes?.first ?? bounds
            let top = bounds.height * 0.4
            let sheet = panes?.second.insetBy(dx: 12, dy: 12)
                ?? CGRect(x: 0, y: top, width: bounds.width, height: bounds.height - top)
            let aspect = StickerArt.shared.aspect(moment.kind)
            let width = min(panes == nil ? min(artwork.width * 0.56, 260) : min(artwork.width * 0.78, 360),
                            artwork.height * (panes == nil ? 0.44 : 0.74) * aspect)
            ZStack {
                Color.black.opacity(0.18)
                    .background {
                        // The lifted artwork gets a page of its own. Soften the sticker piles behind it.
                        if panes != nil { Rectangle().fill(.thinMaterial) }
                    }
                    .ignoresSafeArea()
                    .contentShape(.rect)
                    .onTapGesture(perform: onClose)
                    .accessibilityHidden(true)

                MomentSheet(moment: moment, stickerOverlap: panes == nil ? width / aspect / 2 : 0,
                            allowsPlayback: allowsPlayback, onClose: onClose)
                    .journalFrame(sheet)
                    .transition(reduceMotion ? .opacity : .move(edge: panes?.axis == .horizontal ? .trailing : .bottom))

                let sticker = StickerView(kind: moment.kind, width: width, shadowed: false)
                // With Reduce Motion the sticker fades in place instead of flying from its pile.
                Group {
                    if reduceMotion { sticker } else { sticker.matchedGeometryEffect(id: id, in: lift) }
                }
                .rotationEffect(.degrees(-3))
                .position(x: artwork.midX, y: panes == nil ? top : artwork.midY)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
        }
        .accessibilityAction(.escape, onClose)
    }
}

/**
 * One past moment, opened: a sheet rising from the bottom with the sticker stuck across its top
 * edge (the sticker itself is drawn by the day, so it can fly here from where it lay). Under it,
 * when it was, what was said, and a play button. While it plays, the words fill in as they're said.
 * Drag the sheet down or tap outside it to put the sticker back.
 *
 * Sample moments have no audio, so their preview only moves the words along.
 */
struct MomentSheet: View {
    let moment: LifeMoment
    /** how far the sticker hangs down into the sheet, so the words start below it */
    let stickerOverlap: CGFloat
    var allowsPlayback = true
    let onClose: () -> Void

    @Environment(RecordingLibrary.self) private var recordings
    @Environment(\.scenePhase) private var scenePhase
    @State private var recordingPlayer = RecordingPlayer()
    @State private var playing = false
    @State private var elapsed: TimeInterval = 0
    @State private var drag: CGFloat = 0

    private var playhead: TimeInterval { moment.recording == nil ? elapsed : recordingPlayer.elapsed }
    private var isPlaying: Bool { moment.recording == nil ? playing : recordingPlayer.isPlaying }
    private var progress: Double { min(1, playhead / moment.duration) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(moment.time.isEmpty ? "Voice note" : moment.time)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Gush.ink.opacity(0.55))
                .frame(maxWidth: .infinity, minHeight: stickerOverlap == 0 ? 44 : 18)
                .padding(.bottom, 14)

            ScrollView {
                let words = moment.said.split(separator: " ")
                if words.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("On your sticker")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                        Text(StickerName.words(moment.kind))
                            .font(.title2.weight(.semibold))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    let spoken = playhead == 0 && !isPlaying ? words.count : Int((progress * Double(words.count)).rounded(.up))
                    Text(transcript(words, spoken: spoken))
                        .font(.system(size: 26, weight: .medium))
                        .tracking(-0.6)
                        .lineSpacing(4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .animation(.easeOut(duration: 0.2), value: spoken)
                        .accessibilityLabel(moment.said)
                }
            }
            .scrollIndicators(.hidden)

            player
                .padding(.top, 16)
        }
        .padding(.top, stickerOverlap + 18)
        .padding(.horizontal, 24)
        .padding(.bottom, 28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background {
            let radius: CGFloat = stickerOverlap == 0 ? 34 : 0
            UnevenRoundedRectangle(topLeadingRadius: 34, bottomLeadingRadius: radius,
                                   bottomTrailingRadius: radius, topTrailingRadius: 34, style: .continuous)
                .fill(Gush.raised)
                .shadow(color: .black.opacity(0.08), radius: 20, y: -4)
                .ignoresSafeArea(edges: stickerOverlap == 0 ? [] : .bottom)
        }
        .overlay(alignment: .topTrailing) {
            CloseButton(action: onClose)
                .padding(16)
        }
        .overlay(alignment: .topLeading) {
            ShareLink(item: SharedSticker(kind: moment.kind), preview: SharePreview("Gush sticker")) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 17, weight: .bold))
                    .frame(width: 30, height: 30)
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
            .accessibilityLabel("Share sticker")
            .accessibilityHint("Shares only the image, without your recording or transcript.")
            .padding(16)
        }
        .offset(y: max(0, drag))
        .gesture(
            DragGesture(minimumDistance: 8)
                .onChanged { drag = $0.translation.height }
                .onEnded { value in
                    if value.translation.height > 90 || value.predictedEndTranslation.height > 220 {
                        playing = false
                        onClose()
                    } else {
                        withAnimation(.spring(duration: 0.3)) { drag = 0 }
                    }
                }
        )
        .task(id: playing) {
            guard playing else { return }
            if elapsed >= moment.duration { elapsed = 0 }
            while playing, !Task.isCancelled {
                do { try await Task.sleep(for: .milliseconds(100)) } catch { return }
                guard !Task.isCancelled else { return }
                elapsed += 0.1
                if elapsed >= moment.duration {
                    playing = false
                    elapsed = moment.duration
                }
            }
        }
        .task(id: recordingPlayer.isPlaying) { await recordingPlayer.trackProgress() }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { pausePlayback() }
        }
        .onChange(of: allowsPlayback) { _, allowed in
            if !allowed { pausePlayback() }
        }
        .onDisappear { recordingPlayer.stop() }
        .recordingPlaybackAlert(recordingPlayer)
        .sensoryFeedback(.selection, trigger: isPlaying)
    }

    private func pausePlayback() {
        recordingPlayer.pause()
        playing = false
    }

    // MARK: - what was said

    /// Two colour runs, even for a long recording. Never split the whole
    /// transcript again for each word on every playback tick.
    private func transcript(_ words: [Substring], spoken: Int) -> AttributedString {
        var said = AttributedString(words.prefix(spoken).joined(separator: " "))
        said.foregroundColor = Gush.ink
        if spoken < words.count {
            var remaining = AttributedString((spoken == 0 ? "" : " ") + words.dropFirst(spoken).joined(separator: " "))
            remaining.foregroundColor = Gush.ink.opacity(0.22)
            said += remaining
        }
        return said
    }

    // MARK: - play

    private var player: some View {
        HStack(spacing: 14) {
            Button {
                if let recording = moment.recording {
                    recordingPlayer.toggle(recording, url: recordings.audioURL(for: recording))
                } else {
                    playing.toggle()
                }
            } label: {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Gush.onInk)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 58, height: 58)
                    .background(Circle().fill(Gush.ink))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isPlaying ? "Pause" : "Play")
            .disabled(!allowsPlayback)

            VStack(spacing: 6) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Gush.ink.opacity(0.1))
                        Capsule().fill(Gush.ink)
                            .frame(width: max(6, geo.size.width * progress))
                    }
                    .contentShape(.rect)
                    .gesture(
                        DragGesture(minimumDistance: 0).onChanged { value in
                            guard geo.size.width > 0 else { return }
                            let fraction = min(max(0, value.location.x / geo.size.width), 1)
                            let seconds = Double(fraction) * moment.duration
                            if let recording = moment.recording {
                                recordingPlayer.seek(recording, to: seconds)
                            } else {
                                elapsed = seconds
                            }
                        }
                    )
                }
                .frame(height: 6)
                .accessibilityElement()
                .accessibilityLabel("Position")
                .accessibilityValue("\(VoiceRecording.clock(playhead)) of \(VoiceRecording.clock(moment.duration))")

                HStack {
                    Text(VoiceRecording.clock(playhead))
                    Spacer()
                    Text(VoiceRecording.clock(moment.duration))
                }
                .font(.system(size: 13, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(Gush.ink.opacity(0.45))
                .accessibilityHidden(true)
            }
        }
    }
}
