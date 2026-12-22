import SwiftUI

// Home's own pieces, in its white-page look: the streak flame, the big countdown, the treasure
// chest, the green mic and the tab bar.

/**
 * The streak: a familiar flame and its count, as in Duolingo. The number is consecutive days
 * whose commitment was completed; it turns over with a little pop when it changes. The flame is
 * three soft, leaning blobs, peach round red-orange round pink, with a printed speckle. Once a
 * minute (or when the streak grows), it gives a subtle campfire sway and releases three small
 * embers from the tip, then returns completely to rest so nothing runs while idle.
 */
struct StreakFlame: View {
    let count: Int
    /** driven by Home's once-a-minute timeline so the flame sways softly without a constant timer */
    var pulse: Date?
    /** pauses the flicker while Home is behind another screen or sheet */
    var isActive = true
    /** flares when it changes: a full day bar, played end to end */
    var flare = 0

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var flickerCount = 0

    /** drawn a little under its artwork size, to match the chest */
    private static let scale: CGFloat = 0.82
    private nonisolated static let flameSize = CGSize(width: 31, height: 40)
    private nonisolated static let anchor = UnitPoint(x: 0.5, y: 0.96)
    private static let duration: TimeInterval = 1.55
    private nonisolated static let peach = Color(red: 0.96, green: 0.72, blue: 0.48)
    private nonisolated static let ember = Color(red: 0.95, green: 0.32, blue: 0.04)
    private nonisolated static let blush = Color(red: 0.99, green: 0.68, blue: 0.74)

    private nonisolated static let embers: [FlameEmber] = [
        FlameEmber(start: 0.08, span: 0.66, origin: CGPoint(x: 21, y: 3),
                   rise: 15, drift: -2.5, sway: 2.2, diameter: 3.6, color: ember),
        FlameEmber(start: 0.22, span: 0.70, origin: CGPoint(x: 15, y: 7),
                   rise: 18, drift: -5.0, sway: 2.8, diameter: 2.8, color: peach),
        FlameEmber(start: 0.36, span: 0.58, origin: CGPoint(x: 25, y: 6),
                   rise: 12, drift: 3.5, sway: -1.8, diameter: 2.4, color: blush)
    ]

    var body: some View {
        HStack(spacing: 4) {
            flame
                .scaleEffect(Self.scale)
                .frame(width: Self.flameSize.width * Self.scale, height: Self.flameSize.height * Self.scale)
                .modifier(Stoked(flare: flare))
            Text(count, format: .number)
                .font(HomeLayout.statusFont)
                .monospacedDigit()
                .foregroundStyle(HomeLayout.statusInk)
                .contentTransition(.numericText(value: Double(count)))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }
        .frame(height: HomeLayout.countersHeight)
        .fixedSize(horizontal: true, vertical: false)
        .onChange(of: pulse) { _, next in
            guard next != nil, isActive, count > 0, !reduceMotion else { return }
            flickerCount &+= 1
        }
        .onChange(of: count) { old, next in
            guard next > old, isActive, !reduceMotion else { return }
            flickerCount &+= 1
        }
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier("collectibleCount")
        .accessibilityLabel("Current streak")
        .accessibilityValue(Text(count, format: .number))
    }

