import Foundation

/// Milliseconds throughout. Each tap snapshots the moving parts it interrupts.
nonisolated struct ChestMotion {
    enum Phase { case entering, idle, opening, ready }
    enum Cue: Equatable {
        case land
        case hop(Int)
        case reply(Int)
        case unlock, reveal
    }
    private(set) var phase = Phase.entering
    private(set) var time = 0.0
    private(set) var ambient = 0.0
    private(set) var dust = 0.0
    private var interrupted = Pose()
    let reduced: Bool

    init(reduced: Bool) { self.reduced = reduced }

    struct Pose {
        var travel = 1.0, scale = 1.0, yaw = 0.0, squash = 0.0, jump = 0.0
        var lid = 0.0, glow = 0.0, latch = 0.0, exit = 0.0
        var landing = 1.0, ring = 0.0, burst = 0.0
        var rise = 0.0, focus = 0.0
        var hint = 0.0
    }

    private var readyAt: Double { reduced ? 200 : 920 }
    private var cycle: Double { 2310 }  // 630 + 530 + 1150

    mutating func tap() -> Cue? {
        guard phase == .idle else { return nil }
        interrupted = pose
        phase = .opening
        time = 0
        return .unlock
    }

    mutating func advance(seconds: Double) -> Cue? {
        let dt = min(0.05, max(0, seconds))
        if !reduced {
            ambient += dt
            let focus =
                switch phase {
                case .opening: ease((time - 650) / 390)
                case .ready: 1.0
                default: 0.0
                }
            dust += dt * (1 - 0.68 * focus)
        }
        let previous = time
        time += dt * 1000
        switch phase {
        case .entering:
            let duration = reduced ? 180.0 : 500.0
            if time >= duration {
                time -= duration
                phase = .idle
                return .land
            }
        case .idle:
            guard !reduced, time >= 600 else { break }
            let pair = Int((time - 600) / cycle)
            let start = 600 + Double(pair) * cycle
            if previous < start + 85, time >= start + 85 { return .hop(pair) }
            if previous < start + 695, time >= start + 695 { return .reply(pair) }
        case .opening:
            if time >= readyAt { phase = .ready }
            let chime = reduced ? 90.0 : 300.0
            if previous < chime, time >= chime { return .reveal }
        case .ready: break
        }
        return nil
    }

    var pose: Pose {
        var p = Pose()
        switch phase {
        case .entering:
            p.travel = reduced ? unit(time / 180) : curve(time / 500, 0.22, 1, 0.36, 1)
            p.scale = reduced ? 1 : spring(time, 0.68, 240)
            p.yaw = reduced ? 0 : -0.24 * (1 - spring(time, 0.58, 170))
        case .idle:
            p.hint = reduced ? 1 : out((time - 120) / 280)
            if reduced { return p }
            p.landing = out(time / 420)
            if time < 600 {
                p.scale = spring(time + 500, 0.68, 240)
                p.yaw = -0.24 * (1 - spring(time + 500, 0.58, 170))
                p.squash =
                    time < 75
                    ? -0.08 * out(time / 75)
                    : keys(time, [(75, -0.08), (185, 0.03), (315, 0)], eased: true)
            } else {
                let t = (time - 600).truncatingRemainder(dividingBy: cycle)
                if t < 630 {
                    p.jump =
                        t < 220
                        ? curve((t - 85) / 135, 0.16, 0.88, 0.36, 1)
                        : 1 - curve((t - 220) / 155, 0.55, 0, 0.90, 0.45)
                    p.squash = hopSquash(t, small: false)
                } else if t < 1160 {
                    p.jump =
                        0.58
                        * (t < 805
                            ? curve((t - 695) / 110, 0.18, 0.88, 0.38, 1)
                            : 1 - curve((t - 805) / 125, 0.55, 0, 0.90, 0.45))
                    p.squash = hopSquash(t - 630, small: true)
                } else if Int((time - 600) / cycle) % 3 == 1 {
                    p.yaw = keys(t - 1540, [(0, 0), (70, -0.075), (150, 0.065), (235, -0.028), (340, 0)])
                }
            }
        case .opening:
            if reduced {
                p.exit = ease(time / 200)
                p.rise = 1
                p.focus = p.exit
                return p
            }
            let t = time - 300
            p.hint = interrupted.hint * (1 - ease(time / 110))
            p.jump = interrupted.jump * (1 - ease(time / 90))
            p.yaw = interrupted.yaw * (1 - ease((time - 145) / 110))
            p.latch = ease(time / 110) * (1 - ease(t / 200))
            p.squash =
                t < 0
                ? mix(interrupted.squash, -0.125, ease(time / 135))
                : keys(t, [(0, -0.11), (95, 0.09), (240, -0.035), (480, 0)])
            p.exit = 0.22 * curve(time / 145, 0.35, 0, 0.2, 1) + 0.78 * curve(t / 420, 0.28, 0, 0.16, 1)
            let u = unit(t / 520) - 1
            p.lid = t < 0 ? 0.085 * ease((time - 145) / 110) : mix(0.085, 1.82, 1 + u * u * (2.65 * u + 1.65))
            p.glow = 0.65 * ease((time - 145) / 155) + 0.35 * curve((t - 20) / 320, 0.18, 0.9, 0.3, 1)
            p.burst = curve((t - 35) / 860, 0.18, 0.85, 0.32, 1)
            p.ring = curve((t - 35) / 420, 0.2, 0.9, 0.3, 1)
            p.rise = spring(t - 85, 0.62, 195)
            p.focus = ease((t - 350) / 390)
        case .ready:
            p.exit = 1
            p.glow = reduced ? 0 : 1
            p.rise = 1
            p.focus = 1
            p.burst = reduced ? 0 : 1
        }
        return p
    }

    private func hopSquash(_ t: Double, small: Bool) -> Double {
        let crouch = small ? 65.0 : 85.0
        let launch = crouch + (small ? 55 : 65)
        let peak = launch + (small ? 70 : 90)
        let landing = small ? 300.0 : 375.0
        let rebound = landing + (small ? 60 : 65)
        let low = small ? -0.09 : -0.135
        let stretch = small ? 0.085 : 0.12
        let float = small ? 0.01 : 0.015
        let reach = small ? 0.045 : 0.065
        let sink = small ? -0.085 : -0.12
        if t < crouch { return low * curve(t / crouch, 0.35, 0, 0.2, 1) }
        if t < launch { return mix(low, stretch, out((t - crouch) / (launch - crouch))) }
        if t < peak { return mix(stretch, float, ease((t - launch) / (peak - launch))) }
        if t < landing { return mix(float, reach, curve((t - peak) / (landing - 10 - peak), 0.4, 0, 1, 1)) }
        if t < rebound { return mix(reach, sink, out((t - landing) / (rebound - landing))) }
        let duration = small ? 85.0 : 95.0
        return keys(t - rebound, [(0, sink), (duration, small ? 0.02 : 0.03), (duration * 2, 0)], eased: true)
    }

    private func unit(_ x: Double) -> Double { min(1, max(0, x)) }
    private func mix(_ a: Double, _ b: Double, _ f: Double) -> Double { a + (b - a) * f }
    private func ease(_ t: Double) -> Double { curve(t, 0.4, 0, 0.2, 1) }
    private func out(_ t: Double) -> Double { curve(t, 0, 0, 0.2, 1) }

    private func curve(_ x: Double, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double) -> Double {
        guard x > 0, x < 1 else { return unit(x) }
        func cubic(_ t: Double, _ a: Double, _ b: Double) -> Double {
            let v = 1 - t
            return 3 * v * v * t * a + 3 * v * t * t * b + t * t * t
        }
        var low = 0.0
        var high = 1.0
        for _ in 0..<13 {
            let t = (low + high) / 2
            if cubic(t, x1, x2) < x { low = t } else { high = t }
        }
        return cubic((low + high) / 2, y1, y2)
    }

    private func spring(_ milliseconds: Double, _ damping: Double, _ stiffness: Double) -> Double {
        let t = max(0, milliseconds) / 1000
        let decay = damping * sqrt(stiffness)
        let omega = sqrt(stiffness - decay * decay)
        return 1 - exp(-decay * t) * (cos(omega * t) + decay / omega * sin(omega * t))
    }

    private func keys(_ t: Double, _ values: [(Double, Double)], eased: Bool = false) -> Double {
        var (start, value) = values[0]
        for (end, next) in values.dropFirst() {
            if t <= end {
                let f = unit((t - start) / (end - start))
                return mix(value, next, eased ? ease(f) : f)
            }
            (start, value) = (end, next)
        }
        return value
    }
}
