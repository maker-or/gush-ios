import MetalKit
import OSLog
import QuartzCore
import SwiftUI

/** What drives the drawing: the exploration screen's controls, or a single play-through after a recording. */
protocol CoinMomentSource: AnyObject {
    var t: Double { get }
    var ambient: Double { get }
    var space: Bool { get }
    var shake: Bool { get }
    var paper: SIMD4<Float> { get }
    /** advance by `dt` real seconds; called once per frame */
    func tick(_ dt: Double)
}

/**
 * Draws a `CoinMomentDrawList` with Metal.
 *
 * Lines are triangle strips with round joins. Paper fills (shapes that hide
 * what's behind them) use the stencil buffer, so any outline fills correctly,
 * concave or not: a triangle fan counts winding into the low 7 stencil bits,
 * then a cover quad paints paper where the count isn't zero and clears it.
 * The column's contents are clipped to its outline with the top stencil bit.
 *
 * Shaders compile from source at launch, so the build doesn't need Xcode's
 * separate Metal toolchain.
 */
final class CoinMomentRenderer: NSObject, MTKViewDelegate {
    private let model: any CoinMomentSource
    private var queue: MTLCommandQueue?
    private var solid: MTLRenderPipelineState?
    private var stencilOnly: MTLRenderPipelineState?
    private var dsPlain: MTLDepthStencilState?
    private var dsWinding: MTLDepthStencilState?
    private var dsCover: MTLDepthStencilState?
    private var dsClipToggle: MTLDepthStencilState?
    private var dsClipped: MTLDepthStencilState?
    private var lastTime: CFTimeInterval?

    init(model: any CoinMomentSource) {
        self.model = model
    }

    func configure(_ view: MTKView) {
        guard let device = view.device else { return }
        queue = device.makeCommandQueue()
        do {
            let library = try device.makeLibrary(source: Self.shaders, options: nil)
            let vertex = library.makeFunction(name: "cm_vertex")

            func pipeline(_ fragment: String, colorWrites: Bool) throws -> MTLRenderPipelineState {
                let d = MTLRenderPipelineDescriptor()
                d.vertexFunction = vertex
                d.fragmentFunction = library.makeFunction(name: fragment)
                d.rasterSampleCount = view.sampleCount
                d.stencilAttachmentPixelFormat = view.depthStencilPixelFormat
                let c = d.colorAttachments[0]!
                c.pixelFormat = view.colorPixelFormat
                c.writeMask = colorWrites ? .all : []
                return try device.makeRenderPipelineState(descriptor: d)
            }
            solid = try pipeline("cm_solid", colorWrites: true)
            stencilOnly = try pipeline("cm_solid", colorWrites: false)
        } catch {
            Logger(subsystem: "dev.pipper.gush", category: "CoinMoment").error("Metal setup failed: \(error.localizedDescription, privacy: .public)")
        }

        func stencil(_ compare: MTLCompareFunction, pass: MTLStencilOperation, read: UInt32, write: UInt32) -> MTLStencilDescriptor {
            let s = MTLStencilDescriptor()
            s.stencilCompareFunction = compare
            s.depthStencilPassOperation = pass
            s.readMask = read
            s.writeMask = write
            return s
        }
        func depthStencil(front: MTLStencilDescriptor?, back: MTLStencilDescriptor?) -> MTLDepthStencilState? {
            let d = MTLDepthStencilDescriptor()
            d.frontFaceStencil = front
            d.backFaceStencil = back
            return device.makeDepthStencilState(descriptor: d)
        }
        dsPlain = depthStencil(front: nil, back: nil)
        // non-zero winding: +1 for one facing, -1 for the other
        dsWinding = depthStencil(
            front: stencil(.always, pass: .incrementWrap, read: 0x7F, write: 0x7F),
            back: stencil(.always, pass: .decrementWrap, read: 0x7F, write: 0x7F)
        )
        let cover = stencil(.notEqual, pass: .zero, read: 0x7F, write: 0x7F)
        dsCover = depthStencil(front: cover, back: cover)
        let toggle = stencil(.always, pass: .invert, read: 0x80, write: 0x80)
        dsClipToggle = depthStencil(front: toggle, back: toggle)
        let clipped = stencil(.equal, pass: .keep, read: 0x80, write: 0)
        dsClipped = depthStencil(front: clipped, back: clipped)
    }

    nonisolated func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    nonisolated func draw(in view: MTKView) {
        MainActor.assumeIsolated { render(view) }
    }

