import AuthenticationServices
import SwiftUI

/**
 * The welcome, in the playbook's order:
 *   1. the name: the GUSH sticker drops and lands
 *   2. a woman leaning out of a car window at dusk and the line “for the days you'll want back.”;
 *      either button raises a sheet over her to sign in with Apple
 *   3. your name
 *   4. your birthday
 *   5. welcome: their name sticker pasted up like a poster, half curling off, rolled flat
 *   6. what Gush does
 *   7. how often to check in and when it fits into the day
 *   8. their first moment (simulated): hold to talk, then listening
 *   9. a first try sticker for showing up
 *  10. where their stickers live: a phone with their sheet, and its backgrounds
 *  11. their app icon
 *  12. the plans: weekly first, then monthly
 *  13. you're in: a sticker with your name, to share
 * Steps 3 to 13 share a white backdrop.
 * Sign-in and purchases are simulated.
 */
struct OnboardingFlow: View {
    @Environment(GushStore.self) private var store
    var startAt: Step = .name
    var startAtNudgeTimes = false
    let onDone: () -> Void

    enum Step: Int, CaseIterable { case name, promise, yourName, birthday, hello, intro, nudges, moment, gift, surface, icon, paywall, done }

    @State private var step: Step = .name
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var forward = true
    @State private var fromSplash = false
    @State private var choosingNudgeTimes = false

    var body: some View {
        ZStack {
            if step.isLight {
                Light.page.ignoresSafeArea()
            } else {
                Gush.page.ignoresSafeArea()
            }
            Group {
                switch step {
                case .name: NameSplash { go(.promise) }
                case .promise: Promise { go(.yourName) }
                case .yourName: YourName { go(.birthday) }
                case .birthday: Birthday { go(.hello) }
                case .hello: Hello { go(.intro) }
                case .intro: JournalIntro { go(.nudges) }
                case .nudges: NudgeFrequency(choosingTimes: $choosingNudgeTimes) { go(.moment) }
                case .moment: Moment { go(.gift) }
                case .gift: Gift { go(.surface) }
                case .surface: PickSurface { go(.icon) }
                case .icon: PickIcon { go(.paywall) }
                case .paywall: Paywall(onBack: back, onClose: onDone) { go(.done) }
                case .done: YoureIn(onDone: onDone)
                }
            }
            .id(step)
            .transition(pageTransition)
            .zIndex(step == .name ? 0 : 1)
        }
        .overlay(alignment: .top) {
            // Temporary for previewing the full flow, including the splash.
            if step != .name && step != .paywall {
                HStack {
                    Button { back() } label: {
                        Image(systemName: "chevron.left").font(.system(size: 17, weight: .bold)).frame(width: 30, height: 30)
                    }
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                    .accessibilityLabel("Back")
                    Spacer()
                }
                .padding(.horizontal, 18)
                .padding(.top, 6)
            }
        }
        .onAppear {
            step = startAt
            choosingNudgeTimes = startAt == .nudges && startAtNudgeTimes
        }
        .sensoryFeedback(.selection, trigger: step)
        .preferredColorScheme(step.isLight ? .light : .dark)
    }

    private var pageTransition: AnyTransition {
        if reduceMotion || step == .name { return .opacity }

        let insertion = AnyTransition.move(edge: forward ? .trailing : .leading).combined(with: .opacity)
        let removal = AnyTransition.move(edge: forward ? .leading : .trailing).combined(with: .opacity)
        let sweep = AnyTransition.modifier(
            active: WelcomeLightSweep(progress: 0),
            identity: WelcomeLightSweep(progress: 1)
        )
        return .asymmetric(insertion: step == .promise && fromSplash ? sweep : insertion, removal: removal)
    }

    private func go(_ next: Step) {
        forward = true
        fromSplash = step == .name && next == .promise
        let duration = fromSplash && !reduceMotion ? 0.78 : 0.5
        withAnimation(.easeInOut(duration: duration)) { step = next }
    }

    private func back() {
        guard let previous = Step(rawValue: step.rawValue - 1) else { return }
        Sound.tick.play(volume: 0.35)
        if step == .nudges && choosingNudgeTimes {
            withAnimation(.smooth) { choosingNudgeTimes = false }
            return
        }
        forward = false
        fromSplash = false
        withAnimation(.smooth(duration: 0.5)) { step = previous }
    }
}

extension OnboardingFlow.Step {
    var isLight: Bool { rawValue >= Self.yourName.rawValue }
}

/** Their first moment: whatever they say, it becomes the same first try sticker. */
private enum FirstMoment {
    static let kind = StickerKind.chrome(block: "first", script: "try")
}

extension GushStore {
    /** their name as the headlines say it: lowercase, trimmed */
    var callName: String { name.trimmingCharacters(in: .whitespaces).lowercased() }
}

/** The light steps' page and ink. */
private enum Light {
    static let page = Color.white
    static let ink = Gush.ink
}

/** A light step's question: SF Pro, like the welcome's line, in ink. */
private struct LightHeadline: View {
    let text: String

    var body: some View {
        OnboardingHeadline(text: text, size: 34, ink: Light.ink)
    }
}

/** A question or headline in the welcome: SF Pro, never SF Rounded, set tight like the welcome's line. */
private struct OnboardingHeadline: View {
    let text: String
    var size: CGFloat = 34
    var ink: Color = .white

    var body: some View {
        Text(text)
            .font(.system(size: size, weight: .semibold))
            .tracking(-size * 0.024)
            .foregroundStyle(ink)
            .multilineTextAlignment(.center)
            .accessibilityAddTraits(.isHeader)
    }
}

/** A light step's button: an ink capsule, the welcome's white one turned over. */
private struct InkButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button {
            Sound.tick.play(volume: 0.4)
            action()
        } label: {
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 17)
                .background(Light.ink, in: Capsule())
        }
    }
}

// MARK: - 1. the name

private struct NameSplash: View {
    let onDone: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var landed = false
    @State private var rippled = false

