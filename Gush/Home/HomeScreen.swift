import SwiftUI

/// The day’s sticker canvas. Swipe the date or hold and drag a sticker. Tap the pile to spread it
/// across a canvas bigger than the screen (drag the background to look around); tap a spread
/// sticker to hear that moment; pinch together (or "stack") to pile it back up.
private struct Place {
    /** offset from the center of the sticker pile, as fractions of `sheetWidth` */
    let dx: CGFloat
    let dy: CGFloat
    /** width, as a fraction of `sheetWidth` */
    let width: CGFloat
    let rotation: Double
}

private let sheetAspect: CGFloat = 1.65

/**
 * Where stickers land when the pile spreads, as fractions of the spread canvas (which is wider and
 * taller than the screen). The first four land in view; the rest sit past the edges, so there's
 * something to find by dragging around. Past the list, places wrap round with a nudge.
 */
private let spreadSpots: [(x: CGFloat, y: CGFloat, rotation: Double)] = [
    (0.32, 0.40, -8), (0.66, 0.36, 9), (0.40, 0.62, 5), (0.70, 0.66, -6),
    (0.12, 0.52, 7), (0.88, 0.50, -10), (0.50, 0.88, 4), (0.20, 0.15, -5), (0.80, 0.14, 8),
]

/** the spread canvas, as multiples of the screen */
private let spreadScale = CGSize(width: 1.7, height: 1.35)

/**
 * Center-stacked cluster: stickers overlap each other in the middle of the sheet, with varied
 * rotations and sizes like a physical pile. Any slot ID outside this map falls back to a spiral.
 */
private let stackPlaces: [Int: Place] = [
    0: Place(dx: -0.16, dy: -0.15, width: 0.39, rotation: -11),
    4: Place(dx: 0.17, dy: -0.14, width: 0.36, rotation: 13),
    7: Place(dx: 0.00, dy: -0.02, width: 0.40, rotation: 3),
    5: Place(dx: -0.19, dy: 0.05, width: 0.38, rotation: -8),
    6: Place(dx: 0.19, dy: 0.05, width: 0.34, rotation: 10),
    1: Place(dx: -0.14, dy: 0.17, width: 0.37, rotation: -10),
    2: Place(dx: 0.15, dy: 0.18, width: 0.33, rotation: 8),
    3: Place(dx: 0.00, dy: 0.11, width: 0.35, rotation: -4),
    // the showcase: every kind of sticker piled in the center (-screen stickers)
    10: Place(dx: -0.17, dy: -0.17, width: 0.33, rotation: -10),
    11: Place(dx: 0.16, dy: -0.16, width: 0.33, rotation: 11),
    12: Place(dx: -0.18, dy: 0.01, width: 0.31, rotation: 6),
    13: Place(dx: 0.18, dy: 0.00, width: 0.36, rotation: -8),
    14: Place(dx: -0.01, dy: -0.09, width: 0.35, rotation: 2),
    15: Place(dx: 0.02, dy: 0.07, width: 0.29, rotation: 14),
    16: Place(dx: -0.16, dy: 0.16, width: 0.32, rotation: -13),
    17: Place(dx: 0.16, dy: 0.16, width: 0.36, rotation: 7),
    18: Place(dx: -0.02, dy: 0.21, width: 0.38, rotation: -4),
    19: Place(dx: 0.03, dy: -0.21, width: 0.30, rotation: 5),
]

struct HomeScreen: View {
    @Environment(GushStore.self) private var store
    @Binding var surface: HomeSurface
    @Binding var matColor: Int
    var onTalk: () -> Void = {}
    var onProfile: () -> Void = {}
    /** pinch the day together to zoom out to your life */
    var onZoomOut: () -> Void = {}
    /** open with the pile already spread (`-screen spread`) */
    var startSpread = false
    /** home is what's on screen (nothing covering it): a countdown only bursts at zero if so */
    var isFront = true
    /** a waiting sticker is ready and "open it" was tapped */
    var onOpen: (DaySlot) -> Void = { _ in }
    /** for trying the opening over and over while it's being designed: open a sticker again */
    var onReplay: (() -> Void)?

