import OSLog
import SwiftUI

private let onboardingLog = Logger(subsystem: "dev.pipper.gush", category: "Onboarding")

/**
 * The welcome, in the playbook's order:
 *   1. the splash: the app icon as a whole screen, then it scales up into the welcome
 *   2. a woman leaning out of a car window at dusk and the line “for the days you'll want back.”;
 *      the button explains on-device storage
 *   3. your name
 *   4. your birthday
 *   5. welcome: their name sticker pasted up like a poster, half curling off, rolled flat
 *   6. what Gush does
 *   7. how often to check in and when it fits into the day
 *   8. record their first moment
 *   9. reveal and place their sticker on Home (the app icon is chosen later, in Profile)
 * The plans are presented by Home after the first sticker lands.
 * Every step sits on the tick flow's warm paper and speaks in its voice: a bold ink lead, the key
 * words heavier in the sealed-&-safe orange, quieter lines in warm grey, and its ink Continue.
 * Purchases are simulated.
 */
struct OnboardingFlow: View {
    var startAt: Step = .name
    var startAtNudgeTimes = false
    let onDone: (Int?) -> Void

    enum Step: Int, CaseIterable { case name, promise, yourName, birthday, hello, intro, nudges, committed, moment, done }

    @State private var step: Step = .name
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var forward = true
    @State private var fromSplash = false
    @State private var choosingNudgeTimes = false

