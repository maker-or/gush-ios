import SwiftUI

struct GemReward: Equatable {
    let slotID: Int?
    let loadingStarted: Date
    var isWelcome = false
    /** when this recording's sticker can be peeled, said under the gem so the wait isn't a surprise */
    var peelAt: Date?
}

/// The moment the gem hit the ticket. Home's ticket and stickers react from this one clock.
struct GemImpact: Equatable {
    let date: Date
    /** the day of the ticket it landed on */
    let day: Date
    /** it was the last gem the day needed */
    let completesGoal: Bool
    /** how hard it landed */
    var force = 1.0
}

/// The same loader is drawn over the recorder and Home, using the same clock.
struct GemLoadingScreen: View {
    let startedAt: Date
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var phase
    @Environment(\.conservePower) private var conservePower

    var body: some View {
        TimelineView(.animation(minimumInterval: conservePower ? 1 / 30 : nil,
                                paused: reduceMotion || phase != .active)) { timeline in
            GemSurface(elapsed: reduceMotion ? 1 : max(0, timeline.date.timeIntervalSince(startedAt)),
                       time: 0, still: reduceMotion)
        }
        .ignoresSafeArea()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("taking that in")
        .task {
            guard !reduceMotion else { return }
            // compiled ahead, so the gulp doesn't wait for it
            try? await ShaderLibrary.gemSurface(.float2(0, 0), .float(0), .float(1), .float(0), .float2(0, 0))
                .compile(as: .layerEffect)
        }
    }
}

/**
 * Home's own sky with the loader floating in it, as one soft surface. When loading ends the surface
 * gives under the ring and gulps it down, words and all, closes over, swells, and lets the gem go
 * with a pop that runs out through the whole sky. `time` is seconds since loading ended.
 */
private struct GemSurface: View {
    @Environment(\.horizontalSizeClass) private var widthClass
    let elapsed: Double
    let time: Double
    let still: Bool

    static let ringSize: CGFloat = 200

    var body: some View {
        GeometryReader { geometry in
            let panes = geometry.journalPanes(widthClass)
            let center = GemMotion.center(in: geometry.size, panes: panes)
            let press = GemPress(time: time)
            ZStack {
                OnboardingPaper.color
                HomeBackdrop().opacity(GemMotion.smooth(GemMotion.ramp(elapsed, 0, 0.45)))
                if time < GemMotion.swallowed {
                    ring(press).position(center)
                    caption.position(x: panes?.second.midX ?? center.x,
                                     y: panes?.second.midY ?? center.y + 104 * (1 - press.drawn))
                        .opacity(GemMotion.ramp(elapsed, 0.2, 0.45) * (1 - GemMotion.ramp(press.drawn, 0.75, 1)))
                }
            }
            .layerEffect(
                ShaderLibrary.gemSurface(.float2(center), .float(press.depth), .float(press.radius), .float(press.twist),
                                          .float2(press.ripple.time, press.ripple.amplitude)),
                maxSampleOffset: CGSize(width: 130, height: 130),
                // While loading only the ring moves. The full-screen shader is prewarmed above.
                isEnabled: !still && time > 0)
        }
    }

    private func ring(_ press: GemPress) -> some View {
        let enter = still ? 1 : GemMotion.spring(elapsed - 0.08, damping: 8, frequency: 11)
        return Rectangle()
            .fill(.white)
            .frame(width: Self.ringSize, height: Self.ringSize)
            .colorEffect(ShaderLibrary.jellyRing(
                .float2(Float(Self.ringSize), Float(Self.ringSize)),
                .float(still ? -0.9 : elapsed * 5.2 - 0.9 + press.whirl), .float(still ? 0 : elapsed * 3.4)))
            .scaleEffect(max(0.001, enter) * press.ringScale)
    }

    private var caption: some View {
        Text("taking that in")
            .font(.system(size: 20, weight: .semibold, design: .rounded))
            .foregroundStyle(Gush.ink.opacity(0.72))
            .fixedSize()
            .scaleEffect(1 - 0.85 * GemPress(time: time).drawn)
    }
}

