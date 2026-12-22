import SwiftUI

/// Today on a white page: the streak flame and the chest up top, the stickers in the
/// middle, and the tabs and mic at the foot. On a book the status faces the stickers across the
/// fold. Tap a sticker to hear that moment; hold one and drag it to move it, and the rest make
/// room; pinch the day together to zoom out to your life.
struct HomeScreen: View {
    @Environment(\.horizontalSizeClass) private var widthClass
    @Environment(GushStore.self) private var store
    /** The open moment is shared with Root so an automatic presentation cannot interrupt it. */
    @Binding var picked: Int?
    @Binding var showingChest: Bool
    var onTalk: () -> Void = {}
    var onProfile: () -> Void = {}
    /** pinch the day together to zoom out to your life */
    var onZoomOut: () -> Void = {}
    /** Home is in front, so the ready timer can give a small pop. */
    var isFront = true
    /// Launch directly into the chest for simulator previews, even with stickers waiting.
    var previewChest = false
    /// a talk just ended: its bolt is on the way to the day bar, drawn over Home
    var bolt: BoltReturn?
    var previewTalks = 0
    /// the bolt lab: today's talks and goal, instead of the journal's
    var previewDay: (kept: Int, goal: Int)?
    var tourID: Int?
    var onTourTarget: (HomeTip, CGRect) -> Void = { _, _ in }
    @State private var dialCenter = CGPoint.zero
    @State private var barFrame = CGRect.zero
    /** the day bar was played end to end */
    @State private var flourishes = 0

    @State private var tilt = Tilt()
    @State private var talking = false
    @State private var pinchFired = false
    @Namespace private var lift
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(GushStore.dailyTalkGoalKey) private var savedGoal = 0
    @AppStorage(GushStore.reminderCountKey) private var legacyReminders = 0

    private var art: StickerArt { .shared }

    private var opened: [DaySlot] {
        let opening = store.opening
        return store.opened(on: .now, includeRecentPlacements: true).filter { $0.id != opening }
    }

    /** stands in the grid for the spot kept free for the sticker being opened */
    private static let spotID = Int.min

    /** Only unarranged stickers need sorting. Undated samples follow them in reverse order. */
    private func stickerOrder(_ slots: [DaySlot]) -> [Int] {
        let ids = slots.map(\.id)
        let present = Set(ids)
        let arranged = store.gridOrder.filter { present.contains($0) }
        let kept = Set(arranged)
        let placed = store.placed
        let newest = ids.reversed().filter { !kept.contains($0) }.sorted {
            (placed[$0]?.date ?? .distantPast) > (placed[$1]?.date ?? .distantPast)
        }
        return newest + arranged
    }

    /** the sticker being moved, and where it is under the finger (in the grid's space) */
    @State private var moving: Int?
    @State private var viewport = GridViewport()
    /** the middle of the cell it was lifted from, so it moves by as much as the finger does */
    @State private var movingFrom: CGPoint = .zero
    /** where the finger was as it lifted the sticker */
    @State private var movingGrip: CGPoint = .zero
    @State private var liveOrder: [Int]?
    /** the grid's cell size while moving, for where a sticker lands when it's let go */
    @State private var movingGrid = StickerGridLayout(width: 0)
    /** when the moved sticker was let go: it lays down like a peeled one, far corner first */
    @State private var releasedAt: Date?
    @State private var touchdown = 0
    @State private var stuck = 0
    @State private var shuffled = 0
    private static let gridSpace = "stickerGrid"
    @State private var scroll = ScrollPosition(edge: .top)
    // Only the mask observes the fade. Keep the full offset for drag bounds without invalidating
    // Home, the status row or the grid on every scroll tick.
    private struct ScrollMetrics: Equatable {
        var grid: StickerGridLayout
        var height: CGFloat
        var distance: CGFloat
        var fadeDepth: CGFloat
    }

    @Observable fileprivate final class GridViewport {
        @ObservationIgnored private var distance: CGFloat = 0
        @ObservationIgnored var focusedSticker: Int?
        var scroll: PerformanceReport.Animation?

        private(set) var fadeDepth = HomeScreen.gridTopMargin
        var movingAt: CGPoint = .zero

        var visibleTop: CGFloat { max(0, distance + fadeDepth - HomeScreen.gridTopMargin) }

        func scroll(to distance: CGFloat, fadeDepth: CGFloat) {
            self.distance = distance
            self.fadeDepth = fadeDepth
        }
    }

