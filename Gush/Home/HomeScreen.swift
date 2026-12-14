import SwiftUI

/// The day's ticket and sticker sheet share a page or face each other across the fold. Tap a
/// sticker to hear that moment; hold one and drag it to move it, and the rest make room; pinch the
/// day together to zoom out to your life.
struct HomeScreen: View {
    @Environment(\.horizontalSizeClass) private var widthClass
    @Environment(\.hasVerticalToolbar) private var verticalToolbar
    @Environment(\.dynamicTypeSize) private var typeSize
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
    var pendingGem: GemReward?
    var previewGems: PreviewGems?
    /** the last gem to land: the ticket takes the knock, and the stickers cheer for a finished day */
    var gemImpact: GemImpact?
    var onGemTarget: (GemLanding) -> Void = { _ in }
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
    @State private var cheers = 0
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
                .stickerLighting(tilt, active: isFront && viewport.scroll == nil && viewport.hasLight)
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

    /** The sheet's top corners; its bottom ones are rounded where it meets the talk footer. */
    private static let panelShape = UnevenRoundedRectangle(
        topLeadingRadius: 46, topTrailingRadius: 46,
        style: .continuous)

    private static let gridTopMargin = StickerGridLayout.topMargin
    private static let sheetBottomRadius: CGFloat = 78
    /** space under the last row of stickers, so it scrolls up clear of a floating mic */
    private static let micClearance: CGFloat = MicOrb.diameter + 24
    /** the footer ground: a step deeper than the sheet's tint, toward the sky's lavender */
    private static let footerBackground = Color(red: 0.905, green: 0.88, blue: 0.955)
    nonisolated private static let ticketOffset: CGFloat = 15
    private static let ticketFadeAboveSheet: CGFloat = 36
    private static let ticketFadeIntoSheet: CGFloat = 90
    /** room around the ticket for its glow, and for it to swing up past its place */
    private static let ticketReach: CGFloat = 110
    private static let skyBlendDepth: CGFloat = 144

