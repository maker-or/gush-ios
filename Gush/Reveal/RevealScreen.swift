import OSLog
import SwiftUI

/**
 * Opening a sticker: the peak of the day. Tapped on home once it's ready, and drawn over home.
 *
 * The chest presents the sticker face up. The standalone reveal starts with the blank side up
 * and turns over on a swipe or tap. The sticker sits on glossy backing paper, its bottom-right
 * corner turned back in a dog-ear that tugs now and then. Drag that corner up
 * and to the left and it peels, curling as it comes, leaving its gum on the paper in its own shape,
 * wet just behind the curl and drying after it; past halfway the paper fades with it. All the while
 * the screen round it stays as it is, nothing to look at but the peel. The peel carries forward
 * with your drag speed. The moment it comes free, everything else gives way to your day underneath:
 * all that's left is home and the sticker in your fingers, lifted off towards you, held flat
 * and in full colour, and settled to the size of the stickers on home. Let go wherever you want it:
 * its far corner drops and touches first while the corner you held stays up, the rest tilts away
 * from the light, greying, and lays down after it, steeper and darker the closer the contact gets.
 * Throw it and it carries a little as it falls. Until it's stuck down you can catch it again, and it
 * rises back into your fingers from wherever it had got to. Stuck down it's flat and bright again,
 * and it's part of your day.
 */
struct RevealScreen: View {
    private let log = Logger(subsystem: "dev.pipper.gush", category: "Reveal")
    let slot: DaySlot
    let allowsReplay: Bool
    let chestEntrance: ChestCardEntrance?
    let onLift: () -> Void
    /** stuck down: where its middle is on screen (global) and how wide it is, for home to take it */
    let onPlace: (CGPoint, CGFloat) async -> Void
    /** the celebration's over: take this screen away */
    let onDone: () -> Void

    init(slot: DaySlot, allowsReplay: Bool = false, chestEntrance: ChestCardEntrance? = nil,
         onLift: @escaping () -> Void = {}, onPlace: @escaping (CGPoint, CGFloat) async -> Void,
         onDone: @escaping () -> Void) {
        self.slot = slot
        self.allowsReplay = allowsReplay
        self.chestEntrance = chestEntrance
        self.onLift = onLift
        self.onPlace = onPlace
        self.onDone = onDone
        let faceUp = chestEntrance != nil
        _stage = State(initialValue: faceUp ? .front : .back)
        _turn = State(initialValue: faceUp ? 180 : 0)
        _peel = State(initialValue: faceUp ? Self.corner : 0)
    }

    private enum Stage { case back, front, finishing, held, off }