    @State private var tilt = Tilt()
    /** where stickers have been moved to, as fractions of the canvas (missing: where they start) */
    @State private var moved: [Int: CGPoint] = [:]
    @State private var held: Int?
    @State private var zOrder: [Int] = []
    @State private var dragStart: CGPoint?
    @State private var talking = false
    @State private var pinchFired = false
    /** the pile thrown out across the canvas */
    @State private var spread = false
    /** where spread stickers were moved to, in points on the spread canvas (missing: their spot) */
    @State private var spreadMoved: [Int: CGPoint] = [:]
    /** how far the spread canvas has been dragged from centred */
    @State private var pan: CGSize = .zero
    @State private var panStart: CGSize?
    /** the spread sticker lifted onto its moment's sheet */
    @State private var picked: Int?
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /** bumped when a countdown reaches zero while you watch */
    @State private var celebrate = 0

    private var art: StickerArt { .shared }

    /** the pile: opened stickers only (waiting ones are the countdown, the one opening is over home) */
    private var ids: [Int] { store.slots.filter { $0.isOpen && $0.id != store.opening }.map(\.id) }

    /** how wide a sticker is on home, as a fraction of the sheet */
    private static let stickerWidth: CGFloat = 0.36

    /** How wide a newly opened sticker is on a home screen this size. */
    static func newStickerWidth(in canvas: CGSize) -> CGFloat {
        min(480, canvas.width, canvas.height / sheetAspect) * stickerWidth
    }
    private var isLightWall: Bool { surface == .wall }
    private var homeInk: Color {
        switch surface {
        case .wall:
            Color(red: 0.14, green: 0.14, blue: 0.15)
        case .dusk, .sky:
            Color(red: 81 / 255, green: 110 / 255, blue: 136 / 255)
        case .mat:
            HomeSurface.mat.colorScheme(matColor: matColor) == .dark
                ? Color(red: 1, green: 0.97, blue: 0.83)
                : Color(red: 0x04 / 255, green: 0x1A / 255, blue: 0x2E / 255)
        }
    }

