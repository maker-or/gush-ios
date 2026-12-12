import AVFoundation
import Observation
import OSLog

private let audioLog = Logger(subsystem: "dev.pipper.gush", category: "Recordings")

struct VoiceRecording: Codable, Identifiable, Equatable {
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

    static let defaultDirectory = URL.applicationSupportDirectory.appending(path: "VoiceRecordings", directoryHint: .isDirectory)
    private let directory: URL
    private var index: URL { directory.appending(path: "index.json") }

    init(directory: URL = RecordingLibrary.defaultDirectory) {
        self.directory = directory
        do {
            try Self.prepareLocalDirectory(directory)
            let data = try Data(contentsOf: index)
            recordings = try JSONDecoder().decode([VoiceRecording].self, from: data).sorted { $0.recordedAt > $1.recordedAt }
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
            // A fresh library has no index yet.
        } catch {
            audioLog.error("Recording index failed to load: \(error.localizedDescription, privacy: .public)")
            loadError = "Your recordings couldn’t be loaded."
        }
    }

    static func prepareLocalDirectory(_ directory: URL) throws {
        var url = directory
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        var flags = URLResourceValues()
        flags.isExcludedFromBackup = true
        try url.setResourceValues(flags)
    }

    func audioURL(for recording: VoiceRecording) -> URL { directory.appending(path: recording.filename) }

    func keep(_ draft: RecordingDraft, commitMoment: () throws -> Void) throws {
        guard loadError == nil else { throw VoiceAudioError.libraryUnavailable }
        try Self.prepareLocalDirectory(directory)
        let recording = draft.recording
        let destination = audioURL(for: recording)
        let updated = ([recording] + recordings).sorted { $0.recordedAt > $1.recordedAt }
        let previousIndex = try JSONEncoder().encode(recordings)
        let indexData = try JSONEncoder().encode(updated)
        try FileManager.default.copyItem(at: draft.url, to: destination)
        do {
            try indexData.write(to: index, options: .atomic)
        } catch {
            try? FileManager.default.removeItem(at: destination)
            throw error
        }
        do {
            try commitMoment()
        } catch let journalError {
            do {
                try previousIndex.write(to: index, options: .atomic)
            } catch {
                // The index may still point to the copied audio. Preserve it for recovery.
                recordings = updated
                let failure = VoiceAudioError.rollbackFailed
                loadError = failure.localizedDescription
                throw failure
            }
            try? FileManager.default.removeItem(at: destination)
            throw journalError
        }
        try? FileManager.default.removeItem(at: draft.url)
        recordings = updated
    }
}

/** Hand the audio back after recording or playback, so music or a podcast that was paused picks up again. */
enum AudioSession {
    static func restore() {
        let session = AVAudioSession.sharedInstance()
        do { try session.setActive(false, options: .notifyOthersOnDeactivation) }
        catch { audioLog.error("Audio session deactivate failed: \(error.localizedDescription, privacy: .public)") }
        do { try session.setCategory(.ambient, options: .mixWithOthers) }
        catch { audioLog.error("Audio session category restore failed: \(error.localizedDescription, privacy: .public)") }
    }
}

enum VoiceAudioError: LocalizedError {
    case capture(underlying: Error?), playback(underlying: Error?), libraryUnavailable, rollbackFailed

    /** the framework error behind capture/playback failures, for logs (never for user-facing text) */
    var underlyingError: Error? {
        switch self {
        case .capture(let underlying), .playback(let underlying): return underlying
        case .libraryUnavailable, .rollbackFailed: return nil
        }
    }

    var errorDescription: String? {
        switch self {
        // user-facing text stays clean; the underlying error is logged at the catch site
        case .capture: "Gush couldn’t capture that recording."
        case .playback: "This recording couldn’t be played."
        case .libraryUnavailable: "Gush couldn’t save to your recording library."
        case .rollbackFailed: "Gush kept your audio, but couldn’t finish saving the moment or restore the recording library. Please reopen Gush."
        }
    }
}

@Observable
final class RecordingCapture {
    private var recorder: AVAudioRecorder?
    private var id: UUID?
    private(set) var startedAt: Date?
    private(set) var isPaused = false
    private var accumulated: TimeInterval = 0
    private var resumedAt: Date?