    var body: some View {
        ZStack {
            Light.paper.ignoresSafeArea()
            Group {
                switch step {
                case .name: NameSplash { go(.promise) }
                case .promise: Promise { go(.yourName) }
                case .yourName: YourName { go(.birthday) }
                case .birthday: Birthday { go(.hello) }
                case .hello: Hello { go(.intro) }.grayscale(1)
                case .intro: JournalIntro { go(.nudges) }
                case .nudges: NudgeFrequency(choosingTimes: $choosingNudgeTimes) { go(.committed) }
                case .committed: CommitmentConfirmation { go(.moment) }
                case .moment: Moment { stickerID in onDone(stickerID) }
                case .done: YoureIn { onDone(nil) }
                }
            }
            .id(step)
            .transition(pageTransition)
            // the splash stays on top as it scales away, so the welcome shows through it
            .zIndex(step == .name ? 2 : 1)
        }
        .overlay(alignment: .top) {
            // Temporary for previewing the full flow, including the splash.
            if step != .name {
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
        .tint(Light.ink)
        .sensoryFeedback(.selection, trigger: step)
    }

    private var pageTransition: AnyTransition {
        // the splash leaves by scaling up and fading, as if you're moving through it
        if step == .name {
            return .asymmetric(insertion: .opacity,
                               removal: reduceMotion ? .opacity : .scale(scale: 2.4).combined(with: .opacity))
        }
        if reduceMotion { return .opacity }
        // the welcome simply appears underneath the splash as it goes
        if step == .promise && fromSplash { return .asymmetric(insertion: .opacity, removal: .opacity) }

        let insertion = AnyTransition.move(edge: forward ? .trailing : .leading).combined(with: .opacity)
        let removal = AnyTransition.move(edge: forward ? .leading : .trailing).combined(with: .opacity)
        return .asymmetric(insertion: insertion, removal: removal)
    }

    private func go(_ next: Step) {
        forward = true
        fromSplash = step == .name && next == .promise
        let duration = fromSplash && !reduceMotion ? 0.6 : 0.5
        withAnimation(.easeInOut(duration: duration)) { step = next }
    }

    private func back() {
        guard let previous = Step(rawValue: step.rawValue - 1) else { return }
        if step == .nudges && choosingNudgeTimes {
            withAnimation(.smooth) { choosingNudgeTimes = false }
            return
        }
        if previous == .nudges { choosingNudgeTimes = true }
        forward = false
        fromSplash = false
        withAnimation(.smooth(duration: 0.5)) { step = previous }
    }
}

extension OnboardingFlow.Step {
    var isLight: Bool { rawValue >= Self.yourName.rawValue }
}

extension GushStore {
    /** their name as the headlines say it: lowercase, trimmed */
    var callName: String { name.trimmingCharacters(in: .whitespaces).lowercased() }
}

/**
 * The light steps' palette, the tick flow's (`SealColour`, `CoinWords`): its warm paper and ink, the
 * orange the seal says "sealed & safe" in for key words, and its warm grey for quieter lines.
 */
enum Light {
    static let paper = ARGB.paper.color
    static let ink = ARGB.ink.color
    static let key = SealColour.ringTop.color
    static let muted = SealColour.muted.color
    /** the flow's own inks: the ring's orange and amber, the chest's gold, the coin's green, the cheer's berry */
    static let confetti = [SealColour.ringTop, SealColour.ringBottom, SealColour.chestGold, ARGB(0xFF087128), ARGB(0xFF9D004B)].map(\.color)
}

/** The paper every screen but Home sits on. */
enum OnboardingPaper {
    static let color = Color.white
}

/** A light step's question: SF Pro, like the welcome's line, in ink. */
private struct LightHeadline: View {
    let text: String

    var body: some View {
        OnboardingHeadline(text: text, ink: Light.ink)
    }
}

/**
 * A question or headline in the welcome, set like the seal's "Today's thoughts are / sealed & safe":
 * SF Pro, never SF Rounded. Two lines: a bold ink lead, then the key words, heavier and bigger in
 * the flow's orange. One line: heavy ink on its own.
 */
private struct OnboardingHeadline: View {
    let text: String
    var size: CGFloat = 36
    var ink: Color = Light.ink

    var body: some View {
        let lines = text.split(separator: "\n", maxSplits: 1).map(String.init)
        Group {
            if lines.count == 2 {
                VStack(spacing: 0) {
                    Text(lines[0])
                        .font(.system(size: size * 0.78, weight: .bold))
                        .foregroundStyle(ink)
                    Text(lines[1])
                        .font(.system(size: size, weight: .black))
                        .foregroundStyle(Light.key)
                }
            } else {
                Text(text)
                    .font(.system(size: size, weight: .black))
                    .foregroundStyle(ink)
            }
        }
        .tracking(-size * 0.012)
        .multilineTextAlignment(.center)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/** A light step's button: the seal's Continue, an ink capsule with bold paper letters. */
private struct InkButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Light.paper)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 17)
                .background(Light.ink, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 1. the name

/**
 * 1. The splash: the app icon as a whole screen, its pale sky edge to edge and the
 * jelly ring in the middle, exactly where the launch screen put them, so nothing jumps. It rests for
 * a moment, then scales up and fades into the welcome.
 */
private struct NameSplash: View {
    let onDone: () -> Void

    var body: some View {
        ZStack {
            Color(.splashSky)
            Image(.splashRing)
                .accessibilityLabel("Gush")
        }
        .ignoresSafeArea()
        .task {
            try? await Task.sleep(for: .milliseconds(900))
            guard !Task.isCancelled else { return }
            onDone()
        }
    }
}

// MARK: - 2. welcome

private struct Promise: View {
    let onContinue: () -> Void

    @State private var showingPrivacy = false
    @State private var acceptedPrivacy = false
    private let navy = Color(red: 0.02, green: 0.07, blue: 0.15)

    var body: some View {
        JournalPages {
            photograph
        } secondary: {
            JournalPage { invitation.padding(.vertical, 20) }
        } compact: {
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                invitation
            }
            .background {
                photograph.overlay {
                    LinearGradient(
                        stops: [
                            .init(color: .clear, location: 0.45),
                            .init(color: navy.opacity(0.55), location: 0.68),
                            .init(color: navy.opacity(0.95), location: 1),
                        ],
                        startPoint: .top, endPoint: .bottom
                    )
                    .ignoresSafeArea()
                }
            }
        }
        .background(navy.ignoresSafeArea())
        .sheet(isPresented: $showingPrivacy, onDismiss: { if acceptedPrivacy { onContinue() } }) {
            PrivacySheet {
                acceptedPrivacy = true
                showingPrivacy = false
            }
            .presentationDetents([.height(375), .large])
            .presentationDragIndicator(.visible)
        }
    }

    private var photograph: some View {
        Color.clear
            .overlay { Image(.welcomeWindow).resizable().scaledToFill() }
            .clipped()
            .ignoresSafeArea()
            .accessibilityLabel("A woman leaning out of a car window, laughing at the sky")
    }

    private var invitation: some View {
        VStack(spacing: 28) {
            VStack(spacing: 0) {
                Text("for the days")
                    .font(.system(size: 28, weight: .bold))
                Text("you'll want back.")
                    .font(.system(size: 36, weight: .black))
            }
            .tracking(-0.4)
            .multilineTextAlignment(.center)
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .accessibilityElement(children: .combine)

            Button { showingPrivacy = true } label: {
                Text("let's begin")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Light.ink)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 17)
                    .background(.white, in: Capsule())
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 12)
        }
        .opacity(showingPrivacy ? 0 : 1)
        .animation(.easeOut(duration: 0.25), value: showingPrivacy)
    }
}

private struct PrivacySheet: View {
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                OnboardingHeadline(text: "yours,\nand only yours.", size: 32)
                    .padding(.top, 30)
                Text("Your recordings \(Text("stay on this iPhone").fontWeight(.black).foregroundStyle(Light.ink)). Apple’s on-device models transcribe your voice and make your stickers. Gush doesn’t upload your journal.")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Light.muted)
                    .padding(.top, 10)
                PrivacySticker()
                    .padding(.top, 12)
                    .padding(.bottom, 16)
                InkButton(title: "continue", action: onContinue)
                    .padding(.bottom, 14)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 28)
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationBackground { Light.paper }
    }
}