    @State private var stage: Stage
    /** the card's turn, in degrees: 0 face down, ±180 face up */
    @State private var turn: Double
    /** how far the sticker has come off its paper, 0 to 1 */
    @State private var peel: CGFloat
    @GestureState private var dragActive = false
    @State private var fingerDown = false
    @State private var dragOffset: CGSize = .zero
    /** when it came off its paper and rose towards you */
    @State private var liftedAt: Date?
    @State private var settledLift: Date?
    @State private var flightStart: CGSize = .zero
    @State private var impulse: CGSize = .zero
    @State private var peelTicks = 0
    @State private var nextTick: CGFloat = 0.29
    @State private var pressed = 0
    /** when it was let go, and started to fall */
    @State private var landedAt: Date?
    /** bumped as its far corner touches down, and as it's all the way down */
    @State private var touched = 0
    @State private var stuck = 0
    @State private var paperGone = false
    @State private var burst = 0
    /** where it was caught again while laying down, and when: it rises back into your fingers from there */
    @State private var caught: (shape: StickerLaydown.Pose, at: Date)?
    /** its shape the moment it was let go: the fall starts from there */
    @State private var releasedFrom: StickerLaydown.Pose?
    /** it was pulled off with a finger on it (force behind it), so it bounces up as it lifts */
    @State private var liftBounces = false
    /** where the finger caught it, against `dragOffset` */
    @State private var catchBase: CGSize?
    @GestureState private var catchActive = false
    @State private var caughtCount = 0
    /** the card has arrived over home */
    @State private var entered = false
    /** home has the sticker now: this screen only finishes its confetti */
    @State private var handedOff = false
    /** the size Home took it at, kept after Home's landing spot goes away */
    @State private var placedWidth: CGFloat?
    /** this screen, and the space the card sits in, on screen */
    @State private var screen: CGRect = .zero
    @State private var cardSpace: CGRect = .zero
    /** bumped on replay, so a finish still in flight stops */
    @State private var run = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.conservePower) private var conservePower
    @Environment(\.horizontalSizeClass) private var widthClass
    @Environment(GushStore.self) private var store
    /** the free row home has made for it, if home's showing one */
    private var landingRow: LandingRow? { store.landingRow }

    /** the corner it shows turned back before you touch it: a dog-ear, so you know where to take it */
    fileprivate static let corner: CGFloat = 0.24
    /** let go past this and it comes away by itself */
    private static let away: CGFloat = 0.42
    /** a steady drag at this point starts releasing the last corner */
    fileprivate static let end: CGFloat = 0.74
    /** a strong ease-out, for what enters and leaves */
    private static func easeOut(_ duration: Double) -> Animation { .timingCurve(0.23, 1, 0.32, 1, duration: duration) }

    private var free: Bool { stage == .held || stage == .off }

    var body: some View {
        GeometryReader { geo in
            let panes = geo.journalPanes(widthClass)
            let bounds = CGRect(origin: .zero, size: geo.size)
            let paper = panes?.second ?? bounds
            let side = chestEntrance == nil
                ? max(1, min(paper.width * 0.74, paper.height * 0.76, 310))
                : max(1, min(paper.width * 0.88, paper.height * 0.76, 370))
            ZStack {
                // home stays untouchable underneath until the sticker's stuck down
                Rectangle()
                    .fill(.clear)
                    .contentShape(.rect)
                    .ignoresSafeArea()

                // what it all comes on: it stays put through the peel, and gives way to your day
                // underneath only once the sticker's free
                if chestEntrance == nil {
                    OnboardingPaper.color
                        .ignoresSafeArea()
                        .opacity(free ? 0 : 1)
                        .animation(Self.easeOut(0.3), value: free)
                }

                let at = landing(side: side)

                let hintHeight: CGFloat = 58
                let target = CGPoint(x: paper.midX, y: paper.midY - (panes == nil ? hintHeight / 2 : 0))
                let insets = geo.safeAreaInsets
                let sky = CGRect(x: -insets.leading, y: -insets.top,
                                 width: bounds.width + insets.leading + insets.trailing,
                                 height: bounds.height + insets.top + insets.bottom)
                let entrance = chestEntrance?.transform(in: sky, target: target, side: side)
                let rise = chestEntrance?.pose.rise ?? 1
                ZStack {
                    card(side: side)
                    if free && !handedOff {
                        freeSticker(width: stickerWidth(side: side), settled: homeWidth)
                            .transition(.identity)
                    }
                }
                .frame(width: side, height: side)
                .rotation3DEffect(.radians((1 - rise) * 1.28), axis: (x: 0, y: 1, z: 0), perspective: 0.33)
                .rotationEffect(.degrees((rise - 1) * 5.5))
                .scaleEffect(entrance?.scale ?? (entered || reduceMotion ? 1 : 0.96),
                             anchor: entrance == nil ? entryAnchor : .center)
                .opacity(chestEntrance?.opacity ?? 1)
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { cardSpace = $0 }
                .position(entrance?.center ?? target)

                VStack(spacing: 20) {
                    if panes != nil {
                        Image(systemName: stage == .back ? "hand.draw.fill" : "hand.pinch.fill")
                            .font(.system(size: 48, weight: .light))
                            .accessibilityHidden(true)
                    }
                    Text(stage == .back ? "swipe to flip" : "peel from the corner")
                        .font(.system(size: 15, weight: .semibold, design: .monospaced))
                        .tracking(1.5)
                        .textCase(.uppercase)
                        .multilineTextAlignment(.center)
                        .accessibilityIdentifier("revealGestureHint")
                }
                .padding(.horizontal, 16)
                .foregroundStyle(Gush.text.opacity(0.6))
                .contentTransition(.opacity)
                .opacity(stage == .back || stage == .front ? (chestEntrance?.pose.focus ?? 1) : 0)
                .animation(.smooth(duration: 0.3), value: stage)
                .journalFrame(panes?.first ?? CGRect(x: 0, y: bounds.maxY - 78, width: bounds.width, height: hintHeight))
                .allowsHitTesting(false)

                // it bursts in its own colours
                Confetti(trigger: burst, origin: UnitPoint(
                    x: screen.width > 0 ? (at.x - screen.minX) / screen.width : 0.5,
                    y: screen.height > 0 ? (at.y - screen.minY) / screen.height : 0.4
                ), colours: StickerTheme.current.confetti(for: slot.kind))

                if allowsReplay {
                    Button(action: replay) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(Gush.text)
                            .frame(width: 48, height: 48)
                    }
                    .glassEffect(.regular.interactive(), in: .circle)
                    .padding(.trailing, 20)
                    .padding(.top, 8)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .opacity(free ? 0 : stage == .back && turn == 0 ? 0.35 : 1)
                    .animation(Self.easeOut(0.3), value: free)
                    .allowsHitTesting(!free)
                    .accessibilityLabel("Play it again")
                }
            }
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { screen = $0 }
        }
        .measureAnimation(!handedOff && (fingerDown || stage == .finishing || free) ? .peelAndPlace : nil)
        .allowsHitTesting(!handedOff)
        .task(id: slot.kind) {
            // Prepare the artwork while the user is looking at the back.
            await StickerArt.shared.prepare(slot.kind)
        }
        .onAppear {
            if chestEntrance == nil { withAnimation(Self.easeOut(0.3)) { entered = true } }
        }
        .onChange(of: free) { if free { onLift() } }
        .sensoryFeedback(.impact(weight: .medium), trigger: stage) { _, new in new == .front }
        .sensoryFeedback(.impact(flexibility: .rigid, intensity: 0.27), trigger: peelTicks)
        .sensoryFeedback(.impact(flexibility: .soft, intensity: 0.36), trigger: pressed)
        // coming free is a pop, not a notification
        .sensoryFeedback(.impact(flexibility: .rigid, intensity: 0.7), trigger: free) { _, now in now }
        .sensoryFeedback(.impact(weight: .light), trigger: caughtCount)
        .sensoryFeedback(.impact(flexibility: .soft, intensity: 0.6), trigger: touched)
        .sensoryFeedback(.impact(weight: .medium), trigger: stuck)
        .onChange(of: landingRow) { updateDestination() }
        .onChange(of: cardSpace) { updateDestination() }
        .onChange(of: dragActive) { _, active in
            guard !active, fingerDown else { return }
            Task { @MainActor in
                // A cancelled drag resets GestureState without calling onEnded.
                guard !dragActive, fingerDown else { return }
                endDrag()
            }
        }
        .onChange(of: catchActive) { _, active in
            guard !active, fingerDown, catchBase != nil else { return }
            Task { @MainActor in
                guard !catchActive, fingerDown else { return }
                catchBase = nil
                endDrag()
            }
        }
        .task {
            do { try await ShaderLibrary.peel(.float(0), .float(1), .float(-1), .float(0), .color(.white)).compile(as: .layerEffect) }
            catch { log.error("peel shader failed to compile: \(error.localizedDescription, privacy: .public)") }
            await StickerLaydown.prewarm()
            do { try await ShaderLibrary.gumMark(.float2(100, 100), .float(0), .float(1), .float(0)).compile(as: .layerEffect) }
            catch { log.error("gumMark shader failed to compile: \(error.localizedDescription, privacy: .public)") }
        }
        .task(id: canHint) {
            // face up and waiting: every few seconds the corner gives a little tug, then settles
            guard canHint else { return }
            do { try await Task.sleep(for: .seconds(2.5)) } catch { return } // cancelled before the first tug
            while !Task.isCancelled && stage == .front {
                if !fingerDown {
                    withAnimation(.easeOut(duration: 0.28)) { peel = Self.corner + 0.08 }
                    do { try await Task.sleep(for: .seconds(0.28)) } catch { return }
                    guard !Task.isCancelled, stage == .front else { return }
                    if !fingerDown { withAnimation(.spring(duration: 0.55, bounce: 0.25)) { peel = Self.corner } }
                }
                do { try await Task.sleep(for: .seconds(5.7)) } catch { return }
            }
        }
    }

    private var canHint: Bool {
        stage == .front && !reduceMotion && !conservePower && scenePhase == .active
    }

    /** Put it all back: the card face down, the sticker stuck flat on its paper. */
    private func replay() {
        run += 1
        placedWidth = nil
        impulse = .zero
        caught = nil
        releasedFrom = nil
        catchBase = nil
        withAnimation(.smooth(duration: 0.35)) {
            fingerDown = false
            dragOffset = .zero
            liftedAt = nil
            landedAt = nil
            paperGone = false
            peel = 0
            turn = 0
            stage = .back
        }
    }

    /**
     * Where the free sticker's middle is on screen once it's settled to home's size. It shrinks
     * towards the corner you hold, so that corner stays under your finger.
     */
    private func landing(side: CGFloat) -> CGPoint {
        let width = stickerWidth(side: side)
        let height = width / StickerArt.shared.aspect(slot.kind)
        let shrink = 1 - homeWidth / max(1, width)
        return CGPoint(x: cardSpace.midX + dragOffset.width + width / 2 * shrink,
                       y: cardSpace.midY + dragOffset.height + height / 2 * shrink)
    }

    private var entryAnchor: UnitPoint {
        guard cardSpace.width > 0, cardSpace.height > 0, let origin = store.revealOrigin else { return .center }
        return UnitPoint(x: (origin.x - cardSpace.minX) / cardSpace.width,
                         y: (origin.y - cardSpace.minY) / cardSpace.height)
    }

    // MARK: - the card

    private func card(side: CGFloat) -> some View {
        ZStack {
            TurningCard(turn: turn, flat: reduceMotion) {
                BlankSheet(side: side)
                    .shadow(color: .black.opacity(0.25), radius: side * 0.04, y: side * 0.03)
            } front: {
                BackingPaper(side: side, fromChest: chestEntrance != nil, fade: paperFade) {
                    if !free {
                        GumMark(kind: slot.kind, width: stickerWidth(side: side), peel: peel, seed: Float(slot.id % 97))
                        PeelingSticker(kind: slot.kind, width: stickerWidth(side: side), peel: peel,
                                       reduceMotion: reduceMotion)
                            .transition(.identity)
                    }
                }
            }
            .opacity(paperGone ? 0 : 1)
        }
        .frame(width: side, height: side)
        .contentShape(.rect)
        .gesture(stage == .back ? flipGesture : nil)
        // Keep this gesture on the stationary container as the paper disappears beneath it.
        .gesture(stage == .back ? nil : peelGesture(side: side))
        .onTapGesture {
            if stage == .back { turnOver(to: 180) } else if stage == .front { tapPeel(side: side) }
        }
        .allowsHitTesting(stage != .off)
        .accessibilityElement()
        .accessibilityLabel(stage == .back ? "A new sticker, face down" : "Your sticker, on its backing paper")
        .accessibilityIdentifier("stickerCard")
        .accessibilityValue(stage == .front ? "ready to peel" : "")
        .accessibilityAction(named: stage == .back ? "Turn over" : "Peel off") {
            if stage == .back { turnOver(to: 180) } else { tapPeel(side: side) }
        }
    }

    /**
     * How far the backing paper has faded: none until the peel's halfway, so the gum it leaves can be
     * seen, then it thins away (gum and all) as the peel nears the end, all in the same motion as
     * your drag, so only the sticker is left to look at as it comes off.
     */
    private var paperFade: Double { Self.paperFade(peel) }

    fileprivate static func paperFade(_ peel: CGFloat) -> Double {
        let t = min(max((Double(peel) - 0.5) / 0.35, 0), 1)
        return t * t * (3 - 2 * t)
    }

    /** the sticker fits inside the backing paper with a margin all round */
    private func stickerWidth(side: CGFloat) -> CGFloat {
        let aspect = StickerArt.shared.aspect(slot.kind)
        if chestEntrance != nil {
            // The sloping sides take up a quarter of the sticker's height in
            // horizontal space. Keep even the corners of a knit swatch inside.
            return min(side * 0.74 * aspect, side * 0.71 / (1 + 0.26 / aspect))
        }
        return min(side * 0.74, side * 0.74 * aspect)
    }

    private var flipGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                turn = max(-180, min(180, Double(value.translation.width) * 0.75))
            }
            .onEnded { value in
                let flung = Double(value.predictedEndTranslation.width) * 0.75
                if abs(turn) > 70 || abs(flung) > 150 {
                    turnOver(to: (flung != 0 ? flung : turn) < 0 ? -180 : 180)
                } else {
                    withAnimation(.spring(duration: 0.3, bounce: 0.15)) { turn = 0 }
                }
            }
    }

    private func turnOver(to end: Double) {
        withAnimation(reduceMotion ? Self.easeOut(0.25) : .spring(duration: 0.6, bounce: 0.28)) { turn = end }
        stage = .front
        let current = run
        Task {
            try? await Task.sleep(for: .seconds(0.4))
            guard run == current, stage == .front, !fingerDown else { return }
            // the corner comes up as it lands face up: this is where you take it
            withAnimation(.spring(duration: 0.6, bounce: 0.25)) { peel = Self.corner }
        }
    }

    private func peelReach(side: CGFloat) -> CGFloat {
        let width = stickerWidth(side: side)
        let height = width / StickerArt.shared.aspect(slot.kind)
        return (width + height) / sqrt(2)
    }

    private static func alongPeel(_ vector: CGSize) -> CGFloat {
        (-vector.width - vector.height) / sqrt(2)
    }

    private func peelGesture(side: CGFloat) -> some Gesture {
        let reach = peelReach(side: side)
        return DragGesture(minimumDistance: 2, coordinateSpace: .global)
            .updating($dragActive) { _, active, _ in active = true }
            .onChanged { value in
                // a fresh touch on a sticker already off its paper would make it jump: only a drag
                // that began on the paper carries on
                guard stage == .front || (fingerDown && (stage == .finishing || stage == .held)) else { return }
                if !fingerDown { nextTick = Self.corner + 0.05 }
                fingerDown = true
                dragOffset = value.translation
                guard stage == .front else { return }

                let progress = Self.corner + Self.alongPeel(value.translation) / reach
                var transaction = Transaction()
                transaction.disablesAnimations = true
                withTransaction(transaction) { peel = max(Self.corner, min(Self.end, progress)) }

                // Pulse only for newly lifted adhesive, never for reversal or the idle hint.
                if peel >= nextTick {
                    nextTick = peel + 0.085
                    peelTicks += 1
                }
                let speed = Self.alongPeel(value.velocity)
                let predicted = Self.corner + Self.alongPeel(value.predictedEndTranslation) / reach
                if peel >= Self.end || (peel >= Self.away && speed > 0 && predicted >= 1) {
                    finishPeel(reach: reach, speed: speed)
                }
            }
            .onEnded { value in
                guard fingerDown else { return }
                if stage == .held {
                    release(at: value.translation, predicted: value.predictedEndTranslation)
                    return
                }
                dragOffset = value.translation
                if stage == .front {
                    let progress = Self.corner + Self.alongPeel(value.translation) / reach
                    let predicted = Self.corner + Self.alongPeel(value.predictedEndTranslation) / reach
                    let speed = Self.alongPeel(value.velocity)
                    peel = max(Self.corner, min(Self.end, progress))
                    if peel >= Self.away || (speed > 0 && predicted >= 0.9) {
                        fingerDown = false
                        finishPeel(reach: reach, speed: speed)
                        return
                    }
                }
                endDrag()
            }
    }

    private func endDrag() {
        fingerDown = false
        switch stage {
        case .front:
            withAnimation(.spring(duration: 0.3, bounce: 0.15)) { peel = Self.corner }
        case .held:
            layDown()
        case .back, .finishing, .off:
            break
        }
    }

    private func tapPeel(side: CGFloat) {
        let reach = peelReach(side: side)
        dragOffset = .zero
        peelTicks += 1
        finishPeel(reach: reach, speed: 595)
    }

    private func finishPeel(reach: CGFloat, speed: CGFloat) {
        guard stage == .front else { return }
        stage = .finishing
        let current = run
        let distance = (1 - peel) * reach
        let forwardSpeed = max(0, speed)
        let duration = min(0.28, max(0.10, distance / (240 + forwardSpeed)))
        // Match the start of the automatic peel to the finger's speed along the diagonal.
        let entry = min(0.75, 0.25 * forwardSpeed * duration / max(1, distance))
        let animation: Animation = reduceMotion
            ? .linear(duration: 0.08)
            : .timingCurve(0.25, Double(entry), 0.75, 1, duration: Double(duration))
        withAnimation(animation, completionCriteria: .logicallyComplete) {
            peel = 1
        } completion: {
            guard run == current, stage == .finishing else { return }
            liftedAt = .now
            liftBounces = fingerDown
            stage = .held
            // decoration: it fades where it is, nothing moves
            withAnimation(Self.easeOut(0.25)) { paperGone = true }
            if !fingerDown {
                // Without a finger to track, open toward the waiting cell
                // instead of returning to the card centre and doubling back.
                if let spot = landingRow?.frame, !reduceMotion {
                    let side = cardSpace.width
                    let here = landing(side: side)
                    dragOffset.width += spot.midX - here.x
                    dragOffset.height += (spot.midY - here.y) * 0.35
                }
                layDown()
            }
        }
    }

    private var layTime: Double { StickerLaydown.layTime }

    /// Let a throw carry into the flight before the sticker settles in its cell.
    private func release(at translation: CGSize, predicted: CGSize) {
        let base = catchBase ?? .zero
        catchBase = nil
        dragOffset = CGSize(width: base.width + translation.width, height: base.height + translation.height)
        impulse = StickerLaydown.carry(from: translation, to: predicted)
        endDrag()
    }

    /** Caught again before it's stuck down: it rises back into your fingers from where it is. */
    private func catchIt() {
        run += 1 // the lay-down in flight stops
        let now = Date.now
        // from where it's drawn: past the screen's edge the drawn spot is held in, not the raw one
        dragOffset = visibleOffset(flightOffset(at: now), scale: freeScale(at: now))
        impulse = .zero
        caught = (pose(at: now, span: freeSpan), now)
        releasedFrom = nil
        landedAt = nil
        stage = .held
        fingerDown = true
        catchBase = dragOffset
        caughtCount += 1
    }

    private var catchGesture: some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .global)
            .updating($catchActive) { _, active, _ in active = true }
            .onChanged { value in
                if stage == .off, stuck == 0, !fingerDown { catchIt() }
                guard fingerDown, stage == .held, let base = catchBase else { return }
                dragOffset = CGSize(width: base.width + value.translation.width, height: base.height + value.translation.height)
            }
            .onEnded { value in
                guard fingerDown, stage == .held, catchBase != nil else { return }
                release(at: value.translation, predicted: value.predictedEndTranslation)
            }
    }

    /** the free sticker's diagonal, for its shape in the air */
    private var freeSpan: CGFloat {
        let width = stickerWidth(side: cardSpace.width)
        return (width + width / StickerArt.shared.aspect(slot.kind)) / sqrt(2)
    }

    /** how wide it is on home, where it ends up */
    private var homeWidth: CGFloat {
        if let placedWidth { return placedWidth }
        let cell = landingRow?.cell ?? StickerGridLayout(width: screen.width).cell
        return StickerGridLayout.stickerWidth(cell: cell, aspect: StickerArt.shared.aspect(slot.kind))
    }

    /// The status row, grid and card can all move while the sticker is in flight.
    private func updateDestination() {
        guard stage == .off, !handedOff, let landingRow, !cardSpace.isEmpty else { return }
        let here = landing(side: cardSpace.width)
        let spot = landingRow.landing(under: here.x, sticker: homeWidth)
        dragOffset.width += spot.x - here.x
        dragOffset.height += spot.y - here.y
    }

    // As the sticker shrinks around the held corner, more of the drag
    // fits onscreen. Constrain only what we draw, keeping the raw gesture.
    private func visibleOffset(_ offset: CGSize, scale: CGFloat) -> CGSize {
        guard !screen.isEmpty, !cardSpace.isEmpty else { return offset }
        let width = stickerWidth(side: cardSpace.width)
        let height = width / StickerArt.shared.aspect(slot.kind)
        let right = cardSpace.midX + width / 2
        let bottom = cardSpace.midY + height / 2
        return CGSize(width: min(screen.maxX - right - 8, max(screen.minX + width * scale - right + 8, offset.width)),
                      height: min(screen.maxY - bottom - 8, max(screen.minY + height * scale - bottom + 8, offset.height)))
    }

    /** how far the free sticker has shrunk towards its size on home, as `freeSticker` draws it */
    private func freeScale(at date: Date) -> CGFloat {
        let width = stickerWidth(side: cardSpace.width)
        guard width > 0 else { return 1 }
        let lifted = liftedAt.map { min(max(date.timeIntervalSince($0) / StickerLaydown.liftTime, 0), 1) } ?? 0
        let toward = reduceMotion && liftedAt != nil ? 1 : lifted * lifted * (3 - 2 * lifted)
        return 1 + (homeWidth / width - 1) * toward
    }

    // Reach the cell with zero lateral speed at first contact. Re-catching
    // samples this same path, so it starts at the visible position.
    private func flightOffset(at date: Date) -> CGSize {
        guard !reduceMotion, let landedAt else { return dragOffset }
        let t = min(max(date.timeIntervalSince(landedAt) / StickerLaydown.dropTime, 0), 1)
        let glide = StickerLaydown.smooth(t)
        let carry = 6.75 * t * (1 - t) * (1 - t)
        return CGSize(width: flightStart.width + (dragOffset.width - flightStart.width) * glide + impulse.width * carry,
                      height: flightStart.height + (dragOffset.height - flightStart.height) * glide + impulse.height * carry)
    }

    private func layDown() {
        guard stage == .held else { return }
        // A quick release still needs to finish turning face-up. The final
        // relaxation of the bend overlaps the flight to Home.
        if !reduceMotion, let liftedAt {
            let remaining = PeelingSticker.rollTime - Date.now.timeIntervalSince(liftedAt)
            if remaining > 0 {
                let current = run
                Task {
                    try? await Task.sleep(for: .seconds(remaining))
                    guard run == current, !fingerDown else { return }
                    layDown()
                }
                return
            }
        }
        let side = cardSpace.width
        flightStart = dragOffset
        if let landingRow {
            // it stays as far across the row as you let it go
            let now = landing(side: side)
            let spot = landingRow.landing(under: now.x, sticker: homeWidth)
            dragOffset = CGSize(width: dragOffset.width + spot.x - now.x,
                                height: dragOffset.height + spot.y - now.y)
        } else if !reduceMotion {
            dragOffset = CGSize(width: dragOffset.width + impulse.width, height: dragOffset.height + impulse.height)
            impulse = .zero
        }
        if landingRow == nil {
            dragOffset = visibleOffset(dragOffset, scale: homeWidth / stickerWidth(side: side))
        }
        let at = landing(side: side)
        releasedFrom = pose(at: .now, span: freeSpan)
        landedAt = .now
        stage = .off
        let current = run
        Task {
            if !reduceMotion {
                try? await Task.sleep(for: .seconds(StickerLaydown.dropTime))
                guard run == current else { return }
                touched += 1
                try? await Task.sleep(for: .seconds(layTime * 0.55))
                guard run == current else { return }
                pressed += 1
                try? await Task.sleep(for: .seconds(layTime * 0.45))
                guard run == current else { return }
            }
            stuck += 1
            burst += 1
            try? await Task.sleep(for: .seconds(reduceMotion ? 0.2 : 0.6))
            guard run == current else { return }
            // home takes it, right where it is, and this screen just lets its confetti finish
            let here = landing(side: cardSpace.width)
            let destination = landingRow?.landing(under: here.x, sticker: homeWidth) ?? at
            let width = homeWidth
            placedWidth = width
            await onPlace(destination, width)
            guard run == current else { return }
            // this copy stays over home's for a beat, while home brings it to the top of the pile
            try? await Task.sleep(for: .seconds(0.1))
            guard run == current else { return }
            handedOff = true
            try? await Task.sleep(for: .seconds(1.8))
            guard run == current else { return }
            onDone()
        }
    }

    // MARK: - off the paper

    /** `settled`: the width it shrinks to as it lifts off, the size of the stickers on home */
    private func freeSticker(width: CGFloat, settled: CGFloat) -> some View {
        let size = CGSize(width: width, height: width / StickerArt.shared.aspect(slot.kind))
        let span = StickerLaydown.span(size)
        let heldSince = stage == .held ? (caught?.at ?? liftedAt) : nil
        let holding = heldSince != nil && heldSince == settledLift
        let paused = liftedAt == nil || holding || stuck > 0 || scenePhase != .active
        return TimelineView(.animation(paused: paused)) { context in
            let now = paused ? Date.now : context.date
            let shape = pose(at: now, span: span)
            let lifted = liftedAt.map { min(max(now.timeIntervalSince($0) / StickerLaydown.liftTime, 0), 1) } ?? 0
            let toward = reduceMotion && liftedAt != nil ? 1 : lifted * lifted * (3 - 2 * lifted)
            let scale = 1 + (settled / width - 1) * toward
            let flight = flightOffset(at: now)
            let target = stuck > 0 ? dragOffset : visibleOffset(flight, scale: scale)
            // Rotate around the centre of the folded print, so the loose
            // end opens out without sweeping the whole sheet across Home.
            let roll = reduceMotion ? 1 : PeelingSticker.roll(lifted)
            let centre = PeelingSticker.releaseCentre(span: span)
            let shift = roll < 1 ? shape.centreShift(span: span) * scale + (1 - roll) * centre : 0
            let offset = CGSize(width: target.width * roll + shift, height: target.height * roll + shift)
            StickerView(kind: slot.kind, width: width, shadowed: false)
                .modifier(StickerLaydownEffect(size: size, pose: shape))
                .contentShape(.rect)
                .gesture(catchGesture)
                .scaleEffect(scale, anchor: .bottomTrailing)
                .offset(x: offset.width, y: offset.height)
        }
        .task(id: heldSince) {
            // Once lifted, finger events alone move the sticker until release.
            guard let heldSince else { return }
            do { try await Task.sleep(for: .seconds(StickerLaydown.liftTime)) } catch { return }
            settledLift = heldSince
        }
        .allowsHitTesting(!reduceMotion && ((stage == .off && stuck == 0) || catchBase != nil))
        .accessibilityLabel(StickerName.of(slot.kind))
    }

    /**
     * Its shape in the air at `date` (see the laySticker shader). Held, it's lifted well off the page
     * and nearly flat, so it stays in full colour. Let go, its far corner drops to the page while the
     * corner you held stays up, so it tilts. Then the contact runs towards that corner, which comes
     * down more slowly than the contact closes in: what's left in the air gets shorter and steeper
     * (and darker) until it's all down.
     */
    private func pose(at date: Date, span: CGFloat) -> StickerLaydown.Pose {
        let hold = StickerLaydown.held(span: span)
        guard !reduceMotion, let liftedAt else {
            return .init(base: 0, contact: landedAt == nil ? 0 : span, angle: 0, radius: hold.radius)
        }

        func lift(at time: Date) -> CGFloat {
            let t = min(max(time.timeIntervalSince(liftedAt) / StickerLaydown.liftTime, 0), 1)
            // pulled off with a finger on it, it eases out past where it settles, a small bounce
            // up towards you; tapped or flicked off, nothing pushed it, so it just settles
            let s = t - 1
            return liftBounces ? 1 + 2.4 * s * s * s + 1.4 * s * s : t * t * (3 - 2 * t)
        }
        func held(at time: Date) -> StickerLaydown.Pose {
            if let caught {
                let k = min(max(time.timeIntervalSince(caught.at) / StickerLaydown.liftTime, 0), 1)
                return caught.shape.mix(hold, k * k * (3 - 2 * k))
            }
            let up = lift(at: time)
            let t = min(max(time.timeIntervalSince(liftedAt) / StickerLaydown.liftTime, 0), 1)
            let width = stickerWidth(side: cardSpace.width)
            let roll = PeelingSticker.roll(t)
            let radius = PeelingSticker.radius(width: width, progress: 1)
            // A widening arc carries the reverse through edge-on. Let only
            // the height bounce, so the paper never curls through itself.
            return .init(base: hold.base * up, contact: 0,
                         angle: .pi + (hold.angle - .pi) * roll,
                         radius: radius + (hold.radius - radius) * roll * roll * roll)
        }
        guard let landedAt else { return held(at: date) }
        return StickerLaydown.settling(from: releasedFrom ?? held(at: landedAt),
                                      elapsed: date.timeIntervalSince(landedAt), span: span)
    }
}

