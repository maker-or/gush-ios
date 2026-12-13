/// Run one asynchronous operation at a time across suspension points, in arrival
/// order. Each independent resource owns its own queue. Waiting never blocks a thread.
@MainActor
final class SerialWork {
    private var busy = false
    private var waiting: [CheckedContinuation<Void, Never>] = []

    func run<T>(_ operation: @MainActor () async throws -> T) async rethrows -> T {
        if busy { await withCheckedContinuation { waiting.append($0) } }
        busy = true
        defer {
            if waiting.isEmpty { busy = false } else { waiting.removeFirst().resume() }
        }
        return try await operation()
    }
}