    private var flame: some View {
        Color.clear
            .frame(width: Self.flameSize.width, height: Self.flameSize.height)
            .keyframeAnimator(initialValue: FlameMotion(), trigger: flickerCount) { _, motion in
                let outer = motion.outer
                let middle = motion.middle
                let inner = motion.inner
                ZStack {
                    Self.flameLayer(.outer, color: Self.peach)
                        .scaleEffect(x: outer.scaleX, y: outer.scaleY, anchor: Self.anchor)
                        .rotationEffect(.degrees(outer.angle), anchor: Self.anchor)
                    Self.flameLayer(.middle, color: Self.ember)
                        .scaleEffect(x: middle.scaleX, y: middle.scaleY, anchor: Self.anchor)
                        .rotationEffect(.degrees(middle.angle), anchor: Self.anchor)
                    Self.flameLayer(.inner, color: Self.blush)
                        .scaleEffect(x: inner.scaleX, y: inner.scaleY, anchor: Self.anchor)
                        .rotationEffect(.degrees(inner.angle), anchor: Self.anchor)
                }
                .overlay(alignment: .topLeading) {
                    ZStack(alignment: .topLeading) {
                        ForEach(Self.embers.indices, id: \.self) { index in
                            let spec = Self.embers[index]
                            let pose = motion.ember(spec)
                            Circle()
                                .fill(spec.color)
                                .frame(width: spec.diameter, height: spec.diameter)
                                .scaleEffect(pose.scale)
                                .opacity(pose.opacity)
                                .offset(x: pose.position.x - spec.diameter / 2,
                                        y: pose.position.y - spec.diameter / 2)
                        }
                    }
                    .allowsHitTesting(false)
                }
            } keyframes: { _ in
                KeyframeTrack(\.phase) {
                    LinearKeyframe(1, duration: Self.duration)
                }
            }
    }

    /** each blob keeps its own cached speckle texture so the grain moves with the flame without re-running Metal per frame */
    private nonisolated static func flameLayer(_ layer: StreakFlameShape.Layer, color: Color) -> some View {
        StreakFlameShape(layer: layer)
            .fill(color)
            .colorEffect(ShaderLibrary.grain(.float(0.34)))
            .frame(width: Self.flameSize.width, height: Self.flameSize.height)
            .drawingGroup()
    }
}

nonisolated private struct FlameLayerPose {
    var angle: Double
    var scaleX: CGFloat
    var scaleY: CGFloat
}

nonisolated private struct FlameEmber: Sendable {
    let start: Double
    let span: Double
    let origin: CGPoint
    let rise: CGFloat
    let drift: CGFloat
    let sway: CGFloat
    let diameter: CGFloat
    let color: Color
}

nonisolated private struct FlameEmberPose {
    var position: CGPoint
    var scale: CGFloat
    var opacity: Double
}

/** One-shot campfire progress (0…1) driving all three flame layers and the rising embers together. */
nonisolated private struct FlameMotion {
    var phase: Double = 0

    private static func unit(_ t: Double, from start: Double, to end: Double) -> Double {
        guard end > start else { return 0 }
        return min(max((t - start) / (end - start), 0), 1)
    }

    private func layer(from start: Double, to end: Double, angle: Double, angleCycles: Double,
                       angleShift: Double, stretch: Double, stretchCycles: Double, stretchShift: Double) -> FlameLayerPose {
        let u = Self.unit(phase, from: start, to: end)
        let envelope = sin(.pi * u)
        // soft anticipation dip, gentle lick upward, then slow ease back to rest
        let sy = 1 + stretch * envelope * sin(u * .pi * stretchCycles - stretchShift)
        let sx = 1 - (sy - 1) * 0.45
        let deg = angle * envelope * sin(u * .pi * angleCycles - angleShift)
        return FlameLayerPose(angle: deg, scaleX: sx, scaleY: sy)
    }

    var outer: FlameLayerPose {
        layer(from: 0.00, to: 0.80, angle: 4.2, angleCycles: 2.5, angleShift: 0.35,
              stretch: 0.075, stretchCycles: 2.2, stretchShift: 0.45)
    }

    var middle: FlameLayerPose {
        layer(from: 0.04, to: 0.84, angle: 3.4, angleCycles: 2.7, angleShift: 0.50,
              stretch: 0.085, stretchCycles: 2.4, stretchShift: 0.55)
    }

    var inner: FlameLayerPose {
        layer(from: 0.08, to: 0.86, angle: 2.2, angleCycles: 2.3, angleShift: 0.40,
              stretch: 0.070, stretchCycles: 2.2, stretchShift: 0.45)
    }

    func ember(_ spec: FlameEmber) -> FlameEmberPose {
        let p = (phase - spec.start) / spec.span
        guard p > 0, p < 1 else {
            return FlameEmberPose(position: spec.origin, scale: 0.4, opacity: 0)
        }
        let lift = CGFloat(1 - pow(1 - p, 1.8))
        let x = spec.origin.x + spec.drift * CGFloat(p) + spec.sway * CGFloat(sin(p * .pi * 2))
        let y = spec.origin.y - spec.rise * lift
        let fadeIn = min(1, p / 0.18)
        let fadeOut = min(1, (1 - p) / 0.45)
        let opacity = fadeIn * fadeOut * fadeOut * 0.9
        let scale = CGFloat((0.5 + 0.5 * fadeIn) * (0.3 + 0.7 * (1 - p)))
        return FlameEmberPose(position: CGPoint(x: x, y: y), scale: scale, opacity: opacity)
    }
}

