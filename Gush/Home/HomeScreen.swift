import SwiftUI

/// Today on a white page: the streak flame and the sticker tray up top, the stickers in the
/// middle, and the tabs and mic at the foot. On a book the status faces the stickers across the
/// fold. Tap a sticker to hear that moment; hold one and drag it to move it, and the rest make
/// room; pinch the day together to zoom out to your life.
struct HomeScreen: View {
    @Environment(\.horizontalSizeClass) private var widthClass
    @Environment(GushStore.self) private var store
    /** The open moment is shared with Root so an automatic presentation cannot interrupt it. */
    @Binding var picked: Int?
    var onTalk: () -> Void = {}
    var onProfile: () -> Void = {}
    /** pinch the day together to zoom out to your life */
    var onZoomOut: () -> Void = {}
    /** Home is in front, so the ready timer can give a small pop. */
    var isFront = true
    /** A ready sticker was picked in the tray. */
    var onOpen: (DaySlot) -> Void = { _ in }
    var onTrayVisibility: (Bool) -> Void = { _ in }
    var tourID: Int?
    var onTourTarget: (HomeTip, CGRect) -> Void = { _, _ in }
    @State private var queuePresented = false
    @State private var queuedReveal: DaySlot?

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
    // Home, the ticket or the grid on every scroll tick.
    private struct ScrollMetrics: Equatable {
        var grid: StickerGridLayout
        var height: CGFloat
        var distance: CGFloat
        var fadeDepth: CGFloat
    }

