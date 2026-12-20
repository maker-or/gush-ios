import SwiftUI

// Home's own pieces, in its white-page look: the streak flame, the big countdown, the treasure
// chest, the green mic and the tab bar.

/**
 * The streak: a familiar flame and its count, as in Duolingo. The number is consecutive days
 * whose commitment was completed; it turns over with a little pop when it changes. The flame is
 * three soft, leaning blobs, peach round red-orange round pink, with a printed speckle.
 */
struct StreakFlame: View {
    let count: Int

    static let size = CGSize(width: 70, height: 42)
    private static let peach = Color(red: 0.96, green: 0.72, blue: 0.48)
    private static let ember = Color(red: 0.95, green: 0.32, blue: 0.04)
    private static let blush = Color(red: 0.99, green: 0.68, blue: 0.74)
    private static let number = Color(red: 0.96, green: 0.55, blue: 0)

    var body: some View {
        HStack(spacing: 4) {
            ZStack {
                StreakFlameShape(layer: .outer).fill(Self.peach)
                StreakFlameShape(layer: .middle).fill(Self.ember)
                StreakFlameShape(layer: .inner).fill(Self.blush)
            }
            .compositingGroup()
            .colorEffect(ShaderLibrary.grain(.float(0.34)))
            .frame(width: 31, height: 40)
            Text(count, format: .number)
                .font(.system(size: 26, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Self.number)
                .contentTransition(.numericText(value: Double(count)))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }
        .frame(minWidth: Self.size.width)
        .frame(height: Self.size.height)
        .fixedSize(horizontal: true, vertical: false)
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier("collectibleCount")
        .accessibilityLabel("Current streak")
        .accessibilityValue(Text(count, format: .number))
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

/** an arc of a circle open at the bottom: it starts at the gap's left edge and runs clockwise over the top */
nonisolated struct ChestRing: Shape {
    /** how much of the circle the arc covers, 0…1 */
    var arc: CGFloat

    var animatableData: CGFloat {
        get { arc }
        set { arc = newValue }
    }

    func path(in rect: CGRect) -> Path {
        // SwiftUI's angles run clockwise from 3 o'clock: start half the chest's 100° gap past 6 o'clock
        let start = Angle.degrees(90 + 50)
        var path = Path()
        path.addArc(center: CGPoint(x: rect.midX, y: rect.midY), radius: min(rect.width, rect.height) / 2,
                    startAngle: start, endAngle: start + .degrees(360 * Double(arc)), clockwise: false)
        return path
    }
}

struct StickerWaitState {
    private let remaining: TimeInterval?
    private let total: TimeInterval

    init(slot: DaySlot, now: Date) {
        let deadline = slot.countdownDeadline
        remaining = slot.isGenerating && (deadline ?? .distantPast) <= now ? nil : deadline?.timeIntervalSince(now)
        if let until = deadline, let kept = slot.keptAt {
            total = max(1, until.timeIntervalSince(kept))
        } else {
            total = GushStore.prototypeWait
        }
    }

    var progress: CGFloat? { remaining.map { CGFloat(1 - min(max($0 / total, 0), 1)) } }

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

/// The Home chest shows the next countdown and the number of additional stickers.
struct TreasureChest: View {
    let slots: [DaySlot]
    var onDialCenter: (CGPoint) -> Void = { _ in }
    var tilt: Tilt?
    let onTap: () -> Void

    /** the ring around the chest: open at the bottom, where the time sits in the gap */
    private static let ringSize: CGFloat = 62
    private static let ringWidth: CGFloat = 5.5
    private static let gap = Angle.degrees(100)
    private static let ringTop = Color(red: 0.84, green: 0.36, blue: 0.07)
    private static let ringBottom = Color(red: 1, green: 0.68, blue: 0)
    private static let label = Color(red: 0.66, green: 0.33, blue: 0.16)

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let ready = slots.count { ($0.until ?? .distantFuture) <= timeline.date }
            let timer = slots.first { ($0.countdownDeadline ?? .distantPast) > timeline.date }
            let wait = timer.map { StickerWaitState(slot: $0, now: timeline.date) }
            let status = [ready > 0 ? "\(ready) ready" : nil,
                          (ready == 0 ? wait : nil).map(\.status)]
                .compactMap { $0 }.joined(separator: ", ")
            Button(action: onTap) {
                dial(wait: wait, ready: wait == nil && ready > 0, more: max(0, slots.count - 1))
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("pendingStickerQueue")
            .accessibilityLabel("View chest")
            .accessibilityValue(slots.isEmpty ? "empty"
                : "\(slots.count) \(slots.count == 1 ? "sticker" : "stickers"), \(status.isEmpty ? "making your sticker…" : status)")
            .accessibilityHint("Opens the chest")
        }
        // the row is shorter than the dial: it hangs from the top, and the time and count spill below
        .frame(width: Self.ringSize + 12, height: HomeLayout.statusHeight, alignment: .top)
    }

    /**
     * The chest in its ring. While a sticker is on its way, the ring runs down from the full arc as it
     * gets closer, with the time left in the gap; with only ready ones, it's whole. `more` counts the
     * other stickers, including any that are ready.
     */
    private func dial(wait: StickerWaitState?, ready: Bool, more: Int) -> some View {
        let arc = 1 - Self.gap.degrees / 360
        let left: CGFloat? = slots.isEmpty || ready ? 1 : wait?.progress.map { 1 - $0 }
        let ring = LinearGradient(colors: [Self.ringTop, Self.ringBottom], startPoint: .top, endPoint: .bottom)
        return VStack(spacing: -4) {
            ZStack {
                if left != nil || wait != nil {
                    ChestRing(arc: arc)
                        .stroke(Self.ringBottom.opacity(0.18), style: StrokeStyle(lineWidth: Self.ringWidth, lineCap: .round))
                }
                if let left, left > 0 {
                    ChestRing(arc: arc * left)
                        .stroke(ring, style: StrokeStyle(lineWidth: Self.ringWidth, lineCap: .round))
                        .animation(.linear(duration: 1), value: left)
                }
                let lean = tilt?.lean
                let shadow = CGSize(width: -CGFloat(lean?.x ?? 0) * 36, height: -CGFloat(lean?.y ?? 0) * 36)
                Canvas { context, size in
                    context.translateBy(x: size.width / 2, y: size.height / 2)
                    ChestRenderer.dial.draw(context, width: 34, shadowOffset: shadow)
                }
            }
            .frame(width: Self.ringSize, height: Self.ringSize)
            .onGeometryChange(for: CGPoint.self) { geo in
                let bounds = geo.frame(in: .global)
                return CGPoint(x: bounds.midX, y: bounds.midY)
            } action: { onDialCenter($0) }
            if slots.isEmpty {
                Text("+1")
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .foregroundStyle(Self.label)
                    .offset(y: -11)
            }
            if let time = wait?.dialTime {
                Text(time)
                    .font(.system(size: 21, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(Self.label)
                    .contentTransition(.numericText(countsDown: true))
                    // in the gap, level with the ring's two ends
                    .offset(y: -17)
            }
            if more > 0 {
                Text("+\(more)")
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundStyle(Self.label)
                    .offset(y: -14)
            }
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
