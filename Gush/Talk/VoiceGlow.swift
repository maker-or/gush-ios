import SwiftUI

/**
 * What listens while someone talks: an uneven opening onto the page in a soft green glow,
 * the same family as the mic and the tick. It swells and bends with the voice,
 * and lets go of a wave every so often that rolls out and fades, deeper and clearer the louder they
 * were when it left. Specks drift out with them. Quiet, it's nearly still.
 */
struct VoiceGlow: View {
    let level: Double
    let ambient: Double
    /** how loud the voice was as each wave left the core, by the wave's number */
    var waves: [Int: Double] = [:]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /** seconds between waves, and how long each lasts */
    nonisolated static let every = 0.95
    nonisolated static let life = 3.1

    private nonisolated static let green = Color(red: 0.16, green: 0.78, blue: 0.42)
    private nonisolated static let deep = Color(red: 0.05, green: 0.50, blue: 0.27)

    var body: some View {
        Canvas { g, size in
            let centre = CGPoint(x: size.width / 2, y: size.height / 2)
            let reach = min(size.width, size.height) / 2
            let time = reduceMotion ? 1.6 : ambient
            // Reduce Motion: it brightens with the voice instead of moving
            let core = reach * 0.29 * (1 + (reduceMotion ? 0 : 0.2 * level))

            Self.glow(g, centre, core, reach, level)
            let newest = Int(time / Self.every)
            for number in max(0, newest - Int(Self.life / Self.every))...newest {
                let age = (time - Double(number) * Self.every) / Self.life
                guard age < 1 else { continue }
                Self.wave(g, centre, from: core, to: reach, age: age, loud: waves[number] ?? 0, turn: time * 0.06)
            }
            Self.specks(g, centre, from: core, to: reach, time: time, level: level)
            Self.core(g, centre, core, time: time, level: reduceMotion ? 0 : level)
        }
        .frame(maxWidth: 380, maxHeight: 380)
        .accessibilityHidden(true)
    }

    private nonisolated static func circle(_ c: CGPoint, _ r: Double) -> Path {
        Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2))
    }

    private nonisolated static func glow(_ g: GraphicsContext, _ c: CGPoint, _ core: Double, _ reach: Double, _ level: Double) {
        let strength = 0.26 + 0.3 * level
        let gradient = Gradient(stops: [
            .init(color: green.opacity(strength), location: 0),
            .init(color: green.opacity(strength * 0.42), location: 0.28),
            .init(color: green.opacity(strength * 0.13), location: 0.6),
            .init(color: green.opacity(0), location: 1),
        ])
        g.fill(circle(c, reach), with: .radialGradient(gradient, center: c, startRadius: core * 0.85, endRadius: reach))
    }

    private nonisolated static func wave(_ g: GraphicsContext, _ c: CGPoint, from core: Double, to reach: Double,
                                         age: Double, loud: Double, turn: Double) {
        // quick off the core, slowing as it spreads
        let r = core + (reach * 0.92 - core) * (1 - pow(1 - age, 1.5))
        // shallow on purpose: any deeper and it reads as petals
        let depth = (0.015 + 0.035 * loud) * CM.remap(age, 0, 0.25)
        var path = Path()
        let steps = 120
        for i in 0..<steps {
            let a = Double(i) / Double(steps) * 2 * .pi
            let d = r * (1 + depth * cos(6 * (a + turn)))
            let p = CGPoint(x: c.x + cos(a) * d, y: c.y + sin(a) * d)
            if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        path.closeSubpath()
        let alpha = CM.remap(age, 0, 0.12) * pow(1 - age, 1.1) * (0.4 + 0.6 * loud)
        var haze = g
        haze.addFilter(.blur(radius: 6))
        haze.stroke(path, with: .color(green.opacity(alpha * 0.55)), style: .init(lineWidth: 9, lineJoin: .round))
        var line = g
        line.addFilter(.blur(radius: 0.6))
        line.stroke(path, with: .color(green.opacity(alpha)), style: .init(lineWidth: 1.2 + 0.8 * loud, lineJoin: .round))
    }

    private nonisolated static func specks(_ g: GraphicsContext, _ c: CGPoint, from core: Double, to reach: Double,
                                           time: Double, level: Double) {
        for i in 0..<46 {
            let n = Double(i)
            let trip = (time * (0.03 + 0.04 * CM.hash(n, 1)) + CM.hash(n, 2)).truncatingRemainder(dividingBy: 1)
            let a = CM.hash(n, 3) * 2 * .pi + time * 0.03
            let r = core * 1.15 + (reach * 0.96 - core * 1.15) * trip
            let twinkle = 0.6 + 0.4 * sin(time * (1.5 + 2 * CM.hash(n, 4)) + n)
            let alpha = min(1, trip * 6) * (1 - trip) * twinkle * (0.55 + 0.45 * level)
            g.fill(circle(CGPoint(x: c.x + cos(a) * r, y: c.y + sin(a) * r), 0.8 + 1.5 * CM.hash(n, 5)), with: .color(deep.opacity(alpha)))
        }
    }

    /// Never a perfect circle: a few slow swells, out of step, that lean further the louder the voice.
    private nonisolated static func core(_ g: GraphicsContext, _ c: CGPoint, _ r: Double, time: Double, level: Double) {
        let lean = 1 + 0.9 * level
        var path = Path()
        for i in 0..<90 {
            let a = Double(i) / 90 * 2 * .pi
            let d = r * (1 + lean * (0.055 * sin(2 * a + time * 0.7) + 0.035 * sin(3 * a - time * 1.1 + 1) + 0.014 * sin(5 * a + time * 1.7)))
            let p = CGPoint(x: c.x + cos(a) * d, y: c.y + sin(a) * d)
            if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        path.closeSubpath()
        // a hole, not a white shape: the page itself shows through, so the two can never differ
        var hole = g
        hole.blendMode = .destinationOut
        // a wide, soft edge: strong colour against a crisp one makes the same white look whiter
        hole.addFilter(.blur(radius: r * 0.24))
        hole.fill(path, with: .color(.black))
    }
}