/** one of the flame's three blobs: a blunt, leaning slab, a centred ember, and a pink core */
nonisolated struct StreakFlameShape: Shape {
    enum Layer { case outer, middle, inner }
    var layer: Layer = .outer

    /** points around each blob, clockwise from the tip, on a 100 × 100 grid */
    private var points: [CGPoint] {
        switch layer {
        case .outer:
            [CGPoint(x: 70, y: 1), CGPoint(x: 88, y: 3), CGPoint(x: 97, y: 14), CGPoint(x: 99, y: 36),
             CGPoint(x: 100, y: 62), CGPoint(x: 97, y: 82), CGPoint(x: 90, y: 91), CGPoint(x: 56, y: 99),
             CGPoint(x: 18, y: 99), CGPoint(x: 2, y: 93), CGPoint(x: 5, y: 74), CGPoint(x: 16, y: 49),
             CGPoint(x: 30, y: 36), CGPoint(x: 55, y: 11)]
        case .middle:
            [CGPoint(x: 68, y: 25), CGPoint(x: 78, y: 27), CGPoint(x: 82, y: 40), CGPoint(x: 82, y: 62),
             CGPoint(x: 79, y: 81), CGPoint(x: 70, y: 86), CGPoint(x: 25, y: 88), CGPoint(x: 20, y: 82),
             CGPoint(x: 23, y: 68), CGPoint(x: 32, y: 56), CGPoint(x: 42, y: 47), CGPoint(x: 61, y: 29)]
        case .inner:
            [CGPoint(x: 51, y: 47), CGPoint(x: 60, y: 49), CGPoint(x: 61, y: 62), CGPoint(x: 58, y: 81),
             CGPoint(x: 26, y: 84), CGPoint(x: 23, y: 78), CGPoint(x: 30, y: 66), CGPoint(x: 42, y: 52)]
        }
    }

    func path(in rect: CGRect) -> Path {
        let corners = points.map {
            CGPoint(x: rect.minX + $0.x * rect.width / 100, y: rect.minY + $0.y * rect.height / 100)
        }
        // a closed Catmull-Rom curve through the points, so every blob is round with no corners
        var path = Path()
        path.move(to: corners[0])
        for i in corners.indices {
            let p0 = corners[(i + corners.count - 1) % corners.count]
            let p1 = corners[i]
            let p2 = corners[(i + 1) % corners.count]
            let p3 = corners[(i + 2) % corners.count]
            path.addCurve(to: p2,
                          control1: CGPoint(x: p1.x + (p2.x - p0.x) / 6, y: p1.y + (p2.y - p0.y) / 6),
                          control2: CGPoint(x: p2.x - (p3.x - p1.x) / 6, y: p2.y - (p3.y - p1.y) / 6))
        }
        path.closeSubpath()
        return path
    }
}

/// Today's talks, one piece each, across the page: hold the green mic, fill the green bar, earn
/// the orange flame. It's a shallow groove, sunken where the mic is puffy, so it reads as something
/// to look at rather than press.
struct DayBar: View {
    let kept: Int
    let goal: Int
    /** Home is in view. A piece earned behind Talk waits, so its fill is seen. */
    var isActive = true
    /** the last talk's bolt: while it plays, the newest piece's jump and fill run off its clock */
    var bolt: BoltReturn?
    /** every piece full, and played in order from first to last */
    var onFlourish: () -> Void = {}

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /** the pieces filled on screen; nil until the first layout, which shows them already full */
    @State private var shown: Int?
    // a finger run along it plays the full pieces like a xylophone
    @State private var width: CGFloat = 0
    @State private var hops: [Int: Int] = [:]
    @State private var under: Int?
    @State private var run = 0

