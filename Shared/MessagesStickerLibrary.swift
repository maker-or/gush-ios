import Foundation

/// Only exported PNGs live in this App Group. The journal and audio stay in Gush's own container.
nonisolated enum MessagesStickerLibrary {
    static let appGroup = "group.dev.pipper.gush.stickers"
    static let maxBytes = 500_000

    static var directory: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup)?
            .appending(path: "MessagesStickers", directoryHint: .isDirectory)
    }

    static func imageURL(for id: UUID, in directory: URL) -> URL {
        directory.appending(path: "\(id.uuidString).png")
    }

    static func files(in directory: URL) -> [URL] {
        let keys: Set<URLResourceKey> = [.isRegularFileKey, .fileSizeKey, .creationDateKey]
        let urls = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: Array(keys),
                                                                  options: .skipsHiddenFiles)) ?? []
        let stickers: [(url: URL, date: Date)] = urls.compactMap { url in
            guard url.pathExtension == "png", UUID(uuidString: url.deletingPathExtension().lastPathComponent) != nil,
                  let values = try? url.resourceValues(forKeys: keys), values.isRegularFile == true,
                  let size = values.fileSize, size > 0, size <= maxBytes else { return nil }
            return (url, values.creationDate ?? .distantPast)
        }
        return stickers.sorted { $0.date == $1.date ? $0.url.lastPathComponent < $1.url.lastPathComponent : $0.date > $1.date }
            .map(\.url)
    }

    static func write(_ png: Data, id: UUID, in directory: URL) throws {
        guard !png.isEmpty, png.count <= maxBytes else { throw CocoaError(.fileWriteUnknown) }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try png.write(to: imageURL(for: id, in: directory), options: .atomic)
    }
}
