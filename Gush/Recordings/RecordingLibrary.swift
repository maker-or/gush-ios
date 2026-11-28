import AVFoundation
import Observation

struct VoiceRecording: Codable, Identifiable {
    let id: UUID
    let recordedAt: Date
    let duration: TimeInterval

    var filename: String { "\(id.uuidString).m4a" }

    static func clock(_ duration: TimeInterval) -> String {
        let seconds = Int(max(0, duration))
        return "\(seconds / 60):\(String(format: "%02d", seconds % 60))"
    }
}

struct RecordingDraft {
    let recording: VoiceRecording
    let url: URL
}

@Observable
final class RecordingLibrary {
    private(set) var recordings: [VoiceRecording] = []
    private(set) var loadError: String?

    private let directory = URL.applicationSupportDirectory.appending(path: "VoiceRecordings", directoryHint: .isDirectory)
    private var index: URL { directory.appending(path: "index.json") }

    init() {
        do {
            let data = try Data(contentsOf: index)
            recordings = try JSONDecoder().decode([VoiceRecording].self, from: data).sorted { $0.recordedAt > $1.recordedAt }
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
            // A fresh library has no index yet.
        } catch {
            loadError = "Your recordings couldn’t be loaded."
        }
    }

    func audioURL(for recording: VoiceRecording) -> URL { directory.appending(path: recording.filename) }

    func keep(_ draft: RecordingDraft) throws {
        guard loadError == nil else { throw VoiceAudioError.libraryUnavailable }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let recording = draft.recording
        let destination = audioURL(for: recording)
        let updated = ([recording] + recordings).sorted { $0.recordedAt > $1.recordedAt }
        let indexData = try JSONEncoder().encode(updated)
        try FileManager.default.copyItem(at: draft.url, to: destination)
        do {
            try indexData.write(to: index, options: .atomic)
        } catch {
            try? FileManager.default.removeItem(at: destination)
            throw error
        }
        try? FileManager.default.removeItem(at: draft.url)
        recordings = updated
    }

    func anniversaries(on date: Date, calendar: Calendar) -> [VoiceRecording] {
        let today = calendar.dateComponents([.year, .month, .day], from: date)
        return recordings.filter { recording in
            let then = calendar.dateComponents([.year, .month, .day], from: recording.recordedAt)
            return then.month == today.month && then.day == today.day && (then.year ?? 0) < (today.year ?? 0)
        }
    }
}

enum VoiceAudioError: LocalizedError {
    case capture, playback, libraryUnavailable

    var errorDescription: String? {
        switch self {
        case .capture: "Gush couldn’t capture that recording."
        case .playback: "This recording couldn’t be played."
        case .libraryUnavailable: "Gush couldn’t save to your recording library."
        }
    }
}

@Observable
final class RecordingCapture {
    private var recorder: AVAudioRecorder?
    private var id: UUID?
    private(set) var startedAt: Date?

    func start() throws {
        let id = UUID()
        let url = FileManager.default.temporaryDirectory.appending(path: "\(id.uuidString).m4a")
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .default, options: .defaultToSpeaker)
            try session.setActive(true)
            let recorder = try AVAudioRecorder(url: url, settings: [
                AVFormatIDKey: kAudioFormatMPEG4AAC,
                AVSampleRateKey: 44_100,
                AVNumberOfChannelsKey: 1,
                AVEncoderBitRateKey: 64_000,
            ])
            recorder.isMeteringEnabled = true
            guard recorder.record() else { throw VoiceAudioError.capture }
            self.recorder = recorder
            self.id = id
            startedAt = .now
        } catch {
            try? FileManager.default.removeItem(at: url)
            Sound.restoreAmbientSession()
            throw error
        }
    }

    func level() -> Double {
        guard let recorder, recorder.isRecording else { return 0 }
        recorder.updateMeters()
        return min(1, max(0, (Double(recorder.averagePower(forChannel: 0)) + 55) / 55))
    }

    func finish() throws -> RecordingDraft {
        guard let recorder, let id, let startedAt else { throw VoiceAudioError.capture }
        recorder.stop()
        self.recorder = nil
        self.id = nil
        self.startedAt = nil
        Sound.restoreAmbientSession()
        do {
            let duration = try AVAudioPlayer(contentsOf: recorder.url).duration
            guard duration.isFinite && duration > 0 else { throw VoiceAudioError.capture }
            return RecordingDraft(recording: VoiceRecording(id: id, recordedAt: startedAt, duration: duration), url: recorder.url)
        } catch {
            try? FileManager.default.removeItem(at: recorder.url)
            throw error
        }
    }

    func discard() {
        guard let recorder else { return }
        recorder.stop()
        try? FileManager.default.removeItem(at: recorder.url)
        self.recorder = nil
        id = nil
        startedAt = nil
        Sound.restoreAmbientSession()
    }
}

@Observable
final class RecordingPlayer {
    private var audio: AVAudioPlayer?
    private(set) var activeID: UUID?
    private(set) var isPlaying = false
    private(set) var elapsed: TimeInterval = 0
    var error: String?

    func toggle(_ recording: VoiceRecording, url: URL) {
        if activeID == recording.id && isPlaying {
            pause()
            return
        }

        do {
            if activeID != recording.id {
                stop()
                audio = try AVAudioPlayer(contentsOf: url)
                activeID = recording.id
            }
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio)
            try session.setActive(true)
            guard audio?.play() == true else { throw VoiceAudioError.playback }
            isPlaying = true
        } catch {
            stop()
            self.error = VoiceAudioError.playback.localizedDescription
        }
    }

    func pause() {
        guard let audio, isPlaying else { return }
        audio.pause()
        elapsed = audio.currentTime
        isPlaying = false
        Sound.restoreAmbientSession()
    }

    func seek(to seconds: TimeInterval) {
        guard let audio else { return }
        audio.currentTime = min(seconds, max(0, audio.duration - 0.01))
        elapsed = audio.currentTime
    }

    func stop() {
        if let audio {
            audio.stop()
            Sound.restoreAmbientSession()
        }
        audio = nil
        activeID = nil
        isPlaying = false
        elapsed = 0
    }

    func trackProgress() async {
        while isPlaying && !Task.isCancelled {
            guard let audio, audio.isPlaying else {
                stop()
                return
            }
            elapsed = audio.currentTime
            do { try await Task.sleep(for: .milliseconds(150)) } catch { return }
        }
    }
}