    var body: some View {
        GeometryReader { geometry in
            let logoWidth = min(geometry.size.width * 0.76, 330)

            ZStack {
                RadialGradient(
                    colors: [Color(red: 0.40, green: 0.15, blue: 0.09), Gush.page],
                    center: .center, startRadius: 0, endRadius: logoWidth * 0.87
                )
                .ignoresSafeArea()

                if !reduceMotion {
                    Ellipse()
                        .strokeBorder(Gush.orange, lineWidth: 2)
                        .frame(width: logoWidth * 0.87, height: logoWidth * 0.34)
                        .scaleEffect(rippled ? 1.62 : 0.68)
                        .opacity(rippled ? 0 : 0.55)
                        .opacity(landed ? 1 : 0)
                        .accessibilityHidden(true)
                }

                StickerView(kind: .vinyl("GUSH"), width: logoWidth)
                    .scaleEffect(landed || reduceMotion ? 1 : 0.80)
                    .rotationEffect(.degrees(landed || reduceMotion ? -7 : 14))
                    .offset(y: landed || reduceMotion ? 0 : -120)
                    .opacity(landed ? 1 : 0)
                    .accessibilityLabel("Gush")
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .task {
            do {
                try await Task.sleep(for: .milliseconds(260))
                if reduceMotion {
                    withAnimation(.easeIn(duration: 0.20)) { landed = true }
                } else {
                    Sound.pop.play()
                    withAnimation(.spring(duration: 0.66, bounce: 0.46)) { landed = true }
                    withAnimation(.easeOut(duration: 0.72).delay(0.12)) { rippled = true }
                }
                try await Task.sleep(for: .milliseconds(1350))
                onDone()
            } catch is CancellationError {
                return
            } catch {
                onDone()
            }
        }
        .sensoryFeedback(.impact(weight: .medium), trigger: landed) { _, _ in !reduceMotion }
    }
}

/// The bright edge tracks the diagonal cut as the welcome screen comes into view.
private struct WelcomeLightSweep: ViewModifier, Animatable {
    var progress: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func body(content: Content) -> some View {
        content
            .mask {
                GeometryReader { geometry in
                    let width = geometry.size.width
                    let skew = width * 0.43
                    let edge = -skew + (width + 2 * skew) * progress

                    Path { path in
                        path.move(to: CGPoint(x: 0, y: 0))
                        path.addLine(to: CGPoint(x: max(0, edge + skew / 2), y: 0))
                        path.addLine(to: CGPoint(x: max(0, edge - skew / 2), y: geometry.size.height))
                        path.addLine(to: CGPoint(x: 0, y: geometry.size.height))
                        path.closeSubpath()
                    }
                    .fill(.white)
                }
                .ignoresSafeArea()
            }
            .overlay {
                GeometryReader { geometry in
                    let width = geometry.size.width
                    let height = geometry.size.height
                    let skew = width * 0.43
                    let edge = -skew + (width + 2 * skew) * progress
                    let angle = atan2(skew, max(height, 1))

                    LinearGradient(
                        colors: [.clear, Gush.orange.opacity(0.18), .white.opacity(0.83), .clear],
                        startPoint: .leading, endPoint: .trailing
                    )
                    .frame(width: width * 0.20, height: hypot(width, height))
                    .rotationEffect(.radians(angle))
                    .position(x: edge - width * 0.015, y: height / 2)
                    .opacity(sin(.pi * min(1, max(0, progress))))
                }
                .ignoresSafeArea()
                .clipped()
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
    }
}

// MARK: - 2. welcome

private struct Promise: View {
    let onSignedIn: () -> Void

    @State private var signingIn = false
    @State private var signedIn = false
    private let navy = Color(red: 0.02, green: 0.07, blue: 0.15)

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)

            Text("for the days\nyou'll want back.")
                .font(.system(size: 36, weight: .semibold))
                .tracking(-0.9)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .padding(.horizontal, 24)

            Button { signingIn = true } label: {
                Text("let's begin")
                    .font(.headline)
                    .foregroundStyle(navy)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 17)
                    .background(.white, in: Capsule())
            }
            .padding(.horizontal, 28)
            .padding(.top, 28)

            Button { signingIn = true } label: {
                Text("\(Text("already with us?").foregroundStyle(.white.opacity(0.6))) \(Text("sign in").fontWeight(.semibold).foregroundStyle(.white))")
                    .font(.system(size: 15))
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity)
                    .contentShape(.rect)
            }
            .padding(.top, 8)
            .padding(.bottom, 12)
        }
        .opacity(signingIn ? 0 : 1)
        .animation(.easeOut(duration: 0.25), value: signingIn)
        .background {
            Color.clear
                .overlay { Image(.welcomeWindow).resizable().scaledToFill() }
                .clipped()
                .overlay {
                    LinearGradient(
                        stops: [
                            .init(color: .clear, location: 0.45),
                            .init(color: navy.opacity(0.55), location: 0.68),
                            .init(color: navy.opacity(0.95), location: 1),
                        ],
                        startPoint: .top, endPoint: .bottom
                    )
                }
                .ignoresSafeArea()
                .accessibilityLabel("A woman leaning out of a car window, laughing at the sky")
        }
        .sheet(isPresented: $signingIn, onDismiss: { if signedIn { onSignedIn() } }) {
            SignInSheet {
                signedIn = true
                signingIn = false
            }
            .presentationDetents([.height(320)])
            .presentationDragIndicator(.visible)
        }
    }
}

/// Signing in, as a sheet over the welcome photo: Apple only, and the reason it's worth it.
private struct SignInSheet: View {
    let onSignedIn: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Text("yours, and only yours.")
                .font(.system(size: 28, weight: .semibold))
                .tracking(-0.7)
                .foregroundStyle(.white)
                .padding(.top, 36)
            Text("so nothing's lost, even on a new phone.")
                .font(.system(size: 16))
                .foregroundStyle(.white.opacity(0.6))
                .padding(.top, 8)
            Spacer(minLength: 0)
            SignInWithAppleButton(.continue) { _ in } onCompletion: { _ in onSignedIn() }
                .signInWithAppleButtonStyle(.white)
                .frame(height: 56)
                .clipShape(.capsule)
                .simultaneousGesture(TapGesture().onEnded { onSignedIn() })
            Text("by continuing, you agree to our\n\(Text("terms").fontWeight(.semibold).underline().foregroundStyle(.white.opacity(0.9))) and \(Text("privacy policy").fontWeight(.semibold).underline().foregroundStyle(.white.opacity(0.9)))")
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.6))
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .padding(.top, 20)
                .padding(.bottom, 14)
        }
        .padding(.horizontal, 28)
        .preferredColorScheme(.dark)
    }
}

// MARK: - 3. your name

private struct YourName: View {
    @Environment(GushStore.self) private var store
    let onNext: () -> Void
    @State private var typed = ""
    @FocusState private var focused: Bool

    /** The longest first name that fits on the welcome sticker. */
    private static let limit = 20

