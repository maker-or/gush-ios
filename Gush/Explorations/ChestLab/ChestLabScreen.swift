#if DEBUG
import SceneKit
import SwiftUI

/**
 * The chest lab: the treasure chest as a real 3D object, big, to turn round and inspect while it
 * is refined. Drag to orbit, pinch to zoom, double-tap to reset, and a button swings the lid.
 * Launch argument `-screen chest-lab`. Debug builds only.
 *
 * The chest is the one `drawDial` draws (`SealDrawing.swift`, and Home's `ChestOutline`): its
 * front-face outlines are extruded back into depth, so from the front it reads as the same chest.
 * Same flat colours (`SealColour`), with soft light so the sides and top read.
 *
 * SceneKit, not RealityKit: `SCNShape` extrudes the 2D outlines straight into meshes (with holes
 * and bevels), so the proportions carry over exactly, and `SCNView` orbits and zooms for free.
 */
struct ChestLabScreen: View {
    /** Starts in 2D, as the chest is everywhere in the app; `-chest3d` starts in 3D. */
    @State private var show3D = ProcessInfo.processInfo.arguments.contains("-chest3d")
    @State private var lidOpen = ProcessInfo.processInfo.arguments.contains("-chestOpen")

    var body: some View {
        ZStack {
            ARGB.paper.color.ignoresSafeArea()
            // 2D: the detailed chest (ChestArt), on today's outlines
            Canvas { g, size in
                ChestArt.draw(g, centre: CGPoint(x: size.width / 2, y: size.height / 2), width: size.width * 0.6)
            }
            .ignoresSafeArea()
            .opacity(show3D ? 0 : 1)
            // 3D stays alive underneath, so switching back keeps where you'd turned it to
            ChestSceneView(lidOpen: lidOpen).ignoresSafeArea()
                .opacity(show3D ? 1 : 0)
                .allowsHitTesting(show3D)
        }
        .overlay(alignment: .top) {
            Text(show3D ? "Drag to turn · pinch to zoom · double-tap to reset" : "Flat, as the app would draw it")
                .font(.system(size: 13))
                .foregroundStyle(ARGB.ink.alpha(0.45).color)
                .padding(.top, 14)
        }
        .overlay(alignment: .bottom) { switches }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var switches: some View {
        VStack(spacing: 4) {
            Toggle("3D", isOn: $show3D)
            Toggle("Lid open", isOn: $lidOpen)
                .disabled(!show3D) // the 2D chest has no open state
        }
        .font(.system(size: 15, weight: .medium))
        .foregroundStyle(ARGB.ink.color)
        .tint(ARGB.ink.color)
        .sensoryFeedback(.selection, trigger: show3D)
        .sensoryFeedback(.selection, trigger: lidOpen)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(width: 240)
        .background(ARGB.paper.alpha(0.94).color, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(ARGB.ink.alpha(0.15).color))
        .padding(.bottom, 24)
    }
}

private struct ChestSceneView: UIViewRepresentable {
    let lidOpen: Bool

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        let built = ChestModel.scene()
        view.scene = built.scene
        view.pointOfView = built.camera
        view.backgroundColor = UIColor(ARGB.paper.color)
        view.antialiasingMode = .multisampling4X
        view.allowsCameraControl = true
        view.cameraControlConfiguration.allowsTranslation = false
        let controller = view.defaultCameraController
        controller.interactionMode = .orbitTurntable
        controller.target = SCNVector3(0, 0, 0)
        controller.inertiaEnabled = true
        controller.maximumVerticalAngle = 85
        controller.minimumVerticalAngle = -60

        let reset = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.reset))
        reset.numberOfTapsRequired = 2
        view.addGestureRecognizer(reset)

        context.coordinator.view = view
        context.coordinator.home = built.camera
        context.coordinator.lid = built.lid
        context.coordinator.open = lidOpen
        if lidOpen { built.lid.eulerAngles.x = Float(ChestModel.openAngle) }
        return view
    }

    func updateUIView(_ view: SCNView, context: Context) {
        context.coordinator.setLid(open: lidOpen)
    }

    final class Coordinator: NSObject {
        weak var view: SCNView?
        var home: SCNNode?
        var lid: SCNNode?
        var open = false

        /** Back to the starting view: a smooth move, not a jump. */
        @objc func reset() {
            guard let view, let home else { return }
            SCNTransaction.begin()
            SCNTransaction.animationDuration = 0.6
            SCNTransaction.animationTimingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            view.pointOfView = home
            view.defaultCameraController.target = SCNVector3(0, 0, 0)
            SCNTransaction.commit()
        }

        /**
         * Opening: the lid swings up and back, overshoots a touch and settles (follow-through).
         * Closing: it falls, speeding up like something heavy, then bounces once off the body.
         */
        func setLid(open newValue: Bool) {
            guard newValue != open, let lid else { return }
            open = newValue
            lid.removeAllActions()
            if open {
                let swing = SCNAction.rotateTo(x: ChestModel.openAngle, y: 0, z: 0, duration: 0.75)
                swing.timingFunction = { t in
                    let s: Float = 1.6, u = t - 1
                    return u * u * ((s + 1) * u + s) + 1
                }
                lid.runAction(swing)
            } else {
                let fall = SCNAction.rotateTo(x: 0, y: 0, z: 0, duration: 0.42)
                fall.timingFunction = { t in t * t * t }
                let up = SCNAction.rotateTo(x: -0.07, y: 0, z: 0, duration: 0.08)
                up.timingMode = .easeOut
                let down = SCNAction.rotateTo(x: 0, y: 0, z: 0, duration: 0.12)
                down.timingMode = .easeIn
                lid.runAction(.sequence([fall, up, down]))
            }
        }
    }
}

