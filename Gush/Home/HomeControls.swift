import SwiftUI

extension Gush {
    /** Home's golden yellow: the chest's frame */
    static let gold = Color(red: 1.0, green: 0.79, blue: 0.0)
}

// Home's own pieces, in its white-page look: the streak flame, the big countdown, the treasure
// chest, the green mic and the tab bar.

/**
 * The streak: a familiar flame and its count, as in Duolingo. The number is consecutive days
 * whose commitment was completed; it turns over with a little pop when it changes.
 */
struct StreakFlame: View {
    let count: Int

    static let size = CGSize(width: 64, height: 42)

    var body: some View {
        HStack(spacing: 3) {
            StreakFlameShape()
                .fill(LinearGradient(colors: [Color(red: 1, green: 0.62, blue: 0.15),
                                              Color(red: 1, green: 0.42, blue: 0.12)],
                                     startPoint: .top, endPoint: .bottom))
                .overlay {
                    StreakFlameShape()
                        .fill(Color(red: 1, green: 0.78, blue: 0.42))
                        .frame(width: 15, height: 20)
                        .offset(y: 7)
                }
                .frame(width: 27, height: 36)
            Text(count, format: .number)
                .font(.system(size: 24, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Color(red: 0.96, green: 0.45, blue: 0))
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

/** a soft teardrop flame, leaning a little to the right */
nonisolated struct StreakFlameShape: Shape {
    func path(in rect: CGRect) -> Path {
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * rect.width / 100, y: rect.minY + y * rect.height / 100)
        }
        var path = Path()
        path.move(to: point(52, 98))
        path.addCurve(to: point(84, 80), control1: point(68, 96), control2: point(82, 92))
        path.addCurve(to: point(80, 50), control1: point(88, 66), control2: point(84, 58))
        path.addCurve(to: point(57, 5), control1: point(76, 36), control2: point(68, 18))
        path.addCurve(to: point(37, 33), control1: point(49, 17), control2: point(39, 25))
        path.addCurve(to: point(19, 57), control1: point(25, 43), control2: point(13, 51))
        path.addCurve(to: point(52, 98), control1: point(17, 73), control2: point(29, 92))
        path.closeSubpath()
        return path
    }
}

/** a ticket with a square step cut out of each corner, every corner (in and out) softly rounded */
nonisolated struct SteppedTicket: InsettableShape {
    var notch: CGSize
    var radius: CGFloat
    var inset: CGFloat = 0

    func inset(by amount: CGFloat) -> SteppedTicket {
        SteppedTicket(notch: notch, radius: radius, inset: inset + amount)
    }

    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: inset, dy: inset)
        let nx = min(notch.width, r.width / 3), ny = min(notch.height, r.height / 3)
        let points = [
            CGPoint(x: r.minX + nx, y: r.minY), CGPoint(x: r.maxX - nx, y: r.minY),
            CGPoint(x: r.maxX - nx, y: r.minY + ny), CGPoint(x: r.maxX, y: r.minY + ny),
            CGPoint(x: r.maxX, y: r.maxY - ny), CGPoint(x: r.maxX - nx, y: r.maxY - ny),
            CGPoint(x: r.maxX - nx, y: r.maxY), CGPoint(x: r.minX + nx, y: r.maxY),
            CGPoint(x: r.minX + nx, y: r.maxY - ny), CGPoint(x: r.minX, y: r.maxY - ny),
            CGPoint(x: r.minX, y: r.minY + ny), CGPoint(x: r.minX + nx, y: r.minY + ny)
        ]
        let corner = max(0, min(radius, nx / 2, ny / 2))
        var path = Path()
        // start halfway along the last edge, then round every corner on the way past it
        let last = points[points.count - 1], first = points[0]
        path.move(to: CGPoint(x: (last.x + first.x) / 2, y: (last.y + first.y) / 2))
        for i in points.indices {
            path.addArc(tangent1End: points[i], tangent2End: points[(i + 1) % points.count], radius: corner)
        }
        path.closeSubpath()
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

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let ready = slots.count { ($0.until ?? .distantFuture) <= timeline.date }
            let timer = slots.first { ($0.countdownDeadline ?? .distantPast) > timeline.date }
            let status = [ready > 0 ? "\(ready) ready to peel" : nil,
                          (ready == 0 ? timer : nil).map { StickerWaitState(slot: $0, now: timeline.date).status }]
                .compactMap { $0 }.joined(separator: ", ")
            Button(action: onTap) {
                chest
                    .frame(width: 48, height: 48)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("pendingStickerQueue")
            .accessibilityLabel("Sticker tray")
            .accessibilityValue(slots.isEmpty ? "empty"
                : "\(slots.count) \(slots.count == 1 ? "sticker" : "stickers"), \(status.isEmpty ? "making your sticker…" : status)")
            .accessibilityHint("Opens the sticker tray")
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

/**
 * The next sticker's countdown, big and bold in the corner. When one's ready it says "Peel".
 * Tapping opens the sticker tray. With nothing on its way it's empty.
 */
struct StickerCountdown: View {
    let slots: [DaySlot]
    let onTap: () -> Void

    var body: some View {
        if !slots.isEmpty {
            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                let ready = slots.count { ($0.until ?? .distantFuture) <= timeline.date }
                // the store orders waiting stickers by deadline
                let timer = slots.first { ($0.countdownDeadline ?? .distantPast) > timeline.date }
                let clock = timer?.countdownDeadline.map { Self.clock($0.timeIntervalSince(timeline.date)) }
                let status = [ready > 0 ? "\(ready) ready to peel" : nil,
                              (ready == 0 ? timer : nil).map { StickerWaitState(slot: $0, now: timeline.date).status }]
                    .compactMap { $0 }.joined(separator: ", ")
                Button(action: onTap) {
                    Text(ready > 0 ? "Peel" : clock ?? "Making…")
                        .font(.system(size: ready > 0 || clock != nil ? 46 : 28, weight: .heavy))
                        .monospacedDigit()
                        .foregroundStyle(.black)
                        .contentTransition(.numericText(countsDown: true))
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .accessibilityIdentifier("stickerQueueTime")
                }
                .buttonStyle(.plain)
                .frame(minHeight: 44)
                .accessibilityIdentifier("pendingStickerQueue")
                .accessibilityLabel("Sticker tray")
                .accessibilityValue("\(slots.count) \(slots.count == 1 ? "sticker" : "stickers"), \(status.isEmpty ? "making your sticker…" : status)")
                .accessibilityHint("Opens the sticker tray")
            }
        }
    }

    /** 2:00, or 1:05:00 past an hour */
    static func clock(_ interval: TimeInterval) -> String {
        let seconds = max(0, Int(interval.rounded(.up)))
        let h = seconds / 3600, m = seconds % 3600 / 60, s = seconds % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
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
