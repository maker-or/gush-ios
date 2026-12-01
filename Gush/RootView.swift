import SwiftUI

/**
 * How the screens hang together. Home is the root; pinching it together zooms out to your life;
 * your profile slides in from the side; talking, opening a sticker and the welcome cover the whole
 * screen. The welcome shows on first launch. "every screen and state" (in profile) jumps anywhere.
 *
 * Launching with `-screen <name>` opens one screen straight away (for screenshots): home,
 * firstday, spread, talk, micoff, keep, reveal, life, life-moment, profile, states, or onboarding,
 * packs (the sticker wrapper concept), intro, nudges, nudge-times, moment, gift, surface, icon, paywall, youre-in.
 */
struct RootView: View {
    @AppStorage("homeSurfaceV2") private var surface: HomeSurface = .wall
    @AppStorage("homeMatColor") private var matColor = MatColor.green
    @State private var store: GushStore
    @State private var recordings = RecordingLibrary()
    @State private var path: [Route] = []
    @State private var talk: TalkMode?
    @State private var revealing: DaySlot?
    @State private var onboarding: OnboardingFlow.Step?
    @State private var states = false
    @State private var life = false

    enum Route: Hashable { case profile }

    enum TalkMode: String, Identifiable {
        case talk, previewTalk, micOff, keep
        var id: String { rawValue }
    }

    private static let screen: String? = {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-screen"), i + 1 < args.count else { return nil }
        return args[i + 1]
    }()

    init() {
        let firstDay = Self.screen == "firstday"
        _store = State(initialValue: GushStore(firstDay: firstDay, showcase: Self.screen == "stickers"))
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
        .preferredColorScheme(.light)
        .tint(Gush.orange)
        .environment(store)
        .environment(recordings)
        .fullScreenCover(item: $talk) { mode in
            TalkScreen(
                micOff: mode == .micOff,
                startKeeping: mode == .keep,
                isPreview: mode != .talk,
                surface: surface,
                matColor: matColor
            )
                .environment(store)
                .environment(recordings)
                .preferredColorScheme(surface.colorScheme(matColor: matColor))
        }
        .fullScreenCover(item: $revealing) { slot in
            RevealScreen(slot: slot) {
                revealing = nil
                withAnimation(.spring(duration: 0.5, bounce: 0.4).delay(0.35)) { store.open(slot.id) }
            }
            .preferredColorScheme(.light)
        }
        .fullScreenCover(item: $onboarding) { step in
            OnboardingFlow(startAt: step, startAtNudgeTimes: Self.screen == "nudge-times") {
                store.onboarded = true
                onboarding = nil
            }
            .environment(store)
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
            } else if !store.onboarded {
                onboarding = .name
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
                startSpread: Self.screen == "spread"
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

    /** Open one screen or state by name (the states gallery and `-screen`). */
    private func open(_ name: String) {
        switch name {
        case "talk": talk = .previewTalk
        case "micoff": talk = .micOff
        case "keep": talk = .keep
        case "reveal": revealing = store.slots.first ?? GushStore.midDaySlots[0]
        case "profile": path = [.profile]
        case "life", "life-moment": life = true
        case "states": states = true
        case "onboarding": onboarding = .name
        case "nudge-times": onboarding = .nudges
        case "paywall", "timeline", "trial": onboarding = .paywall
        case "sunday": onboarding = .surface
        case "youre-in": onboarding = .done
        case "home", "firstday", "stickers", "spread": break
        default:
            if let step = OnboardingFlow.Step.allCases.first(where: { "\($0)" == name }) { onboarding = step }
        }
    }
}

extension OnboardingFlow.Step: Identifiable {
    var id: Int { rawValue }
}
