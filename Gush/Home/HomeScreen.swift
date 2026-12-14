import SwiftUI

/// The day's stickers in two tidy columns, inside one rounded panel under the top bar. Tap a
/// sticker to hear that moment; hold one and drag it to move it, and the rest make room; pinch the
/// day together to zoom out to your life.
struct HomeScreen: View {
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
    @State private var movingCell: CGFloat = 0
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
    @Observable fileprivate final class GridViewport {
        @ObservationIgnored private var distance: CGFloat = 0
        @ObservationIgnored private var litCells: Set<Int> = []
        private(set) var hasLight = false
        var scroll: PerformanceReport.Animation?

        func setVisible(_ visible: Bool, id: Int) {
            if visible { litCells.insert(id) } else { litCells.remove(id) }
            hasLight = !litCells.isEmpty
        }

        private(set) var fadeDepth = HomeScreen.gridTopMargin
        var movingAt: CGPoint = .zero

        var visibleTop: CGFloat { distance + fadeDepth - HomeScreen.gridTopMargin }

        func scroll(to distance: CGFloat) {
            self.distance = distance
            fadeDepth = min(HomeScreen.gridFadeMaximum, HomeScreen.gridTopMargin + (distance * 1.75).rounded(.down))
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
            }
        }
    }

    /** The sheet's top corners; its bottom ones are rounded where it meets the talk footer. */
    private static let panelShape = UnevenRoundedRectangle(
        topLeadingRadius: 46, topTrailingRadius: 46,
        style: .continuous)

    private static let gridPadding: CGFloat = 16
    private static let gridSpacing: CGFloat = 8
    private static let gridTopMargin: CGFloat = 20
    private static let gridFadeMaximum: CGFloat = 96
    /** space under the last row of stickers, so it scrolls up clear of the mic */
    private static let micClearance: CGFloat = MicOrb.diameter + 24
    nonisolated private static let ticketOffset: CGFloat = 15
    private static let ticketFadeAboveSheet: CGFloat = 36
    private static let ticketFadeIntoSheet: CGFloat = 90
    /** room around the ticket for its glow, and for it to swing up past its place */
    private static let ticketReach: CGFloat = 110
    private static let skyBlendDepth: CGFloat = 144
    /** how much of its cell a sticker fills */
    private static let stickerFill: CGFloat = 0.86

    /** rows of stickers Home always shows whole, under the ticket */
    private static let rowsShown: CGFloat = 3
    /** the gap kept between the lowest gem engraving and the top of the sheet */
    private static let gemClearance: CGFloat = 24

    private static func cellWidth(in width: CGFloat) -> CGFloat {
        max(0, (width - gridPadding * 2 - gridSpacing) / 2)
    }

    /**
     * How wide a sticker of this shape is in a grid cell on a home screen this size: wide ones fill
     * the cell's width, tall ones are held to the same height.
     */
    static func newStickerWidth(in canvas: CGSize, aspect: CGFloat) -> CGFloat {
        let box = cellWidth(in: canvas.width) * stickerFill
        return min(box, box * aspect)
    }

    var body: some View {
        GeometryReader { geo in
            let canvas = geo.size
            let goal = store.commitment(on: .now, calendar: .current, fallback: configuredGoal)
            let ticketScale = min(324, max(0, canvas.width - 48)) / TicketTokens.width
            // the sheet can rise to just under the gem engravings, never over them
            let gemHeight = TicketGemLayout(goal: goal).bottom * ticketScale + Self.gemClearance
            // Stickers keep their size. To show three whole rows, the sheet rises over the ticket's
            // empty lower part, as far as the gems.
            let cell = Self.cellWidth(in: canvas.width)
            let sheetFloor = canvas.height + geo.safeAreaInsets.bottom
            let rowsNeed = Self.rowsShown * cell + (Self.rowsShown - 1) * Self.gridSpacing + Self.gridTopMargin
            let ticketSlotHeight = max(gemHeight, min(400, canvas.height * 0.46, sheetFloor - rowsNeed))
            let sheetTop = canvas.height * 0.4

            ZStack(alignment: .topLeading) {
                // the sheet runs all the way down, so the stickers keep going past the fold
                homeContent(cell: cell, ticketSlotHeight: ticketSlotHeight)
                    .ignoresSafeArea(.container, edges: .bottom)
                    .accessibilityHidden(picked != nil)

                // the mic floats over the sheet in the bottom corner
                talkButton
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    .padding(.trailing, 20)
                    .padding(.bottom, 6)
                    .accessibilityHidden(picked != nil)
                    .zIndex(2)

                // a moment opened: the day dims, its sheet rises, the sticker sticks across its top
                Color.black.opacity(picked == nil ? 0 : 0.18)
                    .ignoresSafeArea()
                    .allowsHitTesting(picked != nil)
                    .onTapGesture { put() }
                    .zIndex(150)

                if let picked, let slot = slot(picked) {
                    let width = liftedWidth(canvas)
                    MomentSheet(
                        moment: slot.lifeMoment,
                        stickerOverlap: width / art.aspect(slot.kind) / 2,
                        allowsPlayback: isFront,
                        onClose: put
                    )
                    .frame(height: canvas.height - sheetTop + geo.safeAreaInsets.bottom)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .offset(y: geo.safeAreaInsets.bottom)
                    .transition(.move(edge: .bottom))
                    .zIndex(160)

                    StickerView(kind: slot.kind, width: width, shadowed: false, lighting: tilt)
                        .matchedGeometryEffect(id: picked, in: lift)
                        .rotationEffect(.degrees(-3))
                        .position(x: canvas.width / 2, y: sheetTop)
                        .allowsHitTesting(false)
                        .zIndex(170)
                }
            }
            .frame(width: canvas.width, height: canvas.height, alignment: .topLeading)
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
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                collectibleCount
            }
            .sharedBackgroundVisibility(.hidden)
            // the peel pill lives in the bar now, centered between count and calendar/profile
            ToolbarItem(placement: .principal) {
                stickerQueue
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
            if opening != nil { scroll.scrollTo(edge: .top) }
        }
        // the tour's sticker leads the grid, so bring the top into view for its spotlight
        .onChange(of: tourID) { _, id in
            if id != nil { scroll.scrollTo(edge: .top) }
        }
    }

    // MARK: - the pieces

    /** wide stickers fill the cell's width; tall ones are held to the same height */
    private func stickerWidth(_ slot: DaySlot, cell: CGFloat) -> CGFloat {
        let box = cell * Self.stickerFill
        return min(box, box * art.aspect(slot.kind))
    }

    private func cellView(_ slot: DaySlot, index: Int, cell: CGFloat) -> some View {
        ZStack {
            // while it's in your fingers its cell stays empty: that's where it'll go
            if picked != slot.id && moving != slot.id {
                StickerThumbnail(kind: slot.kind, width: cell * Self.stickerFill, fitSquare: true, shadowed: false, lighting: tilt)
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
        .gesture(reorder(slot.id, cell: cell))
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
    private func reorder(_ id: Int, cell: CGFloat) -> HoldToMove {
        HoldToMove(space: .named(Self.gridSpace)) { finger in
            guard picked == nil, store.opening == nil, releasedAt == nil else { return }
            // Reserve half a cell above the centre for the lifted sticker, even after scrolling.
            let minimumY = viewport.visibleTop + cell / 2
            if moving == nil {
                let order = stickerOrder(opened)
                liveOrder = order
                movingCell = cell
                movingFrom = center(of: order.firstIndex(of: id) ?? 0, cell: cell)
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
            let target = index(at: finger, cell: cell)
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

    /** the middle of grid cell `index`, in the grid's space */
    private func center(of index: Int, cell: CGFloat) -> CGPoint {
        let step = cell + Self.gridSpacing
        return CGPoint(x: CGFloat(index % 2) * step + cell / 2, y: CGFloat(index / 2) * step + cell / 2)
    }

    /** the grid cell under a point in the grid's space, kept within the stickers there are */
    private func index(at point: CGPoint, cell: CGFloat) -> Int {
        let step = cell + Self.gridSpacing
        let column = point.x < step - Self.gridSpacing / 2 ? 0 : 1
        // The entire landing cell must clear the same fade as the lifted sticker.
        let firstRow = Int(ceil(viewport.visibleTop / step))
        let row = max(firstRow, Int(point.y / step))
        return min(max(0, row * 2 + column), max(0, (liveOrder?.count ?? 0) - 1))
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
        let landing = center(of: order.firstIndex(of: id) ?? 0, cell: movingCell)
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
            .padding(cell * (1 - Self.stickerFill) / 2)
            .frame(width: cell, height: cell)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { store.landingSpot = $0 }
            .onDisappear { store.landingSpot = nil }
            .accessibilityHidden(true)
    }

    private func dateTicket(sheetEdge: CGFloat) -> some View {
        TimelineView(.everyMinute) { context in
            HomeDailyTicket(date: context.date, isVisible: isFront && picked == nil,
                            pendingGem: pendingGem, previewGems: previewGems, impact: gemImpact)
                .frame(height: 470, alignment: .top)
        }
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

    private func homeContent(cell: CGFloat, ticketSlotHeight: CGFloat) -> some View {
        VStack(spacing: 0) {
            dateTicket(sheetEdge: ticketSlotHeight - Self.ticketOffset)
                .padding(.horizontal, 24)
                .frame(height: ticketSlotHeight, alignment: .top)
                .onGeometryChange(for: CGRect?.self) { geo in
                    guard tourID != nil else { return nil }
                    let frame = geo.frame(in: .global)
                    let width = min(324, frame.width - 48)
                    return CGRect(x: frame.midX - width / 2, y: frame.minY, width: width,
                                  height: frame.height - Self.ticketOffset)
                } action: { if let rect = $0 { onTourTarget(.ticket, rect) } }
                .offset(y: Self.ticketOffset)
            stickerPanel(cell: cell)
        }
    }

    private func stickerPanel(cell: CGFloat) -> some View {
        // Build the lookup and order once for the sheet, never from a lazy cell builder.
        let slots = opened
        let byID = Dictionary(uniqueKeysWithValues: slots.map { ($0.id, $0) })
        let order = liveOrder ?? stickerOrder(slots)
        let gridIDs = store.opening == nil ? order : [Self.spotID] + order
        return ScrollView {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Self.gridSpacing), count: 2),
                      spacing: Self.gridSpacing) {
                ForEach(gridIDs.enumerated(), id: \.element) { index, id in
                    if id == Self.spotID {
                        spotView(cell: cell)
                    } else if let slot = byID[id] {
                        cellView(slot, index: index, cell: cell)
                    }
                }
            }
            .coordinateSpace(.named(Self.gridSpace))
            // the sticker in your fingers, lifted over the grid
            .overlay(alignment: .topLeading) {
                if let moving, let slot = byID[moving] {
                    LiftedSticker(kind: slot.kind, width: stickerWidth(slot, cell: cell), tilt: tilt, viewport: viewport,
                                  releasedAt: releasedAt, plain: reduceMotion)
                        .allowsHitTesting(false)
                        .transition(.identity)
                }
            }
            .padding(.horizontal, Self.gridPadding)
            .animation(reduceMotion ? nil : .spring(duration: 0.45, bounce: 0.2), value: store.opening)
        }
        .onChange(of: slots.map(\.id)) { _, ids in
            // A held sticker that leaves the grid at midnight also loses its gesture.
            if let moving, !ids.contains(moving) { putDown() }
        }
        .scrollPosition($scroll)
        .onScrollPhaseChange { _, phase in
            viewport.scroll = phase.isScrolling ? (slots.count >= 12 ? .homeScrollWith12OrMore : .homeScroll) : nil
        }
        .scrollDisabled(moving != nil)
        .contentMargins(.top, Self.gridTopMargin, for: .scrollContent)
        // room under the last row so it can scroll clear of the mic
        .contentMargins(.bottom, Self.micClearance, for: .scrollContent)
        .scrollIndicators(.hidden)
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            max(0, geometry.contentOffset.y + geometry.contentInsets.top)
        } action: { _, distance in
            viewport.scroll(to: distance)
        }
        .frame(maxHeight: .infinity)
        .mask { GridMask(viewport: viewport) }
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
                        .frame(height: Self.skyBlendDepth)
                        Color.white
                    }
                }
        }
        .zIndex(1)
    }

    private var talkButton: some View {
        TalkPill(pressing: $talking, orb: true, onTalk: onTalk)
            .onGeometryChange(for: CGRect?.self) { geo in
                tourID == nil ? nil : geo.frame(in: .global)
            } action: { if let rect = $0 { onTourTarget(.mic, rect) } }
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

    private func liftedWidth(_ canvas: CGSize) -> CGFloat { min(canvas.width * 0.56, 260) }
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
