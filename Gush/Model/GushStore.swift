import Observation
import OSLog
import StickerLabCore
import SwiftUI

/**
 * The saved journal and its current sheet. RecordingLibrary owns the audio files;
 * a saved slot links the recording, generation status, sticker and placement.
 */

/** One sticker on the day's sheet. */
nonisolated struct DaySlot: Identifiable, Codable, Sendable {
    enum State: Equatable, Codable {
        /** earned and opened: the real sticker */
        case open(at: String)
        case generating
        case waiting(until: Date)
    }

    var isOpen: Bool { if case .open = state { true } else { false } }
    var until: Date? { if case let .waiting(until) = state { until } else { nil } }

    let id: Int
    var kind: StickerKind
    /** the moment of the day it's for ("morning", "lunch") */
    var moment: String
    var state: State
    /** Saved immediately after transcription, reused on retry and on the sticker's back. */
    var said: String = ""
    var recording: VoiceRecording?
    /** from when Gush asked how a talk felt; kept only so older recordings don't lose it */
    var mood: String?
    var keptAt: Date?
    var styleMaterial: String?
    var generatedAt: Date?
    var isWelcomeRecording: Bool?
    var commitment: Int?
    var peelAt: Date?
    var generationFailures: Int?
    var modelRetryAfter: Date?
    var isTimeSticker: Bool?

    // A deadline can be visible before artwork exists. Only waiting slots can be peeled.
    var countdownDeadline: Date? { until ?? (isGenerating ? peelAt : nil) }

    var isGenerating: Bool { state == .generating }
    var isPending: Bool { !isOpen }
    var date: Date? { recording?.recordedAt }

    @MainActor var lifeMoment: LifeMoment {
        let time: String = if case let .open(at) = state { at } else { "" }
        return LifeMoment(kind: kind, time: time, said: said, recording: recording)
    }
}

/** Where a sticker was stuck down on home by hand as it was opened. */
nonisolated struct Placed: Codable, Sendable {
    /** its middle, on screen (global) */
    var center: CGPoint
    var width: CGFloat
    var date: Date?
}

/** A milestone: celebrated once, kept forever, never lost. */
struct Milestone: Identifiable {
    let id: String
    let title: String
    let detail: String
    let sticker: StickerKind
    var earned: Bool
}

@Observable
final class GushStore {
    private(set) var profileName: String?
    var name: String { profileName ?? (previewSamples ? "Maya" : "") }
    /** picked in the welcome; nil until then */
    var birthday: Date?
    private var entries: [DaySlot] = []
    private let writes = SerialWork()
    private var previews: [DaySlot] = []
    private let previewSamples: Bool
    private let showcase: Bool
    var showTestData: Bool {
        didSet { UserDefaults.standard.set(showTestData, forKey: Self.sampleKey) }
    }
    var showsSampleHistory: Bool { showTestData || previewSamples }
    var slots: [DaySlot] { opened(on: .now, includeRecentPlacements: true) + waiting }

    /// Group by recording day once. Days with only unopened recordings still contribute
    /// their month. A late placement belongs on today's Home only, never in two piles.
    func archive(calendar: Calendar, today: Date) -> [Date: [LifeMoment]] {
        var days: [Date: [LifeMoment]] = [today: todayPreviews.map(\.lifeMoment)]
        for slot in entries {
            guard let date = slot.date else { continue }
            let day = calendar.startOfDay(for: date)
            if slot.isOpen {
                days[day, default: []].append(slot.lifeMoment)
            } else if days[day] == nil {
                days[day] = []
            }
        }
        return days
    }

    func ticketStreak(asOf date: Date, calendar: Calendar, fallbackGoal: Int, excluding pendingID: Int?) -> Int {
        var streak = TicketStreak(calendar: calendar)
        for slot in entries where slot.recording != nil && slot.id != pendingID {
            guard let saved = slot.keptAt ?? slot.date else { continue }
            streak.record(at: saved, goal: slot.commitment ?? fallbackGoal)
        }
        return streak.count(asOf: date)
    }

    func commitment(on date: Date, calendar: Calendar, fallback: Int) -> Int {
        ticketGems(on: date, calendar: calendar).first?.commitment ?? fallback
    }

