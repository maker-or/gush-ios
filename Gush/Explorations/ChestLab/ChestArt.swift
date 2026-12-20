#if DEBUG
import SwiftUI

/**
 * The detailed chest, in the chest lab: today's outlines (`drawDial`), with life added. The wood
 * gets planks, grain, knots and the odd crack; small feet sit
 * under the bottom corners; the gold is softly graded, light at the top. No outlines.
 * The 3D chest uses the same plank drawing for its wood (`ChestArt.woodTexture`).
 */
nonisolated enum ChestArt {
    static let gold = SealColour.chestGold
    static let goldDeep = SealColour.chestGoldDeep
    static let goldLight = ARGB.mix(SealColour.chestGold, .white, 0.35)
    static let wood = SealColour.chestWood
    static let woodLight = SealColour.chestWoodLight
    static let woodDark = ARGB.mix(SealColour.chestWood, SealColour.chestInk, 0.45)
    static let ink = SealColour.chestInk

    /** Where the feet stand, across the front (0–1); the 3D hinges line up with them. */
    static let feet: [Double] = [0.29, 0.71]

    // MARK: wood

    /**
     * Planks across `rect`, one under another, with grain. `unit` sets line weights (the chest's
     * width); `seed` keeps the grain the same every frame.
     */
    static func planks(_ g: GraphicsContext, _ rect: CGRect, count: Int, unit: Double, seed: UInt64) {
        g.fill(Path(rect), with: Draw.vertical([ARGB.mix(wood, woodLight, 0.3), wood, ARGB.mix(wood, woodDark, 0.3)],
                                               rect.minY, rect.maxY))
        var rng = GrainRandom(seed)
        let ph = rect.height / Double(count)
        for i in 0..<count {
            let top = rect.minY + ph * Double(i)
            let plank = CGRect(x: rect.minX, y: top, width: rect.width, height: ph)
            // each plank a touch its own tone
            g.fill(Path(plank), with: .color((rng.next() > 0.5 ? woodLight.alpha(0.16) : woodDark.alpha(0.1)).color))
            // light catching the plank's top edge
            Draw.line(g, woodLight.alpha(0.7), CGPoint(x: rect.minX, y: top + unit * 0.008),
                      CGPoint(x: rect.maxX, y: top + unit * 0.008), width: unit * 0.007)
            // grain: long wavy strokes along the plank
            for _ in 0..<4 {
                let y = top + ph * (0.22 + 0.6 * rng.next())
                let x0 = rect.minX + rect.width * (rng.next() * 0.6 - 0.15)
                let len = rect.width * (0.25 + 0.45 * rng.next())
                var p = Path()
                p.move(to: CGPoint(x: x0, y: y))
                let segs = 4
                for s in 1...segs {
                    let x = x0 + len * Double(s) / Double(segs)
                    let bow = (s % 2 == 0 ? 1.0 : -1.0) * ph * 0.05
                    p.addQuadCurve(to: CGPoint(x: x, y: y + ph * 0.03 * (rng.next() - 0.5)),
                                   control: CGPoint(x: x - len / Double(segs) / 2, y: y + bow))
                }
                g.stroke(p, with: .color(woodDark.alpha(0.5).color),
                         style: StrokeStyle(lineWidth: unit * 0.0055, lineCap: .round))
            }
            // now and then a knot, or a crack like a little lightning mark
            let pick = rng.next()
            let cx = rect.minX + rect.width * (0.15 + 0.7 * rng.next())
            let cy = top + ph * (0.35 + 0.3 * rng.next())
            if pick < 0.4 {
                let kw = unit * 0.045, kh = unit * 0.018
                g.stroke(Path(ellipseIn: CGRect(x: cx - kw / 2, y: cy - kh / 2, width: kw, height: kh)),
                         with: .color(woodDark.alpha(0.6).color), lineWidth: unit * 0.006)
                g.fill(Path(ellipseIn: CGRect(x: cx - kw * 0.18, y: cy - kh * 0.2, width: kw * 0.36, height: kh * 0.4)),
                       with: .color(woodDark.alpha(0.7).color))
            } else if pick < 0.8 {
                let s = unit * 0.035
                var c = Path()
                c.move(to: CGPoint(x: cx - s, y: cy + s * 0.15))
                c.addLine(to: CGPoint(x: cx - s * 0.1, y: cy - s * 0.2))
                c.addLine(to: CGPoint(x: cx + s * 0.05, y: cy + s * 0.25))
                c.addLine(to: CGPoint(x: cx + s, y: cy - s * 0.1))
                g.stroke(c, with: .color(woodDark.alpha(0.85).color),
                         style: StrokeStyle(lineWidth: unit * 0.007, lineCap: .round, lineJoin: .round))
            }
            // the seam to the next plank
            if i < count - 1 {
                Draw.line(g, ink.alpha(0.55), CGPoint(x: rect.minX, y: top + ph), CGPoint(x: rect.maxX, y: top + ph),
                          width: unit * 0.012)
            }
        }
    }

    /** A wood texture for the 3D chest: `planks` across an image shaped like the face it covers. */
    @MainActor static func woodTexture(planks count: Int, aspect: Double, unitsAcross: Double, seed: UInt64) -> UIImage? {
        let w = 1024.0, h = w / aspect
        let canvas = Canvas { g, size in
            planks(g, CGRect(origin: .zero, size: size), count: count, unit: size.width / unitsAcross, seed: seed)
        }
        .frame(width: w, height: h)
        let renderer = ImageRenderer(content: canvas)
        renderer.scale = 1
        return renderer.uiImage
    }

    // MARK: the chest

    /** The whole chest, `cw` wide, centred on `centre`. */
    static func draw(_ g: GraphicsContext, centre: CGPoint, width cw: Double) {
        let ch = cw * 43 / 46
        let o = CGPoint(x: centre.x - cw / 2, y: centre.y - ch / 2)
        let hinge = 0.37
        let r = cw * 0.0294 // drawDial's rounding, at this size
        func pt(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: o.x + x * cw, y: o.y + y * ch) }
        func poly(_ list: [(Double, Double)]) -> Path {
            var p = Path()
            for (i, q) in list.enumerated() { if i == 0 { p.move(to: pt(q.0, q.1)) } else { p.addLine(to: pt(q.0, q.1)) } }
            p.closeSubpath()
            return p
        }
        func fill(_ p: Path, _ shading: GraphicsContext.Shading, _ round: Double) {
            g.fill(p, with: shading)
            g.stroke(p, with: shading, style: StrokeStyle(lineWidth: round, lineJoin: .round))
        }
        let lidFrame = poly([(0.164, 0), (0.836, 0), (1, 0.29), (0.988, hinge), (0.012, hinge), (0, 0.29)])
        let lidBoards = poly([(0.29, 0), (0.71, 0), (0.875, 0.366), (0.125, 0.366)])
        let bodyFrame = poly([(0.012, hinge), (0.988, hinge), (0.975, 0.46), (0.836, 1), (0.164, 1), (0.025, 0.46)])
        let bodyPanel = poly([(0.181, 0.549), (0.819, 0.549), (0.752, 0.876), (0.248, 0.876)])
        let whole = bodyFrame.union(lidFrame)

        // feet, under the bottom corners, behind the body
        for (l, rr) in [(0.17, 0.41), (0.59, 0.83)] {
            let foot = Path(roundedRect: CGRect(x: o.x + l * cw, y: o.y + 0.9 * ch, width: (rr - l) * cw, height: 0.16 * ch),
                            cornerRadius: r * 1.2)
            g.fill(foot, with: Draw.vertical([(0, goldLight), (0.55, gold), (1, goldDeep)], o.y + 0.9 * ch, o.y + 1.06 * ch))
            Draw.line(Draw.clipped(g, foot), goldDeep, pt(l, 1.0), pt(rr, 1.0), width: r * 0.5)
        }

        // the body: graded gold, the planked panel set into it
        fill(bodyFrame, Draw.vertical([(0, gold), (0.6, gold), (1, ARGB.mix(gold, goldDeep, 0.6))], o.y + hinge * ch, o.y + ch), r * 2)
        let panelBox = CGRect(x: o.x + 0.181 * cw, y: o.y + 0.549 * ch, width: 0.638 * cw, height: 0.327 * ch)
        planks(Draw.clipped(g, bodyPanel), panelBox, count: 2, unit: cw, seed: 7)
        g.stroke(bodyPanel, with: .color(SealColour.chestWood.color), lineWidth: r * 0.6)
        // the gold casts a little shadow onto the top of the panel
        Draw.clipped(g, bodyPanel).fill(Path(CGRect(x: panelBox.minX, y: panelBox.minY, width: panelBox.width, height: 0.06 * ch)),
                                        with: Draw.vertical([woodDark.alpha(0.55), woodDark.alpha(0)], panelBox.minY, panelBox.minY + 0.06 * ch))
        Draw.line(g, goldDeep, pt(0.19, 0.56), pt(0.81, 0.56), width: r * 0.7)

        // the lid: graded gold, lightest at the top, the planked boards over it
        fill(lidFrame, Draw.vertical([(0, goldLight), (0.45, gold), (1, ARGB.mix(gold, goldDeep, 0.35))], o.y, o.y + hinge * ch), r * 2)
        let boardsBox = CGRect(x: o.x + 0.125 * cw, y: o.y, width: 0.75 * cw, height: 0.366 * ch)
        let boards = Draw.clipped(g, lidBoards)
        planks(boards, boardsBox, count: 3, unit: cw, seed: 3)
        g.stroke(lidBoards, with: .color(SealColour.chestWood.color), lineWidth: r * 0.6)
        // the lid rounds away underneath: a little darker towards the hinge
        boards.fill(Path(boardsBox), with: Draw.vertical([(0, woodDark.alpha(0)), (0.6, woodDark.alpha(0)), (1, woodDark.alpha(0.35))],
                                                         boardsBox.minY, boardsBox.maxY))
        Draw.line(g, woodLight, pt(0.3, 0.03), pt(0.7, 0.03), width: r * 0.7)

        // the seam where the lid shuts onto the body
        Draw.line(Draw.clipped(g, whole), goldDeep, pt(0, hinge), pt(1, hinge), width: r * 0.55)

        // the lock: graded, a shadow under it, a glint on its top edge
        let lt = 0.342, lr = 0.658, top = 0.284, bot = 0.609, cx = 0.085, cy = 0.088
        let lockPts = [(lt + cx, top), (lr - cx, top), (lr, top + cy), (lr, bot - cy), (lr - cx, bot), (lt + cx, bot), (lt, bot - cy), (lt, top + cy)]
        g.fill(poly(lockPts.map { ($0.0, $0.1 + 0.025) }), with: .color(ink.alpha(0.18).color))
        let lock = poly(lockPts)
        fill(lock, Draw.vertical([(0, goldLight), (0.4, gold), (1, ARGB.mix(gold, goldDeep, 0.5))], o.y + top * ch, o.y + bot * ch), r)
        Draw.line(g, goldDeep, pt(lt + cx, bot), pt(lr - cx, bot), width: r * 0.8)
        Draw.line(g, ARGB.white.alpha(0.55), pt(lt + cx + 0.01, top + 0.03), pt(lr - cx - 0.03, top + 0.03), width: r * 0.55, cap: .round)
        let kw = cw * 0.08
        let kx = centre.x
        let ky = o.y + ch * 0.38
        let keyInk = ink.alpha(0.85)
        Draw.circle(g, keyInk, kw / 2, CGPoint(x: kx, y: ky + kw / 2))
        var foot = Path()
        foot.move(to: CGPoint(x: kx - kw * 0.18, y: ky + kw * 0.7))
        foot.addLine(to: CGPoint(x: kx + kw * 0.18, y: ky + kw * 0.7))
        foot.addLine(to: CGPoint(x: kx + kw * 0.42, y: ky + ch * 0.15))
        foot.addLine(to: CGPoint(x: kx - kw * 0.42, y: ky + ch * 0.15))
        foot.closeSubpath()
        g.fill(foot, with: .color(keyInk.color))
    }
}

/** Random but repeatable, so the grain comes out the same every time. */
nonisolated struct GrainRandom {
    private var state: UInt64
    init(_ seed: UInt64) { state = seed &* 0x9E37_79B9_7F4A_7C15 | 1 }
    mutating func next() -> Double {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return Double(state >> 11) / Double(1 << 53)
    }
}
#endif