    private struct Progress: Equatable {
        var kept: Int
        var isActive: Bool
    }

    static let height: CGFloat = 32
    private static let gap: CGFloat = 3
    /** the pieces' inner corners; the bar's two ends are fully round */
    static let corner: CGFloat = 6
    static let fill = Color(red: 0.01, green: 0.68, blue: 0.26)
    private static let track = Color(red: 0.83, green: 0.94, blue: 0.87)
    /** the groove's top edge, in shade */
    private static let shade = Color(red: 0, green: 0.35, blue: 0.15).opacity(0.28)

    var body: some View {
        HStack(spacing: Self.gap) {
            ForEach(0..<goal, id: \.self) { index in
                let piece = shape(index)
                let amount = amount(index)
                let jolt = strike.map { Self.jolt($0, force: bolt?.charge.force ?? 1) } ?? Jolt()
                // the struck piece jumps and squashes; the ones beside it are shoved aside
                let away = index - (min(kept, goal) - 1)
                piece
                    .fill(Self.track.shadow(.inner(color: Self.shade, radius: 1.5, y: 1.5)))
                    .overlay {
                        Spill(amount: amount).fill(Self.fill)
                        // light along the top, like liquid in a tube
                        Spill(amount: amount, shine: (index == 0 ? 15 : 8, index == goal - 1 ? 15 : 8))
                            .fill(.white.opacity(0.36))
                    }
                    .clipShape(piece)
                    .scaleEffect(x: away == 0 ? 1 - jolt.squash * 0.25 : 1, y: away == 0 ? 1 + jolt.squash : 1)
                    .offset(x: abs(away) == 1 ? CGFloat(away) * jolt.shove : 0,
                            y: away == 0 ? -jolt.lift : abs(away) == 1 ? -jolt.lift * 0.3 : 0)
                    .keyframeAnimator(initialValue: 0.0, trigger: hops[index, default: 0]) { piece, hop in
                        piece.scaleEffect(y: 1 + hop * 0.012, anchor: .bottom).offset(y: -hop)
                    } keyframes: { _ in
                        CubicKeyframe(9, duration: 0.09)
                        SpringKeyframe(0, duration: 0.45, spring: .init(duration: 0.28, bounce: 0.5))
                    }
            }
        }
        .frame(height: Self.height)
        .onChange(of: Progress(kept: kept, isActive: isActive), initial: true) {
            guard shown != nil else { shown = kept; return }
            guard isActive, shown != kept else { return }
            // the bolt has already drawn it full
            withAnimation(reduceMotion || strike != nil ? nil : .spring(duration: 0.42, bounce: 0.15)) { shown = kept }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .contentShape(.rect.inset(by: -6))
        .gesture(DragGesture(minimumDistance: 0)
            .onChanged { slide(to: $0.location.x) }
            .onEnded { _ in (under, run) = (nil, 0) })
        .task {
            guard Egg.demo("bar") else { return }
            try? await Task.sleep(for: .seconds(3))
            for index in 0..<goal {
                slide(to: width * (CGFloat(index) + 0.5) / CGFloat(goal))
                try? await Task.sleep(for: .seconds(0.16))
            }
            (under, run) = (nil, 0)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier("dayBar")
        .accessibilityLabel("Today's talks")
        .accessibilityValue("\(kept) of \(goal)")
    }

    private func slide(to x: CGFloat) {
        guard isActive, strike == nil, width > 0 else { return }
        let index = min(goal - 1, max(0, Int(x / width * CGFloat(goal))))
        guard index != under else { return }
        // still going up, one piece at a time?
        run = index == 0 ? 1 : under == index - 1 && run == index ? run + 1 : 0
        under = index
        guard index < (shown ?? kept) else { return }
        play(index)
        if run == goal { flourish() }
    }

    private func play(_ index: Int, volume: Double = 0.5) {
        EggSounds.note(index, volume: volume)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        if !reduceMotion { hops[index, default: 0] += 1 }
    }

    /// A finished day, played end to end: a wave runs back along it and sets off the flame.
    private func flourish() {
        Task {
            try? await Task.sleep(for: .seconds(0.22))
            for index in 0..<goal {
                play(index, volume: 0.32)
                try? await Task.sleep(for: .seconds(0.07))
            }
            onFlourish()
        }
    }

    /// Where one piece is, given the whole bar's frame. Out-of-range pieces give the nearest one.
    static func piece(_ index: Int, of goal: Int, in bar: CGRect) -> CGRect {
        let goal = max(1, goal)
        let width = (bar.width - gap * CGFloat(goal - 1)) / CGFloat(goal)
        let x = bar.minX + CGFloat(min(max(0, index), goal - 1)) * (width + gap)
        return CGRect(x: x, y: bar.minY, width: width, height: bar.height)
    }

    /// Seconds since the bolt hit the bar, negative on its way; nil when there's no bolt.
    private var strike: Double? {
        guard let bolt, !bolt.isReduced, !bolt.finished else { return nil }
        return bolt.t - BoltBeats.hit
    }

    /// How full a piece is, 0–1.
    private func amount(_ index: Int) -> CGFloat {
        guard let strike else { return index < (shown ?? kept) ? 1 : 0 }
        if index < kept - 1 { return 1 }
        guard index == kept - 1, strike >= 0 else { return 0 }
        return max(0.001, Spring(duration: 0.42, bounce: 0.15).value(target: 1, time: strike))
    }

    private struct Jolt {
        var lift: CGFloat = 0
        var squash: CGFloat = 0
        var shove: CGFloat = 0
    }

    /// The struck piece's frame as it jumps, this long after the hit.
    static func jumping(_ piece: CGRect, since strike: Double, force: Double) -> CGRect {
        let jolt = jolt(strike, force: force)
        return piece.insetBy(dx: piece.width * jolt.squash * 0.125, dy: -piece.height * jolt.squash / 2)
            .offsetBy(dx: 0, dy: -jolt.lift)
    }

    private static func jolt(_ strike: Double, force: Double) -> Jolt {
        guard strike >= 0 else { return Jolt() }
        let jolt = jump.value(time: strike)
        return Jolt(lift: jolt.lift * force, squash: jolt.squash * force, shove: jolt.shove * force)
    }

    private static let jump = KeyframeTimeline(initialValue: Jolt()) {
        KeyframeTrack(\.lift) {
            CubicKeyframe(7, duration: 0.09)
            SpringKeyframe(0, duration: 0.5, spring: .init(duration: 0.32, bounce: 0.45))
        }
        KeyframeTrack(\.squash) {
            CubicKeyframe(0.2, duration: 0.09)
            SpringKeyframe(0, duration: 0.5, spring: .init(duration: 0.3, bounce: 0.5))
        }
        KeyframeTrack(\.shove) {
            CubicKeyframe(4, duration: 0.11)
            SpringKeyframe(0, duration: 0.5, spring: .init(duration: 0.34, bounce: 0.4))
        }
    }

    /// Green spreading out from where the bolt struck: a ball as tall as the bar, then all of it.
    nonisolated private struct Spill: Shape {
        var amount: CGFloat
        /** draws the light on it instead, this far in from its two ends once full */
        var shine: (left: CGFloat, right: CGFloat)?
        var animatableData: CGFloat {
            get { amount }
            set { amount = newValue }
        }

        func path(in rect: CGRect) -> Path {
            guard amount > 0 else { return Path() }
            let k = min(1, amount)
            let width = rect.height + (rect.width - rect.height) * k
            let spill = CGRect(x: rect.midX - width / 2, y: rect.minY, width: width, height: rect.height)
            if let shine {
                // on the ball it sits clear of the round edge, then runs out to the ends
                let left = 9 + (shine.left - 9) * k, right = 9 + (shine.right - 9) * k
                return Path(roundedRect: CGRect(x: spill.minX + left, y: spill.minY + 6.5, width: width - left - right, height: 6),
                            cornerRadius: 3)
            }
            // the ends stay round until they reach the piece's own
            return Path(roundedRect: spill, cornerRadius: rect.height / 2 * (1 - k))
        }
    }

    private func shape(_ index: Int) -> UnevenRoundedRectangle {
        let left = index == 0 ? Self.height / 2 : Self.corner
        let right = index == goal - 1 ? Self.height / 2 : Self.corner
        return UnevenRoundedRectangle(topLeadingRadius: left, bottomLeadingRadius: left,
                                      bottomTrailingRadius: right, topTrailingRadius: right)
    }
}

struct StickerWaitState {
    private let remaining: TimeInterval?

    init(slot: DaySlot, now: Date) {
        let deadline = slot.countdownDeadline
        remaining = slot.isGenerating && (deadline ?? .distantPast) <= now ? nil : deadline?.timeIntervalSince(now)
    }

    var dialTime: String? {
        guard let remaining, remaining > 0 else { return nil }
        let seconds = Int(remaining.rounded(.up))
        if seconds >= 3600 { return "\((seconds + 3599) / 3600)h" }
        if seconds >= 300 { return "\((seconds + 59) / 60)m" }
        return VoiceRecording.clock(TimeInterval(seconds))
    }

    var status: String {
        guard let remaining else { return "making your sticker…" }
        let seconds = max(1, Int(remaining.rounded(.up)))
        if seconds >= 3600 { return "\(seconds / 3600)h \(seconds % 3600 / 60)m left" }
        if seconds >= 60 { return "\(seconds / 60)m \(seconds % 60)s left" }
        return "\(seconds)s left"
    }
}

/// The Home chest, with the time to the next sticker beside it. It stays quiet until a sticker is
/// ready; then it says "Open" in the chest's blue and gives a small wiggle now and then.
struct TreasureChest: View {
    let slots: [DaySlot]
    var onDialCenter: (CGPoint) -> Void = { _ in }
    var tilt: Tilt?
    /** off while the chest is still flying here from the seal */
    var showsChest = true
    /** Home is in front, so shaking the phone rattles it */
    var isActive = true
    let onTap: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var wiggles = 0

    private static let size = CGSize(width: 40, height: 40)
    private static let wiggleEvery: TimeInterval = 20

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let ready = slots.count { ($0.until ?? .distantFuture) <= timeline.date }
            let timer = slots.first { ($0.countdownDeadline ?? .distantPast) > timeline.date }
            let wait = timer.map { StickerWaitState(slot: $0, now: timeline.date) }
            let status = [ready > 0 ? "\(ready) ready" : nil,
                          (ready == 0 ? wait : nil).map(\.status)]
                .compactMap { $0 }.joined(separator: ", ")
            let beat = ready > 0 ? Int(timeline.date.timeIntervalSinceReferenceDate / Self.wiggleEvery) : nil
            Button(action: onTap) {
                HStack(spacing: 6) {
                    chest.opacity(showsChest ? 1 : 0)
                    label(ready > 0 ? "Open" : slots.isEmpty ? "+1" : wait?.dialTime,
                          color: ready > 0 ? SealColour.clock.color : HomeLayout.statusInk)
                }
                .frame(height: HomeLayout.countersHeight)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .onChange(of: beat) { _, beat in
                if beat != nil, !reduceMotion { wiggles += 1 }
            }
            .accessibilityIdentifier("pendingStickerQueue")
            .accessibilityLabel("View chest")
            .accessibilityValue(slots.isEmpty ? "empty"
                : "\(slots.count) \(slots.count == 1 ? "sticker" : "stickers"), \(status.isEmpty ? "making your sticker…" : status)")
            .accessibilityHint("Opens the chest")
        }
    }

    private var chest: some View {
        let lean = tilt?.lean
        let shadow = CGSize(width: -CGFloat(lean?.x ?? 0) * 36, height: -CGFloat(lean?.y ?? 0) * 36)
        return Canvas { context, size in
            context.translateBy(x: size.width / 2, y: size.height / 2)
            ChestRenderer.dial.draw(context, width: ChestRenderer.homeWidth, shadowOffset: shadow)
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .keyframeAnimator(initialValue: 0.0, trigger: wiggles) { chest, angle in
            chest.rotationEffect(.degrees(angle), anchor: .bottom)
        } keyframes: { _ in
            CubicKeyframe(-7, duration: 0.10)
            CubicKeyframe(6, duration: 0.13)
            CubicKeyframe(-3, duration: 0.13)
            SpringKeyframe(0, duration: 0.25)
        }
        .modifier(Rattle(isFull: !slots.isEmpty, isActive: isActive && showsChest))
        .onGeometryChange(for: CGPoint.self) { geo in
            let bounds = geo.frame(in: .global)
            return CGPoint(x: bounds.midX, y: bounds.midY)
        } action: { onDialCenter($0) }
    }

    @ViewBuilder
    private func label(_ text: String?, color: Color) -> some View {
        if let text {
            Text(text)
                .font(HomeLayout.statusFont)
                .monospacedDigit()
                .foregroundStyle(color)
                .contentTransition(.numericText(countsDown: true))
                .fixedSize()
        }
    }
}

/** the mic: a pale mint pill, shaded only from inside (deeper green at the rim, most at the
    bottom right), with nothing written on it. It fills a deeper mint as you hold. */
struct GreenMic: View {
    var progress: CGFloat = 0

    static let size = CGSize(width: 146, height: 76)

    private static let face = Color(red: 0.79, green: 0.99, blue: 0.79)
    private static let rim = Color(red: 0.36, green: 0.84, blue: 0.48)
    private static let deep = Color(red: 0.13, green: 0.71, blue: 0.33)
    private static let held = Color(red: 0.80, green: 0.93, blue: 0.80)

    var body: some View {
        // the shading: a soft green all round the inside, and a deeper one at the bottom right
        Capsule()
            .fill(Self.face
                .shadow(.inner(color: Self.rim.opacity(0.9), radius: 9))
                .shadow(.inner(color: Self.deep, radius: 8, x: -5, y: -6)))
            .overlay {
                // the hold fills it from the left; multiplied, so the shading shows through
                GeometryReader { geo in
                    Rectangle()
                        .fill(Self.held)
                        .frame(width: geo.size.width * progress)
                }
                .clipShape(.capsule)
                .blendMode(.multiply)
            }
            .compositingGroup()
            // a narrow page (a book's, or Display Zoom) squeezes it, never below a round button
            .frame(minWidth: Self.size.height, maxWidth: Self.size.width)
            .frame(height: Self.size.height)
    }
}

/** where you are on the left (today, your life, you), the mic on the right */
struct HomeTabBar<Mic: View>: View {
    let onLife: () -> Void
    let onProfile: () -> Void
    @ViewBuilder let mic: Mic

    var body: some View {
        HStack(spacing: 0) {
            // wide gaps between the tabs, so a thumb doesn't land on the wrong one. On a narrow
            // page the gaps close first, then the mic narrows, so it all stays on the page.
            tab("Today", symbol: "house.fill", current: true) {}
            gap
            tab("Your life", symbol: "calendar", current: false, action: onLife)
            gap
            tab("My profile", symbol: "person.fill", current: false, action: onProfile)
            Spacer(minLength: 8)
            mic.layoutPriority(1)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 4)
        .frame(height: HomeLayout.barHeight)
    }

    private var gap: some View { Spacer(minLength: 0).frame(maxWidth: 16) }

    private func tab(_ label: String, symbol: String, current: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(current ? Color.black : Color(white: 0.55))
                .frame(width: 48, height: 48)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(current ? .isSelected : [])
    }
}
