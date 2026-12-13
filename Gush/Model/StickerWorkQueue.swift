import SwiftUI
import UIKit

/// UIKit grants time to the app as a whole. Share one assertion across overlapping
/// saves and the serial sticker queue, and release it even if a model call is slow
/// to observe cancellation.
@MainActor
final class StickerWorkQueue {
    typealias Expiration = @MainActor @Sendable () -> Void
    private let begin: (@escaping Expiration) -> UIBackgroundTaskIdentifier
    private let end: (UIBackgroundTaskIdentifier) -> Void
    private var assertion = UIBackgroundTaskIdentifier.invalid
    private var saving = 0
    private var phase = ScenePhase.inactive
    private var last: Task<Void, Never>?
    private var submitted: [Int: Task<Void, Never>] = [:]
    private var retries: [Int: Task<Void, Never>] = [:]

    init(begin: @escaping (@escaping Expiration) -> UIBackgroundTaskIdentifier = {
        UIApplication.shared.beginBackgroundTask(withName: "Finish sticker", expirationHandler: $0)
    }, end: @escaping (UIBackgroundTaskIdentifier) -> Void = { UIApplication.shared.endBackgroundTask($0) }) {
        self.begin = begin
        self.end = end
    }

    var isActive: Bool { phase == .active }
    var isBackground: Bool { phase == .background }
    var isEmpty: Bool { submitted.isEmpty }

    func update(_ phase: ScenePhase) {
        self.phase = phase
        if phase == .background {
            for retry in retries.values { retry.cancel() }
            retries.removeAll()
            if assertion == .invalid { interrupt() }
        } else if phase == .active, saving > 0 || !submitted.isEmpty {
            protectWork()
        }
    }

    func beginSave() {
        saving += 1
        protectWork()
    }

    func endSave() {
        saving -= 1
        releaseIfIdle()
    }

    func enqueue(id: Int, timing: StickerRequestTimer, resume: @escaping @MainActor () -> Void,
                 operation: @escaping @MainActor () async -> Void) {
        guard submitted[id] == nil, retries[id] == nil, phase != .background || assertion != .invalid else { return }
        protectWork()
        let previous = last
        let queued = previous == nil ? nil : ContinuousClock.now
        let task = Task {
            await previous?.value
            if let queued { timing.add(.queueWait, milliseconds: Performance.finish(.queueWait, since: queued)) }
            if !Task.isCancelled { await AppPower.waitUntilCool(for: timing) }
            if Task.isCancelled {
                timing.complete(.interrupted)
            } else {
                await operation()
            }
            submitted[id] = nil
            if submitted.isEmpty { last = nil }
            // An activation can arrive while the old, cancelled task is unwinding.
            if Task.isCancelled && isActive { resume() }
            releaseIfIdle()
        }
        submitted[id] = task
        last = task
    }

    /// Foreground backoff never blocks the next recording or holds background time.
    func retry(id: Int, after delay: Duration, resume: @escaping @MainActor () -> Void) {
        guard isActive, retries[id] == nil else { return }
        retries[id] = Task {
            do { try await Task.sleep(for: delay) } catch { return }
            guard !Task.isCancelled else { return }
            retries[id] = nil
            if isActive { resume() }
        }
    }

    private func protectWork() {
        guard assertion == .invalid, phase != .background else { return }
        assertion = begin { [weak self] in self?.interrupt() }
    }

    private func interrupt() {
        for task in submitted.values { task.cancel() }
        release()
    }

    private func releaseIfIdle() {
        if saving == 0 && submitted.isEmpty { release() }
    }

    private func release() {
        guard assertion != .invalid else { return }
        let id = assertion
        assertion = .invalid
        end(id)
    }
}