/** The chest, built from `drawDial`'s outlines. Across the front is 1 unit; up is 43/46 of that. */
private enum ChestModel {
    static let w: CGFloat = 1
    static let h: CGFloat = 43.0 / 46.0
    static let hinge: CGFloat = 0.37 // down the front, where lid meets body
    static let depth: CGFloat = 0.62 // front to back
    static let plate: CGFloat = 0.035 // the gold frame round the wood panels on the body
    static let recess: CGFloat = 0.018 // how far the wood panels sit back inside it
    static let cap: CGFloat = 0.012 // how far the lid's gold corners stand proud of its boards
    static let barrel: CGFloat = 0.028 // hinge barrel radius
    static let openAngle: CGFloat = -1.8 // about 103°, up and back

    static var hingeY: CGFloat { y(hinge) }
    static var footXs: [CGFloat] { ChestArt.feet.map { x(CGFloat($0)) } }
    static let footH: CGFloat = 0.06 // how far the feet reach below the body
    static var pivotZ: CGFloat { -depth / 2 - barrel * 0.45 }

    /** Across and down the front, 0–1 as in `drawDial`, to scene units (centred, y up). */
    static func x(_ v: CGFloat) -> CGFloat { (v - 0.5) * w }
    static func y(_ v: CGFloat) -> CGFloat { (0.5 - v) * h }

    static func poly(_ pts: [(CGFloat, CGFloat)]) -> CGPath {
        let p = CGMutablePath()
        for (i, pt) in pts.enumerated() {
            let q = CGPoint(x: x(pt.0), y: y(pt.1))
            if i == 0 { p.move(to: q) } else { p.addLine(to: q) }
        }
        p.closeSubpath()
        return p
    }

    // the outlines, exactly as drawDial has them
    static let lidFrame = poly([(0.164, 0), (0.836, 0), (1, 0.29), (0.988, hinge), (0.012, hinge), (0, 0.29)])
    static let bodyFrame = poly([(0.012, hinge), (0.988, hinge), (0.975, 0.46), (0.836, 1), (0.164, 1), (0.025, 0.46)])
    static let bodyPanel = poly([(0.181, 0.549), (0.819, 0.549), (0.752, 0.876), (0.248, 0.876)])
    /** The lid's gold corners: its frame either side of the boards, nudged outward to stand proud. */
    static func lidCorner(right: Bool) -> CGPath {
        let ex = cap / w, ey = cap / h
        let left: [(CGFloat, CGFloat)] = [(0.164 - ex * 0.6, -ey), (0.29, -ey), (0.125, hinge), (0.012 - ex, hinge), (-ex, 0.29)]
        return poly(right ? left.reversed().map { (1 - $0.0, $0.1) } : left)
    }
    static let lock: CGPath = {
        let l = 0.342, r = 0.658, t = 0.284, b = 0.609, cx = 0.085, cy = 0.088
        return poly([(l + cx, t), (r - cx, t), (r, t + cy), (r, b - cy), (r - cx, b), (l + cx, b), (l, b - cy), (l, t + cy)])
    }()
    static let keyhole: CGPath = {
        let kw = 0.08 * w
        let top = h / 2 - 0.38 * h // scene y of the keyhole's top
        let head = CGPath(ellipseIn: CGRect(x: -kw / 2, y: top - kw, width: kw, height: kw), transform: nil)
        let foot = CGMutablePath()
        foot.move(to: CGPoint(x: -kw * 0.18, y: top - kw * 0.7))
        foot.addLine(to: CGPoint(x: kw * 0.18, y: top - kw * 0.7))
        foot.addLine(to: CGPoint(x: kw * 0.42, y: top - 0.15 * h))
        foot.addLine(to: CGPoint(x: -kw * 0.42, y: top - 0.15 * h))
        foot.closeSubpath()
        return head.union(foot)
    }()

    // MARK: building

