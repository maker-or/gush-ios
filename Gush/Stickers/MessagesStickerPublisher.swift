import ImageIO
import OSLog
import SwiftUI
import UniformTypeIdentifiers

/// The export needs the artwork and a stable file ID, never the journal entry or its audio.
nonisolated struct MessagesStickerSource: Identifiable, Sendable {
    let id: UUID
    let kind: StickerKind
}

@MainActor
enum MessagesStickerPublisher {
    private nonisolated static let log = Logger(subsystem: "dev.pipper.gush", category: "MessagesStickers")

    private static let exports = SerialWork()

    static func publish(_ stickers: [MessagesStickerSource], to directory: URL?) async {
        // A cancelled refresh must finish its checkpoint before the next one reads it.
        await exports.run { await write(stickers, to: directory) }
    }

    /// Listing, checking and writing the App Group files can involve years of stickers.
    /// Only the small SwiftUI image render needs to hop back to the main actor.
    @concurrent private static func write(_ stickers: [MessagesStickerSource], to directory: URL?) async {
        guard let directory, !stickers.isEmpty, !Task.isCancelled else { return }
        let marker = directory.appending(path: ".crayon-knit-pastel-v1")
        let existing: Set<UUID>
        var refresh: Set<UUID>
        do {
            try RecordingLibrary.prepareLocalDirectory(directory)
            let files = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil,
                                                                     options: .skipsHiddenFiles)
            existing = Set(files.compactMap { file in
                file.pathExtension == "png" ? UUID(uuidString: file.deletingPathExtension().lastPathComponent) : nil
            })
            // An empty marker means the artwork update has finished. During a large refresh
            // checkpoint the remaining IDs so interruptions don't restart the whole library.
            if let data = try? Data(contentsOf: marker),
               let remaining = data.isEmpty ? [] : try? JSONDecoder().decode(Set<UUID>.self, from: data) {
                refresh = remaining
            } else {
                refresh = existing.intersection(stickers.map(\.id))
                try checkpoint(refresh, at: marker)
            }
        } catch {
            log.error("Could not prepare Messages artwork: \(error.localizedDescription, privacy: .public)")
            return
        }

        var unsaved = 0
        defer {
            if unsaved > 0 {
                do { try checkpoint(refresh, at: marker) }
                catch { log.error("Could not save Messages export progress") }
            }
        }
        for sticker in stickers where !existing.contains(sticker.id) || refresh.contains(sticker.id) {
            guard !Task.isCancelled else { return }
            let file = MessagesStickerLibrary.imageURL(for: sticker.id, in: directory)
            let created = refresh.contains(sticker.id) ? try? file.resourceValues(forKeys: [.creationDateKey]).creationDate : nil
            let start = ContinuousClock.now
            let png = await render(sticker.kind)
            guard !Task.isCancelled else { return }
            Performance.finish(.messagesRender, since: start, failed: png == nil)
            guard let png else {
                log.error("Could not export sticker artwork for Messages")
                continue
            }
            do {
                try MessagesStickerLibrary.write(png, id: sticker.id, in: directory)
                if let created {
                    try FileManager.default.setAttributes([.creationDate: created], ofItemAtPath: file.path)
                }
                if refresh.remove(sticker.id) != nil {
                    unsaved += 1
                    if unsaved >= 12 {
                        try checkpoint(refresh, at: marker)
                        unsaved = 0
                    }
                }
            } catch {
                log.error("Could not save Messages artwork: \(error.localizedDescription, privacy: .public)")
            }
        }
    }

    private nonisolated static func checkpoint(_ remaining: Set<UUID>, at marker: URL) throws {
        let data = remaining.isEmpty ? Data() : try JSONEncoder().encode(remaining)
        try data.write(to: marker, options: .atomic)
    }

    private static func render(_ kind: StickerKind) async -> Data? {
        await StickerArt.shared.prepare(kind)
        guard !Task.isCancelled else { return nil }
        let width = MessagesPNG.artSize * min(1, StickerArt.shared.aspect(kind))
        let side = CGFloat(MessagesPNG.side)
        let renderer = ImageRenderer(content: StickerView(kind: kind, width: width, shadowed: false)
            .frame(width: side, height: side))
        renderer.isOpaque = false
        renderer.scale = 1
        guard let image = renderer.cgImage else { return nil }
        return await Self.encodePNG(image)
    }

    @concurrent private static func encodePNG(_ image: CGImage) async -> Data? {
        MessagesPNG.encode(image)
    }
}

nonisolated private enum MessagesPNG {
    static let side = 384
    static let artSize: CGFloat = 360

    static func encode(_ image: CGImage) -> Data? {
        func png(_ image: CGImage) -> Data? {
            let data = NSMutableData()
            guard let destination = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil) else { return nil }
            CGImageDestinationAddImage(destination, image, nil)
            return CGImageDestinationFinalize(destination) ? data as Data : nil
        }
        if let data = png(image), data.count <= MessagesStickerLibrary.maxBytes { return data }
        // A 300px square stays within Messages' limit even with a noisy material.
        let smaller = 300
        guard let context = CGContext(data: nil, width: smaller, height: smaller, bitsPerComponent: 8,
                                      bytesPerRow: smaller * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        context.interpolationQuality = .high
        context.draw(image, in: CGRect(x: 0, y: 0, width: smaller, height: smaller))
        return context.makeImage().flatMap(png)
    }
}
