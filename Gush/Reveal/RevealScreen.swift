import SwiftUI

/**
 * Opening a sticker: the peak of the day. Tapped on home once it's ready, and drawn over home.
 *
 * It comes like a real sticker: on its backing card, face down. The back is the blank, the same for
 * every sticker. Swipe it (or tap) and it turns over: the sticker, stuck to its glossy backing
 * paper, its bottom-right corner turned back in a dog-ear that tugs now and then. Drag that corner up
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
    let slot: DaySlot
    /** stuck down: where its middle is on screen (global) and how wide it is, for home to take it */
    let onPlace: (CGPoint, CGFloat) -> Void
    /** the celebration's over: take this screen away */
    let onDone: () -> Void

    private enum Stage { case back, front, finishing, held, off }

    @State private var stage: Stage = .back
    /** the card's turn, in degrees: 0 face down, ±180 face up */
    @State private var turn: Double = 0
    /** how far the sticker has come off its paper, 0 to 1 */
    @State private var peel: CGFloat = 0
    @GestureState private var dragActive = false
    @State private var fingerDown = false
    @State private var dragOffset: CGSize = .zero
    /** when it came off its paper and rose towards you */
    @State private var liftedAt: Date?
    /** when it was let go, and started to fall */
    @State private var landedAt: Date?
    /** bumped as its far corner touches down, and as it's all the way down */
    @State private var touched = 0
    @State private var stuck = 0
    @State private var paperGone = false
    /** when the light last ran across it (the finish) */
    @State private var glint: Date?
    @State private var burst = 0
    /** where it was caught again while laying down, and when: it rises back into your fingers from there */
    @State private var caught: (shape: Shape, at: Date)?
    /** its shape the moment it was let go: the fall starts from there */
    @State private var releasedFrom: Shape?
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
    /** this screen, and the space the card sits in, on screen */
    @State private var screen: CGRect = .zero
    @State private var cardSpace: CGRect = .zero
    /** bumped on replay, so a finish still in flight stops */
    @State private var run = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /** the corner it shows turned back before you touch it: a dog-ear, so you know where to take it */
    private static let corner: CGFloat = 0.2
    /** let go past this and it comes away by itself */
    private static let away: CGFloat = 0.42
    /** a steady drag at this point starts releasing the last corner */
    private static let end: CGFloat = 0.74
    /** how long it rises off the paper towards you */
    private static let liftTime = 0.3
    /** how long the far corner takes to drop and touch */
    private static let dropTime = 0.16
    /** how long the light takes to run across it once it's down, before home takes it */
    private static let glintTime = 0.6
    /** the farthest a throw carries it as it falls */
    private static let carry: CGFloat = 40
    /** a strong ease-out, for what enters and leaves */
    private static func easeOut(_ duration: Double) -> Animation { .timingCurve(0.23, 1, 0.32, 1, duration: duration) }

    private var free: Bool { stage == .held || stage == .off }

    private var adhesion: (duration: Double, flex: Double) {
        switch slot.kind {
        case .candy: (0.34, 0.34)
        case .chrome: (0.38, 0.67)
        case .diecut, .texts: (0.46, 0.58)
        case .pixel, .badge, .arcade: (0.41, 0.46)
        case .label, .disc, .collage: (0.53, 0.72)
        }
    }

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width * 0.74, 310)
            ZStack {
                // home stays untouchable underneath until the sticker's stuck down
                Rectangle()
                    .fill(.clear)
                    .contentShape(.rect)
                    .ignoresSafeArea()

                // what it all comes on: it stays put through the peel, and gives way to your day
                // underneath only once the sticker's free
                OnboardingPaper.color
                    .ignoresSafeArea()
                    .opacity(free ? 0 : 1)
                    .animation(Self.easeOut(0.3), value: free)

                let at = landing(side: side)

                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    ZStack {
                        card(side: side)
                        // drawn, unseen, from the moment it's face up: its shader is ready before the hand-off
                        if stage != .back && !handedOff {
                            freeSticker(width: stickerWidth(side: side), settled: HomeScreen.newStickerWidth(in: geo.size))
                                .modifier(PeelFade(peel: peel, from: 0.8))
                        }
                    }
                    .frame(height: max(side * 1.1, geo.size.height * 0.36))
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { cardSpace = $0 }
                    // it arrives out of the countdown on home, where "open it" was tapped
                    .scaleEffect(entered || reduceMotion ? 1 : 0.96, anchor: entryAnchor)
                    Spacer(minLength: 0)
                    Text(stage == .back ? "swipe to flip" : "peel from the corner")
                        .font(.system(size: 15, weight: .semibold, design: .monospaced))
                        .tracking(1.5)
                        .textCase(.uppercase)
                        .foregroundStyle(Gush.text.opacity(0.6))
                        .contentTransition(.opacity)
                        .opacity(stage == .back || stage == .front ? 1 : 0)
                        .animation(.smooth(duration: 0.3), value: stage)
                        .padding(.bottom, 40)
                }

                // it bursts in its own colours
                Confetti(trigger: burst, origin: UnitPoint(
                    x: screen.width > 0 ? (at.x - screen.minX) / screen.width : 0.5,
                    y: screen.height > 0 ? (at.y - screen.minY) / screen.height : 0.4
                ), colours: StickerTheme.current.confetti(for: slot.kind))

                // for trying it over and over while it's being designed: back to face down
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
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { screen = $0 }
        }
        .allowsHitTesting(!handedOff)
        .onAppear { withAnimation(Self.easeOut(0.3)) { entered = true } }
        .sensoryFeedback(.impact(weight: .medium), trigger: stage) { _, new in new == .front }
        // coming free is a pop, not a notification
        .sensoryFeedback(.impact(flexibility: .rigid, intensity: 0.7), trigger: free) { _, now in now }
        .sensoryFeedback(.impact(weight: .light), trigger: caughtCount)
        .sensoryFeedback(.impact(flexibility: .soft, intensity: 0.6), trigger: touched)
        .sensoryFeedback(.impact(weight: .medium), trigger: stuck)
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
            // compile the curl before it's needed (its first use would cost a frame)
            try? await ShaderLibrary.peel(.float(0), .float(1), .float(-1), .float(0), .color(.white)).compile(as: .layerEffect)
            try? await ShaderLibrary.gumMark(.float2(100, 100), .float(0), .float(1), .float(0)).compile(as: .layerEffect)
            try? await ShaderLibrary.laySticker(.float2(100, 100), .float(0), .float(0), .float(100), .float(0), .float(1), .float(0), .color(.black)).compile(as: .layerEffect)
        }
        .task(id: stage) {
            // face up and waiting: every few seconds the corner gives a little tug, then settles
            guard stage == .front, !reduceMotion else { return }
            try? await Task.sleep(for: .seconds(2.5))
            while !Task.isCancelled && stage == .front {
                if !fingerDown {
                    withAnimation(.easeOut(duration: 0.28)) { peel = Self.corner + 0.08 }
                    try? await Task.sleep(for: .seconds(0.28))
                    guard !Task.isCancelled, stage == .front else { return }
                    if !fingerDown { withAnimation(.spring(duration: 0.55, bounce: 0.25)) { peel = Self.corner } }
                }
                try? await Task.sleep(for: .seconds(5.7))
            }
        }
    }

    /** Put it all back: the card face down, the sticker stuck flat on its paper. */
    private func replay() {
        run += 1
        glint = nil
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
        let shrink = 1 - HomeScreen.newStickerWidth(in: screen.size) / width
        return CGPoint(x: cardSpace.midX + dragOffset.width + width / 2 * shrink,
                       y: cardSpace.midY + dragOffset.height + height / 2 * shrink)
    }

    /** where the countdown sits on home (15% down the screen), as a point in the card's space */
    private var entryAnchor: UnitPoint {
        guard cardSpace.height > 0, screen.height > 0 else { return .center }
        return UnitPoint(x: 0.5, y: (screen.minY + screen.height * 0.15 - cardSpace.minY) / cardSpace.height)
    }

    // MARK: - the card

    private func card(side: CGFloat) -> some View {
        ZStack {
            TurningCard(turn: turn, flat: reduceMotion) {
                BlankSheet(side: side)
                    .shadow(color: .black.opacity(0.25), radius: side * 0.04, y: side * 0.03)
            } front: {
                BackingPaper(side: side, fade: paperFade) {
                    // what it leaves behind, bared as it lifts
                    GumMark(kind: slot.kind, width: stickerWidth(side: side), peel: peel, seed: Float(slot.id % 97))
                        .opacity(free ? 0 : 1)
                    PeelingSticker(kind: slot.kind, width: stickerWidth(side: side), peel: peel)
                        .modifier(PeelFade(peel: peel, from: 0.8, hidden: true))
                        .opacity(free ? 0 : 1)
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
                fingerDown = true
                dragOffset = value.translation
                guard stage == .front else { return }

                let progress = Self.corner + Self.alongPeel(value.translation) / reach
                var transaction = Transaction()
                transaction.disablesAnimations = true
                withTransaction(transaction) { peel = max(Self.corner, min(Self.end, progress)) }

                let speed = Self.alongPeel(value.velocity)
                let predicted = Self.corner + Self.alongPeel(value.predictedEndTranslation) / reach
                if peel >= Self.end || (peel >= Self.away && speed > 0 && predicted >= 1) {
                    finishPeel(reach: reach, speed: speed)
                }
            }
            .onEnded { value in
                guard fingerDown else { return }
                if stage == .held {
                    release(at: value.translation, predicted: value.predictedEndTranslation, velocity: value.velocity)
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
        finishPeel(reach: reach, speed: 595)
    }

    private func finishPeel(reach: CGFloat, speed: CGFloat) {
        guard stage == .front else { return }
        stage = .finishing
        let current = run
        let distance = (1 - peel) * reach
        let forwardSpeed = max(0, speed)
        let duration = min(0.28, max(0.06, distance / (240 + forwardSpeed)))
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
            guard !fingerDown else { return }
            // flicked off, or tapped: it still comes up off the paper before it falls back
            Task {
                try? await Task.sleep(for: .seconds(reduceMotion ? 0 : Self.liftTime * 0.8))
                guard run == current, stage == .held, !fingerDown else { return }
                layDown()
            }
        }
    }

    /** how long the laying down takes once the far corner's touched: stiffer stickers go quicker */
    private var layTime: Double { adhesion.duration * 1.6 }

    /**
     * Let go of it while it's in your fingers: a throw carries it a little further as it falls
     * (never more than `carry`), and it lands where it ends up.
     */
    private func release(at translation: CGSize, predicted: CGSize, velocity: CGSize) {
        let base = catchBase ?? .zero
        catchBase = nil
        var throwX = (predicted.width - translation.width) * 0.3
        var throwY = (predicted.height - translation.height) * 0.3
        let length = hypot(throwX, throwY)
        if length > Self.carry {
            throwX *= Self.carry / length
            throwY *= Self.carry / length
        }
        let carried = hypot(throwX, throwY)
        let target = CGSize(width: base.width + translation.width + throwX, height: base.height + translation.height + throwY)
        if carried > 1, !reduceMotion {
            // leaves the finger at the finger's speed
            let speed = (velocity.width * throwX + velocity.height * throwY) / carried
            withAnimation(.interpolatingSpring(duration: 0.3, bounce: 0, initialVelocity: Double(max(0, speed) / carried))) {
                dragOffset = target
            }
        } else {
            dragOffset = CGSize(width: base.width + translation.width, height: base.height + translation.height)
        }
        endDrag()
    }

    /** Caught again before it's stuck down: it rises back into your fingers from where it is. */
    private func catchIt() {
        run += 1 // the lay-down in flight stops
        caught = (pose(at: .now, span: freeSpan), .now)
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
                release(at: value.translation, predicted: value.predictedEndTranslation, velocity: value.velocity)
            }
    }

    /** the free sticker's diagonal, for its shape in the air */
    private var freeSpan: CGFloat {
        let width = stickerWidth(side: min(screen.width * 0.74, 310))
        return (width + width / StickerArt.shared.aspect(slot.kind)) / sqrt(2)
    }

    private func layDown() {
        guard stage == .held else { return }
        let at = landing(side: min(screen.width * 0.74, 310))
        releasedFrom = pose(at: .now, span: freeSpan)
        landedAt = .now
        stage = .off
        let current = run
        Task {
            if !reduceMotion {
                try? await Task.sleep(for: .seconds(Self.dropTime))
                guard run == current else { return }
                touched += 1
                try? await Task.sleep(for: .seconds(layTime))
                guard run == current else { return }
            }
            stuck += 1
            burst += 1
            if !reduceMotion { glint = .now }
            try? await Task.sleep(for: .seconds(reduceMotion ? 0.2 : Self.glintTime))
            guard run == current else { return }
            // home takes it, right where it is, and this screen just lets its confetti finish
            onPlace(at, HomeScreen.newStickerWidth(in: screen.size))
            glint = nil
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
        let height = width / StickerArt.shared.aspect(slot.kind)
        let span = (width + height) / sqrt(2)
        let inset = span * 0.42
        return TimelineView(.animation(paused: liftedAt == nil || (stuck > 0 && glint == nil))) { context in
            let shape = pose(at: context.date, span: span)
            let lifted = liftedAt.map { min(max(context.date.timeIntervalSince($0) / Self.liftTime, 0), 1) } ?? 0
            let toward = reduceMotion && liftedAt != nil ? 1 : lifted * lifted * (3 - 2 * lifted)
            let since = glint.map { context.date.timeIntervalSince($0) } ?? -1
            let sweep = min(max(since / Self.glintTime, 0), 1)
            let eased = sweep * sweep * (3 - 2 * sweep)
            let pass = SIMD2<Float>(Float(-1.3 + 2.6 * eased), Float(-0.9 + 1.8 * eased)) * Float(sin(.pi * sweep))
            StickerView(kind: slot.kind, width: width, tilt: pass, shadowed: false)
                .padding(inset)
                .layerEffect(
                    ShaderLibrary.laySticker(
                        .float2(width, height), .float(Float(inset)),
                        .float(Float(shape.base)), .float(Float(shape.contact)), .float(Float(shape.angle)),
                        .float(Float(shape.radius)), .float(Float(0.75 / span)), .color(shadowColor)
                    ),
                    maxSampleOffset: CGSize(width: inset, height: inset)
                )
                .padding(-inset)
                .scaleEffect(1 + (settled / width - 1) * toward, anchor: .bottomTrailing)
        }
        .contentShape(.rect)
        .offset(x: dragOffset.width, y: dragOffset.height)
        // it can be caught again until it's stuck down
        .gesture(catchGesture)
        .allowsHitTesting(stage == .off && stuck == 0 && !reduceMotion)
        .accessibilityLabel(StickerName.of(slot.kind))
    }

    /** the shadow it casts lying flat, the same as everywhere else in the app */
    private var shadowColor: Color {
        switch slot.kind {
        case .candy, .chrome: slot.kind.shadow ?? StickerTheme.current.shadowColor(0.28)
        default: StickerTheme.current.shadowColor(0.28)
        }
    }

    /**
     * Its shape in the air at `date` (see the laySticker shader). Held, it's lifted well off the page
     * and nearly flat, so it stays in full colour. Let go, its far corner drops to the page while the
     * corner you held stays up, so it tilts. Then the contact runs towards that corner, which comes
     * down more slowly than the contact closes in: what's left in the air gets shorter and steeper
     * (and darker) until it's all down.
     */
    private func pose(at date: Date, span: CGFloat) -> Shape {
        let holdRadius = span * 1.5
        let hold = Shape(base: span * 0.2, contact: 0, angle: 0.06, radius: holdRadius)
        let steepest: CGFloat = 1.05
        // floppier stickers roll off the page tighter
        let layRadius = span * (0.06 + 0.2 * (1 - adhesion.flex))
        guard !reduceMotion, let liftedAt else {
            return Shape(base: 0, contact: landedAt == nil ? 0 : span, angle: 0, radius: holdRadius)
        }

        func lift(at time: Date) -> CGFloat {
            let t = min(max(time.timeIntervalSince(liftedAt) / Self.liftTime, 0), 1)
            // pulled off with a finger on it, it eases out past where it settles, a small bounce
            // up towards you; tapped or flicked off, nothing pushed it, so it just settles
            let s = t - 1
            return liftBounces ? 1 + 2.4 * s * s * s + 1.4 * s * s : t * t * (3 - 2 * t)
        }
        func held(at time: Date) -> Shape {
            if let caught {
                let k = min(max(time.timeIntervalSince(caught.at) / Self.liftTime, 0), 1)
                return caught.shape.mix(hold, k * k * (3 - 2 * k))
            }
            let up = lift(at: time)
            return Shape(base: hold.base * up, contact: 0, angle: hold.angle * up, radius: holdRadius)
        }
        guard let landedAt else { return held(at: date) }
        let from = releasedFrom ?? held(at: landedAt)
        // how high the corner you held is when you let go: it stays there as the far corner drops
        let height = from.base + span * sin(from.angle)
        let touchAngle = asin(min(height / span, 0.9))
        let falling = date.timeIntervalSince(landedAt)
        if falling < Self.dropTime {
            let k = falling / Self.dropTime
            let eased = k * k
            return Shape(base: from.base * (1 - eased), contact: from.contact * (1 - k),
                         angle: from.angle + (touchAngle - from.angle) * eased,
                         radius: from.radius + (layRadius - from.radius) * k)
        }
        let t = min((falling - Self.dropTime) / layTime, 1)
        // starts slow from the corner, and is still moving as it reaches the end: it slaps down
        let e = t * t * (2.2 - 1.2 * t)
        let contact = span * e
        let left = span - contact
        // the held corner comes down slower than the contact closes in, so the flap steepens
        let end = height * pow(1 - e, 0.35)
        let angle = left > 0.5 ? min(asin(min(end / left, 1)), steepest) : 0
        return Shape(base: 0, contact: contact, angle: angle, radius: layRadius)
    }
}

/** The free sticker's shape in the air, as the laySticker shader takes it. */
private struct Shape {
    var base: CGFloat
    var contact: CGFloat
    var angle: CGFloat
    var radius: CGFloat

    func mix(_ other: Shape, _ k: CGFloat) -> Shape {
        Shape(base: base + (other.base - base) * k, contact: contact + (other.contact - contact) * k,
              angle: angle + (other.angle - angle) * k, radius: radius + (other.radius - radius) * k)
    }
}

/**
 * Fades with the peel, in step with its own animation: in (or out, if `hidden`) between `from` and
 * a peel of 1. The curl hands over to the free sticker this way.
 */
private struct PeelFade: ViewModifier, Animatable {
    var peel: CGFloat
    var from: CGFloat
    var hidden = false

    var animatableData: CGFloat {
        get { peel }
        set { peel = newValue }
    }

    func body(content: Content) -> some View {
        let t = Double(min(max((peel - from) / (1 - from), 0), 1))
        let shown = t * t * (3 - 2 * t)
        // never quite 0, so it keeps being drawn
        content.opacity(hidden ? 1 - shown : max(shown, 0.001))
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

/** The glossy backing paper a sticker comes stuck to, the same size and edge as the blank. */
private struct BackingPaper<Content: View>: View {
    let side: CGFloat
    /** 0 the whole card, 1 all but gone: only the paper fades, never what's stuck to it */
    var fade: Double = 0
    @ViewBuilder let content: Content

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: side * 0.17, style: .continuous)
        ZStack {
            paper(shape)
                .opacity(1 - 0.9 * fade)
                .scaleEffect(1 - 0.04 * fade)
            content
        }
        .frame(width: side, height: side)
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
        // the same line and curl as PeelingSticker
        let radius = max(6, width * (0.035 + 0.07 * peel))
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

    var animatableData: CGFloat {
        get { peel }
        set { peel = newValue }
    }

    var body: some View {
        let height = width / StickerArt.shared.aspect(kind)
        let reach = (width + height) / sqrt(2)
        let box = reach + 80
        let flap = reach * peel
        let bottom = (box + reach) / 2
        let radius = max(6, width * (0.035 + 0.07 * peel))
        StickerView(kind: kind, width: width)
            .frame(width: width, height: height)
            .rotationEffect(.degrees(45))
            .frame(width: box, height: box)
            .layerEffect(
                ShaderLibrary.peel(.float(Float(bottom - flap)), .float(Float(radius)), .float(-1), .float(Float(flap)),
                                   .color(Color(red: 1, green: 0.98, blue: 1))),
                maxSampleOffset: CGSize(width: 0, height: reach),
                isEnabled: flap > 0.5
            )
            .rotationEffect(.degrees(-45))
            .frame(width: width, height: height)
            .allowsHitTesting(false)
    }
}

/** What a sticker is called, the way the app says it. */
enum StickerName {
    static func of(_ kind: StickerKind) -> String {
        switch kind {
        case .candy: "hard candy"
        case .chrome: "chrome foil"
        case .label: "printed label"
        case .diecut: "die-cut vinyl"
        case .pixel: "pixel comic"
        case .disc: "felt-tip disc"
        case .badge: "globe badge"
        case .collage: "cut-out collage"
        case .texts: "texts"
        case .arcade: "arcade title"
        }
    }

    /** The words on it. */
    static func words(_ kind: StickerKind) -> String {
        switch kind {
        case let .candy(w): w.lowercased()
        case let .chrome(block, script): "\(block) \(script)"
        case let .label(w): w.replacingOccurrences(of: "|", with: " ").lowercased()
        case let .diecut(w): w.replacingOccurrences(of: "♥", with: "love").lowercased()
        case let .pixel(w), let .disc(w), let .badge(w): w.lowercased()
        case let .collage(w), let .arcade(w): w.replacingOccurrences(of: "|", with: " ").lowercased()
        case let .texts(w): w.replacingOccurrences(of: "|", with: " / ")
        }
    }
}


