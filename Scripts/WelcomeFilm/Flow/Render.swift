import Metal
import Foundation

// A frame packet contains only path geometry and shader controls. The only
// texture is an alpha atlas of the two lines of Baskerville in the coda.
let gpu = MTLCreateSystemDefaultDevice()!
let queue = gpu.makeCommandQueue()!
let code = try String(contentsOfFile: "Flow.metal", encoding: .utf8)
let program = try gpu.makeLibrary(source: code, options: nil)
let kernel = try gpu.makeComputePipelineState(function: program.makeFunction(name: "paint")!)
let w = Int(CommandLine.arguments[1])!
let h = Int(CommandLine.arguments[2])!
let packet = Int(CommandLine.arguments[3])!
let atlasBytes = try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[4]))
let atlas = atlasBytes.withUnsafeBytes { gpu.makeBuffer(bytes: $0.baseAddress!, length: $0.count, options: .storageModeShared)! }
let output = gpu.makeBuffer(length: w*h*4, options: .storageModeShared)!
let paths = gpu.makeBuffer(length: packet, options: .storageModeShared)!
let input = FileHandle.standardInput
while true {
    var received = 0
    while received < packet {
        let chunk = try input.read(upToCount: packet - received) ?? Data()
        if chunk.isEmpty { exit(received == 0 ? 0 : 1) }
        chunk.copyBytes(to: paths.contents().advanced(by: received).assumingMemoryBound(to: UInt8.self), count: chunk.count)
        received += chunk.count
    }
    try autoreleasepool {
        let command = queue.makeCommandBuffer()!
        let encoder = command.makeComputeCommandEncoder()!
        encoder.setComputePipelineState(kernel)
        encoder.setBuffer(paths, offset: 0, index: 0)
        encoder.setBuffer(output, offset: 0, index: 1)
        encoder.setBuffer(atlas, offset: 0, index: 2)
        encoder.dispatchThreads(MTLSize(width: w, height: h, depth: 1),
                                threadsPerThreadgroup: MTLSize(width: 16, height: 16, depth: 1))
        encoder.endEncoding()
        command.commit()
        command.waitUntilCompleted()
        if let error = command.error { throw error }
        try FileHandle.standardOutput.write(contentsOf: Data(bytesNoCopy: output.contents(), count: output.length, deallocator: .none))
    }
}
