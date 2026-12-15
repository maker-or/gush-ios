import SwiftUI

/**
 * Today's spots: a cluster of grey pebbles, one for each talk in the day's commitment.
 * Every saved recording makes a soft flower bloom out of the next pebble — its colours and
 * petals are seeded by that recording, so no two days flower the same way. Past the goal,
 * extra talks share one extra pebble with a small flower.
 */
struct DayPebbles: View {
    let date: Date
    var pendingGem: GemReward?
    var previewGems: PreviewGems?
    var impact: GemImpact?

    @Environment(GushStore.self) private var store
    @Environment(\.calendar) private var calendar
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(GushStore.dailyTalkGoalKey) private var savedGoal = 0
    @AppStorage(GushStore.reminderCountKey) private var legacyReminders = 0

    static let pebbleSize = CGSize(width: 62, height: 50)
    static let cellWidth: CGFloat = 72
    static let cellHeight: CGFloat = 88
    private static let rowSpacing: CGFloat = 2

    /** how `sockets` pebbles gather: pairs, then the five-pebble cluster, then rows of three */
    static func rows(for sockets: Int) -> [Int] {
        switch max(1, sockets) {
        case 1: return [1]
        case 2: return [2]
        case 3: return [3]
        case 4: return [2, 2]
        case 5: return [3, 2]
        default:
            let count = max(1, sockets)
            return Array(stride(from: 0, to: count, by: 3)).map { min(3, count - $0) }
        }
    }

    /** how tall the cluster stands, keeping room for the bonus pebble */
    static func height(goal: Int) -> CGFloat {
        let rows = rows(for: max(1, goal + 1)).count
        return CGFloat(rows) * cellHeight + CGFloat(max(0, rows - 1)) * rowSpacing
    }

    var body: some View {
        let gems = TicketGems.on(date, store: store, calendar: calendar,
                                  configuredGoal: GushStore.dailyTalkGoal(saved: savedGoal, legacyReminders: legacyReminders),
                                  pendingGem: pendingGem, previewGems: previewGems)
        let shown = shownRecordings()
        let rows = Self.rows(for: gems.sockets)
        VStack(spacing: Self.rowSpacing) {
            ForEach(rows.indices, id: \.self) { row in
                let start = rows[..<row].reduce(0, +)
                HStack(spacing: 2) {
                    ForEach(start..<(start + rows[row]), id: \.self) { index in
                        cell(index, gems: gems, shown: shown)
                    }
                }
            }
        }
        // room for the bonus pebble is always kept, so earning it doesn't move anything
        .frame(height: Self.height(goal: gems.goal), alignment: .top)
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier("todaysSpots")
        .accessibilityLabel("Today, \(gems.completed) of \(gems.goal) spots.")
        .accessibilityValue("\(gems.total) \(gems.total == 1 ? "spot" : "spots")")
    }

    /** the last spot to flower. Only its arrival starts the knock, so later redraws don't play it again. */
    private var playing: GemImpact? {
        guard let impact, !reduceMotion, calendar.isDate(impact.day, inSameDayAs: date) else { return nil }
        return impact
    }

    /** today's kept recordings, holding back one whose flower is still on its way */
    private func shownRecordings() -> [DaySlot] {
        var recordings = store.ticketGems(on: date, calendar: calendar)
        if let id = pendingGem?.slotID { recordings.removeAll { $0.id == id } }
        return recordings
    }