    private var configuredGoal: Int {
        Self.dailyTalkGoal(saved: UserDefaults.standard.integer(forKey: Self.dailyTalkGoalKey),
                           legacyReminders: UserDefaults.standard.integer(forKey: Self.reminderCountKey))
    }

    static let dailyTalkGoalKey = "dailyTalkGoal"
    static let reminderCountKey = "nudgesPerDay"
    static let dailyTalkGoals = 2...5
    static let defaultDailyTalkGoal = 2

    static func dailyTalkGoal(saved: Int, legacyReminders: Int) -> Int {
        let goal = saved > 0 ? saved : legacyReminders
        guard goal > 0 else { return defaultDailyTalkGoal }
        return min(dailyTalkGoals.upperBound, max(dailyTalkGoals.lowerBound, goal))
    }

    func ticketGems(on day: Date, calendar: Calendar) -> [DaySlot] {
        guard let bounds = calendar.dateInterval(of: .day, for: day) else { return [] }
        return entries.filter { slot in
            guard slot.recording != nil, let completed = slot.keptAt ?? slot.date else { return false }
            return completed >= bounds.start && completed < bounds.end
        }.sorted {
            ($0.keptAt ?? $0.date ?? .distantPast, $0.id) < ($1.keptAt ?? $1.date ?? .distantPast, $1.id)
        }
    }

    var messagesStickers: [MessagesStickerSource] {
        entries.compactMap { slot in
            guard slot.isOpen, let recording = slot.recording else { return nil }
            return MessagesStickerSource(id: recording.id, kind: slot.kind)
        }
    }

    private let generation: StickerWorkQueue
    private let returns: StickerReturnTracker
    private let makeGenerator: @MainActor () -> any StickerGenerating
    @ObservationIgnored private var libraryLoadFailed = false
    private var journalError: String?
    private var failedGenerations: Set<Int> = []

    var saveError: String? {
        if let journalError { return journalError }
        guard !failedGenerations.isEmpty else { return nil }
        return "Gush couldn’t save your sticker. It will try again the next time you open the app."
    }

    func dismissSaveError() {
        journalError = nil
        failedGenerations.removeAll()
    }

    private static let sampleKey = "gushShowTestData"
    private static let profileNameKey = "gushProfileName"
    private static let welcomeGemKey = "gushWelcomeGemLandedID"
    private static let welcomeRevealKey = "gushWelcomeRevealID"
    private static let gridOrderKey = "gushHomeGridOrder"
    private let profileDefaults: UserDefaults
    private let journalURL: URL

    private nonisolated struct Journal: Codable, Sendable {
        var entries: [DaySlot]
        var placements: [Int: Placed]

        @concurrent func write(to url: URL, cancellable: Bool = false) async throws {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(self)
            if cancellable { try Task.checkCancellation() }
            try data.write(to: url, options: .atomic)
        }
    }
    /** the day's question above "hold to talk": general at first, personal once there's a recording */
    var question = "how's your day going?"
    var milestones: [Milestone]
    /** every moment ever kept: only ever goes up */
    var moments: Int { entries.count + previews.count }
    /** the sticker being opened right now: off the countdown and the pile until it's stuck down */
    var opening: Int?
    /** Center of Home's queue, where the reveal animation begins. */
    @ObservationIgnored var revealOrigin: CGPoint?
    /** where on screen (global) home has made room for the sticker being opened, so it lands there */
    @ObservationIgnored var landingSpot: CGRect?
    /** stickers stuck down by hand as they were opened, where they were put */
    var placed: [Int: Placed] = [:]
    /**
     * The order Home's stickers have been moved into by hand. Stickers not in it (new ones) come
     * before it, newest first.
     */
    var gridOrder: [Int] = [] {
        // previews (negative ids) last only this session, and the next one reuses their ids
        didSet { profileDefaults.set(gridOrder.filter { $0 >= 0 }, forKey: Self.gridOrderKey) }
    }

    var onboarded: Bool { profileDefaults.bool(forKey: "onboarded") }
    private(set) var welcomeRevealID: Int?
    private(set) var welcomeGemLandedID: Int?