    private struct GridLighting: ViewModifier {
        let tilt: Tilt
        let viewport: GridViewport
        let isFront: Bool

        func body(content: Content) -> some View {
            content
                .stickerLighting(tilt, active: isFront && viewport.scroll == nil)
                .measureAnimation(isFront ? viewport.scroll : nil)
        }
    }

    private struct GridMask: View {
        let viewport: GridViewport

        var body: some View {
            VStack(spacing: 0) {
                LinearGradient(stops: [
                    .init(color: .clear, location: 0),
                    .init(color: .white.opacity(0.06), location: 0.18),
                    .init(color: .white.opacity(0.5), location: 0.50),
                    .init(color: .white.opacity(0.94), location: 0.82),
                    .init(color: .white, location: 1)
                ], startPoint: .top, endPoint: .bottom)
                .frame(height: viewport.fadeDepth)
                Color.white
                LinearGradient(colors: [.white, .clear], startPoint: .top, endPoint: .bottom)
                    .frame(height: StickerGridLayout.bottomMargin)
            }
        }
    }

    private static let gridTopMargin = StickerGridLayout.topMargin
    /** the page: the system's own white (the app is light only) */
    static let page = Color(.systemBackground)

    var body: some View {
        GeometryReader { geo in
            let panes = geo.journalPanes(widthClass)
            let layout = HomeLayout(size: geo.size, panes: panes)
            ZStack {
                journal(layout)
                    .accessibilityElement(children: .contain)
                    .accessibilityHidden(picked != nil || showingChest)
                    .allowsHitTesting(!showingChest)
                if showingChest {
                    ChestFlow(origin: dialCenter, reduced: reduceMotion) {
                        showingChest = false
                    }
                }
                if let picked, let slot = slot(picked) {
                    MomentPresentation(moment: slot.lifeMoment, id: picked, lift: lift,
                                       allowsPlayback: isFront, onClose: put)
                }
            }
            .contentShape(.rect)
            .simultaneousGesture(
                MagnifyGesture()
                    .onChanged { value in
                        guard !showingChest, !pinchFired, picked == nil, value.magnification < 0.8 else { return }
                        pinchFired = true
                        onZoomOut()
                    }
                    .onEnded { _ in pinchFired = false }
            )
        }
        .modifier(BoltQuake(bolt: bolt))
        .background { Self.page.ignoresSafeArea() }
        .overlay {
            if let bolt, !bolt.finished {
                BoltReturnView(model: bolt, chest: dialCenter, piece: DayBar.piece(keptToday(.now) - 1, of: goal(.now), in: barFrame), bar: barFrame)
            }
        }
        // the status row and the tab bar do the navigation bar's work
        .toolbarVisibility(.hidden, for: .navigationBar)
        .sensoryFeedback(.impact(weight: .light), trigger: picked)
        .sensoryFeedback(.impact(weight: .medium), trigger: moving) { _, now in now != nil }
        .sensoryFeedback(.selection, trigger: shuffled)
        .sensoryFeedback(.impact(weight: .light), trigger: touchdown)
        .sensoryFeedback(.impact(weight: .medium), trigger: stuck)
        // ready the stick-down shader before the first sticker's let go (its first use costs a frame)
        .task { if !reduceMotion { await StickerLaydown.prewarm() } }
        .accessibilityAction(.escape) { if picked != nil { put() } }
        .modifier(GridLighting(tilt: tilt, viewport: viewport, isFront: isFront))
        .measureAnimation(isFront && moving != nil ? .rearrange : nil)
        // a sticker's being opened: bring the top of the grid, where its spot is, into view
        .onChange(of: store.opening) { _, opening in
            if opening != nil { showFirstRow() }
        }
        // the tour's sticker leads the grid, so bring the top into view for its spotlight
        .onChange(of: tourID) { _, id in
            if id != nil { showFirstRow() }
        }
    }

    private func showFirstRow() {
        viewport.focusedSticker = nil
        scroll.scrollTo(edge: .top)
    }

    // MARK: - the pieces