/// What the surface is doing, as functions of the seconds since loading ended.
private struct GemPress {
    let time: Double

    /** 0 to 1: how far down the ring and the words have gone */
    var drawn: Double { pow(GemMotion.ramp(time, 0.10, GemMotion.swallowed), 2.6) }

    /** it gathers itself a little before it goes */
    var ringScale: Double {
        (1 + 0.09 * sin(.pi * GemMotion.ramp(time, 0, 0.30))) * (1 - 0.72 * drawn)
    }

    /** the ring speeds up like water down a drain */
    var whirl: Double { 9 * pow(GemMotion.ramp(time, 0, GemMotion.swallowed), 2.4) }

    /** above 0 the surface is pressed in, below 0 it's swollen */
    var depth: Double {
        let swallowed = GemMotion.swallowed
        if time < GemMotion.pop {
            // it gives slowly under the ring, then all at once
            let dimple = 0.35 * GemMotion.smooth(GemMotion.ramp(time, 0.04, 0.34))
                + 0.65 * GemMotion.smooth(GemMotion.ramp(time, 0.28, 0.58))
                * (1 - closing)
            let swell = pow(GemMotion.ramp(time, swallowed + 0.10, GemMotion.pop), 1.6)
            return dimple - swell * (1 + 0.05 * sin(time * 85))
        }
        let since = time - GemMotion.pop
        return min(0.1, -exp(-9 * since) * cos(17 * since))
    }

    var radius: Double { depth > 0 ? 165 : 120 }

    var twist: Double { 1.7 * pow(GemMotion.ramp(time, 0.04, 0.62), 2) * (1 - closing) }

    /** it shuts as soon as the words are in */
    private var closing: Double { GemMotion.smooth(GemMotion.ramp(time, 0.62, GemMotion.swallowed + 0.08)) }

    /** a small wave as it closes over, then the big one as the gem gets out */
    var ripple: (time: Double, amplitude: Double) {
        if time >= GemMotion.pop { return (time - GemMotion.pop, 17) }
        return (max(0, time - GemMotion.swallowed), 6)
    }
}

/**
 * One gem, from the loader to its place on the ticket: the sky swallows the loader and pops the gem
 * out, it hangs long enough to read, then comes apart into shards that build it again in its
 * socket. On contact the ticket takes the gem over (`onContact`) and this only adds its twinkles.
 */
struct GemSequence: View {
    @Environment(\.horizontalSizeClass) private var widthClass
    let reward: GemReward
    /** where the gem is headed; it's frozen on contact, when Home already points at the next socket */
    let landing: GemLanding?
    let onContact: (GemImpact) -> Void
    let onFinished: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var phase
    @Environment(\.conservePower) private var conservePower
    @State private var revealStarted: Date?
    @State private var landed: GemLanding?
    /** where Home says it's headed now; the running task reads this, not the value it started with */
    @State private var latest: GemLanding?
    /** its day's ticket had gone by the time it arrived, so it fades where it is */
    @State private var missed = false
    @State private var swallowed = false
    @State private var popped = false
    @State private var contact = false
    @State private var cheered = false