    var body: some View {
        VStack(spacing: 14) {
            Spacer(minLength: 8)
                .frame(maxHeight: 66)
            LightHeadline(text: "what should we\ncall you?")
                .fixedSize(horizontal: false, vertical: true)
            TextField("", text: $typed, prompt: Text("first name").foregroundStyle(Light.ink.opacity(0.3)))
                .font(.system(size: typed.count > 12 ? 26 : 32, weight: .semibold))
                .foregroundStyle(Light.ink)
                .multilineTextAlignment(.center)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .submitLabel(.continue)
                .focused($focused)
                .padding(.vertical, 12)
                .padding(.horizontal, 30)
                .padding(.top, 6)
                .onSubmit { next() }
                .onChange(of: typed) {
                    if typed.count > Self.limit { typed = String(typed.prefix(Self.limit)) }
                }
            // only near the end, so it's clear why the field stops taking letters
            Text("\(typed.count) of \(Self.limit)")
                .font(.system(size: 13, weight: .medium).monospacedDigit())
                .foregroundStyle(typed.count >= Self.limit ? Gush.orange : Light.ink.opacity(0.4))
                .opacity(typed.count >= Self.limit - 5 ? 1 : 0)
                .animation(.easeOut(duration: 0.2), value: typed.count >= Self.limit - 5)
                .accessibilityHidden(typed.count < Self.limit - 5)
            Spacer(minLength: 8)
            InkButton(title: "that's me") { next() }
                .padding(.horizontal, 28)
                .padding(.bottom, 12)
                .disabled(typed.trimmingCharacters(in: .whitespaces).isEmpty)
                .opacity(typed.trimmingCharacters(in: .whitespaces).isEmpty ? 0.3 : 1)
        }
        .onAppear { focused = true }
    }

    private func next() {
        let name = typed.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        store.name = name
        onNext()
    }
}

// MARK: - 4. birthday

private struct Birthday: View {
    @Environment(GushStore.self) private var store
    let onNext: () -> Void
    /** starts on jan 1, 21 years back: never today's date, so an untouched wheel can't read as a birthday */
    @State private var date: Date = {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: .now) - 21
        return calendar.date(from: DateComponents(year: year, month: 1, day: 1)) ?? .now
    }()
    @State private var moved = false

    var body: some View {
        VStack(spacing: 16) {
            LightHeadline(text: "when's your\nbirthday?")
                .padding(.top, 80)
            DatePicker("", selection: $date, in: ...Date.now, displayedComponents: .date)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .padding(.horizontal, 44)
                .padding(.top, 10)
                .onChange(of: date) { moved = true }
            Spacer()
            InkButton(title: "next") {
                // only what they picked: the untouched starting date isn't their birthday
                store.birthday = moved ? date : nil
                onNext()
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 20)
        }
    }
}

// MARK: - 5. hello

/**
 * Welcome to the gush club, pasted up like a poster. Their name sticker lands and only its bottom
 * half takes: the top half curls up off the screen. A paint roller comes up from below and presses
 * it flat. The bottom half starts curling as the roller nears the top, and the roller comes back
 * down over it. A shine runs across the sticker, "welcome" fades in above it, purple confetti falls
 * and the button arrives. Everything is a function of the time since the screen appeared, so it's one continuous
 * shot. Only their sticker: it's the one thing here that's theirs. No back arrow or progress.
 */