    private func cellView(_ slot: DaySlot, grid: StickerGridLayout) -> some View {
        let cell = grid.cell
        return ZStack {
            // while it's in your fingers its cell stays empty: that's where it'll go
            if picked != slot.id && moving != slot.id {
                StickerThumbnail(kind: slot.kind, width: cell * StickerGridLayout.fill, fitSquare: true, shadowed: false)
                    .matchedGeometryEffect(id: slot.id, in: lift)
            }
        }
        .frame(width: cell, height: grid.row)
        .onGeometryChange(for: CGRect?.self) { geo in
            tourID == slot.id ? geo.frame(in: .global) : nil
        } action: { if let rect = $0 { onTourTarget(.sticker, rect) } }
        .contentShape(.rect)
        .onTapGesture { if moving == nil { open(slot.id) } }
        .gesture(reorder(slot.id, grid: grid))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(stickerLabel(slot))
        .accessibilityIdentifier("daySticker-\(slot.id)")
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Opens this moment")
        .accessibilityAction { open(slot.id) }
        .accessibilityAction(named: "Move earlier") { step(slot.id, by: -1) }
        .accessibilityAction(named: "Move later") { step(slot.id, by: 1) }
        .position(x: x(of: slot, grid: grid), y: grid.row / 2)
        .frame(width: grid.width, height: grid.row)
        .background { if moving == slot.id { FreeRow() } }
    }

    private func x(of slot: DaySlot, grid: StickerGridLayout) -> CGFloat {
        grid.x(across: store.gridAcross[slot.id] ?? 0.5, aspect: art.aspect(slot.kind))
    }

    // MARK: - moving stickers around the grid

    /** Hold a sticker, then drag it: it lifts, follows your finger, and the others make room. */
    private func reorder(_ id: Int, grid: StickerGridLayout) -> HoldToMove {
        return HoldToMove(space: .named(Self.gridSpace)) { finger in
            guard picked == nil, store.opening == nil, releasedAt == nil else { return }
            // Reserve half a cell above the centre for the lifted sticker, even after scrolling.
            let minimumY = viewport.visibleTop + grid.row / 2
            if moving == nil {
                let order = stickerOrder(opened)
                liveOrder = order
                movingGrid = grid
                movingFrom = grid.center(of: order.firstIndex(of: id) ?? 0)
                if let held = slot(id) { movingFrom.x = x(of: held, grid: grid) }
                viewport.movingAt = CGPoint(x: movingFrom.x, y: max(minimumY, movingFrom.y))
                movingGrip = finger
                withAnimation(.spring(duration: 0.25, bounce: 0.3)) { moving = id }
                return
            }
            guard moving == id else { return }
            // held off-centre, it stays under the same part of the finger instead of jumping to it
            viewport.movingAt = CGPoint(x: movingFrom.x + finger.x - movingGrip.x,
                                        y: max(minimumY, movingFrom.y + finger.y - movingGrip.y))
            // A finger above the grid mustn't reorder into a row hidden behind the status row.
            let target = grid.index(at: finger, visibleTop: viewport.visibleTop, count: liveOrder?.count ?? 0)
            if var order = liveOrder, let from = order.firstIndex(of: id), from != target {
                order.remove(at: from)
                order.insert(id, at: target)
                shuffled += 1
                withAnimation(reduceMotion ? nil : .spring(duration: 0.35, bounce: 0.2)) { liveOrder = order }
            }
        } onEnd: {
            if moving == id { putDown() }
        }
    }

