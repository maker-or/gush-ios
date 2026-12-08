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
    /** The open moment is shared with Root so an automatic presentation cannot interrupt it. */
    @Binding var picked: Int?
    var onTalk: () -> Void = {}
    var onProfile: () -> Void = {}
    /** pinch the day together to zoom out to your life */
    var onZoomOut: () -> Void = {}
    /** open with the pile already spread (`-screen spread`) */
    var startSpread = false
    /** Home is in front, so the ready timer can give a small pop. */
    var isFront = true
    /** A ready sticker was picked in the tray. */
    var onOpen: (DaySlot) -> Void = { _ in }
    var onTrayVisibility: (Bool) -> Void = { _ in }
    @State private var queuePresented = false
    @State private var queuedReveal: DaySlot?

    @State private var tilt = Tilt()
    /** where stickers have been moved to, as fractions of the canvas (missing: where they start) */
    @State private var moved: [Int: CGPoint] = [:]
    @State private var held: Int?
    @State private var zOrder: [Int] = []
    @State private var dragStart: CGPoint?
    @State private var press: StickerPress?
    @State private var pickUp: Task<Void, Never>?
    @GestureState private var touchingSticker: Int?
    @State private var landings: [Int: Landing] = [:]
    @State private var touchdown = 0
    @State private var stuck = 0

    private struct StickerPress {
        let id: Int
        let since: ContinuousClock.Instant
        var cancelled = false
    }

    private struct Landing {
        let started: Date
        let velocity: Double
    }
    @State private var talking = false
    @State private var pinchFired = false
    /** the pile thrown out across the canvas */
    @State private var spread = false
    /** where spread stickers were moved to, in points on the spread canvas (missing: their spot) */
    @State private var spreadMoved: [Int: CGPoint] = [:]
    /** how far the spread canvas has been dragged from centred */
    @State private var pan: CGSize = .zero
    @State private var panStart: CGSize?
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var art: StickerArt { .shared }

    /** the pile: opened stickers only (waiting ones are the countdown, the one opening is over home) */
    private var ids: [Int] { store.slots.filter { $0.isOpen && $0.id != store.opening }.map(\.id) }

    /** Home sizes are relative to the sheet, so placed stickers grow with the rest of the pile. */
    private static let stickerScale: CGFloat = 0.44 / 0.36
    private static let stickerWidth: CGFloat = 0.44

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

                let waiting = store.waiting
                SheetDate(sheetWidth: sheetWidth, ink: homeInk, opacity: isLightWall ? 0.50 : 0.72)
                    .position(x: canvas.width / 2, y: canvas.height * 0.15)
                    .opacity(picked == nil ? 1 : 0)

                // stickers stacked on top of each other in the center
                ForEach(Array(ids.enumerated()), id: \.element) { index, id in
                    if let item = layout[id], let center = centers[id], let slot = slot(id) {
                        let lifted = picked == id
                        let order = orderedIDs.firstIndex(of: id) ?? index
                        let width = lifted ? liftedWidth(canvas) : item.size.width * (spread ? 1.3 : 1)
                        let rotation = lifted ? -3 : spread ? spreadSpot(index).rotation : item.rotation
                        ZStack {
                            piece(id, width: width, lift: lifted ? 0.6 : nil)
                                .allowsHitTesting(false)
                            // The hit target stays put as the sticker changes from flat to the lay shader.
                            Rectangle().fill(.clear)
                                .frame(width: width, height: width / art.aspect(slot.kind))
                                .contentShape(.rect)
                                .gesture(drag(id, layout: layout, canvas: canvas))
                        }
                            .rotationEffect(.degrees(rotation))
                            .position(lifted ? CGPoint(x: canvas.width / 2, y: sheetTop) : center)
                            .opacity(picked == nil || lifted ? 1 : 0.35)
                            .animation(positionAnimation(for: id, order: order), value: center)
                            .animation(.spring(duration: 0.5, bounce: 0.25), value: picked)
                            .animation(.spring(duration: 0.3, bounce: 0.4), value: held == id)
                            .zIndex(lifted ? 170 : stackZIndex(for: id, in: orderedIDs))
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(stickerLabel(slot))
                            .accessibilityIdentifier("daySticker-\(id)")
                            .accessibilityAddTraits(.isButton)
                            .accessibilityAction { tapSticker(id) }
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
                        moment: slot.lifeMoment,
                        stickerOverlap: liftedWidth(canvas) / art.aspect(slot.kind) / 2,
                        allowsPlayback: isFront,
                        onClose: put
                    )
                    .frame(height: canvas.height - sheetTop + geo.safeAreaInsets.bottom)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .offset(y: geo.safeAreaInsets.bottom)
                    .transition(.move(edge: .bottom))
                    .zIndex(160)
                }

                // Balance the trailing pocket with an empty leading slot so Talk never shifts.
                HStack(spacing: 13) {
                    Color.clear.frame(width: StickerPocket.hitWidth, height: 1)
                        .accessibilityHidden(true)
                        .allowsHitTesting(false)
                    TalkPill(pressing: $talking, surface: surface, matColor: matColor, onTalk: onTalk)
                    ZStack {
                        if let next = waiting.first {
                            StickerPocket(next: next, count: waiting.count, surface: surface, matColor: matColor,
                                          isFront: isFront && !queuePresented && picked == nil) {
                                onTrayVisibility(true)
                                queuePresented = true
                            }
                            .transition(reduceMotion ? .opacity : .offset(y: 14).combined(with: .opacity))
                        }
                    }
                    .frame(width: StickerPocket.hitWidth, height: 76)
                    .animation(reduceMotion ? nil : .spring(duration: 0.38, bounce: 0.2), value: waiting.isEmpty)
                }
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
                        clearPress()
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
        .sheet(isPresented: $queuePresented, onDismiss: {
            if let slot = queuedReveal { onOpen(slot) }
            queuedReveal = nil
            onTrayVisibility(false)
        }) {
            PendingStickers(onOpen: { slot in
                queuedReveal = slot
                queuePresented = false
            })
            .presentationDetents([.medium, .large])
        }
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                // pile the day back up: the same as pinching a spread day together. It joins the
                // other two in the same pill while the day is spread, and leaves when it's stacked.
                if spread && picked == nil {
                    Button("Stack the day back up", systemImage: "square.stack") { stack() }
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
        .sensoryFeedback(.impact(weight: .light), trigger: touchdown)
        .sensoryFeedback(.impact(weight: .medium), trigger: stuck)
        .task { if !reduceMotion { await StickerLaydown.prewarm() } }
        .sensoryFeedback(.impact(weight: .light), trigger: spread)
        .sensoryFeedback(.impact(weight: .light), trigger: picked)
        .accessibilityAction(.escape) {
            if picked != nil { put() } else if spread { stack() }
        }
        .onAppear {
            tilt.start()
            if startSpread { tapSticker(ids.first ?? 0) }
        }
        .onChange(of: store.opening) { old, new in
            if new != nil {
                // Reset beneath the reveal card so the pile is already stacked when Home reappears.
                stack(animated: false)
            } else if let old {
                bringToFront(old)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { tilt.start() }
            else { tilt.stop(); clearPress() }
        }
        .onChange(of: touchingSticker) { previous, current in
            guard let previous, current == nil, let press, press.id == previous else { return }
            // On cancellation there may be no onEnded. Give a normal release its turn first.
            Task { @MainActor in
                await Task.yield()
                guard touchingSticker == nil, self.press?.since == press.since else { return }
                if held == previous, !reduceMotion, let slot = slot(previous) {
                    startLanding(previous, kind: slot.kind, velocity: 0)
                }
                clearPress()
            }
        }
        .onChange(of: reduceMotion) { _, reduced in
            if reduced { tilt.stop() } else if scenePhase == .active { tilt.start() }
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

    private func stickerLabel(_ slot: DaySlot) -> String {
        let at = if case let .open(time) = slot.state { time } else { "" }
        return "\(slot.kind.key), \(at)"
    }

    private func place(for id: Int, index: Int) -> Place {
        if let preset = stackPlaces[id] {
            return Place(dx: preset.dx, dy: preset.dy, width: preset.width * Self.stickerScale, rotation: preset.rotation)
        }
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
            // Keep the drop point, but use today's sheet size even for previously placed stickers.
            let width = Self.newStickerWidth(in: canvas)
            let size = CGSize(width: width, height: width / aspect)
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

    private func positionAnimation(for id: Int, order: Int) -> Animation? {
        if held == id || (spread && panStart != nil) { return nil }
        if let landing = landings[id] {
            return .interpolatingSpring(duration: 0.3, bounce: 0, initialVelocity: landing.velocity)
        }
        return .spring(duration: 0.55, bounce: 0.28).delay(spreading ? Double(order) * 0.03 : 0)
    }

    @ViewBuilder
    private func piece(_ id: Int, width: CGFloat, lift: CGFloat? = nil) -> some View {
        if let slot = slot(id) {
            SlotView(slot: slot, width: width, lift: lift ?? (held == id ? 1 : 0), tilt: tilt,
                     carried: !reduceMotion && held == id, releasedAt: reduceMotion ? nil : landings[id]?.started)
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
    private func stack(animated: Bool = true) {
        var transaction = Transaction(animation: animated ? .spring(duration: 0.5, bounce: 0.22) : nil)
        transaction.disablesAnimations = !animated
        withTransaction(transaction) {
            picked = nil
            spreading = false
            spread = false
            pan = .zero
            panStart = nil
        }
    }

    private func put() {
        withAnimation(.spring(duration: 0.45, bounce: 0.15)) { picked = nil }
    }

    private func liftedWidth(_ canvas: CGSize) -> CGFloat { min(canvas.width * 0.56, 260) }

    /** Press and hold to pick a sticker up and move it around the pile. */
    private func drag(_ id: Int, layout: [Int: Placement], canvas: CGSize) -> some Gesture {
        let threshold = Duration.milliseconds(300)
        return DragGesture(minimumDistance: 0, coordinateSpace: .global)
            .updating($touchingSticker) { _, touch, _ in touch = id }
            .onChanged { drag in
                guard picked == nil, !pinchFired else { return }
                if press == nil {
                    let since = ContinuousClock.now
                    press = StickerPress(id: id, since: since)
                    pickUp = Task { @MainActor in
                        do { try await Task.sleep(for: threshold) } catch { return }
                        guard press?.since == since, press?.cancelled == false else { return }
                        liftSticker(id, layout: layout, canvas: canvas)
                    }
                }
                guard let press, press.id == id, !press.cancelled else { return }
                if held == nil {
                    if press.since.duration(to: .now) >= threshold {
                        liftSticker(id, layout: layout, canvas: canvas)
                    } else if hypot(drag.translation.width, drag.translation.height) > 12 {
                        self.press?.cancelled = true
                        pickUp?.cancel()
                    }
                }
                guard held == id, let start = dragStart, let extent = layout[id]?.extent else { return }
                move(id, to: CGPoint(x: start.x + drag.translation.width, y: start.y + drag.translation.height),
                     extent: extent, canvas: canvas)
            }
            .onEnded { drag in
                guard let press, press.id == id else { return }
                defer { clearPress() }
                guard !press.cancelled else { return }
                if held == nil {
                    if press.since.duration(to: .now) < threshold {
                        if hypot(drag.translation.width, drag.translation.height) <= 12 { tapSticker(id) }
                        return
                    }
                    liftSticker(id, layout: layout, canvas: canvas)
                }
                guard held == id, let slot = slot(id), let start = dragStart, let extent = layout[id]?.extent else { return }
                let carry = reduceMotion ? .zero : StickerLaydown.carry(from: drag.translation, to: drag.predictedEndTranslation)
                let at = CGPoint(x: start.x + drag.translation.width, y: start.y + drag.translation.height)
                let target = CGPoint(x: at.x + carry.width, y: at.y + carry.height)
                let from = bounded(at, extent: extent, canvas: canvas)
                let to = bounded(target, extent: extent, canvas: canvas)
                let dx = to.x - from.x, dy = to.y - from.y
                let distance = hypot(dx, dy)
                let projected = distance > 1 ? (drag.velocity.width * dx + drag.velocity.height * dy) / (distance * distance) : 0
                if !reduceMotion { startLanding(id, kind: slot.kind, velocity: min(12, max(0, projected))) }
                move(id, to: target, extent: extent, canvas: canvas)
            }
    }

    private func liftSticker(_ id: Int, layout: [Int: Placement], canvas: CGSize) {
        guard held == nil, picked == nil else { return }
        landings[id] = nil
        held = id
        bringToFront(id)
        dragStart = (spread ? spreadCenters(layout, canvas: canvas) : currentCenters(layout, canvas: canvas))[id]
    }

    private func clearPress() {
        pickUp?.cancel()
        pickUp = nil
        press = nil
        held = nil
        dragStart = nil
    }

    private func bounded(_ point: CGPoint, extent: CGSize, canvas: CGSize) -> CGPoint {
        guard spread else { return StickerCollision.constrain(point, extent, canvas) }
        let origin = spreadOrigin(canvas)
        let scaled = CGSize(width: extent.width * 1.3, height: extent.height * 1.3)
        return StickerCollision.constrain(CGPoint(x: point.x - origin.x, y: point.y - origin.y), scaled, spreadSize(canvas))
    }

    private func move(_ id: Int, to point: CGPoint, extent: CGSize, canvas: CGSize) {
        let at = bounded(point, extent: extent, canvas: canvas)
        if spread { spreadMoved[id] = at }
        else { moved[id] = CGPoint(x: at.x / canvas.width, y: at.y / canvas.height) }
    }

    private func startLanding(_ id: Int, kind: StickerKind, velocity: Double) {
        let started = Date.now
        landings[id] = Landing(started: started, velocity: velocity)
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(StickerLaydown.dropTime))
            guard landings[id]?.started == started else { return }
            touchdown += 1
            try? await Task.sleep(for: .seconds(StickerLaydown.layTime(kind)))
            guard landings[id]?.started == started else { return }
            landings[id] = nil
            stuck += 1
        }
    }
}

/** One sticker on the sheet. */
private struct SlotView: View {
    let slot: DaySlot
    let width: CGFloat
    let lift: CGFloat
    let tilt: Tilt
    let carried: Bool
    let releasedAt: Date?

    var body: some View {
        Group {
            if carried || releasedAt != nil {
                let size = CGSize(width: width, height: width / StickerArt.shared.aspect(slot.kind))
                let span = StickerLaydown.span(size)
                TimelineView(.animation(paused: releasedAt == nil)) { timeline in
                    let elapsed = releasedAt.map { max(0, timeline.date.timeIntervalSince($0)) }
                    let held = StickerLaydown.held(span: span)
                    let pose = elapsed.map { StickerLaydown.settling(from: held, elapsed: $0, span: span, kind: slot.kind) } ?? held
                    let duration = StickerLaydown.dropTime + StickerLaydown.layTime(slot.kind)
                    let liftScale = 1 + 0.08 * max(0, 1 - (elapsed ?? 0) / duration)
                    StickerView(kind: slot.kind, width: width, tilt: tilt.lean, shadowed: false)
                        .modifier(StickerLaydownEffect(kind: slot.kind, size: size, pose: pose))
                        .scaleEffect(liftScale)
                }
            } else {
                StickerView(kind: slot.kind, width: width, tilt: tilt.lean, lift: lift)
            }
        }
    }
}

/**
 * Your stickers and your profile, top right: one Liquid Glass pill holding both, like the grouped
 * toolbar buttons in Photos and Mail. Each half is its own button and reacts on its own.
 */
#Preview {
    @Previewable @State var picked: Int?
    HomeScreen(surface: .constant(.mat), matColor: .constant(MatColor.green), picked: $picked)
        .environment(GushStore(previewSamples: true))
        .environment(RecordingLibrary())
        .preferredColorScheme(.light)
}
