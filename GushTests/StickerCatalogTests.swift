import Foundation
import StickerLabCore
import Testing
@testable import Gush

@MainActor
struct StickerCatalogTests {
    @Test func everyCatalogChoiceKeepsItsOwnArtworkThroughASave() throws {
        #expect(Set(Catalog.styles.map(\.material)) == [.crayon, .knit, .pastel])
        for style in Catalog.styles {
            let pick = StickerPick(stickerID: style.id, text: "small|win", description: "")
            let kind = StickerGeneration.kind(for: pick)
            #expect(kind.material == style.material)
            let data = try JSONEncoder().encode(kind)
            #expect(try JSONDecoder().decode(StickerKind.self, from: data) == kind)
        }
    }

    @Test func oldJournalKeepsWordsRecordingAndPlacementWhenAnotherStickerIsPeeled() async throws {
        let root = URL.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let suite = "Gush.catalog.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer {
            defaults.removePersistentDomain(forName: suite)
            try? FileManager.default.removeItem(at: root)
        }
        let designs = ["candy", "chrome", "label", "diecut", "pixel", "disc", "badge", "collage", "texts", "arcade"]
        let now = Date.now
        let audio = UUID()
        var entries: [[String: Any]] = []
        for (index, name) in designs.enumerated() {
            let recording = VoiceRecording(id: index == 0 ? audio : UUID(), recordedAt: now, duration: 4)
            let slot = DaySlot(id: 1000 + index, kind: .crayon("placeholder"), moment: "today",
                               state: index == 1 ? .waiting(until: .distantPast) : .open(at: "1 pm"),
                               said: "one quiet walk", recording: recording)
            let data = try JSONEncoder().encode(slot)
            var object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
            object["kind"] = [name: name == "chrome" ? ["block": "quiet", "script": "walk"] : ["_0": "quiet|walk"]]
            object["styleMaterial"] = name
            entries.append(object)
        }
        let placement = Placed(center: CGPoint(x: 70, y: 140), width: 100, date: now)
        let placements = try JSONSerialization.jsonObject(with: JSONEncoder().encode([1000: placement]))
        let journal: [String: Any] = ["entries": entries, "placements": placements]
        let url = root.appending(path: "journal.json")
        try JSONSerialization.data(withJSONObject: journal).write(to: url)

        let store = GushStore(directory: root, profileDefaults: defaults)
        #expect(store.saveError == nil)
        #expect(store.waiting.map(\.kind) == [.knit("quiet|walk")])
        #expect(store.messagesStickers.count == designs.count - 1)
        await store.stick(1001, at: CGPoint(x: 110, y: 210), width: 140)
        let saved = GushStore(directory: root, profileDefaults: defaults)
        #expect(saved.waiting.isEmpty)
        #expect(saved.messagesStickers.count == designs.count)
        #expect(saved.placed[1000]?.center == placement.center)
        #expect(saved.placed[1001]?.width == 140)
        let moments = saved.opened(on: now).filter { $0.id >= 1000 }
        #expect(moments.count == designs.count)
        #expect(moments.allSatisfy { StickerName.words($0.kind) == "quiet walk" && $0.said == "one quiet walk" })
        #expect(moments.first { $0.id == 1000 }?.recording?.id == audio)
        let encoded = try String(contentsOf: url, encoding: .utf8)
        for name in designs { #expect(!encoded.contains("\"\(name)\"")) }
    }
}