    private func cell(_ index: Int, gems: TicketGems, shown: [DaySlot]) -> some View {
        let isExtra = index == gems.goal
        let filled = isExtra ? gems.extra > 0 : index < gems.completed
        let variant = flowerVariant(for: index, shown: shown, gems: gems)
        let hit = playing.map { $0.completesGoal || index == gems.landed } ?? false
        let finished = playing?.completesGoal ?? false
        return ZStack(alignment: .bottom) {
            BloomingFlower(variant: variant, bloom: filled ? 1 : 0, scale: isExtra ? 0.8 : 1)
                .frame(width: Self.cellWidth, height: 56)
                .offset(y: -24)
                .accessibilityHidden(true)
            pebble(index: index, filled: filled, isExtra: isExtra, extra: gems.extra, variant: variant, gems: gems)
        }
        .frame(width: Self.cellWidth, height: Self.cellHeight, alignment: .bottom)
        .animation(reduceMotion ? nil : .spring(duration: 0.85, bounce: 0.35), value: filled)
        // the pebble takes the knock when its flower lands; a finished day makes them all hop in turn
        .keyframeAnimator(initialValue: CGFloat(1), trigger: playing?.date) { view, scale in
            view.scaleEffect(scale)
        } keyframes: { _ in
            if hit {
                LinearKeyframe(1, duration: finished ? 0.05 * Double(index) : 0)
                CubicKeyframe(0.9, duration: 0.07)
                CubicKeyframe(1.07, duration: 0.12)
                SpringKeyframe(1, duration: 0.4, spring: .bouncy)
            } else {
                LinearKeyframe(1, duration: 0.01)
            }
        }
    }

