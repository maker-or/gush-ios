import SwiftUI

/**
 * How the screens hang together. Home is the root; pinching it together zooms out to your life;
 * your profile slides in from the side; talking and the welcome cover the whole screen. Opening a
 * sticker is drawn over home, which shows through as it's peeled, so it can be stuck down there. The welcome shows on first launch. "every screen and state" (in profile) jumps anywhere.
 *
 * Launching with `-screen <name>` opens one screen straight away (for screenshots): home,
 * firstday, spread, waiting, ready, ticking (ready in 6 seconds), talk, micoff, keep, reveal, life, life-moment, profile, states, or onboarding,
 * packs (the sticker wrapper concept), intro, nudges, nudge-times, moment, gift, surface, icon, paywall, youre-in.
 * Add `-reveal-slot <id>` to `-screen reveal` to preview a specific sticker from today's sheet.
 */
struct RootView: View {
    @AppStorage("homeSurfaceV2") private var surface: HomeSurface = .wall
    @AppStorage("homeMatColor") private var matColor = MatColor.green
    @State private var store: GushStore
    @State private var recordings = RecordingLibrary()
    @State private var path: [Route] = []
    @State private var talk: TalkMode?
    @State private var revealing: DaySlot?
    /** how many times the opening's been replayed from home, to take each of today's stickers in turn */
    @State private var replays = 0
    @State private var onboarding: OnboardingFlow.Step?
    @State private var states = false
    @State private var life = false
    /** the very first welcome: drawn over home from the first frame, not slid up as a sheet */
    @State private var firstRun: Bool

    enum Route: Hashable { case profile }

    enum TalkMode: String, Identifiable {
        case talk, previewTalk, micOff, keep, feel
        var id: String { rawValue }
    }

    private static let screen: String? = {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-screen"), i + 1 < args.count else { return nil }
        return args[i + 1]
    }()

    init() {
        let firstDay = Self.screen == "firstday"
        let waitingFor: [TimeInterval] = switch Self.screen {
        case "waiting": [1 * 3600 + 42 * 60 + 7, 1 * 3600 + 58 * 60]
        case "ready": [-600]
        case "ticking": [6]
        default: []
        }
        let store = GushStore(firstDay: firstDay, showcase: Self.screen == "stickers", waitingFor: waitingFor)
        _store = State(initialValue: store)
        // the welcome is already on screen at the first frame, straight on from the launch screen
        _firstRun = State(initialValue: Self.screen == "onboarding" || (Self.screen == nil && !store.onboarded))
    }

    var body: some View {
        ZStack {
            home
                .scaleEffect(life ? 0.45 : 1)
                .opacity(life ? 0 : 1)
                .allowsHitTesting(!life)
            if life {
                LifeScreen(onToday: { withAnimation(zoom) { life = false } }, showMoment: Self.screen == "life-moment")
                    .transition(.scale(scale: 1.8).combined(with: .opacity))
                    .zIndex(1)
            }
        }
        .sensoryFeedback(.impact(weight: .medium), trigger: life)
        .overlay {
            if let slot = revealing {
                RevealScreen(slot: slot) { center, width in
                    // home takes it exactly where it's lying, so nothing moves
                    var still = Transaction()
                    still.disablesAnimations = true
                    withTransaction(still) { store.stick(slot.id, at: center, width: width) }
                } onDone: {
                    withAnimation(.timingCurve(0.23, 1, 0.32, 1, duration: 0.25)) { revealing = nil }
                }
                .transition(.opacity)
            }
        }
        .overlay {
            if firstRun {
                OnboardingFlow {
                    store.onboarded = true
                    withAnimation(.smooth(duration: 0.5)) { firstRun = false }
                }
                .environment(store)
                .environment(recordings)
                .transition(.opacity)
            }
        }
        .overlay {
            if Self.screen == "export" { StickerExport() }
        }
        .preferredColorScheme(.light)
        .tint(Gush.orange)
        .environment(store)
        .environment(recordings)
        .fullScreenCover(item: $talk) { mode in
            TalkScreen(
                micOff: mode == .micOff,
                startKeeping: mode == .keep,
                startFeeling: mode == .feel,
                isPreview: mode != .talk,
                surface: surface,
                matColor: matColor
            )
                .environment(store)
                .environment(recordings)
                .preferredColorScheme(surface.colorScheme(matColor: matColor))
        }
        .fullScreenCover(item: $onboarding) { step in
            OnboardingFlow(startAt: step, startAtNudgeTimes: Self.screen == "nudge-times") {
                store.onboarded = true
                onboarding = nil
            }
            .environment(store)
            .environment(recordings)
        }
        .fullScreenCover(isPresented: $states) {
            StatesGallery(
                onPick: { pick in
                    states = false
                    Task {
                        try? await Task.sleep(for: .seconds(0.5))
                        open(pick)
                    }
                },
                onClose: { states = false }
            )
            .preferredColorScheme(.light)
        }
        .onAppear {
            if let screen = Self.screen {
                open(screen)
            }
        }
    }

    private var home: some View {
        NavigationStack(path: $path) {
            HomeScreen(
                surface: $surface,
                matColor: $matColor,
                onTalk: { talk = .talk },
                onProfile: { path.append(.profile) },
                onZoomOut: { withAnimation(zoom) { life = true } },
                startSpread: Self.screen == "spread",
                isFront: talk == nil && revealing == nil && onboarding == nil && !states && !life && !firstRun && path.isEmpty,
                onOpen: reveal,
                onReplay: replayReveal
            )
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .profile:
                    ProfileScreen(onReplayOnboarding: { onboarding = .name }, onStates: { states = true })
                }
            }
        }
    }

    private var zoom: Animation { .spring(duration: 0.5, bounce: 0.15) }

    /** Open one of today's stickers again, face down, each in turn, to try the opening over and over. */
    private func replayReveal() {
        let opened = store.slots.filter(\.isOpen)
        guard !opened.isEmpty else { return }
        reveal(opened[replays % opened.count])
        replays += 1
    }

    /** Open a sticker over home: it's off the countdown (and the pile) until it's stuck down. */
    private func reveal(_ slot: DaySlot) {
        store.opening = slot.id
        withAnimation(.timingCurve(0.23, 1, 0.32, 1, duration: 0.3)) { revealing = slot }
    }

    /** Open one screen or state by name (the states gallery and `-screen`). */
    private func open(_ name: String) {
        switch name {
        case "talk": talk = .previewTalk
        case "micoff": talk = .micOff
        case "keep": talk = .keep
        case "feel": talk = .feel
        case "reveal":
            let slotID = UserDefaults.standard.string(forKey: "reveal-slot").flatMap(Int.init)
            reveal(store.slots.first { $0.id == slotID } ?? store.slots.first ?? GushStore.midDaySlots[0])
        case "profile": path = [.profile]
        case "life", "life-moment": life = true
        case "states": states = true
        case "onboarding": break // shown as the first-run welcome
        case "nudge-times": onboarding = .nudges
        case "paywall", "timeline", "trial": onboarding = .paywall
        case "sunday": onboarding = .surface
        case "youre-in": onboarding = .done
        case "home", "firstday", "stickers", "spread", "export", "waiting", "ready", "ticking": break
        default:
            if let step = OnboardingFlow.Step.allCases.first(where: { "\($0)" == name }) { onboarding = step }
        }
    }
}

extension OnboardingFlow.Step: Identifiable {
    var id: Int { rawValue }
}
