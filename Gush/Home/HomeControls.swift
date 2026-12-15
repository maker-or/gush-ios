import SwiftUI

extension Gush {
    /** Home's golden yellow: the chest's frame */
    static let gold = Color(red: 1.0, green: 0.79, blue: 0.0)
}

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

/**
 * The sticker tray, as a treasure chest: a gold frame whose lid slants out to a wide band across the
 * middle, then tapers in to a flat base. Brown boards are set into the lid and the body, and an
 * octagonal lock with a keyhole sits on the band. The gold stands proud of the boards and shades
 * them; tip the phone and that shade shifts. Tapping it opens the tray. VoiceOver hears what's inside.
 */
struct TreasureChest: View {
    let slots: [DaySlot]
    var tilt: Tilt?
    let onTap: () -> Void

    static let size = CGSize(width: 46, height: 43)
    private static let gold = Gush.gold
    private static let goldDeep = Color(red: 0.86, green: 0.62, blue: 0.0)
    private static let wood = Color(red: 0.69, green: 0.34, blue: 0.16)
    private static let woodLight = Color(red: 0.83, green: 0.44, blue: 0.21)
    private static let ink = Color(red: 0.30, green: 0.13, blue: 0.03)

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
            let status = [ready > 0 ? "\(ready) ready to peel" : nil,
                          (ready == 0 ? wait : nil).map(\.status)]
                .compactMap { $0 }.joined(separator: ", ")
            Button(action: onTap) {
                dial(wait: wait, ready: wait == nil && ready > 0, more: max(0, slots.count - 1))
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("pendingStickerQueue")
            .accessibilityLabel("Sticker tray")
            .accessibilityValue(slots.isEmpty ? "empty"
                : "\(slots.count) \(slots.count == 1 ? "sticker" : "stickers"), \(status.isEmpty ? "making your sticker…" : status)")
            .accessibilityHint("Opens the sticker tray")
        }
        // the row is shorter than the dial: it hangs from the top, and the time and count spill below
        .frame(width: Self.ringSize + 12, height: HomeLayout.statusHeight, alignment: .top)
    }

    /**
     * The chest in its ring. While a sticker is on its way, the ring runs down from the full arc as it
     * gets closer, with the time left in the gap; with only ready ones, it's whole. `more` counts the
     * other stickers in the tray, ready or not.
     */
    private func dial(wait: StickerWaitState?, ready: Bool, more: Int) -> some View {
        let arc = 1 - Self.gap.degrees / 360
        let left: CGFloat? = ready ? 1 : wait?.progress.map { 1 - $0 }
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
                chest.scaleEffect(0.74)
            }
            .frame(width: Self.ringSize, height: Self.ringSize)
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

    private var chest: some View {
        // -1…1: x leans right, y leans towards you; the light stays put, so the shade falls the other way
        let lean = tilt.map { CGSize(width: CGFloat($0.lean.x), height: CGFloat($0.lean.y)) } ?? .zero
        let fall = CGSize(width: 0.8 - lean.width * 1.5, height: 1.6 - lean.height * 1.5)
        let boards = Self.wood
            .shadow(.inner(color: Self.ink.opacity(0.55), radius: 2, x: fall.width, y: fall.height))
            .shadow(.inner(color: Self.woodLight, radius: 1.2, x: -0.8, y: -0.4))
        return ZStack {
            RoundedPolygon(points: ChestOutline.frame, radius: 2.5)
                .fill(Self.gold.shadow(.inner(color: Self.goldDeep, radius: 1.5, y: 1)))
            // the boards, set back: the gold's edge shades them from above
            RoundedPolygon(points: ChestOutline.lid, radius: 0.8).fill(boards)
            RoundedPolygon(points: ChestOutline.body, radius: 0.8).fill(boards)
            // the lock stands proud of the band, so it casts a little shade below it
            RoundedPolygon(points: ChestOutline.lock, radius: 1)
                .fill(Self.gold.shadow(.inner(color: Self.goldDeep, radius: 1, y: 0.8)))
                .shadow(color: Self.ink.opacity(0.35), radius: 1, x: fall.width * 0.6, y: fall.height * 0.6)
            Keyhole()
                .fill(Self.wood)
                .frame(width: Self.size.width * 0.08, height: Self.size.height * 0.15)
                .offset(y: Self.size.height * (0.455 - 0.5))
        }
        .frame(width: Self.size.width, height: Self.size.height)
    }
}

