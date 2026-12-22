import SwiftUI

extension View {
    func recordingPlaybackAlert(_ player: RecordingPlayer) -> some View {
        alert("Playback unavailable", isPresented: Binding(get: { player.error != nil }, set: { if !$0 { player.error = nil } })) {
            Button("OK", role: .cancel) { player.error = nil }
        } message: {
            Text(player.error ?? "")
        }
    }
}