    /** Let go: it settles into its cell, and the new order is kept. */
    private func putDown() {
        guard let id = moving, let order = liveOrder else { return }
        // it left today's grid while it was held (midnight passed): there's nothing to put down
        guard let held = slot(id), movingGrid.width > 0 else {
            liveOrder = nil
            moving = nil
            return
        }
        store.gridOrder = order
        liveOrder = nil
        // it stays as far across its row as it was let go
        store.gridAcross[id] = min(max(viewport.movingAt.x / movingGrid.width, 0), 1)
        let landing = CGPoint(x: x(of: held, grid: movingGrid), y: movingGrid.center(of: order.firstIndex(of: id) ?? 0).y)
        guard !reduceMotion else {
            viewport.movingAt = landing
            moving = nil
            return
        }
        // the same stick-down as a peeled sticker: it glides over its cell as its far corner drops,
        // touches, then lays down flat
        let started = Date.now
        releasedAt = started
        let layTime = StickerLaydown.layTime
        withAnimation(.spring(duration: StickerLaydown.dropTime + layTime * 0.5, bounce: 0)) { viewport.movingAt = landing }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(StickerLaydown.dropTime))
            guard releasedAt == started else { return }
            touchdown += 1
            try? await Task.sleep(for: .seconds(layTime))
            guard releasedAt == started else { return }
            stuck += 1
            releasedAt = nil
            if moving == id { moving = nil }
        }
    }

    /** VoiceOver: move a sticker one place earlier or later. */
    private func step(_ id: Int, by offset: Int) {
        var order = stickerOrder(opened)
        guard let from = order.firstIndex(of: id) else { return }
        let to = min(max(0, from + offset), order.count - 1)
        guard to != from else { return }
        order.remove(at: from)
        order.insert(id, at: to)
        withAnimation(reduceMotion ? nil : .spring(duration: 0.35, bounce: 0.2)) { store.gridOrder = order }
    }

    /** The row kept free at the top for the sticker in your fingers: it lands in here, wherever along it you let go. */
    private func spotView(grid: StickerGridLayout) -> some View {
        FreeRow()
            .frame(width: grid.width, height: grid.row)
            .onGeometryChange(for: LandingRow.self) { LandingRow(frame: $0.frame(in: .global), cell: grid.cell) } action: { store.landingRow = $0 }
            .onDisappear { store.landingRow = nil }
            .accessibilityHidden(true)
    }

    private var configuredGoal: Int {
        GushStore.dailyTalkGoal(saved: savedGoal, legacyReminders: legacyReminders)
    }

    /** `-dayNoteKept N` at launch stands in for today's count, to preview progress on the simulator */
    private func keptToday(_ date: Date) -> Int {
        if let previewDay { return previewDay.kept }
        let defaults = UserDefaults.standard
        if defaults.object(forKey: "dayNoteKept") != nil { return defaults.integer(forKey: "dayNoteKept") + previewTalks }
        return store.talks(on: date, calendar: .current) + previewTalks
    }

    private func goal(_ date: Date) -> Int {
        previewDay?.goal ?? store.commitment(on: date, calendar: .current, fallback: configuredGoal)
    }

    private var statusRow: some View {
        let isActive = isFront && picked == nil && !showingChest
        return VStack(spacing: HomeLayout.barGap) {
            HStack {
                chestDial
                Spacer(minLength: 12)
                TimelineView(.everyMinute) { context in
                    StreakFlame(count: store.dayStreak(asOf: context.date, calendar: .current,
                                                           fallbackGoal: configuredGoal),
                                pulse: context.date, isActive: isActive, flare: flourishes)
                }
            }
            .frame(height: HomeLayout.countersHeight)
            TimelineView(.everyMinute) { context in
                DayBar(kept: keptToday(context.date),
                       goal: goal(context.date),
                       isActive: isActive && bolt?.landed != false,
                       bolt: bolt) { flourishes += 1 }
            }
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { if bolt?.quake ?? .zero == .zero { barFrame = $0 } }
        }
        .padding(.horizontal, 24)
    }

    private func journal(_ layout: HomeLayout) -> some View {
        ZStack {
            VStack(spacing: 12) {
                statusRow
                Spacer(minLength: 0)
            }
            .padding(.top, 4)
            .journalFrame(layout.status)

            VStack(spacing: 0) {
                GeometryReader { space in
                    stickerPanel(grid: StickerGridLayout(width: space.size.width, height: space.size.height))
                }
                HomeTabBar(onLife: onZoomOut, onProfile: onProfile) { talkButton }
            }
            .journalFrame(layout.sheet)
        }
    }

    private func stickerPanel(grid: StickerGridLayout) -> some View {
        let cell = grid.cell
        // Build the lookup and order once for the sheet, never from a lazy cell builder.
        let slots = opened
        let byID = Dictionary(uniqueKeysWithValues: slots.map { ($0.id, $0) })
        let order = liveOrder ?? stickerOrder(slots)
        let gridIDs = store.opening == nil ? order : [Self.spotID] + order
        return ScrollView {
            LazyVStack(spacing: StickerGridLayout.spacing) {
                ForEach(gridIDs, id: \.self) { id in
                    if id == Self.spotID {
                        spotView(grid: grid)
                    } else if let slot = byID[id] {
                        cellView(slot, grid: grid)
                    }
                }
            }
            .frame(width: grid.width)
            .coordinateSpace(.named(Self.gridSpace))
            // the sticker in your fingers, lifted over the grid
            .overlay(alignment: .topLeading) {
                if let moving, let slot = byID[moving] {
                    let width = StickerGridLayout.stickerWidth(cell: cell, aspect: art.aspect(slot.kind))
                    LiftedSticker(kind: slot.kind, width: width, viewport: viewport,
                                  releasedAt: releasedAt, plain: reduceMotion)
                        .allowsHitTesting(false)
                        .transition(.identity)
                }
            }
            .frame(maxWidth: .infinity)
            .animation(reduceMotion ? nil : .spring(duration: 0.45, bounce: 0.2), value: store.opening)
        }
        .onChange(of: grid) { _, _ in
            // A resize can cancel the recognizer without a final location in the new grid.
            releasedAt = nil
            liveOrder = nil
            moving = nil
        }
        .onChange(of: slots.map(\.id)) { _, ids in
            // A held sticker that leaves the grid at midnight also loses its gesture.
            if let moving, !ids.contains(moving) { putDown() }
        }
        .scrollPosition($scroll)
        .onScrollPhaseChange { previous, phase, context in
            viewport.scroll = phase.isScrolling ? (slots.count >= 12 ? .homeScrollWith12OrMore : .homeScroll) : nil
            // Only a user's scroll picks a new anchor. Repeated folds mustn't drift by a row.
            if phase == .idle, previous == .interacting || previous == .decelerating {
                let geometry = context.geometry
                let index = grid.focusIndex(distance: geometry.contentOffset.y + geometry.contentInsets.top,
                                            height: geometry.containerSize.height, count: gridIDs.count)
                viewport.focusedSticker = index.map { gridIDs[$0] }
            }
        }
        .scrollDisabled(moving != nil)
        .contentMargins(.top, Self.gridTopMargin, for: .scrollContent)
        .contentMargins(.bottom, StickerGridLayout.bottomMargin, for: .scrollContent)
        .scrollIndicators(.hidden)
        .onScrollGeometryChange(for: ScrollMetrics.self) { geometry in
            let distance = max(0, geometry.contentOffset.y + geometry.contentInsets.top)
            let fade = grid.topFade(distance: distance, height: geometry.containerSize.height)
            return ScrollMetrics(grid: grid, height: geometry.containerSize.height, distance: distance, fadeDepth: fade)
        } action: { old, metrics in
            viewport.scroll(to: metrics.distance, fadeDepth: metrics.fadeDepth)
            if old.grid != metrics.grid || old.height != metrics.height,
               let id = picked ?? viewport.focusedSticker, let index = gridIDs.firstIndex(of: id) {
                // An open moment becomes the anchor, so later resizes keep it in view after it closes.
                viewport.focusedSticker = id
                scroll.scrollTo(y: metrics.grid.offset(centering: index, height: metrics.height))
            }
        }
        .frame(maxHeight: .infinity)
        .mask { GridMask(viewport: viewport) }
        .overlay {
            if gridIDs.isEmpty {
                Text(store.waiting.isEmpty ? "hold the mic to record a moment" : "your stickers will go here")
                    .font(.system(.body, weight: .medium))
                    .foregroundStyle(Color(white: 0.5))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .allowsHitTesting(false)
            }
        }
        .zIndex(1)
    }

    /** the mic: the green pill in the tab bar's corner */
    private var talkButton: some View {
        TalkPill(pressing: $talking, onTalk: onTalk)
            .onGeometryChange(for: CGRect?.self) { geo in
                tourID == nil ? nil : geo.frame(in: .global)
            } action: { if let rect = $0 { onTourTarget(.mic, rect) } }
    }

    private var chestDial: some View {
        TreasureChest(slots: store.waiting, onDialCenter: { center in
            let firstLayout = dialCenter == .zero
            if bolt?.quake ?? .zero == .zero { dialCenter = center }
            store.revealOrigin = center
            if previewChest && firstLayout { showingChest = true }
        }, tilt: tilt, showsChest: bolt?.chestHome != false,
                      isActive: isFront && picked == nil && !showingChest) { showingChest = true }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: store.waiting.isEmpty)
    }

    private func slot(_ id: Int) -> DaySlot? { opened.first { $0.id == id } }

    private func stickerLabel(_ slot: DaySlot) -> String {
        let at = if case let .open(time) = slot.state { time } else { "" }
        return "\(slot.kind.key), \(at)"
    }

    private func open(_ id: Int) {
        withAnimation(reduceMotion ? .easeOut(duration: 0.2) : .spring(duration: 0.5, bounce: 0.25)) { picked = id }
    }

    private func put() {
        withAnimation(reduceMotion ? .easeOut(duration: 0.2) : .spring(duration: 0.45, bounce: 0.15)) { picked = nil }
    }
}