    static func material(_ c: ARGB, shine: CGFloat = 0) -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel = .blinn
        m.diffuse.contents = UIColor(c.color)
        m.specular.contents = UIColor(white: shine, alpha: 1)
        m.shininess = 0.35
        return m
    }

    static let gold = material(SealColour.chestGold, shine: 0.25)
    static let goldDeep = material(SealColour.chestGoldDeep, shine: 0.15)
    static let wood = material(SealColour.chestWood)
    /** Wood with ChestArt's planks and grain, shaped to the face it covers. */
    static func planked(_ count: Int, box: CGRect, seed: UInt64) -> SCNMaterial {
        let m = material(.white)
        m.diffuse.contents = ChestArt.woodTexture(planks: count, aspect: box.width / box.height, unitsAcross: box.width / w, seed: seed)
        m.diffuse.wrapS = .repeat
        m.diffuse.wrapT = .repeat
        return m
    }
    static let panelWood = planked(2, box: bodyPanel.boundingBox, seed: 7)
    static let lidWood = planked(3, box: lidFrame.boundingBox, seed: 3)
    static let woodLight = material(SealColour.chestWoodLight)
    static let ink = material(SealColour.chestInk)

    /** `path` pushed back into a slab `thick` deep, centred on `z`. */
    static func slab(_ path: CGPath, thick: CGFloat, z: CGFloat, chamfer: CGFloat = 0,
                     mode: SCNChamferMode = .both, _ m: SCNMaterial) -> SCNNode {
        let bezier = UIBezierPath(cgPath: path)
        bezier.flatness = 0.001
        let shape = SCNShape(path: bezier, extrusionDepth: thick)
        shape.chamferRadius = chamfer
        shape.chamferMode = mode
        shape.materials = [m]
        let node = SCNNode(geometry: shape)
        node.position.z = Float(z)
        return node
    }

    static func box(w bw: CGFloat, h bh: CGFloat, d bd: CGFloat, at p: SCNVector3, _ m: SCNMaterial, round: CGFloat = 0) -> SCNNode {
        let b = SCNBox(width: bw, height: bh, length: bd, chamferRadius: round)
        b.materials = [m]
        let node = SCNNode(geometry: b)
        node.position = p
        return node
    }

    /** The inside, dark, seen when the lid is up: a sheet just inside the opening. */
    static func inside(facingUp: Bool) -> SCNNode {
        let sheet = SCNPlane(width: w * 0.976 - 0.09, height: depth - 0.09)
        sheet.materials = [ink]
        let node = SCNNode(geometry: sheet)
        node.eulerAngles.x = Float(facingUp ? -CGFloat.pi / 2 : CGFloat.pi / 2)
        node.position.y = Float(hingeY + (facingUp ? 0.0015 : -0.0015))
        return node
    }

    static func body() -> SCNNode {
        let node = SCNNode()
        let core = depth - 2 * plate
        node.addChildNode(slab(bodyFrame, thick: core, z: 0, gold))
        // front and back: a gold frame with the wood panel set back inside it
        let frame = bodyFrame.subtracting(bodyPanel)
        let panelThick = plate - recess
        for side: CGFloat in [1, -1] {
            node.addChildNode(slab(frame, thick: plate, z: side * (core + plate) / 2, chamfer: 0.006,
                                   mode: side > 0 ? .front : .back, gold))
            node.addChildNode(slab(bodyPanel, thick: panelThick, z: side * (core + panelThick) / 2, panelWood))
            // the deep gold line along the top of the panel
            node.addChildNode(box(w: 0.62 * w, h: 0.0206, d: 0.004,
                                  at: SCNVector3(0, Float(y(0.56)), Float(side * (core / 2 + panelThick + 0.002))), goldDeep))
        }
        node.addChildNode(inside(facingUp: true))
        // feet, under the four bottom corners
        for sx in footXs {
            for side: CGFloat in [1, -1] {
                node.addChildNode(box(w: 0.17, h: footH + 0.05, d: 0.17,
                                      at: SCNVector3(Float(sx), Float(y(1) - footH + (footH + 0.05) / 2), Float(side * (depth / 2 - 0.06))),
                                      goldDeep, round: 0.018))
            }
        }
        // the seam where the lid shuts, front and back
        for side: CGFloat in [1, -1] {
            node.addChildNode(box(w: 0.976 * w, h: 0.008, d: 0.004,
                                  at: SCNVector3(0, Float(hingeY + 0.002), Float(side * (depth / 2 + 0.002))), goldDeep))
        }
        // the lock, straddling lid and band, on the front; the keyhole goes through to the ink
        let lockThick: CGFloat = 0.06
        node.addChildNode(slab(lock.subtracting(keyhole), thick: lockThick, z: depth / 2 + lockThick / 2,
                               chamfer: 0.012, mode: .front, gold))
        let hole = keyhole.boundingBox
        node.addChildNode(box(w: hole.width + 0.01, h: hole.height + 0.01, d: 0.004,
                              at: SCNVector3(Float(hole.midX), Float(hole.midY), Float(depth / 2 + 0.003)), ink))
        // hinges at the back: a barrel each, and the leaf on the body
        for hx in footXs {
            let cyl = SCNCylinder(radius: barrel, height: 0.13)
            cyl.materials = [gold]
            let b = SCNNode(geometry: cyl)
            b.eulerAngles.z = .pi / 2
            b.position = SCNVector3(Float(hx), Float(hingeY), Float(pivotZ))
            node.addChildNode(b)
            node.addChildNode(box(w: 0.11, h: 0.08, d: 0.012,
                                  at: SCNVector3(Float(hx), Float(hingeY - 0.045), Float(-depth / 2 - 0.006)), goldDeep, round: 0.003))
        }
        return node
    }

    /** The lid, inside a pivot on the hinge line, so turning the pivot swings it open. */
    static func lid() -> SCNNode {
        let pivot = SCNNode()
        pivot.position = SCNVector3(0, Float(hingeY), Float(pivotZ))
        let lid = SCNNode()
        lid.position = SCNVector3(0, Float(-hingeY), Float(-pivotZ))
        pivot.addChildNode(lid)
        // the boards run over the top, front to back; gold caps the two ends
        lid.addChildNode(slab(lidFrame, thick: depth, z: 0, chamfer: 0.004, lidWood))
        for right in [false, true] {
            lid.addChildNode(slab(lidCorner(right: right), thick: depth + 2 * cap, z: 0, chamfer: 0.006, gold))
        }
        // the light along the top board, front and back
        for side: CGFloat in [1, -1] {
            lid.addChildNode(box(w: 0.4 * w, h: 0.0206, d: 0.004,
                                 at: SCNVector3(0, Float(y(0.03)), Float(side * (depth / 2 + 0.002))), woodLight))
        }
        lid.addChildNode(inside(facingUp: false))
        for hx in footXs {
            lid.addChildNode(box(w: 0.11, h: 0.08, d: 0.012,
                                 at: SCNVector3(Float(hx), Float(hingeY + 0.045), Float(-depth / 2 - 0.006)), goldDeep, round: 0.003))
        }
        return pivot
    }

    static func scene() -> (scene: SCNScene, camera: SCNNode, lid: SCNNode) {
        let scene = SCNScene()
        scene.background.contents = UIColor(ARGB.paper.color)
        let chest = SCNNode()
        chest.addChildNode(body())
        let lidPivot = lid()
        chest.addChildNode(lidPivot)
        scene.rootNode.addChildNode(chest)

        // soft light: mostly even, so the flat colours stay true, with a key from the upper left
        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light?.type = .ambient
        ambient.light?.intensity = 620
        scene.rootNode.addChildNode(ambient)

        let key = SCNNode()
        key.light = SCNLight()
        key.light?.type = .directional
        key.light?.intensity = 520
        key.light?.castsShadow = true
        key.light?.shadowMode = .deferred
        key.light?.shadowColor = UIColor(white: 0, alpha: 0.18)
        key.light?.shadowRadius = 10
        key.light?.shadowSampleCount = 16
        key.light?.orthographicScale = 2
        key.position = SCNVector3(-1.2, 2.4, 2.6)
        key.look(at: SCNVector3(0, 0, 0))
        scene.rootNode.addChildNode(key)

        let fill = SCNNode()
        fill.light = SCNLight()
        fill.light?.type = .directional
        fill.light?.intensity = 140
        fill.position = SCNVector3(1.5, 0.4, -1)
        fill.look(at: SCNVector3(0, 0, 0))
        scene.rootNode.addChildNode(fill)

        // a floor that only catches the shadow, so the chest sits on something
        let floor = SCNFloor()
        floor.reflectivity = 0
        let catcher = SCNMaterial()
        catcher.lightingModel = .shadowOnly
        floor.materials = [catcher]
        let floorNode = SCNNode(geometry: floor)
        floorNode.position.y = Float(-h / 2 - footH)
        scene.rootNode.addChildNode(floorNode)

        // a three-quarter view from a little above, so the depth reads at once
        let camera = SCNCamera()
        camera.projectionDirection = .horizontal
        camera.fieldOfView = 34
        camera.zNear = 0.05
        camera.zFar = 50
        let cam = SCNNode()
        cam.camera = camera
        let dist: Float = 3.4, az: Float = 28 * .pi / 180, el: Float = 16 * .pi / 180
        cam.position = SCNVector3(dist * cos(el) * sin(az), dist * sin(el), dist * cos(el) * cos(az))
        cam.look(at: SCNVector3(0, 0, 0))
        scene.rootNode.addChildNode(cam)
        return (scene, cam, lidPivot)
    }
}
#endif
