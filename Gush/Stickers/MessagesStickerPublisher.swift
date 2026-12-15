import ImageIO
import Metal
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
        let marker = directory.appending(path: ".original-colours-no-violet")
        let existing: Set<UUID>
        var refresh: Set<UUID>
        do {
            try RecordingLibrary.prepareLocalDirectory(directory)
            let files = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil,
                                                                     options: .skipsHiddenFiles)
            existing = Set(files.compactMap { file in
                file.pathExtension == "png" ? UUID(uuidString: file.deletingPathExtension().lastPathComponent) : nil
            })
            // An empty marker means the colour update has finished. During a large refresh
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
        let theme = StickerTheme.current
        // the toy look draws candy and chrome without Metal, so they render like the rest
        if kind.usesMetal {
            let chrome: Bool = if case .chrome = kind { true } else { false }
            let tilt = kind.restingTilt
            let first = chrome ? theme.foil : theme.candy.deep
            let second = chrome ? theme.ink : theme.candy.bright
            guard let map = await StickerArt.shared.load(kind), !Task.isCancelled else { return nil }
            return await Self.encodeMetal(map, chrome: chrome, tilt: tilt, first: first, second: second)
        } else {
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
    }

    @concurrent private static func encodeMetal(_ map: CGImage, chrome: Bool, tilt: SIMD2<Float>,
                                                first: SIMD3<Float>, second: SIMD3<Float>) async -> Data? {
        MetalMessagesSticker.render(map, chrome: chrome, tilt: tilt, first: first, second: second)
            .flatMap(MessagesPNG.encode)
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

nonisolated private enum MetalMessagesSticker {
    private struct Pipeline {
        let device: MTLDevice
        let queue: MTLCommandQueue
        let shader: MTLComputePipelineState
    }

    private static let log = Logger(subsystem: "dev.pipper.gush", category: "MessagesStickerMetal")

    private static let pipeline: Pipeline? = {
        guard let device = MTLCreateSystemDefaultDevice(), let queue = device.makeCommandQueue(),
              let function = device.makeDefaultLibrary()?.makeFunction(name: "renderMessagesSticker") else {
            log.error("Messages sticker Metal function unavailable")
            return nil
        }
        do {
            return Pipeline(device: device, queue: queue, shader: try device.makeComputePipelineState(function: function))
        } catch {
            log.error("Messages sticker pipeline: \(error.localizedDescription)")
            return nil
        }
    }()

    static func render(_ map: CGImage, chrome: Bool, tilt: SIMD2<Float>, first: SIMD3<Float>, second: SIMD3<Float>) -> CGImage? {
        guard let pipeline, map.width > 0, map.height > 0 else { return nil }
        let side = MessagesPNG.side
        let input = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: map.width, height: map.height, mipmapped: false)
        input.storageMode = .shared
        input.usage = .shaderRead
        let output = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: side, height: side, mipmapped: false)
        output.storageMode = .shared
        output.usage = .shaderWrite
        guard let texture = pipeline.device.makeTexture(descriptor: input),
              let image = pipeline.device.makeTexture(descriptor: output),
              let command = pipeline.queue.makeCommandBuffer(), let encoder = command.makeComputeCommandEncoder() else {
            log.error("Messages sticker texture or command allocation failed")
            return nil
        }
        guard let data = map.dataProvider?.data, let pixels = CFDataGetBytePtr(data) else { return nil }
        withExtendedLifetime(data) {
            texture.replace(region: MTLRegionMake2D(0, 0, map.width, map.height), mipmapLevel: 0,
                            withBytes: pixels, bytesPerRow: map.bytesPerRow)
        }

        let fit = Float(MessagesPNG.artSize) / Float(max(map.width, map.height))
        let w = Float(map.width) * fit, h = Float(map.height) * fit
        let parameters: [SIMD4<Float>] = [
            [(Float(side) - w) / 2, (Float(side) - h) / 2, w, h],
            [tilt.x, tilt.y, chrome ? 1 : 0, 0],
            [first.x, first.y, first.z, 0], [second.x, second.y, second.z, 0],
        ]
        encoder.setComputePipelineState(pipeline.shader)
        encoder.setTexture(texture, index: 0)
        encoder.setTexture(image, index: 1)
        parameters.withUnsafeBytes { bytes in
            if let address = bytes.baseAddress { encoder.setBytes(address, length: bytes.count, index: 0) }
        }
        let lanes = pipeline.shader.threadExecutionWidth
        let groups = max(1, pipeline.shader.maxTotalThreadsPerThreadgroup / lanes)
        encoder.dispatchThreads(MTLSize(width: side, height: side, depth: 1),
                                threadsPerThreadgroup: MTLSize(width: lanes, height: groups, depth: 1))
        encoder.endEncoding()
        command.commit()
        command.waitUntilCompleted()
        guard command.status == .completed else {
            log.error("Messages sticker rendering: \(command.error?.localizedDescription ?? "unknown error")")
            return nil
        }

        var bytes = Data(count: side * side * 4)
        bytes.withUnsafeMutableBytes { buffer in
            if let address = buffer.baseAddress {
                image.getBytes(address, bytesPerRow: side * 4, from: MTLRegionMake2D(0, 0, side, side), mipmapLevel: 0)
            }
        }
        guard let provider = CGDataProvider(data: bytes as CFData) else { return nil }
        return CGImage(width: side, height: side, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: side * 4,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }
}