    private func pebble(index: Int, filled: Bool, isExtra: Bool, extra: Int,
                         variant: FlowerVariant, gems: TicketGems) -> some View {
        let rotations: [Double] = [-3, 2, -1, 3, -2, 1]
        let squashes: [CGSize] = [CGSize(width: 1, height: 1), CGSize(width: 0.97, height: 1.02),
                                  CGSize(width: 1.03, height: 0.98), CGSize(width: 0.98, height: 1.01),
                                  CGSize(width: 1.01, height: 0.99), CGSize(width: 0.99, height: 1.02)]
        let squash = squashes[index % squashes.count]
        let greyTop = filled ? Color(red: 0.80, green: 0.79, blue: 0.75) : Color(red: 0.78, green: 0.78, blue: 0.78)
        let greyBottom = filled ? Color(red: 0.66, green: 0.65, blue: 0.60) : Color(red: 0.66, green: 0.66, blue: 0.66)
        return PebbleShape(variant: index)
            .fill(LinearGradient(colors: [greyTop, greyBottom], startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay {
                PebbleShape(variant: index)
                    .strokeBorder(Color(red: 0.35, green: 0.35, blue: 0.35), lineWidth: 4)
            }
            .overlay {
                // a soft sheen along the top, and shade pooling at the foot
                Ellipse()
                    .fill(Color.white.opacity(0.16))
                    .frame(width: Self.pebbleSize.width * 0.5, height: Self.pebbleSize.height * 0.24)
                    .offset(x: -Self.pebbleSize.width * 0.14, y: -Self.pebbleSize.height * 0.24)
                    .blur(radius: 3)
                    .mask(PebbleShape(variant: index))
                Ellipse()
                    .fill(Color.black.opacity(0.10))
                    .frame(width: Self.pebbleSize.width * 0.62, height: Self.pebbleSize.height * 0.26)
                    .offset(x: Self.pebbleSize.width * 0.06, y: Self.pebbleSize.height * 0.3)
                    .blur(radius: 4)
                    .mask(PebbleShape(variant: index))
            }
            .overlay(alignment: .bottomTrailing) {
                if isExtra, extra > 1 {
                    Text("×\(extra)")
                        .font(.system(size: 10, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color(white: 0.35))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Color.white.opacity(0.9)))
                        .offset(x: 4, y: 6)
                }
            }
            .frame(width: Self.pebbleSize.width, height: Self.pebbleSize.height)
            .scaleEffect(x: squash.width, y: squash.height)
            .rotationEffect(.degrees(rotations[index % rotations.count]))
            .anchorPreference(key: GemLandingAnchor.self, value: .bounds) {
                gems.target == index
                    ? GemLandingAnchor.Location(bounds: $0, cut: .hexagon, color: variant.palette.core,
                                                completesGoal: gems.landingCompletesGoal,
                                                day: date, receives: gems.expectsGem) : nil
            }
    }

    /** the flower this pebble grows: from its own recording when there is one, from the one on its way otherwise */
    private func flowerVariant(for index: Int, shown: [DaySlot], gems: TicketGems) -> FlowerVariant {
        if index < shown.count { return FlowerVariant(seed: Self.seed(for: shown[index])) }
        if index == gems.target, let pendingID = pendingGem?.slotID,
           let slot = store.ticketGems(on: date, calendar: calendar).first(where: { $0.id == pendingID }) {
            return FlowerVariant(seed: Self.seed(for: slot))
        }
        let day = UInt64(max(0, Int64(date.timeIntervalSinceReferenceDate)))
        return FlowerVariant(seed: day ^ (UInt64(index &+ 1) &* 0x9E37_79B9_7F4A_7C15))
    }

    /** stable across launches: the same recording always grows the same flower */
    private static func seed(for slot: DaySlot) -> UInt64 {
        var hash: UInt64 = 0xCBF2_9CE4_8422_2325
        let when = slot.keptAt ?? slot.date ?? .distantPast
        let text = "\(slot.kind.key)|\(slot.id)|\(Int(when.timeIntervalSinceReferenceDate))"
        for scalar in text.unicodeScalars {
            hash ^= UInt64(scalar.value)
            hash &*= 0x0000_0100_0000_01B3
        }
        return hash
    }
}

/** A smooth, irregular stone: rounded points with a per-variant wobble, joined by soft curves. */
nonisolated struct PebbleShape: InsettableShape {
    var variant = 0
    var insetAmount: CGFloat = 0

    func inset(by amount: CGFloat) -> PebbleShape {
        PebbleShape(variant: variant, insetAmount: insetAmount + amount)
    }

    func path(in rect: CGRect) -> Path {
        let rect = rect.insetBy(dx: insetAmount, dy: insetAmount)
        let base: [CGPoint] = [
            CGPoint(x: 0.16, y: 0.30), CGPoint(x: 0.36, y: 0.12), CGPoint(x: 0.66, y: 0.10),
            CGPoint(x: 0.86, y: 0.28), CGPoint(x: 0.94, y: 0.56), CGPoint(x: 0.78, y: 0.84),
            CGPoint(x: 0.48, y: 0.96), CGPoint(x: 0.20, y: 0.86), CGPoint(x: 0.06, y: 0.56)
        ]
        let wobbles: [CGFloat] = [1.0, 0.98, 1.02, 0.99, 1.03, 0.97, 1.01, 0.99, 1.0]
        let points = base.enumerated().map { index, point in
            let wobble = wobbles[(variant + index) % wobbles.count]
            return CGPoint(x: rect.midX + (point.x - 0.5) * rect.width * wobble,
                           y: rect.midY + (point.y - 0.5) * rect.height * wobble)
        }
        func point(_ a: CGPoint, _ b: CGPoint, _ t: CGFloat) -> CGPoint {
            CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
        }
        // mostly straight edges between the stones' facets, with short soft corners
        var path = Path()
        path.move(to: point(points[points.count - 1], points[0], 0.78))
        for i in points.indices {
            let next = points[(i + 1) % points.count]
            path.addQuadCurve(to: point(points[i], next, 0.22), control: points[i])
        }
        path.closeSubpath()
        return path
    }
}

/** One recording's flower: palette, petals and lean, all seeded so it blooms the same way every time. */
struct FlowerVariant {
    struct Palette {
        let core: Color
        let deep: Color
        let light: Color
        let halo: Color
        let stem: Color
    }

    let palette: Palette
    let petalCount: Int
    let lean: CGFloat
    let headScale: CGFloat
    let rotation: Double