    @Observable fileprivate final class GridViewport {
        @ObservationIgnored private var distance: CGFloat = 0
        @ObservationIgnored private var litCells: Set<Int> = []
        @ObservationIgnored var focusedSticker: Int?
        private(set) var hasLight = false
        var scroll: PerformanceReport.Animation?

        func setVisible(_ visible: Bool, id: Int) {
            if visible { litCells.insert(id) } else { litCells.remove(id) }
            hasLight = !litCells.isEmpty
        }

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
                // the ticket's recess is always lit by the tilt, not only the shiny stickers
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
    /** today's stickers, in the middle between the status row and the tabs: hidden while the stickers are redesigned */
    static let showsStickers = false
    /** the page: the system's own white (the app is light only) */
    static let page = Color(.systemBackground)

    var body: some View {
        GeometryReader { geo in
            let panes = geo.journalPanes(widthClass)
            let layout = HomeLayout(size: geo.size, panes: panes)
            ZStack {
                journal(layout)
                    .accessibilityElement(children: .contain)
                    .accessibilityHidden(picked != nil)
                if let picked, let slot = slot(picked) {
                    MomentPresentation(moment: slot.lifeMoment, id: picked, lift: lift, tilt: tilt,
                                       allowsPlayback: isFront, onClose: put)
                }
            }
            .contentShape(.rect)
            .simultaneousGesture(
                MagnifyGesture()
                    .onChanged { value in
                        guard !pinchFired, picked == nil, value.magnification < 0.8 else { return }
                        pinchFired = true
                        onZoomOut()
                    }
                    .onEnded { _ in pinchFired = false }
            )
        }
        .background { Self.page.ignoresSafeArea() }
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

    private func cellView(_ slot: DaySlot, index: Int, grid: StickerGridLayout) -> some View {
        let cell = grid.cell
        return ZStack {
            // while it's in your fingers its cell stays empty: that's where it'll go
            if picked != slot.id && moving != slot.id {
                StickerThumbnail(kind: slot.kind, width: cell * StickerGridLayout.fill, fitSquare: true, shadowed: false, lighting: tilt)
                    .matchedGeometryEffect(id: slot.id, in: lift)
            }
        }
        .frame(width: cell, height: grid.row)
        .background {
            if slot.kind.usesMetal {
                Color.clear
                    .onScrollVisibilityChange(threshold: 0.01) { viewport.setVisible($0, id: slot.id) }
                    .onDisappear { viewport.setVisible(false, id: slot.id) }
            }
        }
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
    }

    // MARK: - moving stickers around the grid

    /** Hold a sticker, then drag it: it lifts, follows your finger, and the others make room. */
    private func reorder(_ id: Int, grid: StickerGridLayout) -> HoldToMove {
        let cell = grid.cell
        return HoldToMove(space: .named(Self.gridSpace)) { finger in
            guard picked == nil, store.opening == nil, releasedAt == nil else { return }
            // Reserve half a cell above the centre for the lifted sticker, even after scrolling.
            let minimumY = viewport.visibleTop + cell / 2
            if moving == nil {
                let order = stickerOrder(opened)
                liveOrder = order
                movingGrid = grid
                movingFrom = grid.center(of: order.firstIndex(of: id) ?? 0)
                viewport.movingAt = CGPoint(x: movingFrom.x, y: max(minimumY, movingFrom.y))
                movingGrip = finger
                withAnimation(.spring(duration: 0.25, bounce: 0.3)) { moving = id }
                return
            }
            guard moving == id else { return }
            // held off-centre, it stays under the same part of the finger instead of jumping to it
            viewport.movingAt = CGPoint(x: movingFrom.x + finger.x - movingGrip.x,
                                        y: max(minimumY, movingFrom.y + finger.y - movingGrip.y))
            // A finger above the sheet mustn't reorder into a row hidden behind the ticket.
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
        guard let slot = slot(id) else {
            liveOrder = nil
            moving = nil
            return
        }
        store.gridOrder = order
        liveOrder = nil
        let landing = movingGrid.center(of: order.firstIndex(of: id) ?? 0)
        guard !reduceMotion else {
            viewport.movingAt = landing
            moving = nil
            return
        }
        // the same stick-down as a peeled sticker: it glides over its cell as its far corner drops,
        // touches, then lays down flat
        let started = Date.now
        releasedAt = started
        let layTime = StickerLaydown.layTime(slot.kind)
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

    /** The place kept free at the top for the sticker in your fingers: it lands right here. */
    private func spotView(grid: StickerGridLayout) -> some View {
        RoundedRectangle(cornerRadius: 28, style: .continuous)
            .strokeBorder(Color(white: 0.75), style: StrokeStyle(lineWidth: 2, dash: [7, 7]))
            .padding(.horizontal, grid.cell * (1 - StickerGridLayout.fill) / 2)
            .padding(.vertical, 6)
            .frame(width: grid.cell, height: grid.row)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { store.landingSpot = $0 }
            .onDisappear { store.landingSpot = nil }
            .accessibilityHidden(true)
    }

    private var configuredGoal: Int {
        GushStore.dailyTalkGoal(saved: savedGoal, legacyReminders: legacyReminders)
    }

    /** the streak flame on the left, the sticker tray on the right */
    /** `-dayNoteKept N` at launch stands in for today's count, to see each line on the simulator */
    private func keptToday(_ date: Date) -> Int {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: "dayNoteKept") != nil { return defaults.integer(forKey: "dayNoteKept") }
        return store.talks(on: date, calendar: .current)
    }

    private var statusRow: some View {
        HStack(alignment: .center) {
            TimelineView(.everyMinute) { context in
                StreakFlame(count: store.ticketStreak(asOf: context.date, calendar: .current,
                                                       fallbackGoal: configuredGoal))
            }
            Spacer(minLength: 12)
            stickerQueue
        }
        .frame(height: HomeLayout.statusHeight)
        .padding(.horizontal, 20)
    }

    private func journal(_ layout: HomeLayout) -> some View {
        ZStack {
            VStack(spacing: 12) {
                statusRow
                Spacer(minLength: 0)
            }
            .padding(.top, 4)
            .journalFrame(layout.ticket)

            VStack(spacing: 0) {
                TimelineView(.everyMinute) { context in
                    DayNote(kept: keptToday(context.date), goal: configuredGoal)
                }
                if Self.showsStickers {
                    stickerPanel(grid: layout.grid)
                } else {
                    // the new catalog's stickers so far, shown on their own while the catalog is built
                    // big, one under the other with room to breathe; scroll down for the next
                    GeometryReader { space in
                        ScrollView {
                            VStack(spacing: 56) {
                                StickerView(kind: .crayon("love|you"), width: 300)
                                    .rotationEffect(.degrees(-5))
                                    .accessibilityIdentifier("crayonSticker")
                                StickerView(kind: .knit("warm|hugs"), width: 280)
                                    .rotationEffect(.degrees(4))
                                    .accessibilityIdentifier("knitSticker")
                                StickerView(kind: .pastel("fact|check"), width: 320)
                                    .rotationEffect(.degrees(-3))
                                    .accessibilityIdentifier("pastelSticker")
                            }
                            .padding(.vertical, 32)
                            .frame(maxWidth: .infinity, minHeight: space.size.height)
                        }
                        .scrollBounceBehavior(.basedOnSize)
                        .scrollIndicators(.hidden)
                        // stickers melt away under the day note and into the tab bar, never a hard cut
                        .mask {
                            let fade = Gradient(stops: [.init(color: .clear, location: 0),
                                                        .init(color: .black.opacity(0.35), location: 0.45),
                                                        .init(color: .black, location: 1)])
                            VStack(spacing: 0) {
                                LinearGradient(gradient: fade, startPoint: .top, endPoint: .bottom)
                                    .frame(height: 72)
                                Color.black
                                LinearGradient(gradient: fade, startPoint: .bottom, endPoint: .top)
                                    .frame(height: 72)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                HomeTabBar(onLife: onZoomOut, onProfile: onProfile) { talkButton }
            }
            .journalFrame(layout.sheet)
        }
        .onChange(of: layout.grid) { _, _ in
            // A resize can cancel the recognizer without a final location in the new grid.
            releasedAt = nil
            liveOrder = nil
            moving = nil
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
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: StickerGridLayout.spacing), count: grid.columns),
                      spacing: StickerGridLayout.spacing) {
                ForEach(gridIDs.enumerated(), id: \.element) { index, id in
                    if id == Self.spotID {
                        spotView(grid: grid)
                    } else if let slot = byID[id] {
                        cellView(slot, index: index, grid: grid)
                    }
                }
            }
            .coordinateSpace(.named(Self.gridSpace))
            // the sticker in your fingers, lifted over the grid
            .overlay(alignment: .topLeading) {
                if let moving, let slot = byID[moving] {
                    let width = StickerGridLayout.stickerWidth(cell: cell, aspect: art.aspect(slot.kind))
                    LiftedSticker(kind: slot.kind, width: width, tilt: tilt, viewport: viewport,
                                  releasedAt: releasedAt, plain: reduceMotion)
                        .allowsHitTesting(false)
                        .transition(.identity)
                }
            }
            .padding(.horizontal, StickerGridLayout.padding)
            .animation(reduceMotion ? nil : .spring(duration: 0.45, bounce: 0.2), value: store.opening)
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
        TalkPill(pressing: $talking, onTalk: onTalk, customFace: { AnyView(GreenMic(progress: $0)) })
            // the mascot stands on the mic, feet sunk a touch into it. He acts out the moment:
            // the time of day, what's still owed today, a kept promise, a freeze. Holding the mic
            // squashes him down to listen.
            .overlay(alignment: .top) {
                TimelineView(.everyMinute) { timeline in
                    let (now, frozen) = MascotContext.debugOverrides(timeline.date)
                    MascotView(context: MascotContext(date: now, talks: keptToday(timeline.date),
                                                      goal: configuredGoal, frozen: frozen),
                               pressing: talking)
                }
                .alignmentGuide(.top) { $0[.bottom] - 6 }
            }
            .onGeometryChange(for: CGRect?.self) { geo in
                tourID == nil ? nil : geo.frame(in: .global)
            } action: { if let rect = $0 { onTourTarget(.mic, rect) } }
    }

    private var stickerQueue: some View {
        let waiting = store.waiting
        return ZStack {
            TreasureChest(slots: waiting, tilt: tilt) {
                onTrayVisibility(true)
                queuePresented = true
            }
        }
        .onGeometryChange(for: CGPoint.self) { geometry in
            let frame = geometry.frame(in: .global)
            return CGPoint(x: frame.midX, y: frame.midY)
        } action: { store.revealOrigin = $0 }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: waiting.isEmpty)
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
    let tilt: Tilt
    let viewport: HomeScreen.GridViewport
    let releasedAt: Date?
    /** Reduce Motion: no stick-down, just the sticker */
    let plain: Bool

    var body: some View {
        sticker.position(viewport.movingAt)
    }

    @ViewBuilder private var sticker: some View {
        if plain {
            StickerView(kind: kind, width: width, shadowed: false, lighting: tilt)
        } else {
            let size = CGSize(width: width, height: width / StickerArt.shared.aspect(kind))
            let span = StickerLaydown.span(size)
            TimelineView(.animation(paused: releasedAt == nil)) { timeline in
                let elapsed = releasedAt.map { max(0, timeline.date.timeIntervalSince($0)) }
                let held = StickerLaydown.held(span: span)
                let pose = elapsed.map { StickerLaydown.settling(from: held, elapsed: $0, span: span, kind: kind) } ?? held
                let duration = StickerLaydown.dropTime + StickerLaydown.layTime(kind)
                StickerView(kind: kind, width: width, shadowed: false, lighting: tilt)
                    .modifier(StickerLaydownEffect(kind: kind, size: size, pose: pose, shadowed: false))
                    .scaleEffect(1 + 0.08 * max(0, 1 - (elapsed ?? 0) / duration))
            }
        }
    }
}

#Preview {
    @Previewable @State var picked: Int?
    HomeScreen(picked: $picked)
        .environment(GushStore(previewSamples: true))
        .environment(RecordingLibrary())
        .preferredColorScheme(.light)
}