    var body: some View {
        GeometryReader { geo in
            let panes = geo.journalPanes(widthClass)
            // One screen with the status in the top bar: the mic floats in the corner over a sheet
            // that runs to the bottom. Otherwise (the Duo's panes, a side toolbar, big type) the
            // footer holds the mic and the status, as before.
            let floatingMic = panes == nil && !verticalToolbar && !typeSize.isAccessibilitySize
            let layout = HomeLayout(size: geo.size, panes: panes,
                                    goal: store.commitment(on: .now, calendar: .current, fallback: configuredGoal),
                                    floatingMic: floatingMic)
            let inlineStatus = verticalToolbar || (panes != nil && (!layout.sideBySide || layout.fitsSheetHeader))
                || (typeSize.isAccessibilitySize && !layout.sideBySide)
            ZStack {
                journal(layout, inlineStatus: inlineStatus, floatingMic: floatingMic)
                    .accessibilityElement(children: .contain)
                    .accessibilityHidden(picked != nil)
                if let picked, let slot = slot(picked) {
                    MomentPresentation(moment: slot.lifeMoment, id: picked, lift: lift, tilt: tilt,
                                       allowsPlayback: isFront, onClose: put)
                }
            }
            .toolbar {
                if !inlineStatus {
                    ToolbarItem(placement: .topBarLeading) {
                        collectibleCount
                    }
                    .sharedBackgroundVisibility(.hidden)
                    ToolbarItem(placement: .principal) {
                        stickerQueue
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 6) {
                        // the same place pinching the day together goes, for anyone who can't pinch
                        PuffyCircleButton(label: "Your life", action: onZoomOut) {
                            HomeIconView(icon: .stickers, size: 24, color: Gush.ink)
                        }
                        PuffyCircleButton(label: "My profile", action: onProfile) {
                            if let initial = store.name.trimmingCharacters(in: .whitespaces).first {
                                Text(String(initial).uppercased())
                                    .font(Puffy.chunky(24))
                                    .foregroundStyle(Gush.ink)
                            } else {
                                HomeIconView(icon: .me, size: 24, color: Gush.ink)
                            }
                        }
                    }
                }
                .sharedBackgroundVisibility(.hidden)
            }
            .overlayPreferenceValue(GemLandingAnchor.self) { target in
                if let target {
                    GeometryReader { geometry in
                        let rect = geometry[target.bounds].offsetBy(dx: geometry.frame(in: .global).minX,
                                                                    dy: geometry.frame(in: .global).minY)
                        let destination = GemLanding(rect: rect, cut: target.cut, color: target.color, completesGoal: target.completesGoal,
                                                      day: target.day, receives: target.receives)
                        Color.clear
                            .onChange(of: destination, initial: true) { _, value in onGemTarget(value) }
                    }
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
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
        .onChange(of: gemImpact) { _, impact in
            if impact?.completesGoal == true, !reduceMotion { cheers += 1 }
        }
        .background {
            HomeBackdrop()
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
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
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
        .frame(width: cell, height: cell)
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
        .modifier(Cheer(trigger: cheers, delay: 1.0 + 0.07 * Double(index)))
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
    private func spotView(cell: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 28, style: .continuous)
            .strokeBorder(Gush.ink.opacity(0.22), style: StrokeStyle(lineWidth: 2, dash: [7, 7]))
            .padding(cell * (1 - StickerGridLayout.fill) / 2)
            .frame(width: cell, height: cell)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { store.landingSpot = $0 }
            .onDisappear { store.landingSpot = nil }
            .accessibilityHidden(true)
    }

    private func dailyTicket(full: Bool) -> some View {
        TimelineView(.everyMinute) { context in
            HomeDailyTicket(date: context.date, isVisible: isFront && picked == nil,
                            showsSummary: full, pendingGem: pendingGem, previewGems: previewGems, impact: gemImpact)
        }
    }

    private func dateTicket(sheetEdge: CGFloat) -> some View {
        dailyTicket(full: false)
            .frame(height: 470, alignment: .top)
            .mask(alignment: .top) {
                VStack(spacing: 0) {
                    Color.white.frame(height: max(0, sheetEdge - Self.ticketFadeAboveSheet) + Self.ticketReach)
                    LinearGradient(stops: [
                        .init(color: .white, location: 0),
                        .init(color: .white.opacity(0.96), location: 0.14),
                        .init(color: .white.opacity(0.79), location: 0.33),
                        .init(color: .white.opacity(0.43), location: 0.57),
                        .init(color: .white.opacity(0.13), location: 0.79),
                        .init(color: .white.opacity(0.03), location: 0.92),
                        .init(color: .clear, location: 1)
                    ], startPoint: .top, endPoint: .bottom)
                    .frame(height: Self.ticketFadeAboveSheet + Self.ticketFadeIntoSheet)
                    Spacer(minLength: 0)
                }
                .padding([.horizontal, .top], -Self.ticketReach)
            }
    }

    private var configuredGoal: Int {
        GushStore.dailyTalkGoal(saved: savedGoal, legacyReminders: legacyReminders)
    }

    private var collectibleCount: some View {
        TimelineView(.everyMinute) { context in
            streakBadge(store.ticketStreak(asOf: context.date, calendar: .current,
                                           fallbackGoal: configuredGoal, excluding: pendingGem?.slotID))
        }
    }

    private func streakBadge(_ count: Int) -> some View {
        TicketStub(count: count)
            .accessibilityElement(children: .ignore)
            .accessibilityIdentifier("collectibleCount")
            .accessibilityLabel("Current ticket streak")
            .accessibilityValue(Text(count, format: .number))
    }

    private func journal(_ layout: HomeLayout, inlineStatus: Bool, floatingMic: Bool) -> some View {
        ZStack {
            Group {
                if layout.sideBySide {
                    VStack(spacing: 8) {
                        if inlineStatus { collectibleCount }
                        dailyTicket(full: true)
                            .onGeometryChange(for: CGRect?.self) { geo in
                                tourID == nil ? nil : geo.frame(in: .global)
                            } action: { if let rect = $0 { onTourTarget(.ticket, rect) } }
                            .frame(maxHeight: .infinity)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                } else {
                    dateTicket(sheetEdge: layout.ticket.height - Self.ticketOffset)
                        .padding(.horizontal, 24)
                        .frame(height: layout.ticket.height, alignment: .top)
                        .offset(y: Self.ticketOffset)
                        .overlay(alignment: .topLeading) {
                            if typeSize.isAccessibilitySize {
                                collectibleCount.padding(.leading, 12)
                            }
                        }
                }
            }
            .onGeometryChange(for: CGRect?.self) { geo in
                guard tourID != nil, !layout.sideBySide else { return nil }
                let frame = geo.frame(in: .global)
                let width = min(324, max(0, frame.width - 48))
                return CGRect(x: frame.midX - width / 2, y: frame.minY, width: width, height: frame.height)
            } action: { if let rect = $0 { onTourTarget(.ticket, rect) } }
            .journalFrame(layout.ticket)

            VStack(spacing: 0) {
                if layout.sideBySide && inlineStatus {
                    HStack(spacing: 8) {
                        if !typeSize.isAccessibilitySize || store.waiting.isEmpty {
                            ViewThatFits(in: .horizontal) {
                                Text("today’s stickers")
                                Text("stickers")
                            }
                            .font(.system(.title2, design: .rounded, weight: .bold))
                            .foregroundStyle(Gush.ink)
                            .accessibilityAddTraits(.isHeader)
                            Spacer(minLength: 0)
                        }
                        stickerQueue.layoutPriority(1)
                    }
                    .frame(minHeight: 44)
                    .padding(.horizontal, 20)
                    .padding(.top, HomeLayout.sheetHeaderHeight - 44)
                }
                if floatingMic {
                    // the sheet runs all the way down, so the stickers keep going past the fold
                    stickerPanel(grid: layout.grid, separate: false, floatingMic: true)
                        .ignoresSafeArea(.container, edges: .bottom)
                } else {
                    stickerPanel(grid: layout.grid, separate: layout.sideBySide, floatingMic: false)
                        .background(alignment: .bottom) {
                            Self.footerBackground.frame(height: Self.sheetBottomRadius)
                        }
                    talkFooter(separate: layout.sideBySide, height: layout.footerHeight(inlineStatus: inlineStatus))
                        .overlay {
                            if inlineStatus && !layout.sideBySide && !typeSize.isAccessibilitySize {
                                HStack {
                                    collectibleCount
                                    Spacer()
                                    stickerQueue
                                }
                                .padding(.horizontal, 16)
                            }
                        }
                }
            }
            .overlay(alignment: .bottomTrailing) {
                // the mic floats over the sheet in the bottom corner
                if floatingMic {
                    talkButton
                        .padding(.trailing, 20)
                        .padding(.bottom, 6)
                        .zIndex(2)
                }
            }
            .background {
                if layout.sideBySide {
                    Color(red: 0.94, green: 0.93, blue: 0.97)
                        .clipShape(.rect(cornerRadius: 38))
                }
            }
            .journalFrame(layout.sheet)
        }
        .background(alignment: .bottom) {
            if inlineStatus && !layout.sideBySide {
                LinearGradient(colors: [.clear, Self.footerBackground, Self.footerBackground],
                               startPoint: .top, endPoint: .bottom)
                    .frame(height: 250)
                    .ignoresSafeArea(edges: [.horizontal, .bottom])
            }
        }
        .onChange(of: layout.grid) { _, _ in
            // A resize can cancel the recognizer without a final location in the new grid.
            releasedAt = nil
            liveOrder = nil
            moving = nil
        }
    }

    private func stickerPanel(grid: StickerGridLayout, separate: Bool, floatingMic: Bool) -> some View {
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
                        spotView(cell: cell)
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
        // under a floating mic, room for the last row to scroll up clear of it
        .contentMargins(.bottom, floatingMic ? Self.micClearance : StickerGridLayout.bottomMargin, for: .scrollContent)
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
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .foregroundStyle(Gush.text.opacity(0.65))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .allowsHitTesting(false)
            }
        }
        .background {
            sheetBackground
                .mask(alignment: .top) {
                    VStack(spacing: 0) {
                        LinearGradient(stops: [
                            .init(color: .clear, location: 0),
                            .init(color: .white.opacity(0.08), location: 0.16),
                            .init(color: .white.opacity(0.32), location: 0.45),
                            .init(color: .white.opacity(0.78), location: 0.78),
                            .init(color: .white, location: 1)
                        ], startPoint: .top, endPoint: .bottom)
                        .frame(height: separate ? 0 : Self.skyBlendDepth)
                        Color.white
                    }
                }
        }
        .clipShape(.rect(bottomLeadingRadius: floatingMic ? 0 : Self.sheetBottomRadius,
                         bottomTrailingRadius: floatingMic ? 0 : Self.sheetBottomRadius))
        .zIndex(1)
    }

    /** the mic, floating in the corner: the white disc with the 3D mic */
    private var talkButton: some View {
        TalkPill(pressing: $talking, orb: true, onTalk: onTalk)
            .onGeometryChange(for: CGRect?.self) { geo in
                tourID == nil ? nil : geo.frame(in: .global)
            } action: { if let rect = $0 { onTourTarget(.mic, rect) } }
    }

    private func talkFooter(separate: Bool, height: CGFloat) -> some View {
        HStack(spacing: 24) {
            TalkPill(pressing: $talking, onTalk: onTalk)
                .onGeometryChange(for: CGRect?.self) { geo in
                    tourID == nil ? nil : geo.frame(in: .global)
                } action: { if let rect = $0 { onTourTarget(.mic, rect) } }
                .offset(y: separate ? 0 : 6) // tight in the footer: the sheet gets the space instead
            if !separate && typeSize.isAccessibilitySize && !store.waiting.isEmpty {
                stickerQueue
            }
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .background {
            if separate {
                Self.footerBackground
                    .clipShape(.rect(bottomLeadingRadius: 38, bottomTrailingRadius: 38))
            } else {
                Self.footerBackground.ignoresSafeArea(edges: [.bottom, .horizontal])
            }
        }
    }

    private var sheetBackground: some View {
        Self.panelShape.fill(Color(red: 0.94, green: 0.93, blue: 0.97))
    }

    private var stickerQueue: some View {
        let waiting = store.waiting
        return ZStack {
            if !waiting.isEmpty {
                StickerPocket(slots: waiting, isFront: isFront && !queuePresented && picked == nil) {
                    onTrayVisibility(true)
                    queuePresented = true
                }
                .transition(.opacity)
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

/** A sticker's hop for a finished day: it crouches, jumps and lands soft. */
private struct Cheer: ViewModifier {
    let trigger: Int
    let delay: Double

    private struct Pose {
        var lift: CGFloat = 0
        var stretch: CGFloat = 1
    }

    func body(content: Content) -> some View {
        content.keyframeAnimator(initialValue: Pose(), trigger: trigger) { view, pose in
            view.scaleEffect(x: 1 / pose.stretch, y: pose.stretch, anchor: .bottom)
                .offset(y: -pose.lift)
        } keyframes: { _ in
            KeyframeTrack(\.lift) {
                LinearKeyframe(0, duration: delay + 0.12)
                CubicKeyframe(22, duration: 0.17)
                CubicKeyframe(0, duration: 0.17)
                LinearKeyframe(0, duration: 0.3)
            }
            KeyframeTrack(\.stretch) {
                LinearKeyframe(1, duration: delay)
                CubicKeyframe(0.88, duration: 0.12)
                CubicKeyframe(1.08, duration: 0.10)
                CubicKeyframe(1, duration: 0.10)
                CubicKeyframe(1.05, duration: 0.14)
                CubicKeyframe(0.90, duration: 0.07)
                SpringKeyframe(1, duration: 0.23, spring: .bouncy)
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