/** A card that turns over about its upright axis: `back` face up at 0, `front` at ±180. */
private struct TurningCard<Back: View, Front: View>: View, Animatable {
    var turn: Double
    /** Reduce Motion: no turning, the faces crossfade instead */
    var flat = false
    @ViewBuilder let back: Back
    @ViewBuilder let front: Front

    var animatableData: Double {
        get { turn }
        set { turn = newValue }
    }

    var body: some View {
        if flat {
            let up = min(abs(turn) / 180, 1)
            ZStack {
                back.opacity(1 - up)
                front.opacity(up)
            }
        } else {
            turning
        }
    }

    private var turning: some View {
        let faceUp = abs(turn) > 90
        return ZStack {
            if faceUp {
                // turned the rest of the way, so it isn't mirrored
                front.rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
            } else {
                back
            }
        }
        .rotation3DEffect(.degrees(turn), axis: (x: 0, y: 1, z: 0), perspective: 0.45)
        // it lifts a little as it turns
        .scaleEffect(1 + 0.06 * sin(abs(turn) * .pi / 180))
    }
}

/** The backing fades independently of the sticker as it comes free. */
private struct BackingPaper<Content: View>: View {
    let side: CGFloat
    let fromChest: Bool
    /** 0 the whole card, 1 all but gone: only the paper fades, never what's stuck to it */
    var fade: Double = 0
    @ViewBuilder let content: Content