private struct Hello: View {
    @Environment(GushStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onNext: () -> Void
    /** when the animation's clock started: nil until the sounds and the curl are ready */
    @State private var start: Date?
    @State private var rolling = 0
    @State private var pressedFlat = 0
    @State private var tilt = Tilt()

    // the beats, in seconds
    private static let layOn = (from: 0.2, over: 0.7)
    private static let rollerIn = (from: 1.3, over: 0.45)
    private static let rollUp = (from: 1.75, over: 1.15)
    // Three quarters of the eased pass puts the roller about 85% of the way up.
    private static let letGo = rollUp.from + rollUp.over * 0.75
    private static let rollDown = (from: rollUp.from + rollUp.over, over: 1.0)
    private static let rollerOut = (from: rollDown.from + rollDown.over, over: 0.45)
    private static let shine = (from: rollerOut.from + 0.10, over: 0.85)
    private static let words = (from: shine.from + 0.45, over: 0.9)
    private static let confetti = words.from + 0.3
    private static let button = words.from + 1.2
    /** the confetti: their sticker's own purples, deep to pale, the last for the sparkles */
    private static let grape: [Color] = {
        let deep = Flavour.grape.deep, bright = Flavour.grape.bright
        let mix = { (u: Float) in Color(red: Double(deep.x + (bright.x - deep.x) * u),
                                        green: Double(deep.y + (bright.y - deep.y) * u),
                                        blue: Double(deep.z + (bright.z - deep.z) * u)) }
        return [mix(0.25), mix(0.5), mix(0.75), mix(1), Color(red: 0.88, green: 0.72, blue: 1), Color(red: 0.93, green: 0.83, blue: 1)]
    }()
    /** the sticker's slight lean, which the roller follows */
    private static let lean = -3.0

    private var name: String { store.name.trimmingCharacters(in: .whitespaces).lowercased() }

    var body: some View {
        GeometryReader { geometry in
            TimelineView(.animation(paused: reduceMotion || start == nil)) { context in
                let t = reduceMotion ? 12 : start.map { context.date.timeIntervalSince($0) } ?? 0
                scene(t: t, size: geometry.size)
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: rolling)
        .sensoryFeedback(.impact(weight: .heavy), trigger: pressedFlat)
        .onAppear { tilt.start() }
        .onDisappear { tilt.stop() }
        .task { await play() }
    }

    /** the curl, as a shader */
    private static func peel(line: CGFloat, radius: CGFloat, dir: Float, flap: CGFloat) -> Shader {
        ShaderLibrary.peel(.float(Float(line)), .float(Float(radius)), .float(dir), .float(Float(flap)),
                           .color(Color(red: 1, green: 0.98, blue: 1)))
    }

    private func play() async {
        // everything that would cost a frame the first time it's used is done before anything
        // moves: the curl's shader and the sounds (each first play used to stall drawing)
        Sound.prepare([.tick, .seal])
        try? await Self.peel(line: 0, radius: 1, dir: 1, flap: 0).compile(as: .layerEffect)
        let began = Date.now
        start = began
        if reduceMotion { return }
        func wait(until second: Double) async {
            let left = second - Date.now.timeIntervalSince(began)
            if left > 0 { try? await Task.sleep(for: .seconds(left)) }
        }
        await wait(until: Self.layOn.from + Self.layOn.over)
        Sound.tick.play(volume: 0.5)
        for roll in [Self.rollUp, Self.rollDown] {
            for step in 0..<4 {
                await wait(until: roll.from + roll.over * Double(step) / 4)
                rolling += 1
            }
            if roll.from == Self.rollUp.from {
                await wait(until: Self.letGo)
                Sound.tick.play(volume: 0.4)
            }
            await wait(until: roll.from + roll.over)
            Sound.seal.play()
            pressedFlat += 1
        }
        // the confetti and the button are drawn from the scene's own clock: no state changes once
        // things are falling (each one re-laid the screen and made the confetti skip)
    }

    private func scene(t: Double, size: CGSize) -> some View {
        let w = size.width
        let h = size.height
        let kind = StickerKind.candy(name, .grape)
        let sw = min(w * 0.8, h * 0.19 * StickerArt.shared.aspect(kind))
        let sh = sw / StickerArt.shared.aspect(kind)
        let mid = sh / 2
        let centre = CGPoint(x: w / 2, y: h * 0.47)
        let top = centre.y - sh / 2

        let landedAt = Self.layOn.from + Self.layOn.over
        let lay = Motion.easeOutCubic(Motion.progress(t, from: Self.layOn.from, over: Self.layOn.over))
        let up = Motion.easeInOut(Motion.progress(t, from: Self.rollUp.from, over: Self.rollUp.over))
        let down = Motion.easeInOut(Motion.progress(t, from: Self.rollDown.from, over: Self.rollDown.over))
        // where the roller is on the sticker, 0 at its top edge to sh at its bottom
        let rollerOn = t < Self.rollDown.from ? sh * (1 - up) : sh * down
        // the top half curls up as it lands; the roller's line is where it's pressed flat so far
        // it starts coming away while the landing is still settling, so the motion never stops dead
        let topCurl = Motion.flop(t - (landedAt - 0.3))
        // once the roller has been all the way up, the top half stays down
        let topHinge = t < Self.rollUp.from ? mid : t < Self.rollUp.from + Self.rollUp.over ? min(mid, rollerOn) : 0
        // then the bottom half lets go, and the roller comes back down over it
        let bottomCurl = Motion.flop(t - Self.letGo)
        let bottomHinge = t < Self.rollDown.from ? mid : t < Self.rollDown.from + Self.rollDown.over ? max(mid, rollerOn) : sh
        let topFlap = t >= landedAt - 0.3 && topHinge > 0.5
        let bottomFlap = t >= Self.letGo && bottomHinge < sh - 0.5

        // the shine runs down it once it's stuck, then the light follows the phone. It fades in and
        // out of the resting light rather than jumping to a new one (a jump read as a twitch)
        let sweep = Motion.progress(t, from: Self.shine.from, over: Self.shine.over)
        let settle = Float(Motion.easeInOut(Motion.progress(t, from: Self.shine.from + Self.shine.over, over: 0.8)))
        let pass = SIMD2<Float>(-0.3, Float(-1.4 + 2.8 * Motion.easeInOut(sweep))) * Float(sin(.pi * sweep))
        let light: SIMD2<Float> = sweep < 1 ? pass : tilt.lean * settle

        // the roller: up from below, up the sticker, back down it, and away below
        let rw = sw * 1.12 / PasteRoller.rollerLength
        let rh = rw / PasteRoller.aspect
        let inP = Motion.easeOutCubic(Motion.progress(t, from: Self.rollerIn.from, over: Self.rollerIn.over))
        let outP = Motion.easeInOut(Motion.progress(t, from: Self.rollerOut.from, over: Self.rollerOut.over))
        let rollerY = top + rollerOn + (1 - inP) * (h - top) + outP * (h - top + rh)
        let rollerShown = t > Self.rollerIn.from && outP < 1

        // Each edge can curl independently while the roller turns around.
        let pad: CGFloat = 50
        let curlRadius = { (c: Double) in CGFloat(Double(sh) * 0.14 / max(c, 0.025)) }
        let sampleOffset = CGSize(width: 0, height: sh)

        // the wet paste the roller leaves on the wall: a damp band up its path, then down again,
        // drying off over a couple of seconds
        let cover = rw * PasteRoller.rollerLength
        let upEnd = Self.rollUp.from + Self.rollUp.over
        let downEnd = Self.rollDown.from + Self.rollDown.over
        // its top edge follows the roller up and ends just past the sticker, with no jump when it turns
        let wetTop = t < upEnd ? top + rollerOn - 30 * up : top - 30
        let damp = t < downEnd ? Motion.progress(t, from: Self.rollUp.from, over: 0.3) : exp(-(t - downEnd) / 1.4)
        let wetBottom = top + sh + 30

        return ZStack {
            GeometryReader { geometry in
                PosterWall()
                    .scaleEffect(max(geometry.size.width / PosterWall.size.width, geometry.size.height / PosterWall.size.height))
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .mask {
                        LinearGradient(
                            stops: [
                                .init(color: .clear, location: 0.08),
                                .init(color: .white, location: 0.32),
                                .init(color: .white, location: 0.65),
                                .init(color: .clear, location: 0.85)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
            }
            .opacity(0.30 * Motion.easeInOut(Motion.progress(t, from: 0, over: 0.9)))
            .ignoresSafeArea()
            if damp > 0.01 && wetBottom > wetTop {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(LinearGradient(colors: [Color(white: 0.55), Color(white: 0.7), Color(white: 0.6)],
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(width: cover, height: wetBottom - wetTop)
                    .blur(radius: 6)
                    .opacity(0.16 * damp)
                    .blendMode(.multiply)
                    .rotationEffect(.degrees(Self.lean))
                    .position(x: centre.x, y: (wetTop + wetBottom) / 2)
                    .accessibilityHidden(true)
            }
            // one view from first frame to last (swapping views as it lands made it flicker): it comes
            // down lifted and its lift eases off as it lands, and the curl is there all along, flat
            // until a half comes loose
            StickerView(kind: kind, width: sw, tilt: light, lift: 0.9 * (1 - lay))
                .padding(pad)
                .layerEffect(Self.peel(line: topHinge + pad, radius: curlRadius(topCurl), dir: 1, flap: topHinge),
                             maxSampleOffset: sampleOffset, isEnabled: topFlap)
                .layerEffect(Self.peel(line: bottomHinge + pad, radius: curlRadius(bottomCurl), dir: -1, flap: sh - bottomHinge),
                             maxSampleOffset: sampleOffset, isEnabled: bottomFlap)
                .padding(-pad)
            .frame(width: sw, height: sh)
            .rotationEffect(.degrees(Self.lean))
            .scaleEffect(1 + (1 - lay) * 0.2)
            .position(x: centre.x, y: centre.y - (1 - lay) * h * 0.18)
            .opacity(min(1, lay * 2))
            .accessibilityLabel(name)
            if rollerShown {
                PasteRoller(height: rh, spin: -Double(rollerY) / 16)
                    .rotationEffect(.degrees(Self.lean))
                    .position(x: centre.x + (0.5 - PasteRoller.rollerCentre.x) * rw,
                              y: rollerY + (0.5 - PasteRoller.rollerCentre.y) * rh)
                    .accessibilityHidden(true)
            }
            let words = Motion.progress(t, from: Self.words.from, over: Self.words.over)
            OnboardingHeadline(text: "welcome", size: 34, ink: Light.ink)
                .opacity(words)
                .offset(y: (1 - Motion.easeOutCubic(words)) * 8)
                .position(x: w / 2, y: top - 30)
            VStack(spacing: 0) {
                Spacer()
                InkButton(title: "explore gush", action: onNext)
                    .padding(.horizontal, 28)
                    .padding(.bottom, 20)
                    .opacity(Motion.easeOutCubic(Motion.progress(t, from: Self.button, over: 0.5)))
                    .allowsHitTesting(t >= Self.button)
            }
        }
        .frame(width: w, height: h)
        .overlay {
            Confetti(trigger: 0, count: 110, falling: true, colours: Self.grape, clock: t - Self.confetti)
                .ignoresSafeArea()
        }
    }
}

/**
 * The welcome's wall: old posters for ordinary days (late pasta, golden hour, the window seat, a lost
 * and found for the little things), faded and pasted over each other. It's one image, laid out at
 * its own size; scale it to fill.
 */
private struct PosterWall: View {
    static let size = CGSize(width: 402, height: 874)

    var body: some View {
        Image(.posterWall)
            .resizable()
            .frame(width: Self.size.width, height: Self.size.height)
        .accessibilityHidden(true)
    }
}

/** The welcome's curves and easings: plain functions of time, so a whole scene is one smooth shot. */
private enum Motion {
    static func progress(_ t: Double, from start: Double, over duration: Double) -> Double {
        min(1, max(0, (t - start) / duration))
    }

    static func easeOutCubic(_ x: Double) -> Double { 1 - pow(1 - x, 3) }

    static func easeInOut(_ x: Double) -> Double { -(cos(.pi * x) - 1) / 2 }

    /**
     * 0 to 1 over `duration` after time zero, like a loose flap coming away: it starts gently (no jump
     * on the first frame), swings a little past and settles back.
     */
    static func flop(_ t: Double, over duration: Double = 0.6) -> Double {
        let p = progress(t, from: 0, over: duration)
        let swing = 0.08 * sin(.pi * progress(p, from: 0.55, over: 0.45))
        return easeInOut(min(1, p / 0.8)) + swing
    }
}

// MARK: - 6–12. From a moment to a week worth keeping

private struct StoryHeadline: View {
    let title: String
    var detail: String? = nil
    var highlightedName: String? = nil

    @ScaledMetric(relativeTo: .largeTitle) private var titleSize = 38.0

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            heading
                .font(.system(size: titleSize, weight: .semibold))
                .tracking(-titleSize * 0.025)
                .accessibilityAddTraits(.isHeader)
            if let detail {
                Text(detail)
                    .font(.body)
                    .foregroundStyle(Gush.ink.opacity(0.72))
            }
        }
        .foregroundStyle(Gush.ink)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /** how strong the words after their name are: the name leads, the rest sits back */
    static let restOpacity = 0.55

    private var heading: Text {
        let sentence = Self.keepingLastWordsTogether(title)
        guard let highlightedName, !highlightedName.isEmpty else { return Text(sentence) }
        let rest = Text(", \(sentence)").foregroundStyle(Gush.ink.opacity(Self.restOpacity))
        return Text("\(Text(highlightedName))\(rest)")
    }

    /** a no-break space before the last word, so it never sits alone on the last line ("…say / hi?") */
    static func keepingLastWordsTogether(_ text: String) -> String {
        guard let space = text.lastIndex(of: " ") else { return text }
        return text.replacingCharacters(in: space...space, with: "\u{00A0}")
    }
}

private struct StoryPage<Art: View, Footer: View>: View {
    let title: String
    var detail: String? = nil
    var highlightedName: String? = nil
    /** the art sits just under the headline rather than in the middle of the space left */
    var artNearTop = false
    @ViewBuilder let art: () -> Art
    @ViewBuilder let footer: () -> Footer

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 20) {
                    StoryHeadline(title: title, detail: detail, highlightedName: highlightedName)
                    if artNearTop {
                        Spacer().frame(height: 36)
                    } else {
                        Spacer(minLength: 0)
                    }
                    art()
                    Spacer(minLength: 0)
                    footer()
                }
                .padding(.horizontal, 26)
                .padding(.top, 72)
                .padding(.bottom, 16)
                .frame(minHeight: geometry.size.height)
                .frame(maxWidth: 480)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}

// MARK: - 6. What Gush does

private struct JournalIntro: View {
    let onNext: () -> Void
    @ScaledMetric(relativeTo: .largeTitle) private var quotationSize = 42.0

    var body: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 0)
            VStack(alignment: .leading, spacing: 12) {
                quotation("quote.opening")
                StoryHeadline(title: "remember your life.")
                Text("Talk as things happen. Come back to those moments months or years later.")
                    .font(.title2)
                    .lineSpacing(3)
                    .foregroundStyle(Gush.ink)
                    .fixedSize(horizontal: false, vertical: true)
                quotation("quote.closing")
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            Spacer(minLength: 0)
            InkButton(title: "continue", action: onNext)
                .padding(.horizontal, 8)
        }
        .padding(.horizontal, 18)
        .padding(.top, 72)
        .padding(.bottom, 16)
        .frame(maxWidth: 480)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func quotation(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: quotationSize, weight: .semibold))
            .foregroundStyle(Gush.ink.opacity(0.3))
            .accessibilityHidden(true)
    }
}

// MARK: - 7. Make time to check in

private struct NudgeFrequency: View {
    private enum Routine: String, CaseIterable, Identifiable {
        case breakfast, commute, lunch, afterWork, dinner, bedtime

        var id: String { rawValue }

        var title: String {
            switch self {
            case .breakfast: "with breakfast"
            case .commute: "on my commute"
            case .lunch: "at lunch"
            case .afterWork: "after work"
            case .dinner: "after dinner"
            case .bedtime: "before bed"
            }
        }

        var suggestedHour: Int {
            switch self {
            case .breakfast: 8
            case .commute: 9
            case .lunch: 13
            case .afterWork: 17
            case .dinner: 20
            case .bedtime: 22
            }
        }
    }

    @Environment(GushStore.self) private var store
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @AppStorage("nudgesPerDay") private var savedFrequency = 0
    @AppStorage("nudgeRoutineTimes") private var savedTimes = Data()
    @State private var selection: Int?
    @State private var times: [String: Int] = [:]
    @Binding var choosingTimes: Bool
    let onNext: () -> Void

    var body: some View {
        Group {
            if choosingTimes, let selection {
                schedule(count: selection)
            } else {
                frequency
            }
        }
        .onAppear {
            selection = (1...4).contains(savedFrequency) ? savedFrequency : (choosingTimes ? 2 : nil)
            times = (try? JSONDecoder().decode([String: Int].self, from: savedTimes)) ?? [:]
        }
        .sensoryFeedback(.selection, trigger: selection)
    }

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 12), count: dynamicTypeSize.isAccessibilitySize ? 1 : 2)
    }

    private var chosenRoutines: [Routine] {
        Routine.allCases.filter { times[$0.id] != nil }
    }

    private var frequency: some View {
        StoryPage(
            title: "how often do you want to talk about your day?",
            highlightedName: store.callName
        ) {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(1...4, id: \.self) { count in
                    let label = count == 1 ? "once a day" : "\(count) times a day"
                    option(label, selected: selection == count, checkIns: count) {
                        selection = count
                    }
                }
            }
        } footer: {
            VStack(spacing: 4) {
                InkButton(title: "continue") {
                    guard let selection else { return }
                    let keep = Set(chosenRoutines.prefix(selection).map(\.id))
                    times = times.filter { keep.contains($0.key) }
                    withAnimation(.smooth) { choosingTimes = true }
                }
                .disabled(selection == nil)
                .opacity(selection == nil ? 0.4 : 1)

                Button("skip reminders") { save(0) }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Gush.ink)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
        }
    }

    private func schedule(count: Int) -> some View {
        StoryPage(
            title: count == 1
                ? "pick a moment in your day to talk."
                : "pick \(Self.spelled(count)) moments in your day to talk.",
            highlightedName: store.callName
        ) {
            VStack(spacing: 14) {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(Routine.allCases) { routine in
                        let selected = times[routine.id] != nil
                        let available = selected || chosenRoutines.count < count
                        option(routine.title, selected: selected) {
                            times[routine.id] = selected ? nil : routine.suggestedHour * 60
                        }
                        .disabled(!available)
                        .opacity(available ? 1 : 0.45)
                    }
                }
                if !chosenRoutines.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("reminder times")
                            .font(.subheadline.weight(.semibold))
                        ForEach(chosenRoutines) { routine in
                            DatePicker(routine.title, selection: time(for: routine), displayedComponents: .hourAndMinute)
                                .font(.subheadline)
                        }
                    }
                    .padding(14)
                    .background(Color(white: 0.97), in: .rect(cornerRadius: 16))
                }
            }
        } footer: {
            InkButton(title: "continue") { save(count) }
                .disabled(chosenRoutines.count != count)
                .opacity(chosenRoutines.count == count ? 1 : 0.4)
        }
    }

    private func option(
        _ label: String,
        selected: Bool,
        checkIns: Int? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                if let checkIns {
                    HStack(spacing: 4) {
                        ForEach(0..<checkIns, id: \.self) { _ in
                            Image(systemName: "bubble.left")
                        }
                    }
                    .font(.system(size: 19, weight: .semibold))
                    .accessibilityHidden(true)
                }
                Text(label)
                    .font(.body.weight(.semibold))
            }
            .foregroundStyle(selected ? .white : Gush.ink)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 10)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(selected ? Gush.ink : Color(white: 0.95), in: .rect(cornerRadius: 22))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    /** 2 → "two": the headline says the number the way you'd say it */
    private static func spelled(_ count: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .spellOut
        formatter.locale = Locale(identifier: "en")
        return formatter.string(from: count as NSNumber) ?? "\(count)"
    }

    private func time(for routine: Routine) -> Binding<Date> {
        Binding {
            let minutes = times[routine.id] ?? routine.suggestedHour * 60
            return Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
        } set: { date in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
            times[routine.id] = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        }
    }

    private func save(_ count: Int) {
        savedFrequency = count
        savedTimes = (try? JSONEncoder().encode(count == 0 ? [:] : times)) ?? Data()
        choosingTimes = false
        onNext()
    }
}

