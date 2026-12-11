import SwiftUI

/**
 * A burst of confetti for the big moments (a sticker opening, finishing onboarding, a full
 * sheet): bits of the sticker colours and little four-point sparkles fly up from `origin`, tumble
 * and fall. With `falling`, it rains down from above the top edge instead, drifting as it goes (on a
 * light page, so no white bits). It only ever plays when `trigger` changes (nothing moves on its
 * own), and not at all with Reduce Motion on.
 */
struct Confetti: View {
    let trigger: Int
    /** where it bursts from, as a fraction of the view */
    var origin = UnitPoint(x: 0.5, y: 0.45)
    var count = 90
    /** rain down from above the top edge rather than burst from `origin` */
    var falling = false
    /** its colours, sparkles included; nil for the sticker colours */
    var colours: [Color]?
    /**
     * Seconds since it started, from the caller's own clock: drawn at exactly that moment rather than
     * on a timer of its own, so it can't drift from the rest of a scene. nil to play on `trigger`.
     */
    var clock: Double?

    @State private var started: Date?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let colours: [Color] = [
        Color(red: 1, green: 0.416, blue: 0.141), Gush.yellow, Color(red: 1, green: 0.3, blue: 0.24), Color(red: 0.4, green: 0.8, blue: 1),
        Color(red: 0.8, green: 0.48, blue: 1), Color(red: 0.62, green: 1, blue: 0.3), .white,
    ]
    private var duration: Double { falling ? 4.2 : 2.6 }

    var body: some View {
        if let clock {
            if !reduceMotion { canvas(at: clock).allowsHitTesting(false) }
        } else {
            TimelineView(.animation(paused: started == nil)) { timeline in
                canvas(at: started.map { timeline.date.timeIntervalSince($0) })
            }
            .allowsHitTesting(false)
            .onChange(of: trigger) {
                guard !reduceMotion else { return }
                let burst = Date.now
                started = burst
                Task {
                    do { try await Task.sleep(for: .seconds(duration)) } catch { return }
                    guard !Task.isCancelled, started == burst else { return } // a newer burst owns `started`
                    started = nil
                }
            }
        }
    }

    private func canvas(at time: Double?) -> some View {
            Canvas { context, size in
                guard let t = time, t >= 0, t < duration else { return }
                var random = SplitMix(seed: UInt64(trigger) &* 2654435761)
                let o = CGPoint(x: origin.x * size.width, y: origin.y * size.height)
                let palette = colours ?? (falling ? Array(Self.colours.dropLast()) : Self.colours)
                for i in 0..<count {
                    let angle = -Double.pi / 2 + (random.next() - 0.5) * 2.4
                    let speed = 380 + random.next() * 620
                    let delay = random.next() * (falling ? 0.9 : 0.12)
                    let life = max(0, t - delay)
                    let x: Double
                    let y: Double
                    if falling {
                        // from anywhere above the top, falling steadily and swaying
                        let startX = random.next() * size.width
                        let startY = -20 - random.next() * size.height * 0.35
                        x = startX + sin(life * (1.6 + speed / 600) + Double(i)) * 22
                        y = startY + (150 + speed * 0.18) * life + 40 * life * life
                    } else {
                        // a little air drag, then gravity
                        let drag = (1 - exp(-life * 2.2)) / 2.2
                        x = o.x + cos(angle) * speed * drag + sin(life * 3 + Double(i)) * 14
                        y = o.y + sin(angle) * speed * drag + 520 * life * life * 0.5
                    }
                    let fade = max(0, 1 - max(0, life - (duration - 0.9)) / 0.9)
                    let spin = life * (4 + random.next() * 8) * (random.next() > 0.5 ? 1 : -1)
                    let colour = palette[Int(random.next() * Double(palette.count)) % palette.count]
                    var piece = context
                    piece.opacity = fade
                    piece.translateBy(x: x, y: y)
                    piece.rotate(by: .radians(spin))
                    if i % 7 == 0 {
                        // a four-point sparkle
                        let r = 7 + random.next() * 6
                        var star = Path()
                        star.move(to: CGPoint(x: 0, y: -r))
                        star.addQuadCurve(to: CGPoint(x: r, y: 0), control: .zero)
                        star.addQuadCurve(to: CGPoint(x: 0, y: r), control: .zero)
                        star.addQuadCurve(to: CGPoint(x: -r, y: 0), control: .zero)
                        star.addQuadCurve(to: CGPoint(x: 0, y: -r), control: .zero)
                        piece.fill(star, with: .color(colours?.last ?? (falling ? Gush.yellow : .white)))
                    } else {
                        // a bit of paper, flipping (its height breathes as it turns)
                        let w = 6 + random.next() * 6
                        let h = (8 + random.next() * 8) * abs(cos(life * 6 + Double(i)))
                        piece.fill(Path(roundedRect: CGRect(x: -w / 2, y: -h / 2, width: w, height: max(1.5, h)), cornerRadius: 1.5), with: .color(colour))
                    }
                }
            }
    }
}

/** A tiny seeded random stream, so a burst draws the same way every frame. */
struct SplitMix {
    private var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> Double {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z ^= z >> 31
        return Double(z >> 11) / Double(1 << 53)
    }
}