    func elapsed(at date: Date = .now) -> TimeInterval {
        accumulated + (resumedAt.map { max(0, date.timeIntervalSince($0)) } ?? 0)
    }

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
            guard recorder.record() else { throw VoiceAudioError.capture(underlying: nil) }
            let now = Date.now
            self.recorder = recorder
            self.id = id
            startedAt = now
            accumulated = 0
            resumedAt = now
            isPaused = false
        } catch let error as VoiceAudioError {
            try? FileManager.default.removeItem(at: url)
            AudioSession.restore()
            throw error
        } catch {
            try? FileManager.default.removeItem(at: url)
            AudioSession.restore()
            throw VoiceAudioError.capture(underlying: error)
        }
    }

    func togglePause() {
        if isPaused { resume() } else { pause() }
    }

    func pause() {
        guard let recorder, !isPaused else { return }
        if let resumedAt {
            accumulated += max(0, Date.now.timeIntervalSince(resumedAt))
        }
        resumedAt = nil
        recorder.pause()
        isPaused = true
    }

    func resume() {
        guard let recorder, isPaused else { return }
        guard recorder.record() else { return }
        resumedAt = .now
        isPaused = false
    }

    func level() -> Double {
        guard let recorder, recorder.isRecording, !isPaused else { return 0 }
        recorder.updateMeters()
        let avg = Double(recorder.averagePower(forChannel: 0))
        let peak = Double(recorder.peakPower(forChannel: 0))
        let db = avg * 0.6 + peak * 0.4
        let linear = min(1, max(0, (db + 48) / 42))
        return pow(linear, 0.75)
    }

    func finish() throws -> RecordingDraft {
        guard let recorder, let id, let startedAt else { throw VoiceAudioError.capture(underlying: nil) }
        recorder.stop()
        self.recorder = nil
        self.id = nil
        self.startedAt = nil
        isPaused = false
        accumulated = 0
        resumedAt = nil
        AudioSession.restore()
        do {
            let duration = try AVAudioPlayer(contentsOf: recorder.url).duration
            guard duration.isFinite && duration > 0 else { throw VoiceAudioError.capture(underlying: nil) }
            return RecordingDraft(recording: VoiceRecording(id: id, recordedAt: startedAt, duration: duration), url: recorder.url)
        } catch let error as VoiceAudioError {
            try? FileManager.default.removeItem(at: recorder.url)
            throw error
        } catch {
            try? FileManager.default.removeItem(at: recorder.url)
            throw VoiceAudioError.capture(underlying: error)
        }
    }

    func discard() {
        guard let recorder else { return }
        recorder.stop()
        try? FileManager.default.removeItem(at: recorder.url)
        self.recorder = nil
        id = nil
        startedAt = nil
        isPaused = false
        accumulated = 0
        resumedAt = nil
        AudioSession.restore()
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
            try prepare(recording, url: url)
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio)
            try session.setActive(true)
            guard audio?.play() == true else { throw VoiceAudioError.playback(underlying: nil) }
            isPlaying = true
        } catch let error as VoiceAudioError {
            audioLog.error("Playback failed: \(error.localizedDescription, privacy: .public)")
            stop()
            self.error = error.localizedDescription
        } catch {
            audioLog.error("Playback failed: \(error.localizedDescription, privacy: .public)")
            stop()
            self.error = VoiceAudioError.playback(underlying: error).localizedDescription
        }
    }

    func pause() {
        guard let audio, isPlaying else { return }
        audio.pause()
        elapsed = audio.currentTime
        isPlaying = false
        AudioSession.restore()
    }

    private func prepare(_ recording: VoiceRecording, url: URL) throws {
        guard activeID != recording.id else { return }
        stop()
        audio = try AVAudioPlayer(contentsOf: url)
        activeID = recording.id
    }

    func seek(_ recording: VoiceRecording, url: URL, to seconds: TimeInterval) {
        do {
            try prepare(recording, url: url)
            seek(to: seconds)
        } catch {
            audioLog.error("Playback seek failed: \(error.localizedDescription, privacy: .public)")
            self.error = VoiceAudioError.playback(underlying: error).localizedDescription
        }
    }

    func seek(to seconds: TimeInterval) {
        guard let audio else { return }
        audio.currentTime = min(seconds, max(0, audio.duration - 0.01))
        elapsed = audio.currentTime
    }

    func stop() {
        if let audio {
            audio.stop()
            AudioSession.restore()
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
