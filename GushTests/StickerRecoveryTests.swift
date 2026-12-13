import AVFoundation
import Foundation
import FoundationModels
import StickerLabCore
import SwiftUI
import Testing
import UIKit
@testable import Gush

@MainActor
private final class Generator: StickerGenerating {
    let prewarmTiming: StickerRequestTimer.Prewarm? = nil
    var unavailable: PerformanceReport.Result?
    var speechFailure: PerformanceReport.Result?
    var modelFailure: PerformanceReport.Result?
    var retryAfter: Date?
    var duringSpeech: (() async -> Void)?
    var duringModel: (() async -> Void)?
    var speechCalls = 0
    var prompts: [String] = []

    func transcribe(_ audio: URL, timing: StickerRequestTimer) async -> (text: String, failure: PerformanceReport.Result?) {
        speechCalls += 1
        await duringSpeech?()
        return (speechFailure == nil ? "private test transcript" : "", speechFailure)
    }

    func generate(from transcript: String, styles: [StickerStyle], timing: StickerRequestTimer) async -> StickerGenerationResult {
        prompts.append(transcript)
        await duringModel?()
        if let modelFailure { return StickerGenerationResult(outcome: modelFailure, retryAfter: retryAfter) }
        let pick = StickerPick(stickerID: styles[0].id, text: "test", description: "Test")
        return StickerGenerationResult(pick: pick, outcome: .personalized)
    }
}

@MainActor
private final class BackgroundGrant {
    var granted = true
    var began = 0
    var ended: [UIBackgroundTaskIdentifier] = []
    var expire: StickerWorkQueue.Expiration?

    func queue() -> StickerWorkQueue {
        StickerWorkQueue { handler in
            self.began += 1
            self.expire = self.granted ? handler : nil
            return self.granted ? UIBackgroundTaskIdentifier(rawValue: self.began) : .invalid
        } end: { id in
            self.ended.append(id)
            self.expire = nil
        }
    }
}

@MainActor
private struct Fixture {
    let root = URL.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
    let suite = "Gush.test.\(UUID())"
    let defaults: UserDefaults
    let grant = BackgroundGrant()
    let fresh = Generator()
    let resumed = Generator()
    let library: RecordingLibrary
    let queue: StickerWorkQueue
    let store: GushStore

    init() {
        defaults = UserDefaults(suiteName: suite)!
        library = RecordingLibrary(directory: root)
        queue = grant.queue()
        store = GushStore(directory: root, profileDefaults: defaults, generation: queue, makeGenerator: { [resumed] in resumed })
        store.sceneChanged(to: .active, using: library)
    }

    func cleanUp() {
        store.sceneChanged(to: .background, using: library)
        grant.expire?()
        defaults.removePersistentDomain(forName: suite)
        try? FileManager.default.removeItem(at: root)
    }

    func save(using generator: Generator? = nil, welcome: Bool = true) async throws {
        let url = root.appending(path: "\(UUID()).caf")
        let format = AVAudioFormat(standardFormatWithSampleRate: 16_000, channels: 1)!
        let file = try AVAudioFile(forWriting: url, settings: format.settings)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 1600)!
        buffer.frameLength = buffer.frameCapacity
        try file.write(from: buffer)
        file.close()
        let draft = RecordingDraft(id: UUID(), recordedAt: .now, url: url)
        _ = try await store.keep(draft, using: library, generator: generator ?? fresh, isWelcomeRecording: welcome)
    }

    func phase(_ phase: ScenePhase) { store.sceneChanged(to: phase, using: library) }
}

@MainActor
private func eventually(_ condition: () -> Bool) async throws {
    let deadline = ContinuousClock.now + .seconds(7)
    while !condition(), ContinuousClock.now < deadline { try await Task.sleep(for: .milliseconds(10)) }
    try #require(condition())
}

@MainActor
@Suite(.serialized)
struct StickerRecoveryTests {
    @Test func speechErrorsDistinguishStartupFromInterruptionsAndEmptyAudio() {
        func classify(_ domain: String, _ code: Int) -> PerformanceReport.Result {
            StickerGeneration.speechFailure(NSError(domain: domain, code: code))
        }
        #expect(classify("kLSRErrorDomain", 102) == .noOnDeviceSpeech)
        #expect(classify("kLSRErrorDomain", 201) == .speechPermission)
        #expect(classify("kLSRErrorDomain", 300) == .speechStartFailed)
        #expect(classify("kAFAssistantErrorDomain", 1110) == .speechEmpty)
        #expect(classify("kAFAssistantErrorDomain", 1700) == .speechPermission)
        #expect(classify("kLSRErrorDomain", 301).canRetry)
        #expect(classify("kAFAssistantErrorDomain", 1107).retryDelays == [.seconds(3), .seconds(12)])
        #expect(classify("unrelated", 300) == .speechFailed)
    }

