import SwiftUI

// The gem comes apart into shards that stream over to the ticket and build it again in its socket.

extension JumpMotion {
    /** It comes out of the pop and floats, long enough to read, then comes apart. */
    func pose(at time: Double) -> Pose {
        let seed = width * 0.22
        let since = max(0, min(time, Self.depart) - Self.pop)
        let rise = Self.spring(since, damping: 7.5, frequency: 11)
        let shape = Self.spring(since, damping: 8, frequency: 17)
        let float = 3.5 * sin(since * 2.6) * Self.ramp(since, 0.4, 1)
        var pose = Pose(point: CGPoint(x: center.x, y: center.y - lift * rise + float),
                        width: seed + (width - seed) * rise, stretch: 1.45 - 0.45 * shape)
        // a shiver before it comes apart
        pose.point.x += 2 * sin(time * 90) * Self.ramp(time, Self.depart - 0.16, Self.depart)
        return pose
    }

    /** how much of the gem the shards have taken, from the top down */
    func taken(at time: Double) -> Double { Self.ramp(time, Self.depart, Self.depart + 0.40) }
    /** how much of it they've rebuilt, from the bottom up */
    func rebuilt(at time: Double) -> Double {
        let t = Self.ramp(time, Self.depart + 0.56, Self.contact)
        return t * t * (2 - t)
    }

    static func bezier(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, _ d: CGPoint, _ t: Double) -> CGPoint {
        let u = 1 - t
        let w = (u * u * u, 3 * u * u * t, 3 * u * t * t, t * t * t)
        return CGPoint(x: a.x * w.0 + b.x * w.1 + c.x * w.2 + d.x * w.3, y: a.y * w.0 + b.y * w.1 + c.y * w.2 + d.y * w.3)
    }
}

/// The shards themselves, drawn over the gem.
struct JumpStardust: View {
    let motion: JumpMotion
    let color: Color
    let time: Double

    var body: some View {
        Canvas { context, _ in shards(in: context) }
            .accessibilityHidden(true)
    }

    private func shards(in context: GraphicsContext) {
        guard time > JumpMotion.depart, time < JumpMotion.contact + 0.1 else { return }
        let from = motion.pose(at: JumpMotion.depart)
        let colors = [color, color.mix(with: .white, by: 0.5), color.mix(with: .black, by: 0.22), Color(red: 0.62, green: 0.70, blue: 1), .white]
        var random = SplitMix(seed: 23)
        for index in 0..<170 {
            let v = random.next()
            let reach = v < 0.3 ? 0.36 + 0.4 * v : 0.48 * (1 - (v - 0.3) / 0.7)
            let u = (random.next() * 2 - 1) * reach
            let (r1, r2, r3, r4) = (random.next(), random.next(), random.next(), random.next())
            let leave = JumpMotion.depart + 0.40 * v * 0.94 + 0.05 * r1
            let t = JumpMotion.ramp(time, leave, leave + 0.56 + 0.14 * r2)
            guard t > 0, t < 1 else { continue }
            let start = CGPoint(x: from.point.x + u * from.width, y: from.point.y + (v - 0.5) * from.width * from.aspect)
            let end = CGPoint(x: motion.target.midX + u * motion.target.width * 0.7, y: motion.target.midY + (0.5 - v) * motion.target.width * 0.6)
            let swing = -motion.side * (120 + 90 * r3)
            let a = CGPoint(x: start.x + swing, y: start.y - 20 - 60 * r4)
            let b = CGPoint(x: end.x + swing * 0.55 + 50 * (r1 - 0.5), y: end.y - 150 - 70 * r2)
            let moved = JumpMotion.smooth(pow(t, 0.92))
            let point = JumpMotion.bezier(start, a, b, end, moved)
            let twinkle = 0.75 + 0.25 * sin(time * 26 + Double(index))
            let size = (6 + 10 * r3) * (1 - 0.62 * moved) * min(1, t * 7) * twinkle
            var facet = context
            facet.translateBy(x: point.x, y: point.y)
            facet.rotate(by: .degrees(r4 * 180 + t * 300))
            facet.fill(Path { path in
                path.addLines([CGPoint(x: 0, y: -size), CGPoint(x: size * 0.58, y: 0), CGPoint(x: 0, y: size), CGPoint(x: -size * 0.58, y: 0)])
                path.closeSubpath()
            }, with: .color(colors[index % colors.count].opacity(min(1, (1 - t) * 8))))
        }
        // where they're gathering: a faint haze, gone before the gem is whole
        let filling = motion.rebuilt(at: time)
        let strength = 0.5 * sin(.pi * min(1, filling * 1.15 + 0.05)) * (1 - JumpMotion.ramp(filling, 0.75, 1))
        guard strength > 0 else { return }
        let middle = CGPoint(x: motion.target.midX, y: motion.target.midY)
        let radius = motion.target.width * 1.1
        context.fill(Path(ellipseIn: CGRect(x: middle.x - radius, y: middle.y - radius, width: radius * 2, height: radius * 2)),
                     with: .radialGradient(Gradient(colors: [color.mix(with: .white, by: 0.55).opacity(0.5 * strength), .clear]),
                                           center: middle, startRadius: 0, endRadius: radius))
    }
}