    func markWelcomeGemLanded(_ id: Int) {
        guard id == welcomeRevealID else { return }
        welcomeGemLandedID = id
        profileDefaults.set(id, forKey: Self.welcomeGemKey)
    }

    var unplacedWelcomeSticker: DaySlot? { entries.last { $0.isWelcomeRecording == true && !$0.isOpen } }

    func peelDeadline(id: Int) -> Date? { entries.first { $0.id == id }?.peelAt }
    func welcomeSticker(id: Int) -> DaySlot? { entries.first { $0.id == id && $0.isWelcomeRecording == true } }

    func finishWelcome(reveal id: Int?) {
        if let id, welcomeSticker(id: id) != nil {
            profileDefaults.set(id, forKey: Self.welcomeRevealKey)
            welcomeRevealID = id
        }
        profileDefaults.set(true, forKey: "onboarded")
    }

    func didShowWelcomePaywall(for id: Int) {
        guard welcomeRevealID == id else { return }
        profileDefaults.removeObject(forKey: Self.welcomeRevealKey)
        welcomeRevealID = nil
    }

    static let prototypeWait: TimeInterval = 2 * 60
    private static let timing = Logger(subsystem: "dev.pipper.gush", category: "StickerTiming")

    /**
     * `waitingFor`: seconds until a sample sticker is ready, to look at the wait (`-screen waiting`,
     * `ready`, `ticking`). Negative means it's already ready.
     */
    init(previewSamples: Bool = false, showcase: Bool = false, waitingFor: [TimeInterval] = [],
         directory: URL = RecordingLibrary.defaultDirectory, profileDefaults: UserDefaults = .standard,
         generation: StickerWorkQueue = StickerWorkQueue(),
         makeGenerator: @escaping @MainActor () -> any StickerGenerating = { StickerGeneration() }) {
        self.generation = generation
        returns = StickerReturnTracker(defaults: profileDefaults)
        self.makeGenerator = makeGenerator
        self.profileDefaults = profileDefaults
        profileName = profileDefaults.string(forKey: Self.profileNameKey)
        welcomeGemLandedID = profileDefaults.object(forKey: Self.welcomeGemKey) as? Int
        welcomeRevealID = profileDefaults.object(forKey: Self.welcomeRevealKey) as? Int
        gridOrder = (profileDefaults.array(forKey: Self.gridOrderKey) as? [Int] ?? []).filter { $0 >= 0 }
        journalURL = directory.appending(path: "journal.json")
        self.previewSamples = previewSamples
        self.showcase = showcase
        showTestData = UserDefaults.standard.bool(forKey: Self.sampleKey)
        milestones = Self.sampleMilestones
        for (i, seconds) in waitingFor.enumerated() {
            previews.append(DaySlot(id: -100 - i, kind: Self.waitingSamples[i % Self.waitingSamples.count], moment: "today",
                                    state: .waiting(until: .now + seconds), said: "the sun finally came out on the walk home."))
        }
        do {
            let journal = try JSONDecoder().decode(Journal.self, from: Data(contentsOf: journalURL))
            entries = journal.entries
            // Older journals did not store the goal. Use the current setting until the next journal save persists it.
            let legacyGoal = configuredGoal
            for i in entries.indices where entries[i].commitment == nil {
                entries[i].commitment = legacyGoal
            }
            placed = journal.placements
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
            // The first launch has no journal yet.
        } catch {
            libraryLoadFailed = true
            journalError = "Your saved moments couldn’t be loaded."
        }
    }