    @Test func repeatedRecognizerStartupFailureDoesNotStallTheFirstSticker() async throws {
        let f = Fixture()
        defer { f.cleanUp() }
        f.fresh.speechFailure = .speechStartFailed
        f.resumed.speechFailure = .speechStartFailed
        try await f.save()
        try await eventually { f.queue.isEmpty }
        #expect(f.store.waiting.first?.isGenerating == true)
        try await eventually { f.store.waiting.first?.isTimeSticker == true }
        #expect(f.fresh.speechCalls == 1 && f.resumed.speechCalls == 1)
        #expect(f.fresh.prompts.isEmpty && f.resumed.prompts.isEmpty)
        #expect(f.store.waiting.first?.until ?? .distantFuture <= Date.now)
        #expect(f.library.recordings.count == 1)
    }

    @Test func distinguishesTemporaryModelErrorsFromRefusals() {
        let context = LanguageModelSession.GenerationError.Context(debugDescription: "test")
        let limited = LanguageModelSession.GenerationError.rateLimited(context)
        let blocked = LanguageModelSession.GenerationError.guardrailViolation(context)
        #expect(StickerGeneration.modelFailure(limited).outcome.canRetry)
        #expect(!StickerGeneration.modelFailure(blocked).outcome.canRetry)
        if #available(iOS 27, *) {
            let reset = Date.now + 10
            let limit = LanguageModelError.rateLimited(.init(resetDate: reset, debugDescription: "test"))
            let refusal = LanguageModelError.refusal(.init(explanation: "test", debugDescription: "test"))
            #expect(StickerGeneration.modelFailure(limit).retryAfter == reset)
            #expect(!StickerGeneration.modelFailure(refusal).outcome.canRetry)
        }
    }

    @Test func systemRateLimitSurvivesRelaunchWithoutHoldingBackgroundTime() async throws {
        let f = Fixture()
        defer { f.fresh.duringModel = nil; f.cleanUp() }
        f.fresh.duringModel = { f.phase(.background) }
        f.fresh.modelFailure = .modelTemporaryFailure
        let reset = Date.now + 2
        f.fresh.retryAfter = reset
        try await f.save()
        try await eventually { f.queue.isEmpty }
        let queue = f.grant.queue()
        let reloaded = GushStore(directory: f.root, profileDefaults: f.defaults, generation: queue,
                                 makeGenerator: { f.resumed })
        #expect(reloaded.waiting.first?.modelRetryAfter == reset)
        reloaded.sceneChanged(to: .active, using: f.library)
        #expect(f.grant.began == 1 && f.grant.ended.count == 1)
        #expect(f.resumed.prompts.isEmpty && queue.isEmpty)
        try await eventually { reloaded.waiting.first?.isTimeSticker == false }
        #expect(Date.now >= reset && f.resumed.prompts.count == 1 && f.resumed.speechCalls == 0)
        #expect(reloaded.waiting.first?.modelRetryAfter == nil)
        #expect(f.grant.began == 2 && f.grant.ended.count == 2)
    }

    @Test func expirationDuringInferencePreservesSpeechAcrossRelaunch() async throws {
        let f = Fixture()
        defer { f.cleanUp() }
        f.fresh.duringModel = { try? await Task.sleep(for: .seconds(30)) }
        try await f.save()
        try await eventually { f.fresh.prompts.count == 1 }
        #expect(f.grant.began == 1 && f.grant.ended.isEmpty)
        f.phase(.background)
        f.grant.expire?()
        #expect(f.grant.ended.count == 1)
        try await eventually { f.queue.isEmpty }
        #expect(f.store.waiting.first?.isGenerating == true)
        #expect(f.store.waiting.first?.generationFailures == nil)

        let queue = f.grant.queue()
        let reloaded = GushStore(directory: f.root, profileDefaults: f.defaults, generation: queue,
                                 makeGenerator: { f.resumed })
        let saved = try #require(reloaded.waiting.first)
        #expect(saved.isGenerating && saved.said == "private test transcript")
        let library = RecordingLibrary(directory: f.root)
        #expect(library.recordings.count == 1)
        reloaded.sceneChanged(to: .active, using: library)
        try await eventually { queue.isEmpty }
        #expect(f.resumed.speechCalls == 0)
        #expect(f.resumed.prompts == ["private test transcript"])
        #expect(reloaded.waiting.first?.isTimeSticker == false)
        #expect(reloaded.waiting.first?.id == saved.id)
        #expect(reloaded.waiting.first?.until ?? .distantFuture <= Date.now)
        #expect(f.grant.ended.count == 2)
    }

    @Test func foregroundDuringCancellationRestartsEachQueuedStickerOnlyOnce() async throws {
        let f = Fixture()
        defer { f.cleanUp() }
        f.fresh.duringModel = { try? await Task.sleep(for: .seconds(30)) }
        try await f.save()
        try await eventually { f.fresh.prompts.count == 1 }
        let second = Generator()
        try await f.save(using: second)
        #expect(f.grant.began == 1)
        f.phase(.background)
        f.grant.expire?()
        f.phase(.active)
        f.phase(.active)
        try await eventually { f.queue.isEmpty }
        #expect(second.speechCalls == 0)
        #expect(f.resumed.speechCalls == 1)
        #expect(f.resumed.prompts.count == 2)
        #expect(f.store.waiting.count == 2 && f.store.waiting.allSatisfy { $0.isTimeSticker == false })
        #expect(f.grant.began == 2 && f.grant.ended.count == 2)
    }

    @Test func successfulBackgroundWorkIsNotRepeatedOnReturn() async throws {
        let f = Fixture()
        defer { f.fresh.duringModel = nil; f.cleanUp() }
        f.fresh.duringModel = { f.phase(.background) }
        try await f.save()
        try await eventually { f.queue.isEmpty }
        #expect(f.store.waiting.first?.isTimeSticker == false)
        #expect(f.grant.ended.count == 1)
        f.phase(.active)
        #expect(f.queue.isEmpty && f.resumed.prompts.isEmpty)
    }

    @Test func deniedGrantLeavesInterruptedSpeechPending() async throws {
        let f = Fixture()
        defer { f.fresh.duringSpeech = nil; f.cleanUp() }
        f.grant.granted = false
        f.fresh.duringSpeech = { f.phase(.background) }
        try await f.save()
        try await eventually { f.queue.isEmpty }
        #expect(f.store.waiting.first?.isGenerating == true)
        #expect(f.store.waiting.first?.said.isEmpty == true)
        #expect(f.grant.ended.isEmpty)
        f.phase(.active)
        try await eventually { f.queue.isEmpty }
        #expect(f.resumed.speechCalls == 1 && f.resumed.prompts.count == 1)
        #expect(f.grant.ended.isEmpty)
    }

    @Test func backgroundRateLimitKeepsCheckpointAndRetriesOnReturn() async throws {
        let f = Fixture()
        defer { f.fresh.duringModel = nil; f.cleanUp() }
        f.fresh.duringModel = { f.phase(.background) }
        f.fresh.modelFailure = .modelTemporaryFailure
        try await f.save()
        try await eventually { f.queue.isEmpty }
        #expect(f.store.waiting.first?.isGenerating == true)
        #expect(f.store.waiting.first?.generationFailures == nil)
        #expect(f.resumed.prompts.isEmpty)
        f.phase(.active)
        try await eventually { f.queue.isEmpty }
        #expect(f.resumed.speechCalls == 0 && f.resumed.prompts.count == 1)
        #expect(f.store.waiting.first?.isTimeSticker == false)
    }

    @Test func foregroundRetriesWithoutRequiringAnotherLaunch() async throws {
        let f = Fixture()
        defer { f.cleanUp() }
        f.fresh.unavailable = .modelNotReady
        try await f.save()
        try await eventually { f.queue.isEmpty }
        #expect(f.store.waiting.first?.generationFailures == 1)
        #expect(f.grant.ended.count == 1)
        try await eventually { f.store.waiting.first?.isTimeSticker == false }
        #expect(f.resumed.speechCalls == 1 && f.resumed.prompts.count == 1)
    }

    @Test func retryLimitAndSavedSpeechSurviveRepeatedRelaunches() async throws {
        let f = Fixture()
        defer { f.cleanUp() }
        f.fresh.modelFailure = .modelTemporaryFailure
        f.resumed.modelFailure = .modelTemporaryFailure
        try await f.save()
        try await eventually { f.queue.isEmpty }
        f.phase(.background)

        for attempt in 1...2 {
            let queue = f.grant.queue()
            let relaunched = GushStore(directory: f.root, profileDefaults: f.defaults, generation: queue,
                                       makeGenerator: { f.resumed })
            #expect(relaunched.waiting.first?.generationFailures == attempt)
            relaunched.sceneChanged(to: .active, using: f.library)
            try await eventually { queue.isEmpty }
            #expect(relaunched.waiting.first?.isGenerating == (attempt == 1))
            relaunched.sceneChanged(to: .background, using: f.library)
        }
        let saved = GushStore(directory: f.root, profileDefaults: f.defaults)
        #expect(saved.waiting.first?.isTimeSticker == true)
        #expect(f.resumed.speechCalls == 0 && f.resumed.prompts.count == 2)
    }

    @Test func repeatedFailuresAreBoundedAndNeverResetThePeelTimer() async throws {
        let f = Fixture()
        defer { f.cleanUp() }
        f.fresh.speechFailure = .speechTimeout
        f.resumed.modelFailure = .modelTemporaryFailure
        try await f.save(welcome: false)
        let deadline = try #require(f.store.waiting.first?.peelAt)
        for failure in 1...2 {
            try await eventually { f.queue.isEmpty }
            #expect(f.store.waiting.first?.generationFailures == failure)
            #expect(f.store.waiting.first?.until == nil)
            #expect(f.store.waiting.first?.peelAt == deadline)
            f.phase(.background)
            f.phase(.active)
        }
        try await eventually { f.queue.isEmpty }
        #expect(f.resumed.speechCalls == 1 && f.resumed.prompts.count == 2)
        #expect(f.store.waiting.first?.isTimeSticker == true)
        #expect(f.store.waiting.first?.said == "private test transcript")
        #expect(f.store.waiting.first?.until == deadline)
        ReadyNotice.cancel(id: 1000)
    }

    @Test(arguments: [PerformanceReport.Result.deviceNotEligible, .intelligenceOff, .speechPermission,
                      .noOnDeviceSpeech, .speechEmpty, .modelFailed, .validationFailed])
    func permanentErrorsDoNotLoop(_ reason: PerformanceReport.Result) async throws {
        let f = Fixture()
        defer { f.cleanUp() }
        switch reason {
        case .deviceNotEligible, .intelligenceOff: f.fresh.unavailable = reason
        case .modelFailed, .validationFailed: f.fresh.modelFailure = reason
        default: f.fresh.speechFailure = reason
        }
        try await f.save()
        try await eventually { f.queue.isEmpty }
        #expect(f.store.waiting.first?.isTimeSticker == true)
        f.phase(.background)
        f.phase(.active)
        #expect(f.queue.isEmpty && f.resumed.prompts.isEmpty)
        #expect(f.grant.began == 1 && f.grant.ended.count == 1)
    }

    @Test func generationErrorClearsOnlyWhenTheFailedStickerRecovers() async throws {
        let f = Fixture()
        defer { f.cleanUp() }
        let journal = f.root.appending(path: "journal.json")
        let backup = f.root.appending(path: "checkpoint.json")
        // Block just the final write, after the transcript is safely on disk.
        f.fresh.duringModel = {
            do {
                try FileManager.default.moveItem(at: journal, to: backup)
                try FileManager.default.createDirectory(at: journal, withIntermediateDirectories: false)
            } catch { Issue.record(error) }
        }
        try await f.save()
        try await eventually { f.queue.isEmpty }
        let error = try #require(f.store.saveError)
        #expect(f.store.waiting.first?.isGenerating == true)
        try FileManager.default.removeItem(at: journal)
        try FileManager.default.moveItem(at: backup, to: journal)

        try await f.save(using: Generator())
        try await eventually { f.queue.isEmpty }
        #expect(f.store.saveError == error)
        f.phase(.background)
        f.phase(.active)
        try await eventually { f.queue.isEmpty }
        #expect(f.store.saveError == nil)
        #expect(f.store.waiting.allSatisfy { !$0.isGenerating })
        #expect(f.resumed.speechCalls == 0 && f.resumed.prompts.count == 1)
    }

    @Test func failedSaveReleasesBackgroundTime() async throws {
        let f = Fixture()
        defer { f.cleanUp() }
        let draft = RecordingDraft(id: UUID(), recordedAt: .now, url: f.root.appending(path: "missing.caf"))
        do {
            _ = try await f.store.keep(draft, using: f.library, generator: f.fresh)
            Issue.record("A nonexistent draft should fail validation")
        } catch is VoiceAudioError { }
        #expect(f.store.waiting.isEmpty && f.queue.isEmpty)
        #expect(f.grant.began == 1 && f.grant.ended.count == 1)
    }
}