    var body: some View {
        ZStack {
            backing
                .opacity(1 - 0.9 * fade)
                .scaleEffect(1 - 0.04 * fade)
            content
        }
        .frame(width: side, height: side)
    }

    @ViewBuilder private var backing: some View {
        if fromChest {
            Canvas { context, size in
                context.translateBy(x: size.width / 2, y: size.height / 2)
                ChestCard.draw(context, width: size.width)
            }
        } else {
            paper(RoundedRectangle(cornerRadius: side * 0.17, style: .continuous))
        }
    }

    private func paper(_ shape: RoundedRectangle) -> some View {
        ZStack {
            shape.fill(Color(white: 0.975))
            LinearGradient(colors: [.white.opacity(0.9), .clear, .white.opacity(0.5), .clear],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .clipShape(shape)
            // the release liner's faint printed lines
            Canvas { gc, size in
                var lines = Path()
                let step = size.width / 14
                var x = -size.height
                while x < size.width {
                    lines.move(to: CGPoint(x: x, y: size.height))
                    lines.addLine(to: CGPoint(x: x + size.height, y: 0))
                    x += step
                }
                gc.stroke(lines, with: .color(.black.opacity(0.025)), lineWidth: 1)
            }
            .clipShape(shape)
            shape.strokeBorder(Color(white: 0.79), lineWidth: side * 0.055)
        }
        .compositingGroup()
        .shadow(color: .black.opacity(0.18), radius: side * 0.04, y: side * 0.03)
    }
}

/**
 * The gum a sticker leaves on its paper (see the gumMark shader): torn patches and specks, drawn
 * under it in its place, so they show only where the sticker has lifted. It follows the peel as it animates, and fades
 * with the paper.
 */
private struct GumMark: View, Animatable {
    let kind: StickerKind
    let width: CGFloat
    var peel: CGFloat
    /** each sticker's gum tears its own way */
    let seed: Float