    #if DEBUG
    /// Eight moments per past day exceed the seven-sticker preview. Today has 60.
    func seedStickerLoad(ready: Bool) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        for i in 0..<420 {
            let day = max(0, 45 - i / 8)
            let date = calendar.date(byAdding: .day, value: -day, to: today)!.addingTimeInterval(Double(i))
            let kind: StickerKind = switch i % Self.showcaseSlots.count {
            case 0: .candy("day \(i)")
            case 1: .chrome(block: "hello", script: "\(i)")
            case 4: .pixel("go \(i)")
            default: Self.showcaseSlots[i % Self.showcaseSlots.count].kind
            }
            let recording = VoiceRecording(id: UUID(), recordedAt: date, duration: 1)
            entries.append(DaySlot(id: 1000 + i, kind: kind, moment: "test", state: .open(at: "12:00"),
                                   recording: recording, keptAt: date))
        }
        if ready {
            let recording = VoiceRecording(id: UUID(), recordedAt: .now, duration: 1)
            entries.append(DaySlot(id: 1420, kind: .candy("sun's out"), moment: "test",
                                   state: .waiting(until: .distantPast), recording: recording, keptAt: .now))
        }
    }

    func seedReadyFixture(id: UUID, welcome: Bool = false) {
        let recording = VoiceRecording(id: id, recordedAt: .now, duration: 1)
        entries.append(DaySlot(id: 1000, kind: .candy("little win"), moment: "today", state: .waiting(until: .distantPast),
                               recording: recording, keptAt: .now, isWelcomeRecording: welcome))
        if welcome { finishWelcome(reveal: 1000) }
    }
    #endif

    func setProfileName(_ value: String) {
        let name = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        profileDefaults.set(name, forKey: Self.profileNameKey)
        profileName = name
    }

    func opened(on date: Date, includeRecentPlacements: Bool = false) -> [DaySlot] {
        let calendar = Calendar.current
        guard let bounds = calendar.dateInterval(of: .day, for: date) else { return [] }
        let real = entries.filter { entry in
            guard entry.isOpen else { return false }
            if let recorded = entry.date, recorded >= bounds.start && recorded < bounds.end { return true }
            // If the timer ran overnight, still let the sticker land on today's Home.
            // Its original recording date is where it belongs in the archive.
            guard includeRecentPlacements, let placedAt = placed[entry.id]?.date else { return false }
            return placedAt >= bounds.start && placedAt < bounds.end
        }
        return calendar.isDateInToday(date) ? todayPreviews + real : real
    }

    private var todayPreviews: [DaySlot] {
        let samples = showcase ? Self.showcaseSlots : showsSampleHistory ? Self.midDaySlots : []
        return samples + previews.filter(\.isOpen)
    }

    static let today: String = {
        let now = Date.now
        return "\(now.formatted(.dateTime.month(.abbreviated)).lowercased()) \(Calendar.current.component(.day, from: now))"
    }()

    /** Mid-afternoon on a day: a stack of today's opened stickers. */
    static let midDaySlots: [DaySlot] = [
        DaySlot(id: 0, kind: .label("car cry|again"), moment: "morning", state: .open(at: "8:40 am"),
                said: "cried in the car before work. the good kind, that song came on and it just happened."),
        DaySlot(id: 4, kind: .candy("iced matcha"), moment: "morning", state: .open(at: "9:50 am"),
                said: "walked out in the sun for an iced matcha and forgot my headphones."),
        DaySlot(id: 1, kind: .chrome(block: "lunch", script: "with sam"), moment: "lunch", state: .open(at: "12:40 pm"),
                said: "lunch with sam. she said yes to the trip!!"),
        DaySlot(id: 2, kind: .badge("so much"), moment: "after work", state: .open(at: "4:12 pm"),
                said: "finally wrapped up the deck before five."),
        DaySlot(id: 5, kind: .diecut("I ♥ GYM"), moment: "midday", state: .open(at: "12:15 pm"),
                said: "first time back at the gym in weeks. legs are jelly."),
        DaySlot(id: 6, kind: .pixel("oops!"), moment: "midday", state: .open(at: "1:05 pm"),
                said: "replied-all to the whole team thread instead of just sam."),
        DaySlot(id: 7, kind: .chrome(block: "sunny", script: "walk"), moment: "afternoon", state: .open(at: "2:20 pm"),
                said: "took the long way back through the park."),
    ]

    /** Every kind of sticker there is, opened on one sheet, to look at them together (-screen stickers). */
    static let showcaseSlots: [DaySlot] = {
        let kinds: [StickerKind] = [
            .candy("candy"), .chrome(block: "chrome", script: "foil"),
            .label("printed|label"), .diecut("I ♥ ME"),
            .pixel("oops!"), .disc("weird huh?"),
            .badge("so much"), .collage("forever|young"),
            .texts("lol i failed|lol me too"), .arcade("game|over"),
        ]
        return kinds.enumerated().map { i, kind in
            DaySlot(id: 10 + i, kind: kind, moment: "showcase", state: .open(at: ""))
        }
    }()

    private static let waitingSamples: [StickerKind] = [.candy("sun's out"), .label("walk|home"), .badge("big day")]

    static let sampleMilestones: [Milestone] = [
        Milestone(id: "first", title: "first sticker", detail: "you said it out loud", sticker: .candy("first"), earned: true),
        Milestone(id: "full", title: "a full sheet", detail: "every moment of a day", sticker: .label("full|day"), earned: true),
        Milestone(id: "week", title: "a week of you", detail: "seven days on one cover", sticker: .chrome(block: "week", script: "one"), earned: false),
        Milestone(id: "fifty", title: "50 moments", detail: "13 to go", sticker: .diecut("50 ♥"), earned: false),
    ]

    // MARK: - Saved moments and the generation queue

    func keepPreview(_ kind: StickerKind, said: String, followUp: String) {
        question = followUp
        let id = (previews.map(\.id).min() ?? 0) - 1
        previews.append(DaySlot(id: id, kind: kind, moment: "today",
                                state: .waiting(until: .now + Self.prototypeWait), said: said))
    }

    func keep(_ draft: RecordingDraft, using library: RecordingLibrary,
              generator: any StickerGenerating, isWelcomeRecording: Bool = false) async throws -> Int {
        generation.beginSave()
        defer { generation.endSave() }
        let timing = StickerRequestTimer(resumed: false, prewarm: generator.prewarmTiming)
        let recording = try await draft.recording()
        return try await writes.run {
            guard !libraryLoadFailed else { throw VoiceAudioError.libraryUnavailable }
            let id = (entries.map(\.id).max() ?? 999) + 1
            let saved = Date.now
            var slot = DaySlot(id: id, kind: .candy("today"), moment: "today", state: .generating,
                               recording: recording, keptAt: saved,
                               isWelcomeRecording: isWelcomeRecording ? true : nil,
                               commitment: commitment(on: saved, calendar: .current, fallback: configuredGoal),
                               peelAt: isWelcomeRecording ? nil : saved + Self.prototypeWait)
            let fallback: PerformanceReport.Result?
            if generation.isEmpty, let reason = generator.unavailable, !reason.canRetry {
                fallback = reason
                finish(&slot, pick: nil)
            } else {
                fallback = nil
            }
            let journal = Journal(entries: entries + [slot], placements: placed.filter { $0.key >= 1000 })
            try await library.keep(recording, from: draft.url) { [journalURL] in try await journal.write(to: journalURL) }
            entries = journal.entries
            timing.add(.recordingSave, milliseconds: timing.startedAt.duration(to: .now).elapsedSeconds * 1000)
            if let fallback { timing.complete(fallback) }
            if slot.isGenerating { enqueue(slot, library: library, generator: generator, timing: timing) }
            else { scheduleNotice(for: slot) }
            return id
        }
    }

    func sceneChanged(to phase: ScenePhase, using library: RecordingLibrary) {
        returns.update(phase, entries: entries, opening: opening)
        generation.update(phase)
        guard phase == .active else { return }
        for slot in entries where slot.isGenerating {
            enqueue(slot, library: library, generator: nil, timing: StickerRequestTimer(resumed: true))
        }
    }

    private func resume(_ id: Int, using library: RecordingLibrary) {
        guard let slot = entries.first(where: { $0.id == id && $0.isGenerating }) else { return }
        enqueue(slot, library: library, generator: nil, timing: StickerRequestTimer(resumed: true))
    }

    private func enqueue(_ slot: DaySlot, library: RecordingLibrary, generator: (any StickerGenerating)?,
                         timing: StickerRequestTimer) {
        guard let recording = slot.recording else { return }
        let resume: @MainActor () -> Void = { [weak self, id = slot.id] in
            self?.resume(id, using: library)
        }
        // A foreground transition can bring a normal retry forward. Respect a
        // system rate limit even across a process restart.
        if let remaining = slot.modelRetryAfter?.timeIntervalSinceNow, remaining > 0 {
            generation.retry(id: slot.id, after: .seconds(remaining), resume: resume)
            return
        }
        generation.enqueue(id: slot.id, timing: timing, resume: resume) { [weak self] in
            guard let self else { return }
            // Keep the original warmed session for fresh recordings. Allocate a
            // replacement for resumed work only once it reaches the front.
            let generator = generator ?? self.makeGenerator()
            var updated = slot
            do {
                let result = try await self.generate(&updated, audio: library.audioURL(for: recording),
                                                     generator: generator, timing: timing)
                try Task.checkCancellation()
                if try await self.deferRetry(result, for: updated, resume: resume) {
                    timing.complete(result.outcome)
                    return
                }
                self.finish(&updated, pick: result.pick)
                guard try await self.saveChange(updated) else { return }
                self.failedGenerations.remove(slot.id)
                self.returns.finished(slot.id)
                timing.complete(result.outcome)
                if result.pick != nil, let kept = slot.keptAt {
                    let elapsed = Date.now.timeIntervalSince(kept)
                    let resumed = timing.resumed
                    Self.timing.info("Artwork ready after \(elapsed, privacy: .public)s, resumed: \(resumed, privacy: .public)")
                }
                if let notice = self.scheduleNotice(for: updated), self.generation.isBackground {
                    // Keep the background assertion until the notification service accepts the request.
                    await notice.value
                }
            } catch is CancellationError {
                timing.complete(.interrupted)
            } catch {
                timing.complete(.generationSaveFailed)
                self.failedGenerations.insert(slot.id)
            }
        }
    }

    @discardableResult
    private func scheduleNotice(for slot: DaySlot) -> Task<Void, Never>? {
        guard slot.isWelcomeRecording != true, let until = slot.until,
              until > .now || generation.isBackground else { return nil }
        return ReadyNotice.schedule(id: slot.id, at: until)
    }

    /// Only failures while active use up the retry budget. Background rejection
    /// leaves the sticker pending even if this was the last scheduled attempt.
    private func deferRetry(_ result: StickerGenerationResult, for slot: DaySlot,
                            resume: @escaping @MainActor () -> Void) async throws -> Bool {
        let backoff = result.outcome.retryDelays
        guard !backoff.isEmpty else { return false }
        let active = generation.isActive
        let failures = slot.generationFailures ?? 0
        guard !active || backoff.indices.contains(failures) else { return false }
        var pending = slot
        if active { pending.generationFailures = failures + 1 }
        pending.modelRetryAfter = result.retryAfter
        if active || pending.modelRetryAfter != slot.modelRetryAfter {
            guard try await saveChange(pending) else { throw CancellationError() }
        }
        let delay = active ? backoff[failures] : .zero
        let limit = max(0, result.retryAfter?.timeIntervalSinceNow ?? 0)
        generation.retry(id: slot.id, after: max(delay, .seconds(limit)), resume: resume)
        return true
    }

    private func generate(_ slot: inout DaySlot, audio: URL, generator: any StickerGenerating,
                          timing: StickerRequestTimer) async throws -> StickerGenerationResult {
        if let unavailable = generator.unavailable { return StickerGenerationResult(outcome: unavailable) }
        if slot.said.isEmpty {
            let heard = await generator.transcribe(audio, timing: timing)
            try Task.checkCancellation()
            if let failure = heard.failure { return StickerGenerationResult(outcome: failure) }
            slot.said = heard.text
            // Commit speech before inference. Remain .generating with the original
            // peel deadline, so a process kill can only repeat the unfinished stage.
            let saved = try await Performance.measure(.transcriptSave, for: timing) {
                try await saveChange(slot)
            }
            guard saved else { throw CancellationError() }
            try Task.checkCancellation()
        }
        return await generator.generate(from: slot.said, styles: eligibleStyles(), timing: timing)
    }

    private func eligibleStyles() -> [StickerStyle] {
        var history = StickerStyleHistory()
        var lastUse: [StickerLabCore.Material: Date] = [:] // qualified: SwiftUI.Material is also in scope
        for entry in entries.sorted(by: { ($0.generatedAt ?? .distantPast) < ($1.generatedAt ?? .distantPast) }) {
            guard let date = entry.generatedAt else { continue }
            guard let material = entry.styleMaterial.flatMap(StickerLabCore.Material.init(rawValue:)) else {
                // a retired style breaks the streak; skipping it would merge the uses either side into one
                if entry.styleMaterial != nil { history.resetRecentStreak() }
                continue
            }
            history.record(material, on: date, allowingRepeat: true)
            lastUse[material] = date
        }
        let styles = history.availableStyles(on: .now)
        if !styles.isEmpty { return styles }
        let oldest = Catalog.styles.min { (lastUse[$0.material] ?? .distantPast) < (lastUse[$1.material] ?? .distantPast) }
        return oldest.map { [$0] } ?? Catalog.styles
    }

    private func finish(_ slot: inout DaySlot, pick: StickerPick?) {
        if let pick {
            slot.kind = StickerGeneration.kind(for: pick)
            slot.styleMaterial = Catalog.style(pick.stickerID)?.material.rawValue
        } else {
            // Keep the memory identifiable without inventing words the person never said.
            let time = (slot.date ?? .now).formatted(date: .omitted, time: .shortened)
            slot.kind = .candy(time)
            slot.styleMaterial = StickerLabCore.Material.candy.rawValue
        }
        slot.generationFailures = nil
        slot.modelRetryAfter = nil
        slot.isTimeSticker = pick == nil
        slot.generatedAt = .now
        let deadline = slot.peelAt ?? ((slot.keptAt ?? .now) + Self.prototypeWait)
        slot.state = .waiting(until: slot.isWelcomeRecording == true ? .now : deadline)
    }

    /** Order by the original deadline even while artwork is being made. */
    var waiting: [DaySlot] {
        let opening = self.opening
        let pending = entries.filter { $0.isPending && $0.id != opening }
        return (pending + previews.filter { $0.isPending && $0.id != opening }).sorted {
            let left = $0.countdownDeadline ?? .distantFuture
            let right = $1.countdownDeadline ?? .distantFuture
            return left == right ? $0.id < $1.id : left < right
        }
    }

    func stick(_ id: Int, at center: CGPoint, width: CGFloat) async {
        // The revealed sticker is already at its destination. Swap it for the
        // Home cell without starting a second animation after the save.
        var still = Transaction()
        still.disablesAnimations = true
        defer { withTransaction(still) { opening = nil } }
        let placement = Placed(center: center, width: width, date: .now)
        if var slot = entries.first(where: { $0.id == id }) {
            let time = slot.date ?? .now
            slot.state = .open(at: time.formatted(date: .omitted, time: .shortened).lowercased())
            do {
                let saved = try await Performance.measure(.stickerPlacement) {
                    try await saveChange(slot, placement: placement)
                }
                guard saved else { return }
                ReadyNotice.cancel(id: id)
            } catch {
                journalError = "Gush couldn’t place your sticker. Please try again."
                return
            }
        } else if let i = previews.firstIndex(where: { $0.id == id }) {
            previews[i].state = .open(at: Date.now.formatted(date: .omitted, time: .shortened))
            placed[id] = placement
        }
    }

    /// A placement, a freshly saved recording and a generation result can overlap.
    /// Take the snapshot inside the same queue that commits it, so no writer can
    /// publish a stale copy after another writer has added a moment.
    private func saveChange(_ slot: DaySlot, placement: Placed? = nil) async throws -> Bool {
        try await writes.run {
            // Background time can expire in this queue. Once committed, always publish the snapshot.
            let isGeneration = placement == nil
            if isGeneration { try Task.checkCancellation() }
            guard !libraryLoadFailed else { throw VoiceAudioError.libraryUnavailable }
            guard let index = entries.firstIndex(where: { $0.id == slot.id }) else { return false }
            var journal = Journal(entries: entries, placements: placed.filter { $0.key >= 1000 })
            journal.entries[index] = slot
            if let placement { journal.placements[slot.id] = placement }
            try await journal.write(to: journalURL, cancellable: isGeneration)
            entries = journal.entries
            if let placement { placed[slot.id] = placement }
            return true
        }
    }
}