// MARK: - 8. Try a moment

private struct Moment: View {
    @Environment(GushStore.self) private var store
    let onNext: () -> Void

    /** 8a: hold to talk. 8b: listening, for as long as they like, until "done". */
    private enum Stage { case prompt, listening }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var stage = Stage.prompt
    @State private var pressing = false
    @State private var started: Date?

    var body: some View {
        StoryPage(
            title: "spill it. what just happened?",
            highlightedName: store.callName
        ) {
            if stage == .listening { listening }
        } footer: {
            switch stage {
            case .prompt:
                TalkButton(pressing: $pressing) { listen() }
                    .background(TalkArch().fill(Gush.ink.opacity(0.05)))
                    .accessibilityAction { listen() }
            case .listening:
                InkButton(title: "done", action: onNext)
            }
        }
    }

    /** No words on screen: whatever they say is theirs. Just that it's listening, and for how long. */
    private var listening: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let seconds = started.map { context.date.timeIntervalSince($0) } ?? 0
            VStack(spacing: 14) {
                Image(systemName: "waveform")
                    .font(.system(size: 56, weight: .medium))
                    .symbolEffect(.variableColor.iterative, isActive: !reduceMotion)
                    .accessibilityHidden(true)
                Text(TalkScreen.clock(seconds))
                    .font(.title2.weight(.semibold))
                    .monospacedDigit()
                    .accessibilityLabel("Listening")
                Text("say as much as you like.")
                    .font(.body)
                    .foregroundStyle(Gush.ink.opacity(StoryHeadline.restOpacity))
            }
            .foregroundStyle(Gush.ink)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 28)
            .background(Gush.ink.opacity(0.05), in: .rect(cornerRadius: 20))
        }
        .transition(.opacity)
    }

    private func listen() {
        guard stage == .prompt else { return }
        started = .now
        withAnimation(reduceMotion ? nil : .smooth) { stage = .listening }
    }
}

