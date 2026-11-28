import SwiftUI

struct PreviouslyScreen: View {
    @Environment(RecordingLibrary.self) private var library
    @Environment(\.calendar) private var calendar
    @Environment(\.scenePhase) private var scenePhase
    @State private var player = RecordingPlayer()
    let onRecord: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                Text("Previously")
                    .font(.largeTitle.weight(.bold))
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("PreviouslyHeading")

                if let error = library.loadError {
                    ContentUnavailableView("Recordings unavailable", systemImage: "waveform.slash", description: Text(error))
                } else if library.recordings.isEmpty {
                    ContentUnavailableView {
                        Label("No recordings yet", systemImage: "waveform")
                    } description: {
                        Text("The recordings you keep will be here to listen to again.")
                    } actions: {
                        Button("Record a moment", action: onRecord)
                            .buttonStyle(.glassProminent)
                    }
                } else {
                    TimelineView(.periodic(from: .now, by: 60)) { timeline in
                        onThisDay(timeline.date)
                    }
                    archive
                }
            }
            .frame(maxWidth: 660)
            .padding(.horizontal, 22)
            .padding(.vertical, 20)
            .frame(maxWidth: .infinity)
        }
        .background(Gush.page.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task(id: player.isPlaying) { await player.trackProgress() }
        .onDisappear { player.stop() }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { player.pause() }
        }
        .recordingPlaybackAlert(player)
    }

    private func onThisDay(_ date: Date) -> some View {
        let memories = library.anniversaries(on: date, calendar: calendar)
        let year = calendar.component(.year, from: date)
        return VStack(alignment: .leading, spacing: 12) {
            Text("On this day")
                .font(.title2.weight(.bold))
                .accessibilityAddTraits(.isHeader)
            if memories.isEmpty {
                Text("No recordings from this date in past years yet.")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                ForEach(memories) { recording in
                    let yearsAgo = year - calendar.component(.year, from: recording.recordedAt)
                    RecordingPlaybackRow(recording: recording, url: library.audioURL(for: recording), player: player,
                                         title: yearsAgo == 1 ? "1 year ago" : "\(yearsAgo) years ago")
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Gush.card, in: .rect(cornerRadius: 24))
    }

    private var archive: some View {
        let groups = Dictionary(grouping: library.recordings) { calendar.startOfDay(for: $0.recordedAt) }
        return LazyVStack(alignment: .leading, spacing: 18) {
            Text("All recordings")
                .font(.title2.weight(.bold))
                .accessibilityAddTraits(.isHeader)
            ForEach(groups.keys.sorted(by: >), id: \.self) { date in
                VStack(alignment: .leading, spacing: 8) {
                    Text(date.formatted(.dateTime.month(.abbreviated).day().year()))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(groups[date, default: []]) { recording in
                        RecordingPlaybackRow(recording: recording, url: library.audioURL(for: recording), player: player,
                                             title: recording.recordedAt.formatted(date: .omitted, time: .shortened))
                    }
                }
            }
        }
    }
}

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
                        .background(Gush.orange, in: .circle)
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