/// Questions and their answers stay together on a phone. A spread gives the answer
/// (and its keyboard or picker) a separate page, with the same state in the parent.
private struct WelcomeQuestion<Field: View, Action: View>: View {
    @Environment(\.horizontalSizeClass) private var widthClass
    let title: String
    @ViewBuilder let field: () -> Field
    @ViewBuilder let action: () -> Action

    var body: some View {
        GeometryReader { geometry in
            let panes = placement(in: geometry)
            let form = panes?.second ?? CGRect(origin: .zero, size: geometry.size)
            ZStack {
                if let panes {
                    JournalPage { heading.padding(.vertical, 56) }
                        .journalFrame(panes.first)
                }
                // The field keeps the same parent, selection and keyboard while the display changes.
                JournalPage {
                    VStack(spacing: 14) {
                        if panes == nil { heading.padding(.top, 56) }
                        answer
                    }
                }
                .journalFrame(form)
            }
        }
    }

    private func placement(in geometry: GeometryProxy) -> JournalPanes? {
        let panes = geometry.journalPanes(widthClass)
        // The keyboard can occupy almost the entire lower page in tabletop mode.
        // Put the prompt and the editor together above the fold in that case.
        if let panes, panes.axis == .vertical, panes.second.height < 230 {
            return JournalPanes(size: panes.first.size, regularWidth: false, division: nil)
        }
        return panes
    }

    private var heading: some View {
        LightHeadline(text: title)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
    }

    private var answer: some View {
        VStack(spacing: 14) {
            Spacer(minLength: 0)
            field()
            Spacer(minLength: 8)
            action()
                .padding(.horizontal, 28)
                .padding(.bottom, 16)
        }
    }
}

// MARK: - 3. your name

struct YourName: View {
    @Environment(GushStore.self) private var store
    var saveTitle = "that's me"
    var onCancel: (() -> Void)? = nil
    let onNext: () -> Void
    @State private var typed = ""
    @FocusState private var focused: Bool

    /** The longest first name that fits on the welcome sticker. */
    private static let limit = 20

    var body: some View {
        WelcomeQuestion(title: "what should we\ncall you?") {
            TextField("", text: $typed, prompt: Text("first name").foregroundStyle(Light.muted.opacity(0.6)))
                .font(.system(size: typed.count > 12 ? 26 : 32, weight: .bold))
                .foregroundStyle(Light.ink)
                .multilineTextAlignment(.center)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .accessibilityIdentifier("profileNameInput")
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
                .foregroundStyle(typed.count >= Self.limit ? Light.key : Light.muted)
                .opacity(typed.count >= Self.limit - 5 ? 1 : 0)
                .animation(.easeOut(duration: 0.2), value: typed.count >= Self.limit - 5)
                .accessibilityHidden(typed.count < Self.limit - 5)
        } action: {
            InkButton(title: saveTitle) { next() }
                .disabled(typed.trimmingCharacters(in: .whitespaces).isEmpty)
                .opacity(typed.trimmingCharacters(in: .whitespaces).isEmpty ? 0.3 : 1)
        }
        .overlay(alignment: .topTrailing) {
            if let onCancel {
                CloseButton(action: onCancel)
                    .padding(.trailing, 18)
                    .padding(.top, 8)
            }
        }
        .onAppear {
            typed = store.profileName ?? ""
            focused = true
        }
    }

    private func next() {
        let name = typed.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        store.setProfileName(name)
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
        WelcomeQuestion(title: "when's your\nbirthday?") {
            ViewThatFits(in: .horizontal) {
                picker.datePickerStyle(.wheel).fixedSize()
                picker.datePickerStyle(.compact)
            }
            .padding(.horizontal, 12)
            .onChange(of: date) { moved = true }
        } action: {
            InkButton(title: "next") {
                // only what they picked: the untouched starting date isn't their birthday
                store.birthday = moved ? date : nil
                onNext()
            }
        }
    }

    private var picker: some View {
        DatePicker("Birthday", selection: $date, in: ...Date.now, displayedComponents: .date)
            .labelsHidden()
    }
}

// MARK: - 5. hello

/**
 * Welcome to the gush club, pasted up like a poster. Their name sticker lands and only its bottom
 * half takes: the top half curls up off the screen. A paint roller comes up from below and presses
 * it flat. The bottom half starts curling as the roller nears the top, and the roller comes back
 * down over it. "welcome" fades in above it, paper confetti falls
 * and the button arrives. Everything is a function of the time since the screen appeared, so it's one continuous
 * shot. Only their sticker: it's the one thing here that's theirs. No back arrow or progress.
 */
