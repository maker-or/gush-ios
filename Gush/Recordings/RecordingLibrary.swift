import AVFoundation
import Observation
import OSLog
import Synchronization

private nonisolated let audioLog = Logger(subsystem: "dev.pipper.gush", category: "Recordings")

nonisolated struct VoiceRecording: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    let recordedAt: Date
    let duration: TimeInterval

    var filename: String { "\(id.uuidString).m4a" }

    static func clock(_ duration: TimeInterval) -> String {
        let seconds = Int(max(0, duration))
        return "\(seconds / 60):\(String(format: "%02d", seconds % 60))"
    }
}

nonisolated struct RecordingDraft: Sendable {
    let id: UUID
    let recordedAt: Date
    let url: URL

    /// Validate the finalized file while the loader is up. Reading its frame count
    /// doesn't require creating a player or re-entering the live audio session.
    @concurrent func recording() async throws -> VoiceRecording {
        do {
            let file = try AVAudioFile(forReading: url)
            let duration = Double(file.length) / file.processingFormat.sampleRate
            guard duration.isFinite, duration > 0 else { throw VoiceAudioError.capture(underlying: nil) }
            return VoiceRecording(id: id, recordedAt: recordedAt, duration: duration)
        } catch {
            throw error as? VoiceAudioError ?? VoiceAudioError.capture(underlying: error)
        }
    }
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

    nonisolated static func prepareLocalDirectory(_ directory: URL) throws {
        var url = directory
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        var flags = URLResourceValues()
        flags.isExcludedFromBackup = true
        try url.setResourceValues(flags)
    }

    func audioURL(for recording: VoiceRecording) -> URL { directory.appending(path: recording.filename) }

    func keep(_ recording: VoiceRecording, from source: URL, commitMoment: @Sendable () async throws -> Void) async throws {
        guard loadError == nil else { throw VoiceAudioError.libraryUnavailable }
        let updated = ([recording] + recordings).sorted { $0.recordedAt > $1.recordedAt }
        do {
            try await Self.save(source, to: audioURL(for: recording), index: index, previous: recordings, updated: updated,
                                commitMoment: commitMoment)
            recordings = updated
        } catch VoiceAudioError.rollbackFailed {
            // The index may still point to the copied audio. Preserve it for recovery.
            recordings = updated
            let failure = VoiceAudioError.rollbackFailed
            loadError = failure.localizedDescription
            throw failure
        }
    }

    @concurrent private static func save(_ source: URL, to destination: URL, index: URL,
                                         previous: [VoiceRecording], updated: [VoiceRecording],
                                         commitMoment: @Sendable () async throws -> Void) async throws {
        try prepareLocalDirectory(destination.deletingLastPathComponent())
        let indexData = try JSONEncoder().encode(updated)
        try FileManager.default.copyItem(at: source, to: destination)
        do {
            try indexData.write(to: index, options: .atomic)
        } catch {
            try? FileManager.default.removeItem(at: destination)
            throw error
        }
        do {
            try await commitMoment()
        } catch let journalError {
            do {
                try JSONEncoder().encode(previous).write(to: index, options: .atomic)
            } catch {
                throw VoiceAudioError.rollbackFailed
            }
            try? FileManager.default.removeItem(at: destination)
            throw journalError
        }
        try? FileManager.default.removeItem(at: source)
    }
}

/// Audio session calls can wait on the system audio service. Serialize them away
/// from the UI, including restoration, so rapid dismiss/reopen always runs in order.
private enum AudioSession {
    private static let queue = DispatchQueue(label: "dev.pipper.gush.audio", qos: .userInitiated)
    // Main-actor requests can invalidate a queued preparation without waiting on audio I/O.
    private nonisolated static let owner = Mutex<UUID?>(nil)

    /// The queue creates a fresh recorder or player and transfers it to the main actor
    /// exactly once. Only the caller controls it after preparation.
    static func prepare<T>(for id: UUID, _ make: @escaping @Sendable (AVAudioSession) throws -> sending T) async throws -> T {
        owner.withLock { $0 = id }
        return try await withCheckedThrowingContinuation { continuation in
            queue.async {
                guard owner.withLock({ $0 == id }) else {
                    continuation.resume(throwing: CancellationError())
                    return
                }
                do { continuation.resume(returning: try make(AVAudioSession.sharedInstance())) }
                catch { continuation.resume(throwing: error) }
            }
        }
    }

    /// Switch the recording session on ahead of a capture. Only when nothing else
    /// (such as playback) owns the session; a capture that follows takes it over.
    static func warm(for id: UUID) {
        let claimed = owner.withLock { current in
            guard current == nil else { return false }
            current = id
            return true
        }
        guard claimed else { return }
        queue.async {
            guard owner.withLock({ $0 == id }) else { return }
            let session = AVAudioSession.sharedInstance()
            do {
                try session.setCategory(.playAndRecord, mode: .default, options: .defaultToSpeaker)
                try session.setActive(true)
            } catch {
                audioLog.error("Audio session warm-up failed: \(error.localizedDescription, privacy: .public)")
            }
        }
    }

    static func restore(for id: UUID) {
        // A previous screen's cleanup must not deactivate a newer capture or playback.
        let shouldRestore = owner.withLock { current in
            guard current == id else { return false }
            current = nil
            return true
        }
        guard shouldRestore else { return }
        queue.async {
            let session = AVAudioSession.sharedInstance()
            do { try session.setActive(false, options: .notifyOthersOnDeactivation) }
            catch { audioLog.error("Audio session deactivate failed: \(error.localizedDescription, privacy: .public)") }
            do { try session.setCategory(.ambient, options: .mixWithOthers) }
            catch { audioLog.error("Audio session category restore failed: \(error.localizedDescription, privacy: .public)") }
        }
    }
}

