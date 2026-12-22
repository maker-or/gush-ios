import SwiftUI

/// Chest-local coordinates are thousandths of the width. The hinge stays on the back rim.
nonisolated struct ChestRenderer {
    let pose: ChestMotion.Pose
    let time: Double
    let flat: Bool
    private let sy, cy, sp, cp, sa, ca: Double
    private let gold = ARGB(0xffff_c900), deep = ARGB(0xffdb_9e00), light = ARGB(0xffff_dc59)

    init(_ pose: ChestMotion.Pose, time: Double, flat: Bool = false) {
        self.pose = pose
        self.time = time
        self.flat = flat
        let pitch = pose.travel * Double.pi / 16
        let yaw = pitch + pose.yaw
        sy = sin(yaw)
        cy = cos(yaw)
        sp = sin(pitch)
        cp = cos(pitch)
        sa = sin(pose.lid)
        ca = cos(pose.lid)
    }

    private func project(_ x: Double, _ y: Double, _ z: Double, _ lid: Bool = false) -> CGPoint {
        if flat { return CGPoint(x: x - 500, y: y - 467) }
        let dx = x - 500
        let dy = lid ? (y - 346) * ca - (z + 310) * sa - 121 : y - 467
        let dz = lid ? (y - 346) * sa + (z + 310) * ca - 310 : z
        let depth = sy * dx + cy * dz
        let k = 3400 / (3400 - cp * depth + sp * dy)
        return CGPoint(x: (cy * dx - sy * dz) * k, y: (cp * dy + sp * depth) * k)
    }

    private func polygon(_ points: [CGPoint]) -> Path {
        var p = Path()
        p.addLines(points)
        p.closeSubpath()
        return p
    }

    private func plane(_ x: Double, _ y: Double, _ depth: Double, lid: Bool) -> [CGPoint] {
        [
            project(x, y, depth, lid), project(x, y, -depth, lid),
            project(1000 - x, y, -depth, lid), project(1000 - x, y, depth, lid),
        ]
    }

    /** the chest's width on Home, where the full-screen chest flies from */
    static let homeWidth = 34.0
    static let dial = ChestRenderer(.init(), time: 0, flat: true)

    // The same outlines also clip the sweep of light after the countdown appears.
    private static let upper: Outline = [(164, 0), (836, 0), (1000, 271), (988, 346), (12, 346), (0, 271)]
    private static let lower: Outline = [(12, 346), (988, 346), (975, 430), (836, 935), (164, 935), (25, 430)]

    func draw(_ context: GraphicsContext, width: Double, crestScale: Double = 1, glint: Double = -1,
              shadowOffset: CGSize = .zero) {
        var g = context
        g.scaleBy(x: width / 1000, y: width / 1000)
        let sx = 1 - 0.62 * pose.squash
        if !flat {
            shadow(g, sx: sx, scale: width / 1000)
            g.translateBy(x: 0, y: 525 - 155 * pose.jump)
            g.scaleBy(x: sx, y: 1 + pose.squash)
            g.translateBy(x: 0, y: -525)
        }
        for x in [290.0, 710] {
            if flat {
                g.fill(
                    Path(roundedRect: CGRect(x: x - 620, y: 374, width: 240, height: 150), cornerRadius: 35),
                    with: Draw.vertical([gold, deep], 374, 524))
            } else {
                for z in [-235.0, 235] {
                    let foot = [(x - 85, 885.0), (x + 85, 885), (x + 85, 991), (x - 85, 991)]
                    extrude(g, foot, front: z + 85, back: z - 85, face: [deep, gold, deep])
                }
            }
        }
        let behind = 3400 * sp <= 121 || pose.lid > pose.travel * Double.pi / 16
        if behind { lid(g) }
        extrude(
            g, Self.lower,
            face: [gold, gold, ARGB(0xffe9_ab00)])
        wood(g, [(181, 513), (819, 513), (752, 819), (248, 819)], count: 2)
        if pose.lid > 0.02 { cavity(g, lid: false) }
        let mouth = plane(12, 346, 310, lid: false)
        let center = CGPoint(x: mouth.map(\.x).reduce(0, +) / 4, y: mouth.map(\.y).reduce(0, +) / 4)
        if pose.lid > 0.15 {
            let a = pose.glow * CM.clamp01((pose.lid - 0.15) / 0.55)
            let c = CGPoint(x: center.x + sin(time * 1.4) * 5.4, y: center.y - 60)
            let radius = abs(mouth[3].x - mouth[0].x) * 0.56
            Draw.circle(
                g,
                Draw.radial(
                    [ARGB(0xffff_e07a).alpha(a * 0.22), ARGB(0xffff_bd38).alpha(a * 0.11), .clear],
                    center: c, radius: radius), radius, c)
        }
        if !behind { lid(g) }
        if pose.glow > 0 && pose.lid < 0.2 {
            let a = pose.glow * (1 - pose.lid / 0.2) * 2.4
            Draw.line(g, ARGB(0xffff_af19).alpha(a), mouth[0], mouth[3], width: 32)
            Draw.line(g, ARGB(0xffff_f6ad).alpha(a), mouth[0], mouth[3], width: 10)
        }
        if pose.rise > 0.01 && pose.rise < 0.24 {
            func lip(_ i: Int, _ j: Int) -> CGPoint {
                CGPoint(x: mouth[i].x * 0.88 + mouth[j].x * 0.12, y: mouth[i].y * 0.88 + mouth[j].y * 0.12)
            }
            let clip = polygon([lip(0, 1), lip(3, 2), CGPoint(x: 900, y: -1200), CGPoint(x: -900, y: -1200)])
            var card = Draw.clipped(g, clip)
            card.translateBy(x: center.x, y: center.y + 190 - pose.rise * 640)
            ChestCard.draw(card, width: 540 * (0.42 + 0.58 * pose.rise), rise: pose.rise)
        }
        if flat, (0...1).contains(glint) {
            var silhouette = polygon(Self.upper.map { project($0.0, $0.1, 310) })
            silhouette.addPath(polygon(Self.lower.map { project($0.0, $0.1, 310) }))
            let x = -800 + glint * 1600
            Draw.line(Draw.clipped(g, silhouette), ARGB.white.alpha(0.55),
                      CGPoint(x: x, y: 468), CGPoint(x: x + 350, y: -467), width: 120)
        }
        if crestScale > 0 { crest(g, width: width, scale: crestScale, shadowOffset: shadowOffset) }
    }

    private func shadow(_ g: GraphicsContext, sx: Double, scale: Double) {
        let h = pose.jump
        let area = (1 - h * 0.30) * (1 - pose.squash * 0.22)
        func pad(
            _ half: Double, _ depth: Double, _ factor: Double, _ color: ARGB,
            _ alpha: Double, _ blur: Double, _ offset: Double
        ) {
            let f = area * factor
            let points = plane(500 - half * sx * f, 991, depth * f, lid: false)
            var c = g
            c.translateBy(x: h * 24, y: h * 18 + offset)
            c.addFilter(.blur(radius: blur * scale))
            c.fill(ChestCard.rounded(points, radius: 40 * f), with: .color(color.alpha(alpha * (1 - h * 0.44)).color))
        }
        pad(350, 315, 1.12 + h * 0.08, ARGB(0xffa8_5518), 0.20, 58 + h * 36, 12)
        pad(325, 295, 1 - h * 0.04, ARGB(0xff3f_1b02), 0.24, 34 + h * 24, 6)
        let a = max(0, 1 - h * 1.85)
        guard a > 0.01 else { return }
        for x in [290.0, 710] {
            for z in [-235.0, 235] {
                let pt = project(500 + (x - 500) * sx, 991, z)
                var c = g
                c.translateBy(x: pt.x, y: pt.y + 2)
                let spread = 1 + max(0, -pose.squash) * 0.35
                c.scaleBy(x: 112 * sx * spread, y: max(8, 108 * sp * spread))
                Draw.circle(
                    c,
                    Draw.radial(
                        [ARGB(0xff38_1700).alpha(0.34 * a), ARGB(0xff52_2300).alpha(0.14 * a), .clear],
                        center: .zero, radius: 1), 1, .zero)
            }
        }
    }

    private func lid(_ g: GraphicsContext) {
        extrude(
            g, Self.upper, lid: true, face: [light, gold, deep])
        if ca * cp + sa * sp > 310 / 3400.0 {
            wood(g, [(290, 0), (710, 0), (875, 342), (125, 342)], count: 3, lid: true)
            Draw.line(g, SealColour.chestWoodLight, project(300, 28, 310, true), project(700, 28, 310, true), width: 14)
            Draw.line(g, deep, project(12, 346, 310, true), project(988, 346, 310, true), width: 9)
        }
        if !flat && sp * ca - cp * cy * sa > 467 / 3400.0 {
            wood(g, [(188, -310), (812, -310), (812, 310), (188, 310)], count: 4, lid: true, roof: true)
        }
        if pose.lid > pose.travel * Double.pi / 16 { cavity(g, lid: true) }
    }

    private typealias Outline = [(Double, Double)]
    private func extrude(
        _ g: GraphicsContext, _ points: Outline, front: Double = 310, back: Double = -310,
        lid: Bool = false, face: [ARGB]
    ) {
        let near = points.map { project($0.0, $0.1, front, lid) }
        if !flat {
            let far = points.map { project($0.0, $0.1, back, lid) }
            for i in points.indices {
                let j = (i + 1) % points.count
                let a = near[i]
                let b = far[i]
                let c = far[j]
                guard (b.x - a.x) * (c.y - a.y) > (b.y - a.y) * (c.x - a.x) else { continue }
                let path = polygon([a, b, c, near[j]])
                let tint = i == 0 ? light : deep
                g.fill(path, with: .color(tint.color))
                g.stroke(path, with: .color(tint.color), lineWidth: 2)
            }
        }
        if lid && ca * cp + sa * sp <= 310 / 3400.0 { return }
        let path = polygon(near)
        let bounds = path.boundingRect
        let fill = Draw.vertical(face, bounds.minY, bounds.maxY)
        g.fill(path, with: fill)
        g.stroke(path, with: fill, style: .init(lineWidth: flat ? 28 : 5, lineJoin: .round))
    }

    /// Project the wood grain with its face, including the foreshortened roof.
    private func wood(_ g: GraphicsContext, _ pts: Outline, count: Int, lid: Bool = false, roof: Bool = false) {
        func point(_ x: Double, _ y: Double) -> CGPoint {
            roof ? project(x, 0, y, true) : project(x, y, 310, lid)
        }
        let path = polygon(pts.map { point($0.0, $0.1) })
        let c = Draw.clipped(g, path)
        let step = (pts[2].1 - pts[0].1) / Double(count)
        for i in 0..<count {
            let top = pts[0].1 + step * Double(i)
            let bottom = top + step
            let plank = polygon([point(0, top), point(1000, top), point(1000, bottom), point(0, bottom)])
            let mid = i % 2 == 0 ? SealColour.chestWood : ARGB(0xff0a_61ba)
            c.fill(
                plank,
                with: Draw.linear([ARGB(0xff0d_70d6), mid, ARGB(0xff09_58a8)], point(500, top), point(500, bottom)))
            Draw.line(c, SealColour.chestWoodLight, point(0, top + 7), point(1000, top + 7), width: 7)
            Draw.line(c, ARGB(0xff06_4382), point(0, bottom), point(1000, bottom), width: 10)
            for j in 0..<4 {
                let seed = Double(i * 4 + j)
                let x = 70 + CM.hash(seed, 3) * 490
                let y = top + step * (0.2 + 0.17 * Double(j))
                var wave = Path()
                wave.move(to: point(x, y))
                wave.addQuadCurve(to: point(x + 320, y + 4), control: point(x + 140, y - 24))
                c.stroke(wave, with: .color(ARGB(0xff07_4c92).alpha(0.4).color), lineWidth: 5.5)
            }
            if roof { continue }
            let k = point(i % 2 == 0 ? 625 : 345, top + step * 0.55)
            c.stroke(
                Path(ellipseIn: CGRect(x: k.x - 21, y: k.y - 8, width: 42, height: 16)),
                with: .color(ARGB(0xff07_4788).alpha(0.6).color), lineWidth: 5)
        }
        if !lid {
            c.fill(path, with: Draw.linear([ARGB(0x8804_2d56), ARGB(0x0004_2d56)], point(500, 513), point(500, 569)))
        }
        // The projected roof becomes nearly edge-on as the lid opens. A miter
        // here would extend far past the gold corner.
        g.stroke(
            path, with: .color(SealColour.chestWood.color),
            style: .init(lineWidth: roof ? 2 : 10, lineJoin: .round))
    }

    private func cavity(_ g: GraphicsContext, lid: Bool) {
        let rim = plane(74, 346, 250, lid: lid)
        let inner = lid ? plane(208, 68, 195, lid: true) : plane(124, 760, 210, lid: false)
        let opening = polygon(rim)
        let c = Draw.clipped(g, opening)
        c.fill(opening, with: .color(ARGB(0xff02_1222).color))
        c.fill(
            polygon(inner),
            with: Draw.vertical(
                [ARGB(0xff03_1a31), ARGB(0xff02_1222)],
                opening.boundingRect.minY, opening.boundingRect.maxY))
        let walls: [[UInt32]] =
            lid
            ? [
                [0xff05_2f59, 0xff03_182d], [0xff03_1a32, 0xff04_294e], [0xff06_3668, 0xff03_1b34],
                [0xff06_3b70, 0xff04_2445],
            ]
            : [
                [0xff04_294f, 0xff03_182d, 0xff01_0e1a], [0xff06_3566, 0xff04_2343, 0xff02_1222],
                [0xff05_3260, 0xff03_1d38, 0xff02_101f], [0xff01_0d18, 0xff03_1d38],
            ]
        for i in 0..<4 {
            let j = (i + 1) % 4
            let wall = polygon([rim[i], rim[j], inner[j], inner[i]])
            c.fill(wall, with: Draw.linear(walls[i].map { ARGB($0) }, rim[i], inner[i]))
            Draw.line(c, ARGB(0x5502_0e1b), rim[i], inner[i], width: 3)
        }
        let bounds = opening.boundingRect
        let center = CGPoint(x: bounds.midX, y: lid ? bounds.maxY : bounds.midY + 28)
        let radius = bounds.width * (lid ? 0.62 : 0.48)
        let glow = pose.glow
        c.fill(
            opening,
            with: Draw.radial(
                [
                    ARGB(0xffff_cf5c).alpha(glow * (lid ? 0.36 : 0.58)),
                    ARGB(0xffff_9614).alpha(glow * (lid ? 0.16 : 0.34)),
                    ARGB(0x004d_1800),
                ], center: center, radius: radius))
        g.stroke(opening, with: .color(ARGB(0x6603_2445).color), lineWidth: 3.5)
    }

    private func crest(_ context: GraphicsContext, width: Double, scale multiplier: Double, shadowOffset: CGSize) {
        let scale = multiplier * (1 + 0.14 * pose.latch)
        let g = Draw.scaled(context, scale, scale, pivot: CGPoint(x: 0, y: -50))
        // Project the two axes of the plate so the carving follows the chest as it turns.
        let center = project(500, 417, 370)
        let right = project(672, 417, 370)
        let bottom = project(500, 589, 370)
        var face = g
        face.concatenate(CGAffineTransform(
            a: (right.x - center.x) / 400, b: (right.y - center.y) / 400,
            c: (bottom.x - center.x) / 400, d: (bottom.y - center.y) / 400,
            tx: center.x, ty: center.y))
        face.translateBy(x: -410, y: -515)
        let back = project(500, 417, 310)
        let depth = CGSize(width: (back.x - center.x) / 0.43, height: (back.y - center.y) / 0.43)
        ChestLock.draw(face, depth: depth, width: width * scale * 0.34,
                     shadowOffset: CGSize(width: shadowOffset.width / 0.43, height: shadowOffset.height / 0.43))
    }
}