    var body: some View {
        GeometryReader { geo in
            let canvas = geo.size
            let sheetWidth = min(480, canvas.width, canvas.height / sheetAspect)
            let origin = geo.frame(in: .global).origin
            let layout = Dictionary(uniqueKeysWithValues: ids.enumerated().map { index, id in
                (id, placement(for: id, index: index, sheetWidth: sheetWidth, canvas: canvas, origin: origin))
            })
            let centers = spread ? spreadCenters(layout, canvas: canvas) : currentCenters(layout, canvas: canvas)
            let orderedIDs = stackOrderedIDs
            let sheetTop = canvas.height * 0.4

            ZStack(alignment: .topLeading) {
                // the background: drag it to look around the spread canvas
                Color.clear
                    .contentShape(.rect)
                    .gesture(panGesture(canvas: canvas))

                // the date, centered near the top; while something's waiting, the countdown instead
                let waiting = store.waiting
                ZStack {
                    if waiting.isEmpty {
                        SheetDate(sheetWidth: sheetWidth, ink: homeInk, opacity: isLightWall ? 0.50 : 0.72)
                            .transition(.opacity)
                    } else {
                        Countdown(waiting: waiting, isFront: isFront, ink: homeInk, width: canvas.width,
                                  celebrate: $celebrate, onOpen: onOpen)
                            .transition(reduceMotion ? .opacity : .scale(scale: 0.6).combined(with: .opacity))
                    }
                }
                .animation(.spring(duration: 0.6, bounce: 0.35), value: waiting.isEmpty)
                .position(x: canvas.width / 2, y: canvas.height * 0.15)
                .opacity(picked == nil ? 1 : 0)

                // stickers stacked on top of each other in the center
                ForEach(Array(orderedIDs.enumerated()), id: \.element) { order, id in
                    if let item = layout[id], let center = centers[id] {
                        let lifted = picked == id
                        let index = ids.firstIndex(of: id) ?? order
                        let rotation = lifted ? -3 : spread ? spreadSpot(index).rotation : item.rotation
                        piece(id, width: lifted ? liftedWidth(canvas) : item.size.width * (spread ? 1.3 : 1), lift: lifted ? 0.6 : nil)
                            .scaleEffect(held == id ? 1.08 : 1)
                            .rotationEffect(.degrees(rotation))
                            .position(lifted ? CGPoint(x: canvas.width / 2, y: sheetTop) : center)
                            .opacity(picked == nil || lifted ? 1 : 0.35)
                            .animation(held == id || (spread && panStart != nil) ? nil
                                       : .spring(duration: 0.55, bounce: 0.28).delay(spreading ? Double(order) * 0.03 : 0),
                                       value: center)
                            .animation(.spring(duration: 0.5, bounce: 0.25), value: picked)
                            .animation(.spring(duration: 0.3, bounce: 0.4), value: held == id)
                            .zIndex(lifted ? 170 : stackZIndex(for: id, in: orderedIDs))
                            .onTapGesture { tapSticker(id) }
                            .gesture(drag(id, layout: layout, canvas: canvas))
                            .accessibilityAddTraits(.isButton)
                            .accessibilityHint(spread ? "Opens this moment" : "Spreads the day out")
                    }
                }

                // a moment opened: the day dims, its sheet rises, the sticker sticks across its top
                Color.black.opacity(picked == nil ? 0 : 0.18)
                    .ignoresSafeArea()
                    .allowsHitTesting(picked != nil)
                    .onTapGesture { put() }
                    .zIndex(150)

                if let picked, let slot = slot(picked) {
                    MomentSheet(
                        moment: LifeMoment(kind: slot.kind, time: Self.time(slot), said: slot.said),
                        stickerOverlap: liftedWidth(canvas) / art.aspect(slot.kind) / 2,
                        onClose: put
                    )
                    .frame(height: canvas.height - sheetTop + geo.safeAreaInsets.bottom)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .offset(y: geo.safeAreaInsets.bottom)
                    .transition(.move(edge: .bottom))
                    .zIndex(160)
                }

                // zero, while you watched: confetti over the whole screen
                Confetti(trigger: celebrate, origin: UnitPoint(x: 0.5, y: 0.15), count: 140)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .zIndex(180)

                // bottom-center hold-to-talk pill
                TalkPill(pressing: $talking, surface: surface, matColor: matColor, onTalk: onTalk)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, 12)
                    .zIndex(100)
            }
            .frame(width: canvas.width, height: canvas.height, alignment: .topLeading)
            .contentShape(.rect)
            .simultaneousGesture(
                MagnifyGesture()
                    .onChanged { value in
                        guard !pinchFired, held == nil, picked == nil, value.magnification < 0.8 else { return }
                        pinchFired = true
                        // a spread day stacks back up first; a stacked one zooms out to your life
                        if spread { stack() } else { onZoomOut() }
                    }
                    .onEnded { _ in pinchFired = false }
            )
        }
        .background {
            HomeSurfaceBackground(surface: surface, matColor: matColor)
                .ignoresSafeArea()
        }
        .toolbar {
            // while the opening's being designed: peel and stick one of today's stickers again
            ToolbarItemGroup(placement: .topBarLeading) {
                if let onReplay, picked == nil, !ids.isEmpty {
                    Button("Open a sticker again", systemImage: "arrow.counterclockwise", action: onReplay)
                        .tint(.secondary)
                }
            }
            ToolbarItemGroup(placement: .topBarTrailing) {
                // pile the day back up: the same as pinching a spread day together. It joins the
                // other two in the same pill while the day is spread, and leaves when it's stacked.
                if spread && picked == nil {
                    Button("Stack the day back up", systemImage: "square.stack", action: stack)
                        .tint(.secondary)
                }
                // the same place pinching the day together goes, for anyone who can't pinch
                Button("Your life", systemImage: "calendar", action: onZoomOut)
                    .tint(.secondary)
                Button("My profile", systemImage: "person.crop.circle", action: onProfile)
                    .tint(.secondary)
            }
        }
        .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
        .sensoryFeedback(.impact(weight: .medium), trigger: held) { _, now in now != nil }
        .sensoryFeedback(.impact(weight: .light), trigger: spread)
        .sensoryFeedback(.impact(weight: .light), trigger: picked)
        .accessibilityAction(.escape) {
            if picked != nil { put() } else if spread { stack() }
        }
        .onAppear {
            tilt.start()
            if startSpread { tapSticker(ids.first ?? 0) }
        }
        // a sticker just stuck down by hand lands on top of the pile
        .onChange(of: store.opening) { old, new in
            if let old, new == nil { bringToFront(old) }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { tilt.start() } else { tilt.stop() }
        }
    }

    // MARK: - the pieces

    private struct Placement {
        let size: CGSize
        /** half the rotated box, for keeping clear of the edges */
        let extent: CGSize
        let start: CGPoint
        let rotation: Double
    }

    private var stackOrderedIDs: [Int] {
        let current = ids
        let kept = zOrder.filter { current.contains($0) }
        let added = current.filter { !kept.contains($0) }
        return kept + added
    }

    private func stackZIndex(for id: Int, in ordered: [Int]) -> Double {
        if held == id { return Double(ordered.count + 10) }
        return Double((ordered.firstIndex(of: id) ?? 0) + 1)
    }

    private func bringToFront(_ id: Int) {
        var next = stackOrderedIDs
        next.removeAll { $0 == id }
        next.append(id)
        zOrder = next
    }

    private func slot(_ id: Int) -> DaySlot? { store.slots.first { $0.id == id } }

    private func place(for id: Int, index: Int) -> Place {
        if let preset = stackPlaces[id] { return preset }
        let angle = Double(index) * 2.39996
        let radius = 0.06 + 0.045 * Double(index % 4)
        return Place(
            dx: CGFloat(cos(angle) * radius),
            dy: CGFloat(sin(angle) * radius),
            width: Self.stickerWidth,
            rotation: Double((index % 5) - 2) * 5.5
        )
    }

    /** `origin`: where the canvas is on screen, for stickers stuck down by hand (kept on screen) */
    private func placement(for id: Int, index: Int, sheetWidth: CGFloat, canvas: CGSize, origin: CGPoint) -> Placement {
        let aspect = slot(id).map { art.aspect($0.kind) } ?? 1
        if let placed = store.placed[id] {
            // straight, where it was let go, the size it was stuck down at
            let size = CGSize(width: placed.width, height: placed.width / aspect)
            let extent = CGSize(width: min(size.width / 2, canvas.width / 2), height: min(size.height / 2, canvas.height / 2))
            let center = CGPoint(x: placed.center.x - origin.x, y: placed.center.y - origin.y)
            return Placement(size: size, extent: extent, start: center, rotation: 0)
        }
        let p = place(for: id, index: index)
        let width = sheetWidth * p.width
        let size = CGSize(width: width, height: width / aspect)
        let angle = p.rotation * .pi / 180
        let extent = CGSize(
            width: min((abs(cos(angle)) * size.width + abs(sin(angle)) * size.height) / 2, canvas.width / 2),
            height: min((abs(sin(angle)) * size.width + abs(cos(angle)) * size.height) / 2, canvas.height / 2)
        )
        let center = CGPoint(
            x: canvas.width / 2 + p.dx * sheetWidth,
            y: canvas.height * 0.51 + p.dy * sheetWidth
        )
        return Placement(size: size, extent: extent, start: center, rotation: p.rotation)
    }

    private func currentCenters(_ layout: [Int: Placement], canvas: CGSize) -> [Int: CGPoint] {
        var out: [Int: CGPoint] = [:]
        for (id, p) in layout {
            let at = moved[id].map { CGPoint(x: $0.x * canvas.width, y: $0.y * canvas.height) } ?? p.start
            out[id] = StickerCollision.constrain(at, p.extent, canvas)
        }
        return out
    }

    @ViewBuilder
    private func piece(_ id: Int, width: CGFloat, lift: CGFloat? = nil) -> some View {
        if let slot = slot(id) {
            SlotView(slot: slot, width: width, lift: lift ?? (held == id ? 1 : 0), tilt: tilt)
        }
    }

    // MARK: - spreading the pile

    /** true for the moment the pile is flying apart, so the stickers leave one after another */
    @State private var spreading = false

    private func spreadSpot(_ index: Int) -> (x: CGFloat, y: CGFloat, rotation: Double) {
        let base = spreadSpots[index % spreadSpots.count]
        let lap = CGFloat(index / spreadSpots.count)
        return (min(0.95, base.x + lap * 0.06), min(0.95, base.y + lap * 0.08), base.rotation)
    }

    private func spreadSize(_ canvas: CGSize) -> CGSize {
        CGSize(width: canvas.width * spreadScale.width, height: canvas.height * spreadScale.height)
    }

    /** where the spread canvas's top-left corner is on screen */
    private func spreadOrigin(_ canvas: CGSize) -> CGPoint {
        let world = spreadSize(canvas)
        return CGPoint(x: (canvas.width - world.width) / 2 + pan.width, y: (canvas.height - world.height) / 2 + pan.height)
    }

    private func spreadCenters(_ layout: [Int: Placement], canvas: CGSize) -> [Int: CGPoint] {
        let world = spreadSize(canvas)
        let origin = spreadOrigin(canvas)
        var out: [Int: CGPoint] = [:]
        for (index, id) in ids.enumerated() {
            let spot = spreadSpot(index)
            let at = spreadMoved[id] ?? CGPoint(x: spot.x * world.width, y: spot.y * world.height)
            out[id] = CGPoint(x: origin.x + at.x, y: origin.y + at.y)
        }
        return out
    }

    /** the most the spread canvas can be dragged each way before its edge comes into view */
    private func clampPan(_ pan: CGSize, _ canvas: CGSize) -> CGSize {
        let world = spreadSize(canvas)
        let maxX = (world.width - canvas.width) / 2
        let maxY = (world.height - canvas.height) / 2
        return CGSize(width: min(max(pan.width, -maxX), maxX), height: min(max(pan.height, -maxY), maxY))
    }

    private func panGesture(canvas: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 6)
            .onChanged { value in
                guard spread, picked == nil else { return }
                if panStart == nil { panStart = pan }
                pan = clampPan(CGSize(width: panStart!.width + value.translation.width,
                                      height: panStart!.height + value.translation.height), canvas)
            }
            .onEnded { value in
                guard spread, let start = panStart else { return }
                panStart = nil
                // a flick carries on a little, then settles
                let thrown = CGSize(width: start.width + value.predictedEndTranslation.width,
                                    height: start.height + value.predictedEndTranslation.height)
                withAnimation(.spring(duration: 0.6, bounce: 0.1)) { pan = clampPan(thrown, canvas) }
            }
    }

    /** Tap the pile to spread it; tap a spread sticker to open its moment. */
    private func tapSticker(_ id: Int) {
        guard held == nil else { return }
        if spread {
            withAnimation(.spring(duration: 0.5, bounce: 0.2)) { picked = id }
        } else {
            spreading = true
            withAnimation(.spring(duration: 0.55, bounce: 0.28)) { spread = true }
            Task {
                try? await Task.sleep(for: .seconds(0.6))
                spreading = false
            }
        }
    }

    /** Pile the spread day back up in the middle. Moved stickers remember their spread spots. */
    private func stack() {
        picked = nil
        withAnimation(.spring(duration: 0.5, bounce: 0.22)) {
            spread = false
            pan = .zero
        }
    }

    private func put() {
        withAnimation(.spring(duration: 0.45, bounce: 0.15)) { picked = nil }
    }

    private func liftedWidth(_ canvas: CGSize) -> CGFloat { min(canvas.width * 0.56, 260) }

    private static func time(_ slot: DaySlot) -> String {
        if case let .open(at) = slot.state { return at }
        return ""
    }

    /** Press and hold to pick a sticker up and move it around the pile. */
    private func drag(_ id: Int, layout: [Int: Placement], canvas: CGSize) -> some Gesture {
        LongPressGesture(minimumDuration: 0.3)
            .sequenced(before: DragGesture(minimumDistance: 0))
            .onChanged { value in
                guard case let .second(true, drag) = value else { return }
                guard picked == nil else { return }
                if held != id {
                    held = id
                    bringToFront(id)
                    dragStart = (spread ? spreadCenters(layout, canvas: canvas) : currentCenters(layout, canvas: canvas))[id]
                }
                guard let drag, let start = dragStart, let extent = layout[id]?.extent else { return }
                let to = CGPoint(x: start.x + drag.translation.width, y: start.y + drag.translation.height)
                if spread {
                    // moved on the spread canvas, kept inside its edges
                    let origin = spreadOrigin(canvas)
                    let world = spreadSize(canvas)
                    let at = StickerCollision.constrain(CGPoint(x: to.x - origin.x, y: to.y - origin.y), extent, world)
                    spreadMoved[id] = at
                    return
                }
                let next = StickerCollision.constrain(to, extent, canvas)
                moved[id] = CGPoint(x: next.x / canvas.width, y: next.y / canvas.height)
            }
            .onEnded { _ in
                held = nil
                dragStart = nil
            }
    }
}

/** One sticker on the sheet. */
private struct SlotView: View {
    let slot: DaySlot
    let width: CGFloat
    let lift: CGFloat
    let tilt: Tilt

    var body: some View {
        let at: String = if case let .open(time) = slot.state { time } else { "" }
        StickerView(kind: slot.kind, width: width, tilt: tilt.lean, lift: lift)
            .accessibilityLabel("\(slot.kind.key), \(at)")
    }
}

/**
 * Your stickers and your profile, top right: one Liquid Glass pill holding both, like the grouped
 * toolbar buttons in Photos and Mail. Each half is its own button and reacts on its own.
 */
#Preview {
    HomeScreen(surface: .constant(.mat), matColor: .constant(MatColor.green))
        .environment(GushStore())
        .preferredColorScheme(.light)
}