// MARK: - 9. A reward for showing up

private struct Gift: View {
    @Environment(GushStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onNext: () -> Void
    @State private var shown = false

    /** the confetti: the sticker's own foil, dark silver to pale, a cool chrome glint, and silver sparkles */
    private static let chrome: [Color] = [
        Color(white: 0.4), Color(white: 0.56), Color(white: 0.7), Color(white: 0.82),
        Color(red: 0.72, green: 0.77, blue: 0.84), Color(white: 0.62),
    ]

    var body: some View {
        StoryPage(
            title: "here's to your first try.",
            highlightedName: store.callName,
            artNearTop: true
        ) {
            VStack(spacing: 12) {
                StickerView(kind: FirstMoment.kind, width: 252)
                    .rotationEffect(.degrees(shown ? -8 : 6))
                    .scaleEffect(shown ? 1 : 0.85)
                    .opacity(shown ? 1 : 0)
                    .frame(height: 220)
                    .accessibilityLabel("First try sticker")
            }
        } footer: {
            InkButton(title: "save this entry") {
                if !store.slots.contains(where: { $0.kind == FirstMoment.kind }) {
                    store.keep(FirstMoment.kind, said: "", followUp: "how’s the rest of the day going?")
                    if let slot = store.slots.first(where: { $0.kind == FirstMoment.kind }) {
                        store.open(slot.id)
                    }
                }
                onNext()
            }
        }
        .overlay {
            if !reduceMotion { Confetti(trigger: shown ? 1 : 0, origin: UnitPoint(x: 0.5, y: 0.36), colours: Self.chrome) }
        }
        .sensoryFeedback(.success, trigger: shown)
        .task {
            if !reduceMotion {
                do { try await Task.sleep(for: .milliseconds(180)) }
                catch { return }
            }
            Sound.chime.play()
            withAnimation(reduceMotion ? nil : .spring(duration: 0.55, bounce: 0.34)) { shown = true }
        }
    }
}

// MARK: - 10. Where their stickers live

/**
 * Their home in miniature: a phone with today's sheet on it, their name sticker and their first try
 * stuck down. Under it, what the sheet can sit on: the cutting mat in each colour, or the sky. A pick
 * changes the phone at once and is what home opens on (the same setting as home's surface picker).
 */
private struct PickSurface: View {
    @Environment(GushStore.self) private var store
    @AppStorage("homeSurface") private var surface: HomeSurface = .mat
    @AppStorage("homeMatColor") private var matColor = MatColor.green
    let onNext: () -> Void