    var animatableData: CGFloat {
        get { peel }
        set { peel = newValue }
    }

    var body: some View {
        let height = width / StickerArt.shared.aspect(kind)
        let reach = (width + height) / sqrt(2)
        let radius = PeelingSticker.radius(width: width, progress: peel)
        let fade = RevealScreen.paperFade(peel)
        StickerView(kind: kind, width: width, shadowed: false)
            .layerEffect(
                ShaderLibrary.gumMark(.float2(width, height), .float(Float(reach * peel)), .float(Float(radius)), .float(seed)),
                maxSampleOffset: CGSize(width: 5, height: 5)
            )
            .opacity(1 - fade)
            .scaleEffect(1 - 0.04 * fade)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/**
 * The sticker on its paper, its bottom-right corner peeled back by `peel` (0 flat, 1 corner to
 * corner). The curl is the welcome screen's peel shader, run along the diagonal: the sticker is
 * turned 45° so the diagonal lies flat, curled from the bottom, and turned back.
 */
private struct PeelingSticker: View, Animatable {
    let kind: StickerKind
    let width: CGFloat
    var peel: CGFloat
    let reduceMotion: Bool

    static let rollTime = StickerLaydown.liftTime * 0.85

    static func roll(_ lifted: CGFloat) -> CGFloat {
        let t = min(lifted * StickerLaydown.liftTime / rollTime, 1)
        return t * (1 + t * (1 - t))
    }

    static func releaseCentre(span: CGFloat) -> CGFloat { -span * 0.235 }

    static func radius(width: CGFloat, progress: CGFloat) -> CGFloat {
        max(6, width * (0.035 + 0.07 * progress))
    }

    var animatableData: CGFloat {
        get { peel }
        set { peel = newValue }
    }

    var body: some View {
        let height = width / StickerArt.shared.aspect(kind)
        let reach = (width + height) / sqrt(2)
        let box = reach + 32
        // Reduce Motion keeps the dog-ear still, so the corner to peel is always shown
        let flap = reach * (reduceMotion ? min(peel, RevealScreen.corner) : peel)
        let radius = Self.radius(width: width, progress: peel)
        // The folded tip reaches back twice the flap less the arc, plus its shadow.
        // Reserve space only once that tip extends beyond the far edge of the print.
        let read = max(flap, 2 * flap - .pi * radius + 5)
        let headroom = max(0, (read - reach).rounded(.up))
        let bottom = headroom + (box + reach) / 2
        // Keep the original fold fixed to the paper throughout the drag.
        // Only the automatic last corner travels into the release pose.
        let release = StickerLaydown.smooth((peel - RevealScreen.end) / (1 - RevealScreen.end))
        let travel = reduceMotion ? 0 : release * ((reach - .pi * radius) / sqrt(2) + Self.releaseCentre(span: reach))
        StickerView(kind: kind, width: width)
            .frame(width: width, height: height)
            .rotationEffect(.degrees(45))
            .frame(width: box, height: box)
            .padding(.top, headroom)
            .layerEffect(
                ShaderLibrary.peel(.float(Float(bottom - flap)), .float(Float(radius)), .float(-1), .float(Float(flap)),
                                   .color(Color(red: 1, green: 0.98, blue: 1))),
                maxSampleOffset: CGSize(width: 8, height: read),
                isEnabled: flap > 0.5
            )
            .padding(.top, -headroom)
            .rotationEffect(.degrees(-45))
            .frame(width: width, height: height)
            .offset(x: travel, y: travel)
            .allowsHitTesting(false)
    }
}

/** What a sticker is called, the way the app says it. */
enum StickerName {
    static func of(_ kind: StickerKind) -> String {
        switch kind {
        case .crayon: "wax crayon"
        case .knit: "knitted wool"
        case .pastel: "oil pastel"
        }
    }

    /** The words on it. */
    static func words(_ kind: StickerKind) -> String {
        switch kind {
        case let .crayon(w): CrayonArt.lines(w).joined(separator: " ")
        case let .knit(w): KnitArt.lines(w).joined(separator: " ").lowercased()
        case let .pastel(w): PastelArt.lines(w).joined(separator: " ")
        }
    }
}

/** One blank card back: a checker inside a thick rounded border. */
private struct BlankSheet: View {
    let side: CGFloat

    var body: some View {
        let outer = RoundedRectangle(cornerRadius: side * 0.17, style: .continuous)
        let inner = outer.scale(0.86)
        ZStack {
            outer.fill(Color(white: 0.79))
            Canvas { gc, size in
                gc.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(white: 0.965)))
                let cells = 9
                let cell = size.width / CGFloat(cells)
                var dark = Path()
                for row in 0..<cells {
                    for column in 0..<cells where (row + column).isMultiple(of: 2) {
                        dark.addRect(CGRect(x: CGFloat(column) * cell, y: CGFloat(row) * cell, width: cell, height: cell))
                    }
                }
                gc.fill(dark, with: .color(Color(white: 0.89)))
            }
            .clipShape(inner)
        }
        .frame(width: side, height: side)
    }
}


