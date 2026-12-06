import SwiftUI

/**
 * Opening a sticker: the peak of the day. Tapped on home once it's ready.
 *
 * It comes like a real sticker: on its backing card, face down. The back is the blank, the same for
 * every sticker. Swipe it (or tap) and it turns over: the sticker, stuck to its glossy backing
 * paper, its bottom-right corner turned back in a dog-ear that tugs now and then. Drag that corner up
 * and to the left and it peels, curling as it comes, while the paper fades. Near the far corner (or
 * on letting go past the middle) it comes off with your finger's speed and springs to the middle
 * face on, the paper falls away and light runs across it. Then what it is, when you said it and
 * your words, and "keep it".
 */
struct RevealScreen: View {
    let slot: DaySlot
    let onKeep: () -> Void

    private enum Stage { case back, front, off }

    @State private var stage: Stage = .back
    /** the card's turn, in degrees: 0 face down, ±180 face up */
    @State private var turn: Double = 0
    /** how far the sticker has come off its paper, 0 to 1 */
    @State private var peel: CGFloat = 0
    @State private var peeling = false
    /** the sticker, free of its paper: from where it lay to the middle, face on */
    @State private var free = false
    /** when it let go of the paper, and how fast your finger was going then (points a second) */
    @State private var letGo: Date?
    @State private var fling: CGSize = .zero
    @State private var paperGone = false
    /** when the light last ran across it (the finish) */
    @State private var glint: Date?
    @State private var burst = 0
    @State private var flash = 0.0
    @State private var shown = false
    @State private var tip: CGSize = .zero
    /** bumped on replay, so a finish still in flight stops */
    @State private var run = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /** the corner it shows turned back before you touch it: a dog-ear, so you know where to take it */
    private static let corner: CGFloat = 0.2
    /** let go past this and it comes away by itself */
    private static let away: CGFloat = 0.42

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width * 0.74, 310)
            let final = min(geo.size.width * 0.8, 340)
            ZStack {
                OnboardingPaper.color.ignoresSafeArea()

                // the flash: a soft burst of light behind the sticker as it comes away
                Circle()
                    .fill(RadialGradient(colors: [.white.opacity(0.7), .white.opacity(0)], center: .center, startRadius: 0, endRadius: 260))
                    .frame(width: 520, height: 520)
                    .scaleEffect(0.5 + flash * 0.9)
                    .opacity(flash)
                    .position(x: geo.size.width / 2, y: geo.size.height * 0.4)
                    .allowsHitTesting(false)

                VStack(spacing: 0) {
                    Headline(text: "you got", size: 36)
                        .opacity(shown ? 1 : 0)
                        .offset(y: shown ? 0 : 14)
                        .padding(.top, 60)
                    Spacer(minLength: 0)
                    ZStack {
                        card(side: side)
                            .offset(y: paperGone ? 90 : 0)
                            .rotationEffect(.degrees(paperGone ? 6 : 0))
                            .opacity(paperGone ? 0 : 1)
                        if free {
                            freeSticker(start: stickerWidth(side: side), final: final)
                        }
                    }
                    .frame(height: max(side * 1.1, geo.size.height * 0.36))
                    Text(StickerName.of(slot.kind))
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(Gush.text)
                        .opacity(shown ? 1 : 0)
                        .offset(y: shown ? 0 : 10)
                        .padding(.top, 18)
                    Text("from \(slot.moment)")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Gush.text.opacity(0.75))
                        .opacity(shown ? 1 : 0)
                        .offset(y: shown ? 0 : 10)
                        .padding(.top, 2)
                    if !slot.said.isEmpty {
                        Note(text: slot.said)
                            .padding(.horizontal, 32)
                            .padding(.top, 20)
                            .opacity(shown ? 1 : 0)
                            .offset(y: shown ? 0 : 20)
                    }
                    Spacer(minLength: 0)
                    ZStack {
                        Text(stage == .back ? "swipe to flip" : "peel from the corner")
                            .font(.system(size: 15, weight: .semibold, design: .monospaced))
                            .tracking(1.5)
                            .textCase(.uppercase)
                            .foregroundStyle(Gush.text.opacity(0.6))
                            .contentTransition(.opacity)
                            .opacity(stage == .off ? 0 : 1)
                            .animation(.smooth(duration: 0.3), value: stage)
                        PrimaryButton(title: "keep it", systemImage: "hand.thumbsup.fill") {
                            onKeep()
                        }
                        .opacity(shown ? 1 : 0)
                        .offset(y: shown ? 0 : 12)
                        .allowsHitTesting(shown)
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 20)
                }

                Confetti(trigger: burst, origin: UnitPoint(x: 0.5, y: 0.4))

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
                .opacity(stage == .back && turn == 0 ? 0.35 : 1)
                .accessibilityLabel("Play it again")
            }
        }
        .sensoryFeedback(.impact(weight: .medium), trigger: stage == .front)
        .sensoryFeedback(.success, trigger: free) { _, now in now }
        .sensoryFeedback(.impact(weight: .light), trigger: glint != nil) { _, now in now }
        .task {
            // compile the curl before it's needed (its first use would cost a frame)
            try? await ShaderLibrary.peel(.float(0), .float(1), .float(-1), .float(0), .color(.white)).compile(as: .layerEffect)
        }
        .task(id: stage) {
            // face up and waiting: every few seconds the corner gives a little tug, then settles
            guard stage == .front, !reduceMotion else { return }
            try? await Task.sleep(for: .seconds(1.6))
            while !Task.isCancelled && stage == .front {
                if !peeling {
                    withAnimation(.easeOut(duration: 0.28)) { peel = Self.corner + 0.08 }
                    try? await Task.sleep(for: .seconds(0.28))
                    if !peeling { withAnimation(.spring(duration: 0.55, bounce: 0.5)) { peel = Self.corner } }
                }
                try? await Task.sleep(for: .seconds(2.6))
            }
        }
    }

    /** Put it all back: the card face down, the sticker stuck flat on its paper. */
    private func replay() {
        run += 1
        glint = nil
        withAnimation(.smooth(duration: 0.35)) {
            shown = false
            flash = 0
            free = false
            letGo = nil
            fling = .zero
            paperGone = false
            tip = .zero
            peel = 0
            turn = 0
            stage = .back
        }
    }

    // MARK: - the card

    private func card(side: CGFloat) -> some View {
        TurningCard(turn: turn) {
            BlankSheet(side: side)
                .shadow(color: .black.opacity(0.25), radius: side * 0.04, y: side * 0.03)
        } front: {
            BackingPaper(side: side, fade: paperFade) {
                PeelingSticker(kind: slot.kind, width: stickerWidth(side: side), peel: peel)
                    .opacity(free ? 0 : 1)
            }
        }
        .frame(width: side, height: side)
        .contentShape(.rect)
        .gesture(stage == .back ? flipGesture : nil)
        .gesture(stage == .front ? peelGesture(side: side) : nil)
        .onTapGesture {
            if stage == .back { turnOver(to: 180) } else if stage == .front { comeAway() }
        }
        .allowsHitTesting(stage != .off)
        .accessibilityElement()
        .accessibilityLabel(stage == .back ? "A new sticker, face down" : "Your sticker, on its backing paper")
        .accessibilityAction(named: stage == .back ? "Turn over" : "Peel off") {
            if stage == .back { turnOver(to: 180) } else { comeAway() }
        }
    }

    /**
     * How far the backing paper has faded: none while the corner's only turned back, then it thins
     * away as the peel nears the end, all in the same motion as your drag, so only the sticker is
     * left to look at as it comes off.
     */
    private var paperFade: Double {
        let t = min(max((Double(peel) - 0.25) / 0.55, 0), 1)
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
                    withAnimation(.spring(duration: 0.45, bounce: 0.3)) { turn = 0 }
                }
            }
    }

    private func turnOver(to end: Double) {
        withAnimation(reduceMotion ? .smooth(duration: 0.3) : .spring(duration: 0.6, bounce: 0.28)) { turn = end }
        stage = .front
        let current = run
        Task {
            try? await Task.sleep(for: .seconds(0.4))
            guard run == current, stage == .front else { return }
            // the corner comes up as it lands face up: this is where you take it
            withAnimation(.spring(duration: 0.6, bounce: 0.5)) { peel = Self.corner }
        }
    }

    private func peelGesture(side: CGFloat) -> some Gesture {
        let width = stickerWidth(side: side)
        let height = width / StickerArt.shared.aspect(slot.kind)
        // corner to corner, along the diagonal the peel travels
        let reach = (width + height) / sqrt(2)
        return DragGesture(minimumDistance: 2)
            .onChanged { value in
                guard stage == .front else { return }
                peeling = true
                // drag the bottom-right corner up and to the left
                let along = (-value.translation.width - value.translation.height) / sqrt(2)
                var t = Transaction()
                t.disablesAnimations = true
                withTransaction(t) { peel = max(Self.corner, min(Self.end, Self.corner + along / reach)) }
                // near the far corner it doesn't wait for you to let go: it comes off, still moving
                if peel >= Self.end { comeAway(velocity: value.velocity) }
            }
            .onEnded { value in
                peeling = false
                guard stage == .front else { return }
                let flung = (-value.predictedEndTranslation.width - value.predictedEndTranslation.height) / sqrt(2)
                if peel > Self.away || Self.corner + flung / reach > 0.9 {
                    comeAway(velocity: value.velocity)
                } else {
                    withAnimation(.spring(duration: 0.45, bounce: 0.35)) { peel = Self.corner }
                }
            }
    }

    /** peeled this far while you're dragging, it comes away on its own */
    private static let end: CGFloat = 0.74

    /**
     * The finish, one unbroken motion carried on from your finger: the peel runs on to the last
     * corner by itself, the sticker lets go with the speed your finger had, overshoots, and springs
     * back to the middle face on, growing and swinging round as it comes, wobbling as it settles
     * (real damped springs, from the moment it let go). The paper falls away beneath it, light runs
     * across it as it comes to rest, then the words come up.
     */
    private func comeAway(velocity: CGSize = CGSize(width: -420, height: -420)) {
        guard stage == .front else { return }
        stage = .off
        peeling = false
        let current = run
        Task {
            // the rest of the peel, quicker the less is left
            let rest = Double(max(0, 0.96 - peel))
            let time = 0.05 + 0.3 * rest
            withAnimation(.easeIn(duration: time)) { peel = 0.96 }
            try? await Task.sleep(for: .seconds(time))
            guard run == current else { return }
            // it lets go
            fling = velocity
            letGo = .now
            free = true
            burst += 1
            withAnimation(.easeOut(duration: 0.1)) { flash = 0.7 }
            withAnimation(.easeOut(duration: 1.0).delay(0.1)) { flash = 0 }
            withAnimation(.easeIn(duration: 0.4)) { paperGone = true }
            // it's come to rest
            try? await Task.sleep(for: .seconds(0.62))
            guard run == current else { return }
            if !reduceMotion { glint = .now }
            try? await Task.sleep(for: .seconds(0.3))
            guard run == current else { return }
            withAnimation(.smooth(duration: 0.6)) { shown = true }
        }
    }

    /** How far a damped spring still is from rest `t` seconds after starting `x0` out at speed `v0`. */
    private static func spring(_ t: Double, x0: Double, v0: Double, omega: Double, zeta: Double) -> Double {
        guard t > 0 else { return x0 }
        let wd = omega * sqrt(1 - zeta * zeta)
        return exp(-zeta * omega * t) * (x0 * cos(wd * t) + (v0 + zeta * omega * x0) / wd * sin(wd * t))
    }

    // MARK: - off the paper

    private func freeSticker(start: CGFloat, final: CGFloat) -> some View {
        // where it was as it let go: folded up towards the top-left, smaller, swung up off the paper
        let height = start / StickerArt.shared.aspect(slot.kind)
        let reach = (start + height) / sqrt(2)
        let from = CGSize(width: -reach * 0.22, height: -reach * 0.22 + 12)
        let speed = CGSize(width: max(-1600, min(1600, fling.width)) * 0.7,
                           height: max(-1600, min(1600, fling.height)) * 0.7)
        let still = reduceMotion
        return TimelineView(.animation(paused: letGo == nil)) { context in
            let t = still ? 9 : letGo.map { context.date.timeIntervalSince($0) } ?? 0
            // position: overshoots the way your finger went, then back to the middle
            let x = Self.spring(t, x0: from.width, v0: speed.width, omega: 10, zeta: 0.5)
            let y = Self.spring(t, x0: from.height, v0: speed.height, omega: 10, zeta: 0.5) - 12
            // it spins a little with the throw and wobbles out
            let spin = Self.spring(t, x0: -14, v0: Double(speed.width - speed.height) * 0.04, omega: 12, zeta: 0.32)
            // swung up off the paper, coming round face on
            let swing = Self.spring(t, x0: 50, v0: 0, omega: 11, zeta: 0.42)
            // it grows to full size with a little pop past it
            let grow = 1 - Self.spring(t, x0: 1 - start / final, v0: 1.5, omega: 10, zeta: 0.55)
            let lift = 0.6 + 0.4 * max(0, 1 - t / 0.6)

            let since = glint.map { context.date.timeIntervalSince($0) } ?? -1
            let sweep = min(max(since / 0.9, 0), 1)
            let eased = sweep * sweep * (3 - 2 * sweep)
            // the light runs across it once, corner to corner, then it follows your finger
            let pass = SIMD2<Float>(Float(-1.3 + 2.6 * eased), Float(-0.9 + 1.8 * eased)) * Float(sin(.pi * sweep))
            let lean = SIMD2<Float>(Float(tip.width / 120), Float(tip.height / 120)) * 1.6
            StickerView(kind: slot.kind, width: final, tilt: since >= 0 && since < 0.9 ? pass : lean, lift: lift)
                .rotation3DEffect(.degrees(swing), axis: (x: 1, y: -1, z: 0), perspective: 0.5)
                .scaleEffect(grow)
                .rotationEffect(.degrees(spin))
                .offset(x: x, y: y)
        }
        .rotation3DEffect(.degrees(Double(tip.width) / 8), axis: (x: 0, y: 1, z: 0))
        .rotation3DEffect(.degrees(Double(-tip.height) / 8), axis: (x: 1, y: 0, z: 0))
        .gesture(
            DragGesture()
                .onChanged { tip = CGSize(width: max(-120, min(120, $0.translation.width)), height: max(-120, min(120, $0.translation.height))) }
                .onEnded { _ in withAnimation(.spring(duration: 0.6, bounce: 0.5)) { tip = .zero } }
        )
        .allowsHitTesting(shown)
        .accessibilityLabel(StickerName.of(slot.kind))
    }
}

/** A card that turns over about its upright axis: `back` face up at 0, `front` at ±180. */
private struct TurningCard<Back: View, Front: View>: View, Animatable {
    var turn: Double
    @ViewBuilder let back: Back
    @ViewBuilder let front: Front

    var animatableData: Double {
        get { turn }
        set { turn = newValue }
    }

    var body: some View {
        let faceUp = abs(turn) > 90
        ZStack {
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

/** What you said, in a quiet card under the sticker. */
struct Note: View {
    let text: String

    var body: some View {
        Text("“\(text)”")
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(Gush.text.opacity(0.9))
            .multilineTextAlignment(.leading)
            .lineSpacing(3)
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Gush.card, in: .rect(cornerRadius: 20))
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


