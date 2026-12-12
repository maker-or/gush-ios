import ImageIO
import Metal
import OSLog
import SwiftUI
import UniformTypeIdentifiers

/// The export needs the artwork and a stable file ID, never the journal entry or its audio.
struct MessagesStickerSource: Identifiable {
    let id: UUID
    let kind: StickerKind
}

@MainActor
enum MessagesStickerPublisher {
    private static let log = Logger(subsystem: "dev.pipper.gush", category: "MessagesStickers")

    static func publish(_ stickers: [MessagesStickerSource], to directory: URL?) async {
        guard let directory else { return }
        do { try RecordingLibrary.prepareLocalDirectory(directory) }
        catch {
            log.error("Could not exclude Messages artwork from backup")
            return
        }
        for sticker in stickers {
            guard !Task.isCancelled else { return }
            let file = MessagesStickerLibrary.imageURL(for: sticker.id, in: directory)
            if FileManager.default.fileExists(atPath: file.path) { continue }
            guard let png = await render(sticker.kind) else {
                log.error("Could not export sticker artwork for Messages")
                continue
            }
            guard !Task.isCancelled else { return }
            do { try MessagesStickerLibrary.write(png, id: sticker.id, in: directory) }
            catch { log.error("Could not save sticker artwork in the Messages App Group: \(error.localizedDescription, privacy: .public)") }
        }
    }

    private static func render(_ kind: StickerKind) async -> Data? {
        let theme = StickerTheme.current
        switch kind {
        case .candy, .chrome:
            let chrome: Bool = if case .chrome = kind { true } else { false }
            let tilt = kind.restingTilt
            let first = chrome ? theme.foil : theme.candy.deep
            let second = chrome ? theme.ink : theme.candy.bright
            return await Self.encodeMetal(kind, chrome: chrome, tilt: tilt, first: first, second: second)
        default:
            let frame = kind.frame
            let width = MessagesPNG.artSize * min(1, frame.width / max(1, frame.height))
            let side = CGFloat(MessagesPNG.side)
            let renderer = ImageRenderer(content: StickerView(kind: kind, width: width, shadowed: false)
                .frame(width: side, height: side))
            renderer.isOpaque = false
            renderer.scale = 1
            guard let image = renderer.cgImage else { return nil }
            return await Self.encodePNG(image)
        }
    }

    @concurrent private static func encodeMetal(_ kind: StickerKind, chrome: Bool, tilt: SIMD2<Float>,
                                                first: SIMD3<Float>, second: SIMD3<Float>) async -> Data? {
        MetalMessagesSticker.render(kind.build(), chrome: chrome, tilt: tilt, first: first, second: second)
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

    static func render(_ map: StickerMap, chrome: Bool, tilt: SIMD2<Float>, first: SIMD3<Float>, second: SIMD3<Float>) -> CGImage? {
        guard let pipeline, map.w > 0, map.h > 0 else { return nil }
        let side = MessagesPNG.side
        let input = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: map.w, height: map.h, mipmapped: false)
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
        map.pixels.withUnsafeBytes { bytes in
            if let address = bytes.baseAddress {
                texture.replace(region: MTLRegionMake2D(0, 0, map.w, map.h), mipmapLevel: 0, withBytes: address, bytesPerRow: map.w * 4)
            }
        }

        let fit = Float(MessagesPNG.artSize) / Float(max(map.w, map.h))
        let w = Float(map.w) * fit, h = Float(map.h) * fit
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
