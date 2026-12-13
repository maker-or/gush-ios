import Synchronization

/// A small working set per material. Looking through older months should never
/// retain every path, glyph or bitmap in the journal for the life of the app.
nonisolated final class StickerCache<Key: Hashable & Sendable, Value: Sendable>: Sendable {
    private struct Storage {
        var values: [Key: Value] = [:]
        var order: [Key] = []
    }

    private let storage = Mutex(Storage())

    subscript(key: Key) -> Value? { storage.withLock { $0.values[key] } }

    func value(for key: Key, build: (Key) -> Value) -> Value {
        if let hit = self[key] { return hit }
        // Never hold the lock while tracing letters or drawing an image.
        return insert(build(key), for: key)
    }

    func insert(_ made: Value, for key: Key) -> Value {
        storage.withLock {
            if let hit = $0.values[key] { return hit }
            if $0.order.count == 48 {
                $0.values.removeValue(forKey: $0.order.removeFirst())
            }
            $0.order.append(key)
            $0.values[key] = made
            return made
        }
    }
}