private struct Hello: View {
    @Environment(\.horizontalSizeClass) private var widthClass
    @Environment(GushStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onNext: () -> Void
    /** when the animation's clock started: nil until the curl is ready */
    @State private var start: Date?
    @State private var rolling = 0
    @State private var pressedFlat = 0
    @State private var finished = false
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.conservePower) private var conservePower

    // the beats, in seconds
    private static let layOn = (from: 0.2, over: 0.7)
    private static let rollerIn = (from: 1.3, over: 0.45)
    private static let rollUp = (from: 1.75, over: 1.15)
    // Three quarters of the eased pass puts the roller about 85% of the way up.
    private static let letGo = rollUp.from + rollUp.over * 0.75
    private static let rollDown = (from: rollUp.from + rollUp.over, over: 1.0)
    private static let rollerOut = (from: rollDown.from + rollDown.over, over: 0.45)
    private static let words = (from: rollerOut.from + 0.55, over: 0.9)
    private static let confetti = words.from + 0.3
    private static let button = words.from + 1.2
    /** the sticker's slight lean, which the roller follows */
    private static let lean = -3.0

    private var name: String { store.name.trimmingCharacters(in: .whitespaces).lowercased() }

    var body: some View {
        GeometryReader { geometry in
            TimelineView(.animation(minimumInterval: conservePower ? 1 / 30 : nil,
                                    paused: reduceMotion || finished || start == nil || scenePhase != .active)) { context in
                let t = reduceMotion || finished ? 12 : start.map { context.date.timeIntervalSince($0) } ?? 0
                scene(t: t, size: geometry.size, panes: geometry.journalPanes(widthClass))
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: rolling)
        .sensoryFeedback(.impact(weight: .heavy), trigger: pressedFlat)
        .task { await play() }
    }

    /** the curl, as a shader */
    private static func peel(line: CGFloat, radius: CGFloat, dir: Float, flap: CGFloat) -> Shader {
        ShaderLibrary.peel(.float(Float(line)), .float(Float(radius)), .float(dir), .float(Float(flap)),
                           .color(Color(red: 1, green: 0.98, blue: 1)))
    }

    private func play() async {
        guard !reduceMotion else { finished = true; return }
        // the curl's shader is compiled before anything moves (its first use would cost a frame)
        do { try await Self.peel(line: 0, radius: 1, dir: 1, flap: 0).compile(as: .layerEffect) }
        catch { onboardingLog.error("peel shader failed to compile: \(error.localizedDescription, privacy: .public)") }
        guard !Task.isCancelled else { return }
        let began = Date.now
        start = began
        func wait(until second: Double) async {
            let left = second - Date.now.timeIntervalSince(began)
            if left > 0 { do { try await Task.sleep(for: .seconds(left)) } catch { return } }
        }
        // a tap of haptics as the roller passes, and a heavy one each time it presses the sticker flat
        for roll in [Self.rollUp, Self.rollDown] {
            for step in 0..<4 {
                await wait(until: roll.from + roll.over * Double(step) / 4)
                guard !Task.isCancelled else { return }
                rolling += 1
            }
            await wait(until: roll.from + roll.over)
            guard !Task.isCancelled else { return }
            pressedFlat += 1
        }
        // Stop drawing once the confetti and the roller trail have faded.
        await wait(until: 11)
        if !Task.isCancelled { finished = true }
    }

    private func scene(t: Double, size: CGSize, panes: JournalPanes?) -> some View {
        let canvas = CGRect(origin: .zero, size: size)
        let art = panes?.first ?? canvas
        let w = art.width
        let h = art.height
        let kind = StickerKind.crayon(name)
        let sw = min(w * 0.8, h * (panes == nil ? 0.19 : 0.32) * StickerArt.shared.aspect(kind))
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
            StickerView(kind: kind, width: sw, lift: 0.9 * (1 - lay))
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
            let action = panes?.second ?? canvas
            OnboardingHeadline(text: "welcome", ink: Light.ink)
                .opacity(words)
                .offset(y: (1 - Motion.easeOutCubic(words)) * 8)
                .position(x: action.midX, y: panes == nil ? top - 30 : action.midY)
            VStack(spacing: 0) {
                Spacer()
                InkButton(title: "explore gush", action: onNext)
                    .padding(.horizontal, 28)
                    .padding(.bottom, 20)
                    .opacity(Motion.easeOutCubic(Motion.progress(t, from: Self.button, over: 0.5)))
                    .allowsHitTesting(t >= Self.button)
            }
            .frame(maxWidth: 480)
            .journalFrame(action)
        }
        .frame(width: size.width, height: size.height)
        .overlay {
            Confetti(trigger: 0, count: 110, falling: true, colours: Light.confetti, clock: t - Self.confetti)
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

/**
 * A story page's headline in the tick flow's voice: bold ink, with the key words (their name, or
 * `key`) heavier in the flow's orange.
 */
private struct StoryHeadline: View {
    let title: String
    var highlightedName: String? = nil
    /** the words in `title` to set in the key colour */
    var key: String? = nil

    @ScaledMetric(relativeTo: .largeTitle) private var titleSize = 36.0

    var body: some View {
        heading
            .font(.system(size: titleSize, weight: .bold))
            .tracking(-titleSize * 0.015)
            .accessibilityAddTraits(.isHeader)
            .foregroundStyle(Light.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func keyed(_ words: String) -> Text {
        Text(words).fontWeight(.black).foregroundStyle(Light.key)
    }

    private var heading: Text {
        let sentence = Self.keepingLastWordsTogether(title)
        if let highlightedName, !highlightedName.isEmpty {
            return Text("\(keyed(highlightedName)), \(sentence)")
        }
        guard let key, let range = sentence.range(of: Self.keepingLastWordsTogether(key)) ?? sentence.range(of: key) else {
            return Text(sentence)
        }
        return Text("\(String(sentence[..<range.lowerBound]))\(keyed(String(sentence[range])))\(String(sentence[range.upperBound...]))")
    }

    /** a no-break space before the last word, so it never sits alone on the last line ("…say / hi?") */
    static func keepingLastWordsTogether(_ text: String) -> String {
        guard let space = text.lastIndex(of: " ") else { return text }
        return text.replacingCharacters(in: space...space, with: "\u{00A0}")
    }
}

/// Keep the next action reachable as the prompt wraps or the available height changes.
private struct WelcomePage<Content: View, Footer: View>: View {
    @ViewBuilder let content: () -> Content
    @ViewBuilder let footer: () -> Footer

    var body: some View {
        VStack(spacing: 0) {
            JournalPage { content().padding(.vertical, 16) }
            footer()
                .frame(maxWidth: 480)
                .padding(.bottom, 16)
        }
    }
}

private struct StoryPage<Art: View, Footer: View>: View {
    let title: String
    var highlightedName: String? = nil
    var key: String? = nil
    @ViewBuilder let art: () -> Art
    @ViewBuilder let footer: () -> Footer

    var body: some View {
        JournalPages {
            JournalPage { heading.padding(.vertical, 60) }
        } secondary: {
            WelcomePage(content: art, footer: footer)
                .padding(.horizontal, 16)
        } compact: {
            WelcomePage {
                VStack(spacing: 20) {
                    heading
                    Spacer(minLength: 0)
                    art()
                    Spacer(minLength: 0)
                }
                .padding(.top, 56)
            } footer: {
                footer().padding(.horizontal, 26)
            }
        }
    }

    private var heading: some View {
        StoryHeadline(title: title, highlightedName: highlightedName, key: key)
            .padding(.horizontal, 26)
    }
}

// MARK: - 6. What Gush does

private struct JournalIntro: View {
    let onNext: () -> Void
    @ScaledMetric(relativeTo: .largeTitle) private var quotationSize = 42.0

    var body: some View {
        JournalPages {
            JournalPage { heading.padding(.horizontal, 24).padding(.vertical, 60) }
        } secondary: {
            WelcomePage {
                explanation
            } footer: {
                InkButton(title: "continue", action: onNext)
            }
            .padding(.horizontal, 24)
        } compact: {
            WelcomePage {
                VStack(spacing: 12) {
                    heading
                    explanation
                }
                .padding(.top, 56)
            } footer: {
                InkButton(title: "continue", action: onNext)
                    .padding(.horizontal, 8)
            }
            .padding(.horizontal, 18)
        }
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: 12) {
            quotation("quote.opening")
            StoryHeadline(title: "remember your life.", key: "your life.")
        }
    }

    private var explanation: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Each recording becomes a sticker that reflects your memory. Peel it, then tap it to \(Text("hear your voice again").fontWeight(.black).foregroundStyle(Light.ink)).")
                .font(.title2.weight(.semibold))
                .lineSpacing(3)
                .foregroundStyle(Light.muted)
                .fixedSize(horizontal: false, vertical: true)
            quotation("quote.closing")
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private func quotation(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: quotationSize, weight: .semibold))
            .foregroundStyle(Light.key.opacity(0.35))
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

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @AppStorage(GushStore.reminderCountKey) private var savedFrequency = 0
    @AppStorage(GushStore.dailyTalkGoalKey) private var savedGoal = 0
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
            selection = GushStore.dailyTalkGoal(saved: savedGoal, legacyReminders: savedFrequency)
            if savedTimes.isEmpty {
                times = [:] // first run: nothing saved yet, not a failure
            } else {
                do { times = try JSONDecoder().decode([String: Int].self, from: savedTimes) }
                catch {
                    onboardingLog.error("Saved nudge times couldn't be read: \(error.localizedDescription, privacy: .public)")
                    times = [:]
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }

    private var chosenRoutines: [Routine] {
        Routine.allCases.filter { times[$0.id] != nil }
    }

    /** 7a: choose the daily commitment before choosing reminder times. */
    private var frequency: some View {
        let count = selection ?? GushStore.defaultDailyTalkGoal
        return StoryPage(title: "how many recordings a day?", key: "a day?") {
            VStack(spacing: 28) {
                Text(count, format: .number)
                    .font(.system(size: 150, weight: .black))
                    .monospacedDigit()
                    .tracking(-6)
                    .contentTransition(.numericText(value: Double(count)))
                    // the seal's ring: orange at the top running into amber
                    .foregroundStyle(LinearGradient(colors: [SealColour.ringTop.color, SealColour.ringBottom.color],
                                                    startPoint: .top, endPoint: .bottom))
                    .accessibilityHidden(true)

                HStack(spacing: 8) {
                    ForEach(GushStore.dailyTalkGoals, id: \.self) { n in
                        let on = n == count
                        Button {
                            withAnimation(.snappy) { selection = n }
                        } label: {
                            Text("\(n)")
                                .font(.system(size: 22, weight: .bold))
                                .monospacedDigit()
                                .foregroundStyle(on ? Light.paper : Light.ink)
                                .frame(width: 54, height: 54)
                                .background(on ? Light.ink : Light.ink.opacity(0.06), in: Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(n) recordings a day")
                        .accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
            }
            .frame(maxWidth: .infinity)
        } footer: {
            InkButton(title: "continue") {
                let keep = Set(chosenRoutines.prefix(count).map(\.id))
                times = times.filter { keep.contains($0.key) }
                withAnimation(.smooth) { choosingTimes = true }
            }
        }
    }

    /// Keep the confirmation within reach while people scroll through the routine choices.
    private func schedule(count: Int) -> some View {
        let title = StoryHeadline(title: "pick \(count.formatted(.number)) times a day.", key: "\(count.formatted(.number)) times")
        return JournalPages {
            JournalPage { title.padding(.horizontal, 26).padding(.vertical, 60) }
        } secondary: {
            routines(count: count, title: nil)
        } compact: {
            routines(count: count, title: title).padding(.top, 56)
        }
    }

    private func routines(count: Int, title: StoryHeadline?) -> some View {
        let complete = chosenRoutines.count == count
        return VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 8) {
                    if let title { title.padding(.top, 12).padding(.bottom, 16) }
                    ForEach(Routine.allCases) { routine in
                        momentRow(routine, count: count)
                    }
                }
                .padding(.top, title == nil ? 16 : 2)
                .padding(.bottom, 8)
            }
            .scrollBounceBehavior(.basedOnSize)

            InkButton(title: "continue") { save(count) }
                .disabled(!complete)
                .opacity(complete ? 1 : 0.4)
                .padding(.top, 12)
                .padding(.bottom, 16)
        }
        .padding(.horizontal, 18)
        .frame(maxWidth: 480)
    }

    private func momentRow(_ routine: Routine, count: Int) -> some View {
        let selected = times[routine.id] != nil
        let available = selected || chosenRoutines.count < count
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 8))
        return layout {
            Button {
                withAnimation(.snappy) { times[routine.id] = selected ? nil : routine.suggestedHour * 60 }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: selected ? "checkmark.circle.fill" : "circle.fill")
                        .font(.system(size: 22, weight: .medium))
                        // unchosen: a faint filled dot, an empty place for the check
                        .foregroundStyle(selected ? Light.key : Light.ink.opacity(0.14))
                        .contentTransition(.symbolEffect(.replace))
                    Text(routine.title)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Light.ink)
                    Spacer(minLength: 0)
                    if !selected && !dynamicTypeSize.isAccessibilitySize {
                        Text(time(for: routine).wrappedValue, style: .time)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(Light.muted)
                    }
                }
                .frame(minHeight: 48)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .disabled(!available)
            .accessibilityAddTraits(selected ? .isSelected : [])
            if selected {
                DatePicker("\(routine.title) reminder", selection: time(for: routine), displayedComponents: .hourAndMinute)
                    .datePickerStyle(.compact)
                    .labelsHidden()
                    .fixedSize()
                    .tint(Light.key)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 5)
        .background(Light.ink.opacity(selected ? 0.07 : 0.035), in: .rect(cornerRadius: 17))
        .opacity(available ? 1 : 0.45)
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
        savedGoal = count
        savedFrequency = count
        do { savedTimes = try JSONEncoder().encode(times) }
        catch { onboardingLog.error("Nudge times couldn't be saved: \(error.localizedDescription, privacy: .public)") }
        onNext()
    }
}

/// A promise to yourself. The first Gem still comes from saving a recording.
private struct CommitmentConfirmation: View {
    @AppStorage(GushStore.dailyTalkGoalKey) private var goal = GushStore.defaultDailyTalkGoal
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var confirmed = false
    let onNext: () -> Void

    var body: some View {
        JournalPages {
            check
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } secondary: {
            confirmation(showCheck: false)
        } compact: {
            confirmation(showCheck: true)
        }
        .sensoryFeedback(.success, trigger: confirmed)
        .task {
            do { try await Task.sleep(for: .milliseconds(420)) } catch { return }
            confirmed = true
        }
    }

    private var check: some View {
        Image(systemName: "checkmark")
            .font(.system(size: 52, weight: .heavy))
            .foregroundStyle(Light.key)
            .symbolEffect(.drawOn, isActive: !confirmed && !reduceMotion)
            .accessibilityHidden(true)
    }

    private func confirmation(showCheck: Bool) -> some View {
        WelcomePage {
            VStack(spacing: 24) {
                if showCheck { check }
                OnboardingHeadline(text: "\(goal) moments a day.\njust for you.")
            }
            .padding(.top, showCheck ? 40 : 0)
        } footer: {
            InkButton(title: "let’s start", action: onNext)
        }
        .padding(.horizontal, 24)
    }
}

// MARK: - 8. Try a moment

private struct Moment: View {
    @Environment(GushStore.self) private var store
    let onNext: (Int) -> Void

    /**
     * 8: the same as Home. Hold Home's mic button until the grey fills, and the app's own recording
     * screen opens. Keep what they said and the welcome carries on; close it without keeping and
     * they're back here to try again.
     */
    @State private var pressing = false
    @State private var talking = false
    @State private var recordedStickerID: Int?

    var body: some View {
        StoryPage(
            title: "spill it. what just happened?",
            highlightedName: store.callName
        ) {
            EmptyView()
        } footer: {
            VStack(spacing: 0) {
                HoldHint()
                TalkPill(pressing: $pressing, accessibilityID: "welcomeHoldToTalk") {
                    recordedStickerID = nil
                    talking = true
                }
            }
            .frame(maxWidth: .infinity)
        }
        .fullScreenCover(isPresented: $talking, onDismiss: {
            if let recordedStickerID { onNext(recordedStickerID) }
        }) {
            TalkScreen(onWelcomeRecording: { recordedStickerID = $0 })
        }
    }
}

/**
 * A note in pen beside the talk pill, the one place the welcome teaches the hold: "press and hold
 * it to talk", and a hand-drawn arrow curling down to the pill. The arrow draws itself in once
 * (or just appears, with Reduce Motion). Home never shows this; by then they know.
 */
private struct HoldHint: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn: CGFloat = 0

    private let ink = Light.ink.opacity(0.78)

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            // the mic is centred under this, TalkPill.micSize.width wide
            let pillLeft = w / 2 - TalkPill.micSize.width / 2
            ZStack(alignment: .topLeading) {
                Text("press and hold\nit to talk")
                    .font(.custom("BradleyHandITCTT-Bold", size: 25, relativeTo: .title3))
                    .foregroundStyle(ink)
                    .rotationEffect(.degrees(-6))
                    .fixedSize()
                    .position(x: max(70, pillLeft - 38), y: h * 0.28)

                HandArrow(
                    start: CGPoint(x: max(40, pillLeft - 66), y: h * 0.62),
                    end: CGPoint(x: pillLeft + 6, y: h + 22)
                )
                .trim(from: 0, to: drawn)
                .stroke(ink, style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
                .frame(width: w, height: h)
            }
        }
        .frame(height: 120)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Press and hold the button below to talk")
        .onAppear {
            if reduceMotion { drawn = 1 } else {
                withAnimation(.easeInOut(duration: 0.9).delay(0.5)) { drawn = 1 }
            }
        }
    }
}