    private let columns = Array(repeating: GridItem(.flexible(minimum: 44), spacing: 6), count: 5)

    var body: some View {
        StoryPage(title: "pick where your stickers live.", highlightedName: store.callName) {
            PhoneMockup(surface: surface, matColor: matColor, name: store.callName)
        } footer: {
            VStack(spacing: 18) {
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(MatColor.swatches, id: \.rgb) { swatch in
                        swatchButton(swatch.name, selected: surface == .mat && matColor == swatch.rgb) {
                            Circle().fill(MatColor.color(swatch.rgb))
                        } action: {
                            surface = .mat
                            matColor = swatch.rgb
                        }
                    }
                    swatchButton("Sky", selected: surface == .sky) {
                        Image(.homeSky).resizable().scaledToFill().clipShape(.circle)
                    } action: {
                        surface = .sky
                    }
                }
                InkButton(title: "continue", action: onNext)
            }
        }
        .sensoryFeedback(.selection, trigger: surface)
        .sensoryFeedback(.selection, trigger: matColor)
    }

    private func swatchButton<Fill: View>(
        _ name: String, selected: Bool, @ViewBuilder fill: () -> Fill, action: @escaping () -> Void
    ) -> some View {
        Button {
            Sound.tick.play(volume: 0.35)
            withAnimation(.smooth(duration: 0.35)) { action() }
        } label: {
            fill()
                .frame(width: 40, height: 40)
                .overlay { Circle().strokeBorder(Gush.ink.opacity(0.12), lineWidth: 1) }
                .padding(4)
                .overlay { Circle().strokeBorder(Gush.ink, lineWidth: 2).opacity(selected ? 1 : 0) }
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(name)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/**
 * The top of a phone showing home: the chosen surface, today's date and their two stickers. Drawn at a
 * real phone's size and shrunk, so it looks like home does; the bottom fades into the page.
 */
private struct PhoneMockup: View {
    let surface: HomeSurface
    let matColor: Int
    let name: String
    var width: CGFloat = 214

    /** a phone's screen in points */
    private static let screen = CGSize(width: 402, height: 874)
    /** how much of the phone shows, from the top */
    private static let shown: CGFloat = 0.7

    private var ink: Color {
        if surface == .sky { return Color(red: 0.79, green: 0.91, blue: 1) }
        return surface.colorScheme(matColor: matColor) == .dark ? .white : Gush.ink
    }

    var body: some View {
        let scale = width / Self.screen.width
        let bezel = width * 0.04
        let corner = width * 0.15
        ZStack(alignment: .top) {
            home
                .frame(width: Self.screen.width, height: Self.screen.height)
                .scaleEffect(scale, anchor: .topLeading)
                .frame(width: width, height: Self.screen.height * scale, alignment: .topLeading)
                .clipShape(.rect(cornerRadius: corner, style: .continuous))
            Capsule()
                .fill(.black)
                .frame(width: width * 0.3, height: width * 0.088)
                .padding(.top, width * 0.03)
        }
        .padding(bezel)
        .background(Gush.ink, in: .rect(cornerRadius: corner + bezel, style: .continuous))
        .frame(height: (Self.screen.height * scale + bezel * 2) * Self.shown, alignment: .top)
        .clipped()
        .mask {
            LinearGradient(stops: [.init(color: .black, location: 0.72), .init(color: .clear, location: 1)],
                           startPoint: .top, endPoint: .bottom)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Your home on the \(surface == .sky ? "sky" : "cutting mat"), with your two stickers")
    }

    private var home: some View {
        let now = Date.now
        return ZStack(alignment: .topLeading) {
            HomeSurfaceBackground(surface: surface, matColor: matColor)
            VStack(alignment: .leading, spacing: -12) {
                Text(Calendar.current.component(.day, from: now), format: .number)
                    .font(.system(size: 100, weight: .regular, design: .rounded))
                    .tracking(-5)
                Text(now.formatted(.dateTime.month(.abbreviated)).lowercased())
                    .font(.system(size: 36, weight: .regular, design: .rounded))
            }
            .foregroundStyle(ink)
            .padding(.leading, 22)
            .padding(.top, 66)
            StickerView(kind: .candy(name.isEmpty ? "you" : name, .grape), width: 236)
                .rotationEffect(.degrees(-8))
                .position(x: 266, y: 250)
            StickerView(kind: FirstMoment.kind, width: 168)
                .rotationEffect(.degrees(9))
                .position(x: 136, y: 392)
        }
    }
}

// MARK: - 11. Their app icon

/** The icons Gush can wear: the GUSH sticker on something of Gush's own. */
enum AppIconStyle: String, CaseIterable, Identifiable {
    case night, orange, lemon, mat, sky, paper

    var id: Self { self }

    var title: String {
        switch self {
        case .night: "night"
        case .orange: "orange"
        case .lemon: "lemon"
        case .mat: "mat"
        case .sky: "sky"
        case .paper: "paper"
        }
    }
}

/** One app icon: the GUSH sticker on its background, in an icon's rounded square. */
struct GushIcon: View {
    let style: AppIconStyle
    let size: CGFloat

    var body: some View {
        ZStack {
            background
            StickerView(kind: .vinyl("GUSH"), width: size * 0.8)
                .rotationEffect(.degrees(-7))
        }
        .frame(width: size, height: size)
        .clipShape(.rect(cornerRadius: size * 0.225, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: size * 0.225, style: .continuous)
                .strokeBorder(Gush.ink.opacity(style == .paper ? 0.12 : 0), lineWidth: 1)
        }
    }

    @ViewBuilder
    private var background: some View {
        switch style {
        case .night:
            RadialGradient(colors: [Color(red: 0.40, green: 0.15, blue: 0.09), Gush.page],
                           center: .center, startRadius: 0, endRadius: size * 0.7)
        case .orange: Gush.orange
        case .lemon: Gush.yellow
        case .mat: MatColor.color(MatColor.green)
        case .sky: Image(.homeSky).resizable().scaledToFill()
        case .paper: Color.white
        }
    }
}

/**
 * Pick the icon on their home screen: the chosen one big, as it'll sit among their apps, and the
 * others under it. Only the choice is kept for now: switching the real icon needs each one's artwork
 * in the asset catalog for setAlternateIconName.
 */
private struct PickIcon: View {
    @Environment(GushStore.self) private var store
    @AppStorage("appIcon") private var icon = AppIconStyle.night
    let onNext: () -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)

    var body: some View {
        StoryPage(title: "make the icon yours.", highlightedName: store.callName) {
            VStack(spacing: 8) {
                GushIcon(style: icon, size: 120)
                    .shadow(color: Gush.ink.opacity(0.18), radius: 14, y: 8)
                    .id(icon)
                    .transition(.scale(scale: 0.9).combined(with: .opacity))
                Text("Gush")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Gush.ink)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Gush icon, \(icon.title)")
        } footer: {
            VStack(spacing: 18) {
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(AppIconStyle.allCases) { style in
                        Button {
                            Sound.tick.play(volume: 0.35)
                            withAnimation(.spring(duration: 0.35, bounce: 0.3)) { icon = style }
                        } label: {
                            VStack(spacing: 6) {
                                GushIcon(style: style, size: 64)
                                    .padding(4)
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 64 * 0.225 + 4, style: .continuous)
                                            .strokeBorder(Gush.ink, lineWidth: 2)
                                            .opacity(icon == style ? 1 : 0)
                                    }
                                Text(style.title)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(Gush.ink.opacity(icon == style ? 1 : StoryHeadline.restOpacity))
                            }
                            .frame(maxWidth: .infinity)
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(style.title)
                        .accessibilityAddTraits(icon == style ? .isSelected : [])
                    }
                }
                InkButton(title: "continue", action: onNext)
            }
        }
        .sensoryFeedback(.selection, trigger: icon)
    }
}

// MARK: - 12. Choose a plan

private struct Paywall: View {
    @Environment(GushStore.self) private var store
    let onBack: () -> Void
    let onClose: () -> Void
    let onNext: () -> Void
    @State private var selected = Plan.weekly