/** A row a sticker can be stuck in, anywhere along it: light grey, edge to edge. */
private struct FreeRow: View {
    var body: some View {
        Color(white: 0.94)
            .overlay(alignment: .top) { edge }
            .overlay(alignment: .bottom) { edge }
    }

    private var edge: some View {
        Line().stroke(Color(white: 0.75), style: StrokeStyle(lineWidth: 2, dash: [7, 7])).frame(height: 2)
    }

    nonisolated private struct Line: Shape {
        func path(in rect: CGRect) -> Path {
            Path { path in
                path.move(to: CGPoint(x: rect.minX, y: rect.midY))
                path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            }
        }
    }
}

/**
 * Hold, then drag. UIKit's long press rather than SwiftUI's `LongPressGesture` sequenced with a drag:
 * that one claims every touch on a sticker, so the grid can't scroll.
 */
private struct HoldToMove: UIGestureRecognizerRepresentable {
    let space: NamedCoordinateSpace
    let onMove: (CGPoint) -> Void
    /** let go, or cut short (a call, the app closing) */
    let onEnd: () -> Void

    func makeUIGestureRecognizer(context: Context) -> UILongPressGestureRecognizer {
        let press = UILongPressGestureRecognizer()
        press.minimumPressDuration = 0.3
        return press
    }

