import SwiftUI

/**
 * While someone talks, a crayon draws on the page. Their voice is the hand: louder moves it faster
 * and presses harder, so the line gets fatter and scribblier; a pause lifts the crayon off the
 * page; and each new burst of talking after a pause picks up the next crayon in the box. A talk
 * leaves a little drawing behind, made of the same waxes as the crayon sticker.
 *
 * Why it's here: it shows at once, and all the time, that the phone is hearing them (feedback,
 * visibility of system status: strong evidence), and the drawing piles up the longer they talk, so
 * talking feels like making something (the IKEA effect and goal-gradient: moderate evidence).
 */
final class VoiceScribble {
    struct Mark {
        /** where on the page, 0–1 both ways */
        let point: CGPoint
        /** how hard the crayon was pressing, 0–1 */
        let pressure: Double
        let colour: Int
        /** the crayon was lifted just before this mark: don't join it to the last one */
        let fresh: Bool
    }

    private(set) var marks: [Mark] = []
    private(set) var level: Double = 0
    /** how far the hand has travelled: runs faster while they talk */
    private var travel: Double = 0
    private var lastT: Double = -1
    private var quietSince: Double?
    private var lifted = true
    private var colour = 0

    /** enough for a couple of minutes of talking; the oldest marks go first after that */
    private static let limit = 3000
    /** a pause at least this long means the next words take a new crayon */
    private static let newCrayonAfter = 0.7
    /** below this the crayon isn't touching the page */
    private static let touch = 0.07

    /**
     * Moves the crayon on to `t`. A slow frame rate never slows the drawing: a long gap since the
     * last frame is walked in thirtieths of a second, so the picture always matches the talk.
     */
    /// `voice` gives the loudness at a moment of the talk: the real microphone ignores the
    /// moment and gives what it hears now; the pretend voice in previews is worked out for each step.
    func step(at t: Double, voice: (Double) -> Double) {
        if t < lastT { lastT = -1 } // the clock went back (a fresh talk): carry on from here
        let gap = lastT < 0 ? 1.0 / 30 : min(2, t - lastT)
        let start = lastT < 0 ? t - gap : lastT
        lastT = t
        let steps = max(1, Int((gap * 30).rounded(.up)))
        for k in 1...steps {
            let moment = start + gap * Double(k) / Double(steps)
            advance(raw: voice(moment), dt: gap / Double(steps), at: moment)
        }
    }

    private func advance(raw: Double, dt: Double, at t: Double) {
        let clamped = min(1, max(0, raw))
        let ticks = dt * 60
        level += (clamped - level) * (1 - pow(clamped > level ? 0.55 : 0.85, ticks))

        // the hand never quite stops; talking makes it hurry
        travel += dt * (0.35 + level * 2.6)

        guard level > Self.touch else {
            if quietSince == nil { quietSince = t }
            lifted = true
            return
        }
        if let quiet = quietSince, t - quiet >= Self.newCrayonAfter, !marks.isEmpty {
            colour += 1
        }
        quietSince = nil
        marks.append(Mark(point: point(), pressure: level, colour: colour, fresh: lifted))
        lifted = false
        if marks.count > Self.limit { marks.removeFirst(marks.count - Self.limit) }
    }

    /** A wandering loop over the page, wobbling side to side more the louder they are. */
    private func point() -> CGPoint {
        let a = travel
        let x = 0.5 + 0.3 * sin(a * 0.93 + 1.7 * sin(a * 0.31)) + 0.1 * sin(a * 2.3 + 0.6)
        let y = 0.5 + 0.3 * sin(a * 0.71 + 1.3 * cos(a * 0.27)) + 0.1 * cos(a * 1.9)
        // the scribble: a quick back-and-forth across the direction of travel
        let wobble = sin(a * 26) * (0.012 + level * 0.05)
        return CGPoint(x: x + wobble, y: y - wobble * 0.6)
    }
}

/** Draws a VoiceScribble in crayon. */
struct VoiceScribbleView: View {
    let scribble: VoiceScribble
    /** the talk's clock: the drawing object stays the same, so this is what tells SwiftUI to redraw */
    let t: Double

    var body: some View {
        let waxes = StickerTheme.current.crayon.waxes
        Canvas { gc, size in
            var wax = gc
            wax.blendMode = .multiply
            let side = min(size.width, size.height)
            let origin = CGPoint(x: (size.width - side) / 2, y: (size.height - side) / 2)
            func at(_ p: CGPoint) -> CGPoint { CGPoint(x: origin.x + p.x * side, y: origin.y + p.y * side) }

            // One layer per crayon stroke, drawn solid and then laid down translucent all at once,
            // so the pieces of a line merge cleanly instead of darkening where they meet. Pieces of a
            // few marks each let the pressure change along it.
            let marks = scribble.marks
            var start = 0
            while start < marks.count {
                var end = start + 1
                while end < marks.count, !marks[end].fresh, marks[end].colour == marks[start].colour { end += 1 }
                let v = waxes[marks[start].colour % max(1, waxes.count)]
                let ink = Color(red: Double(v.x), green: Double(v.y), blue: Double(v.z))
                var layer = wax
                layer.opacity = 0.8
                layer.drawLayer { stroke in
                    // a few draws per line, however long: its pieces sorted into three pressures
                    var pressed = [Path(), Path(), Path()]
                    var whole = Path()
                    whole.move(to: at(marks[start].point))
                    var i = start
                    repeat {
                        let stop = min(end - 1, i + 4)
                        var pressure = marks[i].pressure
                        var piece = Path()
                        piece.move(to: at(marks[i].point))
                        if stop == i { piece.addLine(to: at(marks[i].point)) } // a single dab
                        for k in stride(from: i + 1, through: stop, by: 1) {
                            piece.addLine(to: at(marks[k].point))
                            whole.addLine(to: at(marks[k].point))
                            pressure = max(pressure, marks[k].pressure)
                        }
                        pressed[min(2, Int(pressure * 3))].addPath(piece)
                        i = max(i + 1, stop)
                    } while i < end - 1
                    for (level, path) in pressed.enumerated() where !path.isEmpty {
                        let width = side * (0.01 + (CGFloat(level) + 0.6) / 3 * 0.024)
                        stroke.stroke(path, with: .color(ink),
                                      style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
                    }
                    // the paper's tooth: fine streaks where the wax skipped, along the line
                    let width = side * 0.022
                    stroke.blendMode = .destinationOut
                    stroke.stroke(whole, with: .color(.black.opacity(0.5)),
                                  style: StrokeStyle(lineWidth: width * 0.12, lineCap: .butt,
                                                     dash: [width * 0.9, width * 0.5, width * 0.3, width * 0.7],
                                                     dashPhase: CGFloat(start) * 2.3))
                }
                start = end
            }
        }
        .accessibilityHidden(true)
    }
}
