import SwiftUI

/**
 * What the mascot knows about this moment: the time of day, how far through today's promise they
 * are, and whether today is a freeze. From it comes his mood, which picks what he does.
 *
 * This is also the list of inputs the Rive state machine will take, so the Rive file can replace
 * the placeholder below without the app changing what it tells him (see `riveInputs`).
 */
struct MascotContext: Equatable {
    enum TimeOfDay: String { case morning, afternoon, evening, night }

    var time: TimeOfDay
    /** talks kept today */
    var talks: Int
    /** today's promise */
    var goal: Int
    /** a streak freeze covers today: nothing is owed, nothing is lost */
    var frozen: Bool

    var goalMet: Bool { talks >= goal }
    var owed: Int { max(0, goal - talks) }

    init(date: Date, talks: Int, goal: Int, frozen: Bool, calendar: Calendar = .current) {
        let hour = calendar.component(.hour, from: date)
        time = switch hour {
        case 5..<12: .morning
        case 12..<17: .afternoon
        case 17..<22: .evening
        default: .night
        }
        self.talks = talks
        self.goal = max(1, goal)
        self.frozen = frozen
    }

    /** What he's feeling, most important first: a freeze or a met goal outranks the clock. */
    enum Mood: String {
        /** freeze day: snug and calm, shivering a little, no guilt */
        case cosy
        /** promise kept: celebrates, then stands proud */
        case proud
        /** morning, nothing yet: stretches awake */
        case waking
        /** talks owed and the day's running out: eager, nudging at the button */
        case eager
        /** talks owed, plenty of day left: friendly nudge now and then */
        case hopeful
        /** late at night: sleepy */
        case sleepy
    }

    var mood: Mood {
        if frozen { return .cosy }
        if goalMet { return .proud }
        switch time {
        case .morning: return talks == 0 ? .waking : .hopeful
        case .afternoon: return .hopeful
        case .evening: return .eager
        case .night: return owed > 0 ? .eager : .sleepy
        }
    }

    /** The Rive state machine's inputs, by name. */
    var riveInputs: [String: Double] {
        let times: [TimeOfDay] = [.morning, .afternoon, .evening, .night]
        return [
            "timeOfDay": Double(times.firstIndex(of: time) ?? 0),
            "talksToday": Double(talks),
            "goal": Double(goal),
            "goalMet": goalMet ? 1 : 0,
            "frozen": frozen ? 1 : 0,
        ]
    }

    /// For trying moods without waiting for the clock: launch with `-mascotHour 22` or `-mascotFrozen YES`.
    static func debugOverrides(_ date: Date) -> (Date, Bool) {
        let defaults = UserDefaults.standard
        var date = date
        if defaults.object(forKey: "mascotHour") != nil {
            date = Calendar.current.date(bySettingHour: defaults.integer(forKey: "mascotHour"),
                                         minute: 0, second: 0, of: date) ?? date
        }
        return (date, defaults.bool(forKey: "mascotFrozen"))
    }
}

/**
 * The placeholder mascot: the single drawing, acting out each mood with simple squash, hops, leans
 * and shivers until the Rive version arrives. He breathes all the time and performs his mood's
 * action on arriving and then every few seconds; holding the talk button squashes him down to listen.
 */
struct MascotView: View {
    let context: MascotContext
    let pressing: Bool
    var width: CGFloat = 108

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /** when the current action started */
    @State private var performedAt = Date.distantPast

    struct Pose {
        var squash: Double = 1 // < 1 squashed down and wide, > 1 stretched up and thin
        var hop: Double = 0
        var lean: Double = 0 // degrees, + leans right
        var shiver: Double = 0
    }

    /** a pose to reach, and how long getting there takes */
    private typealias Beat = (pose: Pose, time: Double)

