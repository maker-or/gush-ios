import SwiftUI

struct RecordingPlaybackRow: View {
    let recording: VoiceRecording
    let url: URL
    let player: RecordingPlayer
    let title: String

    private var active: Bool { player.activeID == recording.id }
    private var playing: Bool { active && player.isPlaying }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 12) {
                Button { player.toggle(recording, url: url) } label: {
                    Image(systemName: playing ? "pause.fill" : "play.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .frame(width: 44, height: 44)
                        .foregroundStyle(Gush.ink)
                        .background(Gush.accent, in: .circle)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(playing ? "Pause \(title)" : "Play \(title)")
                .accessibilityIdentifier("RecordingPlayback")
                Text(title)
                    .font(.headline)
                Spacer(minLength: 8)
                Text(VoiceRecording.clock(recording.duration))
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            if active {
                Slider(value: Binding(get: { player.elapsed }, set: { player.seek(to: $0) }), in: 0...max(recording.duration, 0.01))
                    .accessibilityLabel("Playback position")
            }
        }
        .padding(.vertical, 8)
    }
}

extension View {
    func recordingPlaybackAlert(_ player: RecordingPlayer) -> some View {
        alert("Playback unavailable", isPresented: Binding(get: { player.error != nil }, set: { if !$0 { player.error = nil } })) {
            Button("OK", role: .cancel) { player.error = nil }
        } message: {
            Text(player.error ?? "")
        }
    }
}