    private func render(_ view: MTKView) {
        let now = CACurrentMediaTime()
        let dt = min(0.05, max(0, now - (lastTime ?? now)))
        lastTime = now
        model.tick(dt)

        let size = view.drawableSize
        guard size.width > 0, size.height > 0,
              let queue, let solid, let stencilOnly,
              let pass = view.currentRenderPassDescriptor,
              let drawable = view.currentDrawable,
              let buffer = queue.makeCommandBuffer(),
              let encoder = buffer.makeRenderCommandEncoder(descriptor: pass)
        else { return }

        var scene = CoinMomentScene(
            t: model.t,
            ambient: model.ambient,
            space: model.space,
            shake: model.shake,
            paper: model.paper,
            viewSize: SIMD2(Double(size.width), Double(size.height))
        )
        scene.build()
        let list = scene.list

        if !list.verts.isEmpty, let verts = view.device?.makeBuffer(
            bytes: list.verts,
            length: list.verts.count * MemoryLayout<SIMD2<Float>>.stride,
            options: .storageModeShared
        ) {
            var uniforms = [
                SIMD2<Float>(repeating: Float(scene.scale)),
                SIMD2(Float(scene.offset.x), Float(scene.offset.y)),
                SIMD2(Float(size.width), Float(size.height)),
            ]
            encoder.setVertexBuffer(verts, offset: 0, index: 0)
            encoder.setVertexBytes(&uniforms, length: MemoryLayout<SIMD2<Float>>.stride * 3, index: 1)

            for command in list.commands {
                var color = command.color
                switch command.kind {
                case .stroke:
                    encoder.setRenderPipelineState(solid)
                    encoder.setDepthStencilState(dsPlain)
                case .clippedStroke:
                    encoder.setRenderPipelineState(solid)
                    encoder.setDepthStencilState(dsClipped)
                    encoder.setStencilReferenceValue(0x80)
                case .fillWinding:
                    encoder.setRenderPipelineState(stencilOnly)
                    encoder.setDepthStencilState(dsWinding)
                case .fillCover:
                    encoder.setRenderPipelineState(solid)
                    encoder.setDepthStencilState(dsCover)
                    encoder.setStencilReferenceValue(0)
                case .clipToggle:
                    encoder.setRenderPipelineState(stencilOnly)
                    encoder.setDepthStencilState(dsClipToggle)
                }
                encoder.setFragmentBytes(&color, length: MemoryLayout<SIMD4<Float>>.stride, index: 0)
                encoder.drawPrimitives(type: .triangle, vertexStart: command.start, vertexCount: command.count)
            }
        }

        encoder.endEncoding()
        buffer.present(drawable)
        buffer.commit()
    }

    private static let shaders = """
    #include <metal_stdlib>
    using namespace metal;

    struct Uniforms { float2 scale; float2 offset; float2 viewSize; };
    struct VOut { float4 position [[position]]; };

    // design space (origin at centre, y down) -> pixels -> clip space
    vertex VOut cm_vertex(uint vid [[vertex_id]],
                          const device float2 *verts [[buffer(0)]],
                          constant Uniforms &u [[buffer(1)]]) {
        float2 p = verts[vid] * u.scale + u.offset;
        VOut out;
        out.position = float4(p.x / u.viewSize.x * 2.0 - 1.0, 1.0 - p.y / u.viewSize.y * 2.0, 0.0, 1.0);
        return out;
    }

    fragment float4 cm_solid(VOut in [[stage_in]], constant float4 &color [[buffer(0)]]) {
        return color;
    }
    """
}

/** The Metal drawing surface, for SwiftUI. */
struct CoinMomentMetalView: UIViewRepresentable {
    let source: any CoinMomentSource

    func makeCoordinator() -> CoinMomentRenderer { CoinMomentRenderer(model: source) }

    func makeUIView(context: Context) -> MTKView {
        let view = MTKView(frame: .zero, device: MTLCreateSystemDefaultDevice())
        let paper = source.paper
        view.colorPixelFormat = .bgra8Unorm
        view.depthStencilPixelFormat = .stencil8
        view.sampleCount = 4
        view.clearColor = MTLClearColor(red: Double(paper.x), green: Double(paper.y), blue: Double(paper.z), alpha: 1)
        view.clearStencil = 0
        view.preferredFramesPerSecond = 120
        context.coordinator.configure(view)
        view.delegate = context.coordinator
        return view
    }

    func updateUIView(_ view: MTKView, context: Context) {}
}