    private static let palettes: [Palette] = [
        Palette(core: Color(red: 1.0, green: 0.35, blue: 0.24), deep: Color(red: 1.0, green: 0.48, blue: 0.35),
                light: Color(red: 1.0, green: 0.76, blue: 0.66), halo: Color(red: 1.0, green: 0.85, blue: 0.78),
                stem: Color(red: 0.31, green: 0.56, blue: 0.48)),
        Palette(core: Color(red: 0.36, green: 0.49, blue: 1.0), deep: Color(red: 0.50, green: 0.63, blue: 1.0),
                light: Color(red: 0.77, green: 0.82, blue: 1.0), halo: Color(red: 0.85, green: 0.89, blue: 1.0),
                stem: Color(red: 0.31, green: 0.56, blue: 0.48)),
        Palette(core: Color(red: 0.60, green: 0.42, blue: 1.0), deep: Color(red: 0.72, green: 0.61, blue: 1.0),
                light: Color(red: 0.89, green: 0.83, blue: 1.0), halo: Color(red: 0.92, green: 0.88, blue: 1.0),
                stem: Color(red: 0.36, green: 0.58, blue: 0.50)),
        Palette(core: Color(red: 1.0, green: 0.54, blue: 0.24), deep: Color(red: 1.0, green: 0.70, blue: 0.42),
                light: Color(red: 1.0, green: 0.88, blue: 0.72), halo: Color(red: 1.0, green: 0.92, blue: 0.80),
                stem: Color(red: 0.31, green: 0.56, blue: 0.48)),
        Palette(core: Color(red: 1.0, green: 0.36, blue: 0.54), deep: Color(red: 1.0, green: 0.52, blue: 0.68),
                light: Color(red: 1.0, green: 0.78, blue: 0.86), halo: Color(red: 1.0, green: 0.87, blue: 0.91),
                stem: Color(red: 0.36, green: 0.58, blue: 0.50))
    ]

    init(seed: UInt64) {
        var rng = SplitMix(seed: seed)
        palette = Self.palettes[Int(rng.next() * Double(Self.palettes.count)) % Self.palettes.count]
        petalCount = 5 + Int(rng.next() * 3)
        lean = CGFloat(rng.next() * 22 - 11)
        headScale = CGFloat(0.9 + rng.next() * 0.25)
        rotation = rng.next() * 26 - 13
    }
}

/**
 * A soft, dreamy flower growing out of its pebble: a curved stem, one leaf, and translucent
 * petals that unfurl as `bloom` goes from 0 to 1. At rest it stays still.
 */
struct BloomingFlower: View {
    let variant: FlowerVariant
    /** 0 hidden in the stone … 1 fully bloomed */
    let bloom: Double
    var scale: CGFloat = 1