/// Switching the audio session on is most of the ~0.3 s it takes the microphone to start.
/// The mic button does it during the hold, so Talk only has to start the recorder.
@MainActor
enum MicWarmup {
    private static var id: UUID?
    private static var expiry: Task<Void, Never>?

    static func begin() {
        guard id == nil, AVAudioApplication.shared.recordPermission == .granted else { return }
        let id = UUID()
        self.id = id
        AudioSession.warm(for: id)
        // If Talk never takes the session over, hand other apps their audio back.
        expiry = Task {
            do { try await Task.sleep(for: .seconds(4)) } catch { return }
            end()
        }
    }

    /// Does nothing once a capture owns the session.
    static func end() {
        expiry?.cancel()
        expiry = nil
        guard let id else { return }
        self.id = nil
        AudioSession.restore(for: id)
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

    func start() async throws {
        guard self.id == nil else { throw CancellationError() }
        let id = UUID()
        self.id = id
        let url = FileManager.default.temporaryDirectory.appending(path: "\(id.uuidString).m4a")
        do {
            let recorder = try await AudioSession.prepare(for: id) { session in
                try session.setCategory(.playAndRecord, mode: .default, options: .defaultToSpeaker)
                try session.setActive(true)
                let recorder = try AVAudioRecorder(url: url, settings: [
                    AVFormatIDKey: kAudioFormatMPEG4AAC,
                    AVSampleRateKey: 44_100,
                    AVNumberOfChannelsKey: 1,
                    AVEncoderBitRateKey: 64_000,
                ])
                recorder.isMeteringEnabled = true
                guard recorder.prepareToRecord() else { throw VoiceAudioError.capture(underlying: nil) }
                return recorder
            }
            guard self.id == id, !Task.isCancelled else {
                recorder.stop()
                throw CancellationError()
            }
            guard recorder.record() else { throw VoiceAudioError.capture(underlying: nil) }
            let now = Date.now
            self.recorder = recorder
            startedAt = now
            accumulated = 0
            resumedAt = now
            isPaused = false
        } catch {
            try? FileManager.default.removeItem(at: url)
            AudioSession.restore(for: id)
            guard self.id == id else { throw CancellationError() }
            self.id = nil
            if error is CancellationError || Task.isCancelled { throw CancellationError() }
            throw error as? VoiceAudioError ?? VoiceAudioError.capture(underlying: error)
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

    /** The tick flow's voice drawing: the recorder's average (RMS) power in dBFS, mapped as `VoiceListener` does. */
    func voiceLevel() -> Double {
        guard let recorder, recorder.isRecording, !isPaused else { return 0 }
        recorder.updateMeters()
        return VoiceListener.level(dBFS: Double(recorder.averagePower(forChannel: 0)))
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
        AudioSession.restore(for: id)
        return RecordingDraft(id: id, recordedAt: startedAt, url: recorder.url)
    }

    func discard() {
        guard let id else { return }
        self.id = nil
        defer { AudioSession.restore(for: id) }
        // If preparation is still in flight, start() cleans up the file on return.
        guard let recorder else { return }
        recorder.stop()
        try? FileManager.default.removeItem(at: recorder.url)
        self.recorder = nil
        startedAt = nil
        isPaused = false
        accumulated = 0
        resumedAt = nil
    }
}

@Observable
final class RecordingPlayer {
    private var audio: AVAudioPlayer?
    private(set) var activeID: UUID?
    private(set) var isPlaying = false
    private(set) var elapsed: TimeInterval = 0
    var error: String?

    private var requestID: UUID?
    private var duration: TimeInterval = 0

    func toggle(_ recording: VoiceRecording, url: URL) {
        if activeID == recording.id, requestID != nil {
            pause()
            return
        }
        select(recording)
        let request = UUID()
        requestID = request
        let start = ContinuousClock.now
        Task {
            guard requestID == request else { return }
            do {
                let player = try await AudioSession.prepare(for: request) { session in
                    let player = try AVAudioPlayer(contentsOf: url)
                    try session.setCategory(.playback, mode: .spokenAudio)
                    try session.setActive(true)
                    guard player.prepareToPlay() else { throw VoiceAudioError.playback(underlying: nil) }
                    return player
                }
                // The sheet may have closed, paused or switched recordings while loading.
                guard requestID == request else { return }
                if elapsed > 0 { player.currentTime = elapsed }
                guard player.play() else { throw VoiceAudioError.playback(underlying: nil) }
                audio = player
                isPlaying = true
                Performance.finish(.playbackStart, since: start)
            } catch {
                guard requestID == request else { return }
                Performance.finish(.playbackStart, since: start, failed: true)
                audioLog.error("Playback failed: \(error.localizedDescription, privacy: .public)")
                stop()
                self.error = VoiceAudioError.playback(underlying: error).localizedDescription
            }
        }
    }

    func pause() {
        guard let requestID else { return }
        self.requestID = nil
        if let audio {
            audio.pause()
            elapsed = audio.currentTime
            self.audio = nil
        }
        isPlaying = false
        AudioSession.restore(for: requestID)
    }

    private func select(_ recording: VoiceRecording) {
        guard activeID != recording.id else { return }
        stop()
        activeID = recording.id
        duration = recording.duration
    }

    func seek(_ recording: VoiceRecording, to seconds: TimeInterval) {
        select(recording)
        seek(to: seconds)
    }

    func seek(to seconds: TimeInterval) {
        elapsed = min(seconds, max(0, duration - 0.01))
        audio?.currentTime = elapsed
    }

    func stop() {
        pause()
        activeID = nil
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