    var body: some View {
        let height = width * 1146 / 919
        TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { timeline in
            let now = timeline.date.timeIntervalSinceReferenceDate
            let pose = reduceMotion ? Pose() : Self.pose(Self.beats(context.mood),
                                                         at: timeline.date.timeIntervalSince(performedAt))
            // breathing, always: a slow rise and fall, slower when sleepy
            let breath = reduceMotion ? 0 : (sin(now * .pi * 2 / (context.mood == .sleepy ? 4.5 : 3)) + 1) / 2 * 0.018
            let squash = pose.squash + breath
            Image("Mascot")
                .resizable()
                .interpolation(.high)
                .aspectRatio(contentMode: .fit)
                .frame(width: width, height: height)
                // a freeze day: a cold blue cast
                .colorMultiply(context.mood == .cosy ? Color(red: 0.86, green: 0.93, blue: 1) : .white)
                // volume is kept: squashed down means wider
                .scaleEffect(x: 1 / squash.squareRoot(), y: squash, anchor: .bottom)
                .rotationEffect(.degrees(pose.lean), anchor: .bottom)
                .offset(x: pose.shiver, y: -pose.hop)
        }
        .frame(width: width, height: height)
        .fixedSize()
        // listening: squashed down and wide while the button is held, springing back on release
        .scaleEffect(x: pressing ? 1.08 : 1, y: pressing ? 0.86 : 1, anchor: .bottom)
        .animation(reduceMotion ? nil : .spring(duration: 0.35, bounce: pressing ? 0.2 : 0.55), value: pressing)
        .task(id: context.mood) {
            guard !reduceMotion else { return }
            performedAt = .now
            while !Task.isCancelled {
                do { try await Task.sleep(for: .seconds(Self.interval(context.mood))) } catch { return }
                if !pressing { performedAt = .now }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private static func interval(_ mood: MascotContext.Mood) -> Double {
        switch mood {
        case .eager: 4
        case .hopeful, .waking: 7
        case .proud: 8
        case .cosy: 5
        case .sleepy: 9
        }
    }

    /** Ease from beat to beat; past the last beat he's at rest. */
    private static func pose(_ beats: [Beat], at elapsed: Double) -> Pose {
        guard elapsed >= 0 else { return Pose() }
        var from = Pose(), t = elapsed
        for beat in beats {
            if t < beat.time {
                let k = t / beat.time
                let e = k * k * (3 - 2 * k) // slow in, slow out
                func mix(_ a: Double, _ b: Double) -> Double { a + (b - a) * e }
                return Pose(squash: mix(from.squash, beat.pose.squash), hop: mix(from.hop, beat.pose.hop),
                            lean: mix(from.lean, beat.pose.lean), shiver: mix(from.shiver, beat.pose.shiver))
            }
            t -= beat.time
            from = beat.pose
        }
        return Pose()
    }

    private static func beats(_ mood: MascotContext.Mood) -> [Beat] {
        typealias P = Pose
        switch mood {
        case .proud:
            // a celebratory double hop: crouch (anticipation), spring up stretched, land squashed
            return [(P(squash: 0.84), 0.14), (P(squash: 1.12, hop: 20), 0.16), (P(squash: 1.04, hop: 22), 0.06),
                    (P(squash: 0.86), 0.14), (P(squash: 1.1, hop: 15), 0.15), (P(squash: 0.9), 0.14),
                    (P(squash: 1.03), 0.14), (P(), 0.2)]
        case .eager:
            // tap tap: two quick bounces, leaning toward the button's face as if to say "come on"
            return [(P(squash: 0.9, lean: -4), 0.1), (P(squash: 1.05, hop: 7, lean: -8), 0.11),
                    (P(squash: 0.9, lean: -8), 0.11), (P(squash: 1.05, hop: 7, lean: -8), 0.11),
                    (P(squash: 0.92, lean: -8), 0.11), (P(lean: -6), 0.4), (P(squash: 1.02), 0.3), (P(), 0.2)]
        case .hopeful:
            // a small hop and a curious head-tilt
            return [(P(squash: 0.92), 0.12), (P(squash: 1.05, hop: 8, lean: 2), 0.15), (P(squash: 0.96, lean: 5), 0.15),
                    (P(lean: 5), 0.7), (P(), 0.5)]
        case .waking:
            // a big slow stretch up tall, a sway, then settling
            return [(P(squash: 0.94), 0.3), (P(squash: 1.13, lean: -3), 0.7), (P(squash: 1.13, lean: 3), 0.8),
                    (P(squash: 0.97), 0.35), (P(), 0.35)]
        case .sleepy:
            // nodding off to one side, then a jolt back awake
            return [(P(squash: 0.95, lean: 7), 1.5), (P(squash: 1.04, hop: 3), 0.12), (P(squash: 0.98), 0.15), (P(), 0.25)]
        case .cosy:
            // hunched down with a shiver
            var beats: [Beat] = [(P(squash: 0.94), 0.2)]
            for k in 0..<10 { beats.append((P(squash: 0.94, shiver: k % 2 == 0 ? 1.6 : -1.6), 0.045)) }
            beats += [(P(squash: 0.94), 0.3), (P(), 0.4)]
            return beats
        }
    }
}