    private enum Plan: String, CaseIterable, Identifiable {
        case weekly, monthly

        var id: Self { self }
        var title: String { rawValue.capitalized }
        var price: String { self == .weekly ? "$4.99" : "$14.99" }
        var period: String { self == .weekly ? "week" : "month" }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
                .accessibilityLabel("Back")
                Spacer()
                CloseButton(action: onClose)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 6)

            GeometryReader { geometry in
                ScrollView {
                    VStack(spacing: 22) {
                        StoryHeadline(title: "let’s keep your days. first week’s on us.", highlightedName: store.callName)
                        Spacer(minLength: 0)
                        VStack(spacing: 8) {
                            ForEach(Plan.allCases) { plan($0) }
                        }
                    }
                    .padding(.horizontal, 26)
                    .padding(.top, 12)
                    .padding(.bottom, 18)
                    .frame(minHeight: geometry.size.height)
                    .frame(maxWidth: 480)
                    .frame(maxWidth: .infinity)
                }
                .scrollBounceBehavior(.basedOnSize)
            }

            VStack(spacing: 8) {
                Text("7 days free, then \(selected.price) per \(selected.period) starting \(ProfileScreen.date(7)). Cancel in Settings before then to avoid being charged.")
                    .font(.footnote)
                    .foregroundStyle(Gush.ink.opacity(0.72))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                InkButton(title: "start my free week", action: onNext)
                HStack(spacing: 22) {
                    Button("Restore") {}
                    Button("Terms") {}
                    Button("Privacy") {}
                }
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Gush.ink.opacity(0.72))
                .controlSize(.small)
            }
            .padding(.horizontal, 26)
            .padding(.vertical, 8)
            .frame(maxWidth: 480)
        }
        .frame(maxWidth: .infinity)
        .sensoryFeedback(.selection, trigger: selected)
    }

    private func plan(_ plan: Plan) -> some View {
        let isSelected = selected == plan
        return Button {
            Sound.tick.play(volume: 0.4)
            selected = plan
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? Gush.ink : Gush.ink.opacity(0.52))
                    .accessibilityHidden(true)
                Text(plan.title)
                    .fontWeight(.semibold)
                Spacer(minLength: 4)
                Text("\(plan.price) / \(plan.period)")
                    .fontWeight(.medium)
                    .monospacedDigit()
                    .multilineTextAlignment(.trailing)
            }
            .font(.subheadline)
            .foregroundStyle(Gush.ink)
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .frame(minHeight: 52)
            .background(Gush.ink.opacity(isSelected ? 0.06 : 0.02), in: .rect(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Gush.ink.opacity(isSelected ? 0.85 : 0.19), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - 13. you're in

private struct YoureIn: View {
    @Environment(GushStore.self) private var store
    let onDone: () -> Void
    @State private var shown = false
    @State private var burst = 0

    var body: some View {
        VStack(spacing: 14) {
            OnboardingHeadline(text: "you're in,\n\(store.name.lowercased())!", size: 37, ink: Light.ink)
                .padding(.top, 80)
            StickerView(kind: .chrome(block: "early", script: String(store.name.lowercased().prefix(9))), width: 300)
                .rotationEffect(.degrees(shown ? -7 : -25))
                .scaleEffect(shown ? 1 : 0.3)
                .opacity(shown ? 1 : 0)
                .frame(height: 220)
            Text("one of the very first to say it out loud. this one's yours to keep.")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Light.ink.opacity(0.82))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
            ShareLink(item: "I'm early on gush, the voice journal that's fun to use") {
                Label("share my sticker", systemImage: "square.and.arrow.up")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.glass)
            .controlSize(.large)
            .padding(.horizontal, 40)
            PrimaryButton(title: "go to my sheet", action: onDone)
                .padding(.horizontal, 40)
                .padding(.bottom, 20)
        }
        .overlay { Confetti(trigger: burst, origin: UnitPoint(x: 0.5, y: 0.38)) }
        .task {
            try? await Task.sleep(for: .seconds(0.35))
            Sound.chime.play()
            burst += 1
            withAnimation(.spring(duration: 0.7, bounce: 0.5)) { shown = true }
        }
        .sensoryFeedback(.success, trigger: shown)
    }
}