    var body: some View {
        GeometryReader { geo in
            let base = CGPoint(x: geo.size.width / 2, y: geo.size.height - 1)
            let stemHeight = geo.size.height * 0.52 * scale
            let headRadius = 21.5 * scale * variant.headScale * (0.65 + 0.35 * bloom)
            let head = CGPoint(x: base.x + variant.lean * bloom,
                               y: base.y - stemHeight * bloom - headRadius * 0.72)
            ZStack {
                // stem, curving up to the head
                Path { path in
                    path.move(to: base)
                    path.addQuadCurve(to: head,
                                      control: CGPoint(x: base.x + (head.x - base.x) * 0.25,
                                                       y: base.y - (base.y - head.y) * 0.55))
                }
                .stroke(LinearGradient(colors: [variant.palette.stem, variant.palette.stem.mix(with: .white, by: 0.35)],
                                       startPoint: .bottom, endPoint: .top),
                        style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .opacity(bloom)
                // one leaf partway up
                Ellipse()
                    .fill(variant.palette.stem.opacity(0.8))
                    .frame(width: 17 * scale, height: 8 * scale)
                    .rotationEffect(.degrees(variant.lean >= 0 ? -32 : 148))
                    .position(x: (base.x + head.x) / 2 + (variant.lean >= 0 ? 9 : -9) * scale,
                              y: (base.y + head.y) / 2 + 4)
                    .opacity(bloom)
                    .scaleEffect(bloom)
                // the head: a hazy halo, unfurling petals, and a spotted centre
                Circle()
                    .fill(variant.palette.halo.opacity(0.65 * bloom))
                    .frame(width: headRadius * 3.4, height: headRadius * 3.4)
                    .position(head)
                    .blur(radius: 6)
                ForEach(0..<variant.petalCount, id: \.self) { i in
                    let angle = Double(i) * 360 / Double(variant.petalCount) + variant.rotation - (1 - bloom) * 26
                    Ellipse()
                        .fill(LinearGradient(colors: [variant.palette.light, variant.palette.deep],
                                             startPoint: .top, endPoint: .bottom))
                        .frame(width: headRadius * 1.02, height: headRadius * 1.62)
                        .offset(y: -headRadius * 0.66)
                        .frame(width: headRadius * 2, height: headRadius * 2)
                        .scaleEffect(x: 1, y: 0.62 + 0.38 * bloom)
                        .rotationEffect(.degrees(angle))
                        .position(head)
                        .opacity((i.isMultiple(of: 2) ? 0.8 : 0.6) * bloom)
                }
                .blur(radius: 0.6)
                Circle()
                    .fill(RadialGradient(colors: [variant.palette.core.mix(with: .white, by: 0.35),
                                                  variant.palette.core, variant.palette.deep],
                                         center: .topLeading, startRadius: 0, endRadius: headRadius))
                    .frame(width: headRadius * 0.92, height: headRadius * 0.92)
                    .position(head)
                    .opacity(bloom)
                ForEach(dots, id: \.self) { dot in
                    Circle()
                        .fill(Color.white.opacity(0.5 * bloom))
                        .frame(width: 1.8 * scale, height: 1.8 * scale)
                        .position(x: head.x + dot.x * headRadius, y: head.y + dot.y * headRadius)
                }
            }
        }
        .opacity(bloom <= 0.01 ? 0 : 1)
        .accessibilityHidden(true)
    }

    private var dots: [CGPoint] {
        [CGPoint(x: -0.22, y: -0.14), CGPoint(x: 0.16, y: -0.24), CGPoint(x: 0.02, y: 0.1), CGPoint(x: -0.1, y: 0.22)]
    }
}

/**
 * What flies to the pebble: a closed bud on its stone, in the flower's own colour.
 * It builds bottom-up in the socket, then the pebble's flower takes over.
 */
struct RewardBloom: View {
    let color: Color

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width, height = geo.size.height
            let midX = width / 2
            ZStack {
                // the stone it will grow from
                PebbleShape(variant: 0)
                    .fill(LinearGradient(colors: [Color(red: 0.82, green: 0.82, blue: 0.82),
                                                  Color(red: 0.68, green: 0.68, blue: 0.68)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                    .overlay {
                        PebbleShape(variant: 0)
                            .strokeBorder(Color(red: 0.35, green: 0.35, blue: 0.35), lineWidth: max(2, width * 0.05))
                    }
                    .frame(width: width * 0.78, height: height * 0.52)
                    .position(x: midX, y: height * 0.76)
                // the stem nub
                Path { path in
                    path.move(to: CGPoint(x: midX, y: height * 0.56))
                    path.addQuadCurve(to: CGPoint(x: midX, y: height * 0.98),
                                      control: CGPoint(x: midX + width * 0.04, y: height * 0.78))
                }
                .stroke(Color(red: 0.31, green: 0.56, blue: 0.48),
                        style: StrokeStyle(lineWidth: max(2, width * 0.045), lineCap: .round))
                // folded petals, still closed
                ForEach(0..<5, id: \.self) { i in
                    let angle = Double(i) * 72 - 18
                    Ellipse()
                        .fill(LinearGradient(colors: [color.mix(with: .white, by: 0.45), color],
                                             startPoint: .top, endPoint: .bottom))
                        .frame(width: width * 0.26, height: width * 0.44)
                        .offset(y: -width * 0.17)
                        .frame(width: width * 0.5, height: width * 0.5)
                        .rotationEffect(.degrees(angle))
                        .position(x: midX, y: height * 0.36)
                        .opacity(i.isMultiple(of: 2) ? 0.95 : 0.78)
                }
                Circle()
                    .fill(color.mix(with: .black, by: 0.08))
                    .frame(width: width * 0.2, height: width * 0.2)
                    .position(x: midX, y: height * 0.36)
            }
        }
        .accessibilityHidden(true)
    }
}