/** the chest's pieces, as points from 0 to 1 across and down it (traced from the drawing) */
nonisolated enum ChestOutline {
    /** all of it: the lid's slanted posts (open between them at the top), the wide band, the body
        tapering to its base */
    static let frame: [CGPoint] = [
        CGPoint(x: 0.164, y: 0), CGPoint(x: 0.836, y: 0), CGPoint(x: 1, y: 0.29), CGPoint(x: 0.975, y: 0.46),
        CGPoint(x: 0.836, y: 1), CGPoint(x: 0.164, y: 1), CGPoint(x: 0.025, y: 0.46), CGPoint(x: 0, y: 0.29)
    ]
    /** the lid's boards, between the slanted posts and above the band, reaching the top edge so
        the lid reads open between the posts */
    static let lid: [CGPoint] = [
        CGPoint(x: 0.29, y: 0), CGPoint(x: 0.71, y: 0), CGPoint(x: 0.875, y: 0.366), CGPoint(x: 0.125, y: 0.366)
    ]
    /** the body's boards, below the band, narrowing to the base */
    static let body: [CGPoint] = [
        CGPoint(x: 0.181, y: 0.549), CGPoint(x: 0.819, y: 0.549), CGPoint(x: 0.752, y: 0.876), CGPoint(x: 0.248, y: 0.876)
    ]
    /** the lock: an octagon on the band */
    static let lock: [CGPoint] = {
        let left = 0.342, right = 0.658, top = 0.284, bottom = 0.609, cutX = 0.085, cutY = 0.088
        return [
            CGPoint(x: left + cutX, y: top), CGPoint(x: right - cutX, y: top),
            CGPoint(x: right, y: top + cutY), CGPoint(x: right, y: bottom - cutY),
            CGPoint(x: right - cutX, y: bottom), CGPoint(x: left + cutX, y: bottom),
            CGPoint(x: left, y: bottom - cutY), CGPoint(x: left, y: top + cutY)
        ]
    }()
}

/** a polygon from points 0…1 across and down its frame, every corner softly rounded */
nonisolated struct RoundedPolygon: Shape {
    let points: [CGPoint]
    var radius: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let p = points.map { CGPoint(x: rect.minX + $0.x * rect.width, y: rect.minY + $0.y * rect.height) }
        guard p.count > 2 else { return Path() }
        var path = Path()
        // start halfway along the last edge, then round every corner on the way past it
        path.move(to: CGPoint(x: (p[p.count - 1].x + p[0].x) / 2, y: (p[p.count - 1].y + p[0].y) / 2))
        for i in p.indices {
            path.addArc(tangent1End: p[i], tangent2End: p[(i + 1) % p.count], radius: radius)
        }
        path.closeSubpath()
        return path
    }
}

/** a keyhole: a round head over a foot that widens to the bottom */
nonisolated struct Keyhole: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        var head = Path(ellipseIn: CGRect(x: rect.minX, y: rect.minY, width: w, height: w))
        var foot = Path()
        foot.move(to: CGPoint(x: rect.midX - w * 0.18, y: rect.minY + w * 0.7))
        foot.addLine(to: CGPoint(x: rect.midX + w * 0.18, y: rect.minY + w * 0.7))
        foot.addLine(to: CGPoint(x: rect.midX + w * 0.42, y: rect.maxY))
        foot.addLine(to: CGPoint(x: rect.midX - w * 0.42, y: rect.maxY))
        foot.closeSubpath()
        head = head.union(foot)
        return head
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