    var body: some View {
        GeometryReader { geometry in
            let landing = landed ?? landing ?? GemLanding(
                rect: CGRect(x: geometry.size.width / 2 - 26, y: geometry.size.height * 0.24, width: 52, height: 52),
                cut: .brilliant, color: TicketTokens.gem(at: 0, golden: 0), completesGoal: false, day: .now)
            let motion = GemMotion(canvas: geometry.size, target: landing.rect, panes: geometry.journalPanes(widthClass))
            TimelineView(.animation(minimumInterval: conservePower ? 1 / 30 : nil,
                                    paused: phase != .active)) { timeline in
                let elapsed = timeline.date.timeIntervalSince(reward.loadingStarted)
                let time = revealStarted.map { max(0, timeline.date.timeIntervalSince($0)) }
                if reward.isWelcome {
                    welcome(motion: motion, landing: landing, elapsed: time ?? 0)
                } else if reduceMotion {
                    still(motion: motion, landing: landing, time: time, elapsed: elapsed)
                } else {
                    sequence(motion: motion, landing: landing, time: time ?? 0, elapsed: elapsed)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(reward.isWelcome ? Text("your first Gem") : revealStarted == nil ? Text("taking that in") : spokenTitle)
        .accessibilityIdentifier(reward.isWelcome ? "welcomeGemReveal" : "gemReveal")
        .accessibilityHidden(contact)
        .sensoryFeedback(.impact(flexibility: .soft, intensity: 0.5), trigger: swallowed)
        .sensoryFeedback(.impact(flexibility: .solid, intensity: 0.8), trigger: popped)
        .sensoryFeedback(.impact(weight: .medium), trigger: contact)
        .sensoryFeedback(.success, trigger: cheered)
        .onChange(of: landing, initial: true) { _, value in latest = value }
        .measureAnimation(.gem)
        .task { await play() }
    }

    private func play() async {
        do {
            if !reward.isWelcome {
                try await Self.wait(until: max(reward.loadingStarted.addingTimeInterval(GemMotion.loadingMinimum),
                                               .now.addingTimeInterval(0.1)))
            }
            let start = Date.now
            revealStarted = start
            let contactTime: Double
            if reward.isWelcome {
                contactTime = reduceMotion ? Self.welcomeDeparture : Self.welcomeDeparture + GemMotion.contact - GemMotion.depart
                try await Self.wait(until: start.addingTimeInterval(Self.welcomePop))
                popped = true
            } else if reduceMotion {
                contactTime = GemMotion.stillContact
            } else {
                contactTime = GemMotion.contact
                try await Self.wait(until: start.addingTimeInterval(GemMotion.swallowed))
                swallowed = true
                try await Self.wait(until: start.addingTimeInterval(GemMotion.pop))
                popped = true
            }
            try await Self.wait(until: start.addingTimeInterval(contactTime))
            // read once, so the gem, its twinkles and the ticket's knock all agree on where it went
            let target = latest
            if target?.receives == false {
                missed = true
                try await Self.wait(until: start.addingTimeInterval(contactTime + 0.4))
                onFinished()
                return
            }
            let completesGoal = target?.completesGoal ?? false
            landed = target
            contact = true
            onContact(GemImpact(date: .now, day: target?.day ?? .now, completesGoal: completesGoal,
                                 force: reduceMotion ? 1 : GemMotion.force))
            if completesGoal {
                try await Self.wait(until: start.addingTimeInterval(contactTime + GemMotion.cheer))
                cheered = true
            }
            let tail = reduceMotion ? 0.4 : completesGoal ? GemMotion.goalTail : GemMotion.tail
            try await Self.wait(until: start.addingTimeInterval(contactTime + tail))
            onFinished()
        } catch { return }
    }

    private static func wait(until date: Date) async throws {
        try await Task.sleep(for: .seconds(max(0, date.timeIntervalSinceNow)))
    }

    private static let welcomePop = 0.24
    private static let welcomeDeparture = 2.1

    /// No processing screen after a peel. Hold the first Gem in front of white paper,
    /// then join the regular flight at its departure so the shards and ticket stay in sync.
    private func welcome(motion: GemMotion, landing: GemLanding, elapsed: Double) -> some View {
        let pop = Self.welcomePop
        let departure = Self.welcomeDeparture
        let hold = GemMotion.depart - 0.18
        let time = min(GemMotion.pop + elapsed - pop, hold) + max(0, elapsed - departure + 0.18)
        let fade = GemMotion.smooth(GemMotion.ramp(elapsed, departure - 0.22, departure + 0.15))
        let enter = GemMotion.smooth(GemMotion.ramp(elapsed, 0, pop))
        return ZStack {
            OnboardingPaper.color.opacity(enter * (1 - fade))
            if reduceMotion {
                RewardGem(cut: landing.cut, color: landing.color)
                    .frame(width: motion.width, height: motion.width * GemMotion.aspect)
                    .position(x: motion.center.x, y: motion.center.y - motion.lift)
                    .opacity(enter * (1 - fade))
            } else {
                GemSparks(motion: motion, landing: landing, time: time, landed: contact)
                if !contact, time >= GemMotion.pop { gem(landing, motion: motion, time: time) }
                GemStardust(motion: motion, color: landing.color, time: time)
            }
            Text("your first Gem")
                .font(.largeTitle.weight(.semibold))
                .tracking(-1)
                .foregroundStyle(Gush.ink)
                .multilineTextAlignment(.center)
                .frame(width: max(1, (motion.panes?.second.width ?? motion.canvas.width) - 48))
                .opacity(GemMotion.smooth(GemMotion.ramp(elapsed, pop, pop + 0.28)) * (1 - fade))
                .position(motion.titleCenter)
        }
        .opacity(missed ? 0 : 1)
    }

    /** Reduce Motion: the gem and its name, then a fade to Home with the gem already in place. */
    private func still(motion: GemMotion, landing: GemLanding, time: Double?, elapsed: Double) -> some View {
        ZStack {
            if time == nil {
                GemSurface(elapsed: elapsed, time: 0, still: true)
            } else {
                GemSurface(elapsed: .infinity, time: GemMotion.swallowed, still: true)
                RewardGem(cut: landing.cut, color: landing.color)
                    .frame(width: motion.width, height: motion.width * GemMotion.aspect)
                    .position(x: motion.center.x, y: motion.center.y - motion.lift)
                title.position(motion.titleCenter)
            }
        }
        .opacity(1 - GemMotion.ramp(time ?? 0, GemMotion.stillContact, GemMotion.stillContact + 0.3))
    }

    private func sequence(motion: GemMotion, landing: GemLanding, time: Double, elapsed: Double) -> some View {
        let homeArrives = GemMotion.homeArrives
        let sky = 1 - GemMotion.smooth(GemMotion.ramp(time, homeArrives, homeArrives + 0.34))
        let titleIn = GemMotion.spring(time - GemMotion.pop - 0.07, damping: 8, frequency: 15)
        let titleOut = GemMotion.smooth(GemMotion.ramp(time, homeArrives - 0.04, homeArrives + 0.14))
        return ZStack {
            if sky > 0 {
                GemSurface(elapsed: elapsed, time: time, still: false)
                    // the pop's wave pulls the surface in from the edges; there's more sky behind it
                    .background { HomeBackdrop().background(OnboardingPaper.color) }
                    .opacity(sky)
            }
            GemSparks(motion: motion, landing: landing, time: time, landed: contact)
            if !contact, time > GemMotion.pop { gem(landing, motion: motion, time: time) }
            GemStardust(motion: motion, color: landing.color, time: time)
            if titleIn > 0, titleOut < 1 {
                title
                    .scaleEffect(0.5 + 0.5 * titleIn - 0.14 * titleOut)
                    .opacity(min(1, titleIn * 2.5) * (1 - titleOut))
                    .position(x: motion.titleCenter.x, y: motion.titleCenter.y + 22 * (1 - titleIn))
            }
        }
        .opacity(missed ? 1 - GemMotion.ramp(time, GemMotion.contact, GemMotion.contact + 0.35) : 1)
    }

    @ViewBuilder private func gem(_ landing: GemLanding, motion: GemMotion, time: Double) -> some View {
        let pose = motion.pose(at: time)
        let taken = motion.taken(at: time)
        if taken < 1 {
            RewardGem(cut: landing.cut, color: landing.color)
                .frame(width: pose.width, height: pose.width * pose.aspect)
                // it comes apart from the top, along a soft edge the shards hide
                .mask {
                    LinearGradient(stops: [.init(color: taken > 0 ? .clear : .black, location: taken * 1.12 - 0.12),
                                           .init(color: .black, location: max(0.0001, taken * 1.12))],
                                   startPoint: .top, endPoint: .bottom)
                        .padding(-8)
                }
                .scaleEffect(x: 1 / pose.stretch, y: pose.stretch)
                .position(pose.point)
        }
        if case let rebuilt = motion.rebuilt(at: time), rebuilt > 0 {
            let size = motion.target.width
            RewardGem(cut: landing.cut, color: landing.color)
                .frame(width: size, height: size)
                .brightness(0.18 * (1 - rebuilt))
                .mask(alignment: .bottom) { Rectangle().frame(height: size * rebuilt) }
                .position(x: motion.target.midX, y: motion.target.midY)
        }
    }

    private var title: some View {
        VStack(spacing: 6) {
            Text("+1 Gem")
                .font(.system(size: 46, weight: .black, design: .rounded))
                .tracking(-2)
            if let peelAt = reward.peelAt, peelAt > .now {
                Text("sticker ready at \(peelAt, style: .time)")
                    .font(.system(.headline, design: .rounded, weight: .semibold))
                    .opacity(0.6)
            }
        }
        .foregroundStyle(Gush.ink)
        .fixedSize()
    }

    private var spokenTitle: Text {
        guard let peelAt = reward.peelAt, peelAt > .now else { return Text("+1 Gem") }
        return Text("+1 Gem. sticker ready at \(peelAt, style: .time)")
    }
}

/// Light off the gem: chips when it springs out, and a few twinkles once it's settled in its socket.
private struct GemSparks: View {
    let motion: GemMotion
    let landing: GemLanding
    let time: Double
    let landed: Bool

    var body: some View {
        Canvas { context, _ in
            glow(in: context)
            burst(in: context, from: CGPoint(x: motion.center.x, y: motion.center.y - motion.lift * 0.6),
                  age: time - GemMotion.pop, count: 14, reach: motion.width * 1.05, size: 9, seed: 5)
            if landed { twinkles(in: context) }
        }
        .accessibilityHidden(true)
    }

    private var palette: [Color] {
        [landing.color, landing.color.mix(with: .white, by: 0.45), landing.color.mix(with: .black, by: 0.18)]
    }

    private func glow(in context: GraphicsContext) {
        let strength = GemMotion.ramp(time, GemMotion.pop, GemMotion.pop + 0.14)
            * (1 - GemMotion.ramp(time, GemMotion.pop + 0.2, GemMotion.depart))
        guard strength > 0 else { return }
        let middle = motion.pose(at: time).point
        let radius = motion.width * 1.05
        context.fill(Path(ellipseIn: CGRect(x: middle.x - radius, y: middle.y - radius, width: radius * 2, height: radius * 2)),
                     with: .radialGradient(Gradient(colors: [.white.opacity(0.95 * strength),
                                                             landing.color.opacity(0.20 * strength), .clear]),
                                           center: middle, startRadius: 0, endRadius: radius))
    }

    private func burst(in context: GraphicsContext, from origin: CGPoint, age: Double, count: Int,
                       reach: CGFloat, size: CGFloat, seed: UInt64, gravity: CGFloat = 60) {
        guard age > 0, age < 0.75 else { return }
        var random = SplitMix(seed: seed)
        for index in 0..<count {
            let angle = (Double(index) + random.next() * 0.7) / Double(count) * 2 * .pi
            let distance = reach * (0.62 + 0.5 * random.next()) * (1 - exp(-age * 6.5))
            let life = GemMotion.ramp(age, 0, 0.42 + 0.3 * random.next())
            let point = CGPoint(x: origin.x + cos(angle) * distance,
                                y: origin.y + sin(angle) * distance + gravity * age * age)
            chip(in: context, at: point, size: size * (0.6 + 0.7 * random.next()) * (1 - life * life),
                 angle: random.next() * 90 + age * 160, color: palette[index % palette.count])
        }
    }

    /**
     * Once the gem has settled, it catches the light: one star blooms on its shoulder and turns as
     * it goes, then three small ones wink round it, each drifting a little out.
     */
    private func twinkles(in context: GraphicsContext) {
        let age = time - GemMotion.contact
        let size = motion.target.width
        let middle = CGPoint(x: motion.target.midX, y: motion.target.midY)
        let white = Color.white
        let tint = landing.color.mix(with: .white, by: 0.35)
        star(in: context, at: CGPoint(x: middle.x - size * 0.22, y: middle.y - size * 0.24), age: age - 0.10,
             length: 0.56, radius: size * 0.34, turn: 45, glow: tint, color: white)
        for (index, (angle, distance)) in [(-25.0, 0.78), (200.0, 0.74), (95.0, 0.70)].enumerated() {
            let direction = CGPoint(x: cos(angle * .pi / 180), y: sin(angle * .pi / 180))
            let born = age - 0.30 - 0.10 * Double(index)
            let drift = 6 * GemMotion.smooth(GemMotion.ramp(born, 0, 0.42))
            star(in: context, at: CGPoint(x: middle.x + direction.x * (size * distance + drift),
                                          y: middle.y + direction.y * (size * distance + drift) - drift),
                 age: born, length: 0.42, radius: size * (0.15 - 0.02 * Double(index)), turn: -30,
                 glow: tint, color: index == 1 ? tint : white)
        }
    }

    /** a four-pointed star that springs open, turns, and closes again */
    private func star(in context: GraphicsContext, at point: CGPoint, age: Double, length: Double,
                      radius: CGFloat, turn: Double, glow: Color, color: Color) {
        guard age > 0, age < length else { return }
        let t = age / length
        // quick to open, slow to close
        let open = t < 0.32 ? GemMotion.spring(age, damping: 9, frequency: 22) : 1 - GemMotion.smooth(GemMotion.ramp(t, 0.32, 1))
        let r = radius * max(0, open)
        guard r > 0.5 else { return }
        let shape = Path { path in
            let waist = r * 0.13
            path.move(to: CGPoint(x: 0, y: -r))
            path.addQuadCurve(to: CGPoint(x: r, y: 0), control: CGPoint(x: waist, y: -waist))
            path.addQuadCurve(to: CGPoint(x: 0, y: r), control: CGPoint(x: waist, y: waist))
            path.addQuadCurve(to: CGPoint(x: -r, y: 0), control: CGPoint(x: -waist, y: waist))
            path.addQuadCurve(to: CGPoint(x: 0, y: -r), control: CGPoint(x: -waist, y: -waist))
            path.closeSubpath()
        }
        var spark = context
        spark.translateBy(x: point.x, y: point.y)
        spark.rotate(by: .degrees(turn * t))
        var soft = spark
        soft.addFilter(.blur(radius: r * 0.35))
        soft.fill(shape.applying(CGAffineTransform(scaleX: 1.25, y: 1.25)), with: .color(glow.opacity(0.75)))
        spark.fill(shape, with: .color(color))
    }

    private func chip(in context: GraphicsContext, at point: CGPoint, size: CGFloat, angle: Double, color: Color) {
        guard size > 0.4 else { return }
        var facet = context
        facet.translateBy(x: point.x, y: point.y)
        facet.rotate(by: .degrees(angle))
        facet.fill(Path { path in
            path.addLines([CGPoint(x: 0, y: -size), CGPoint(x: size * 0.6, y: 0),
                           CGPoint(x: 0, y: size), CGPoint(x: -size * 0.6, y: 0)])
            path.closeSubpath()
        }, with: .color(color))
    }
}

struct GemMotion {
    /** one good turn of the ring, so it reads as a thing before it goes */
    static let loadingMinimum = 1.15
    // the beats, in seconds from the end of loading
    static let swallowed = 0.74
    static let pop = 1.14
    static let homeArrives = 1.90
    static let depart = 2.05
    static let contact = 3.22
    /** how hard the ticket is knocked; it's set down more than dropped */
    static let force = 0.45
    /** how long the gem's layer stays after contact, for its twinkles */
    static let tail = 1.0
    // from contact
    static let cheer = 0.46
    static let goalTail = GemRecoil.goalLength
    static let stillContact = 0.95

    static let aspect: CGFloat = 0.86

    struct Pose {
        var point: CGPoint
        var width: CGFloat
        var stretch: CGFloat = 1
        var angle: Double = 0
        var aspect = GemMotion.aspect
    }

    let canvas: CGSize
    let target: CGRect
    let panes: JournalPanes?
    var center: CGPoint { Self.center(in: canvas, panes: panes) }
    var width: CGFloat { min(172, (panes?.first.width ?? canvas.width) * 0.42) }
    /** how far it springs up, leaving room for its name */
    var lift: CGFloat { width * 0.20 }
    var titleCenter: CGPoint {
        if let panes { return CGPoint(x: panes.second.midX, y: panes.second.midY) }
        return CGPoint(x: center.x, y: center.y - lift + width * Self.aspect / 2 + 44)
    }
    /** it winds up away from where it's going */
    var side: CGFloat { target.midX < center.x - 8 ? -1 : 1 }

    static func center(in canvas: CGSize, panes: JournalPanes?) -> CGPoint {
        if let panes { return CGPoint(x: panes.first.midX, y: panes.first.midY) }
        return CGPoint(x: canvas.width / 2, y: canvas.height * 0.42)
    }

    static func ramp(_ value: Double, _ start: Double, _ end: Double) -> Double {
        min(1, max(0, (value - start) / (end - start)))
    }

    static func smooth(_ t: Double) -> Double { t * t * (3 - 2 * t) }

    /** 0 to 1, past it, and back: a soft spring let go at 0 */
    static func spring(_ time: Double, damping: Double, frequency: Double) -> Double {
        time <= 0 ? 0 : 1 - exp(-damping * time) * cos(frequency * time)
    }
}

/**
 * How the ticket takes the hit, as functions of the seconds since: it's knocked down and swings back,
 * the gem squashes into its socket, its neighbours hop, and a finished day turns to foil outward from
 * the last gem. Everything is at rest by `length`.
 */
struct GemRecoil {
    static let arrivalStretch = 0.24
    static let length = 1.1
    static let goalLength = 2.6

    /** seconds since contact; nil at rest */
    let time: Double?
    let completesGoal: Bool
    var force = 1.0

    var dip: CGFloat {
        guard let time else { return 0 }
        return force * (completesGoal ? 21 : 15) * exp(-5.2 * time) * sin(14.5 * time) * settle
    }

    /** A finished day's ticket swells as the foil reaches its edges. */
    var swell: CGFloat {
        guard let time, completesGoal else { return 1 }
        let t = time - 0.34
        return t <= 0 ? 1 : 1 + 0.07 * exp(-5 * t) * sin(13 * t) * settle
    }

    /** 0 to 1: how far the foil has spread */
    var foil: CGFloat {
        guard let time, completesGoal else { return 1 }
        let t = GemMotion.ramp(time, 0.10, 0.72)
        return t * t * (2 - t)
    }

    /** seconds for the paper's ripple, while there's one */
    var ripple: Double? { time.flatMap { $0 < Self.length ? $0 : nil } }

    func gem(at index: Int, landed: Int) -> (lift: CGFloat, stretch: CGFloat) {
        guard let time else { return (0, 1) }
        var lift = 0.0
        var stretch = 1.0
        if index == landed {
            stretch += min(1.2, force) * (Self.arrivalStretch * exp(-34 * time) - 0.50 * exp(-6.5 * time) * sin(16 * time)) * settle
        } else {
            (lift, stretch) = hop(time - 0.04 - 0.05 * Double(abs(index - landed)), height: 9, length: 0.30)
        }
        if completesGoal {
            // the whole row cheers, one after another
            let cheer = hop(time - 0.78 - 0.09 * Double(index), height: 24, length: 0.46)
            lift += cheer.lift
            stretch *= cheer.stretch
        }
        return (lift, stretch)
    }

    private func hop(_ time: Double, height: Double, length: Double) -> (lift: Double, stretch: Double) {
        guard time > 0 else { return (0, 1) }
        if time < length {
            let air = time / length
            return (height * 4 * air * (1 - air), 1 + 0.12 * abs(1 - 2 * air) * min(1, air * 8))
        }
        let after = time - length
        return (0, 1 + (0.12 * exp(-40 * after) - 0.24 * exp(-11 * after) * sin(20 * after)))
    }

    /** brings the last of a swing to exactly nothing, so going to rest can't show */
    private var settle: Double {
        let end = completesGoal ? Self.goalLength : Self.length
        return 1 - GemMotion.smooth(GemMotion.ramp(time ?? end, end - 0.3, end))
    }
}