/** A pen arrow: a loose curve that dips and swings down to its end, with a two-stroke head. */
private nonisolated struct HandArrow: Shape {
    let start: CGPoint
    let end: CGPoint

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let s = start
        let e = end
        p.move(to: s)
        // a little hook first, like a pen starting, then a long swing round to the pill
        p.addCurve(
            to: e,
            control1: CGPoint(x: s.x - 10, y: s.y + (e.y - s.y) * 0.9),
            control2: CGPoint(x: e.x - (e.x - s.x) * 0.55, y: e.y + 6)
        )
        // the head: two short strokes back from the tip, a touch uneven
        p.move(to: CGPoint(x: e.x - 15, y: e.y - 11))
        p.addLine(to: e)
        p.addLine(to: CGPoint(x: e.x - 16, y: e.y + 9))
        return p
    }
}

// MARK: - Choose a plan after the reveal

struct Paywall: View {
    @Environment(GushStore.self) private var store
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
            CloseButton(action: onClose)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.horizontal, 18)
                .padding(.top, 14)
                .padding(.bottom, 6)

            JournalPages {
                JournalPage { heading.padding(24) }
            } secondary: {
                JournalPage {
                    VStack(spacing: 16) {
                        plans
                        terms
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }
            } compact: {
                VStack(spacing: 0) {
                    JournalPage {
                        VStack(spacing: 22) {
                            heading
                            Spacer(minLength: 0)
                            plans
                        }
                        .padding(.horizontal, 26)
                        .padding(.top, 12)
                        .padding(.bottom, 18)
                    }
                    terms
                        .padding(.horizontal, 26)
                        .padding(.vertical, 8)
                        .frame(maxWidth: 480)
                }
            }
        }
        .background(Light.paper.ignoresSafeArea())
        .sensoryFeedback(.selection, trigger: selected)
    }

    private var heading: some View {
        StoryHeadline(title: "let’s keep your days. first week’s on us.", highlightedName: store.callName)
    }

    private var plans: some View {
        VStack(spacing: 8) {
            ForEach(Plan.allCases) { plan($0) }
        }
    }

    private var terms: some View {
        VStack(spacing: 8) {
            Text("7 days free, then \(selected.price) per \(selected.period) starting \(ProfileScreen.date(7)). Cancel in Settings before then to avoid being charged.")
                .font(.footnote.weight(.medium))
                .foregroundStyle(Light.muted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            InkButton(title: "start my free week", action: onNext)
            HStack(spacing: 22) {
                Button("Restore") {}
                Button("Terms") {}
                Button("Privacy") {}
            }
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Light.muted)
            .controlSize(.small)
        }
    }

    private func plan(_ plan: Plan) -> some View {
        let isSelected = selected == plan
        return Button {
            selected = plan
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle.fill")
                    // unchosen: a faint filled dot, an empty place for the check
                    .foregroundStyle(isSelected ? Light.key : Light.ink.opacity(0.18))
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
            .foregroundStyle(Light.ink)
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .frame(minHeight: 52)
            .background(Light.ink.opacity(isSelected ? 0.06 : 0.02), in: .rect(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(isSelected ? Light.key : Light.ink.opacity(0.19), lineWidth: isSelected ? 2 : 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - you're in (preview)

private struct YoureIn: View {
    @Environment(GushStore.self) private var store
    let onDone: () -> Void
    @State private var shown = false
    @State private var burst = 0

    var body: some View {
        JournalPages {
            sticker.frame(maxWidth: .infinity, maxHeight: .infinity)
        } secondary: {
            JournalPage { invitation(showSticker: false) }
        } compact: {
            JournalPage { invitation(showSticker: true) }
        }
        .overlay { Confetti(trigger: burst, origin: UnitPoint(x: 0.5, y: 0.38), colours: Light.confetti) }
        .task {
            do { try await Task.sleep(for: .seconds(0.35)) } catch { return }
            guard !Task.isCancelled else { return }
            burst += 1
            withAnimation(.spring(duration: 0.7, bounce: 0.5)) { shown = true }
        }
        .sensoryFeedback(.success, trigger: shown)
    }

    private var sticker: some View {
        GeometryReader { geometry in
            let width = min(300, geometry.size.width * 0.88)
            StickerView(kind: .pastel("early|\(store.name.lowercased().prefix(9))"), width: width)
                .rotationEffect(.degrees(shown ? -7 : -25))
                .scaleEffect(shown ? 1 : 0.3)
                .opacity(shown ? 1 : 0)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(height: 220)
    }

    private func invitation(showSticker: Bool) -> some View {
        VStack(spacing: 14) {
            OnboardingHeadline(text: "you're in,\n\(store.name.lowercased())!", size: 37, ink: Light.ink)
                .padding(.horizontal, 20)
            if showSticker { sticker }
            Text("one of the very first to say it out loud. this one's yours to keep.")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Light.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            ShareLink(item: "I'm early on gush, the voice journal that's fun to use") {
                Label("share my sticker", systemImage: "square.and.arrow.up.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.glass)
            .controlSize(.large)
            .padding(.horizontal, 24)
            InkButton(title: "go to my sheet", action: onDone)
                .padding(.horizontal, 24)
        }
        .padding(.top, showSticker ? 72 : 20)
        .padding(.bottom, 20)
    }
}