    func handleUIGestureRecognizerAction(_ press: UILongPressGestureRecognizer, context: Context) {
        switch press.state {
        case .began, .changed: onMove(context.converter.location(in: space))
        case .ended, .cancelled, .failed: onEnd()
        default: break
        }
    }
}

/**
 * The sticker in your fingers while it's moved round the grid. Held, it's lifted off the page and
 * nearly flat. Let go (`releasedAt`), it lays down like a peeled sticker: far corner first, the rest
 * tilting away from the light and greying, then flat and bright again.
 */
private struct LiftedSticker: View {
    let kind: StickerKind
    let width: CGFloat
    let viewport: HomeScreen.GridViewport
    let releasedAt: Date?
    /** Reduce Motion: no stick-down, just the sticker */
    let plain: Bool

    var body: some View {
        sticker.position(viewport.movingAt)
    }

    @ViewBuilder private var sticker: some View {
        if plain {
            StickerView(kind: kind, width: width, shadowed: false)
        } else {
            let size = CGSize(width: width, height: width / StickerArt.shared.aspect(kind))
            let span = StickerLaydown.span(size)
            TimelineView(.animation(paused: releasedAt == nil)) { timeline in
                let elapsed = releasedAt.map { max(0, timeline.date.timeIntervalSince($0)) }
                let held = StickerLaydown.held(span: span)
                let pose = elapsed.map { StickerLaydown.settling(from: held, elapsed: $0, span: span) } ?? held
                let duration = StickerLaydown.dropTime + StickerLaydown.layTime
                StickerView(kind: kind, width: width, shadowed: false)
                    .modifier(StickerLaydownEffect(size: size, pose: pose, shadowed: false))
                    .scaleEffect(1 + 0.08 * max(0, 1 - (elapsed ?? 0) / duration))
            }
        }
    }
}

#Preview {
    @Previewable @State var picked: Int?
    @Previewable @State var showingChest = false
    HomeScreen(picked: $picked, showingChest: $showingChest)
        .environment(GushStore(previewSamples: true))
        .environment(RecordingLibrary())
        .preferredColorScheme(.light)
}

/** Home shaking under an overcharged bolt. On its own, so only this follows the bolt's clock, not all of Home. */
private struct BoltQuake: ViewModifier {
    let bolt: BoltReturn?

    func body(content: Content) -> some View { content.offset(bolt?.quake ?? .zero) }
}
