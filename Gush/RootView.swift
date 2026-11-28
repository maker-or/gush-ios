import SwiftUI

/**
 * How the screens hang together. Home is the root; your stickers and your profile slide in from
 * the side; talking, opening a sticker and the welcome cover the whole screen; a sticker opens as a
 * sheet. The welcome shows on first launch. "every screen and state" (in profile) jumps anywhere.
 *
 * Launching with `-screen <name>` opens one screen straight away (for screenshots): home, previously,
 * firstday, talk, micoff, keep, reveal, book, emptybook, detail, profile, states, or onboarding,
 * intro, nudges, nudge-times, moment, gift, surface, icon, paywall, youre-in.
 */
struct RootView: View {
    @AppStorage("homeSurface") private var surface: HomeSurface = .mat
    @AppStorage("homeMatColor") private var matColor = MatColor.green
    @State private var store: GushStore
    @State private var recordings = RecordingLibrary()
    @State private var tab = MainTab.today
    @State private var path: [Route] = []
    @State private var talk: TalkMode?
    @State private var revealing: DaySlot?
    @State private var detail: BookSticker?
    @State private var onboarding: OnboardingFlow.Step?
    @State private var states = false

    enum Route: Hashable { case book, profile }
    enum MainTab: Hashable { case today, previously }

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
        let firstDay = ["firstday", "emptybook"].contains(Self.screen ?? "")
        _store = State(initialValue: GushStore(firstDay: firstDay))
    }

    var body: some View {
        TabView(selection: $tab) {
            Tab("Today", systemImage: "square.stack", value: MainTab.today) { home }
            Tab("Previously", systemImage: "clock.arrow.circlepath", value: MainTab.previously) {
                PreviouslyScreen(onRecord: { talk = .talk })
            }
        }
        .preferredColorScheme(tab == .previously || !path.isEmpty ? .dark : surface.colorScheme(matColor: matColor))
        .tint(Gush.orange)
        .environment(store)
        .environment(recordings)
        .fullScreenCover(item: $talk) { mode in
            TalkScreen(micOff: mode == .micOff, startKeeping: mode == .keep, isPreview: mode != .talk)
                .environment(store)
                .environment(recordings)
                .preferredColorScheme(.dark)
        }
        .fullScreenCover(item: $revealing) { slot in
            RevealScreen(slot: slot) {
                revealing = nil
                withAnimation(.spring(duration: 0.5, bounce: 0.4).delay(0.35)) { store.open(slot.id) }
            }
            .preferredColorScheme(.dark)
        }
        .sheet(item: $detail) { sticker in
            StickerDetail(sticker: sticker)
                .presentationBackground(Gush.page)
                .preferredColorScheme(.dark)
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
            .preferredColorScheme(.dark)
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
                onOpen: { revealing = $0 },
                onSticker: { slot in detail = BookSticker(kind: slot.kind, time: Self.time(slot), said: slot.said) },
                onBook: { path.append(.book) },
                onProfile: { path.append(.profile) }
            )
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .book:
                    StickerBook(onTalk: {
                        path.removeAll()
                        talk = .talk
                    })
                case .profile:
                    ProfileScreen(onReplayOnboarding: { onboarding = .name }, onStates: { states = true })
                }
            }
        }
    }

    /** Open one screen or state by name (the states gallery and `-screen`). */
    private func open(_ name: String) {
        switch name {
        case "talk": talk = .previewTalk
        case "previously": tab = .previously
        case "micoff": talk = .micOff
        case "keep": talk = .keep
        case "reveal": revealing = store.slots.first { $0.state == .ready } ?? store.slots[0]
        case "book", "emptybook": path = [.book]
        case "detail": detail = GushStore.sampleBook[1].stickers[2]
        case "profile": path = [.profile]
        case "states": states = true
        case "onboarding": onboarding = .name
        case "nudge-times": onboarding = .nudges
        case "paywall", "timeline", "trial": onboarding = .paywall
        case "sunday": onboarding = .surface
        case "youre-in": onboarding = .done
        case "home", "firstday": break
        default:
            if let step = OnboardingFlow.Step.allCases.first(where: { "\($0)" == name }) { onboarding = step }
        }
    }

    private static func time(_ slot: DaySlot) -> String {
        if case let .open(at) = slot.state { return at }
        return ""
    }
}

extension OnboardingFlow.Step: Identifiable {
    var id: Int { rawValue }
}
