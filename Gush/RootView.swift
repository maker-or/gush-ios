import SwiftUI
import UIKit

/**
 * How the screens hang together. Home is the root; pinching it together zooms out to your life;
 * your profile slides in from the side; talking and the welcome cover the whole screen. Opening a
 * sticker is drawn over home, which shows through as it's peeled, so it can be stuck down there. The welcome shows on first launch. "every screen and state" (in profile) jumps anywhere.
 *
 * Launching with `-screen <name>` opens one screen straight away (for screenshots): home,
 * firstday, spread, waiting, ready, ticking (ready in 6 seconds), talk, micoff, keep, jump, reveal, life, life-moment, profile, states, or onboarding,
 * packs (the sticker wrapper concept), intro, nudges, nudge-times, moment, icon, paywall, youre-in.
 * Add `-reveal-slot <id>` to `-screen reveal` to preview a specific sticker from today's sheet.
 */
struct RootView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.calendar) private var calendar
    @State private var store: GushStore
    @State private var recordings: RecordingLibrary
    @State private var path: [Route] = []
    @State private var talk: TalkMode?
    @State private var revealing: DaySlot?
    @State private var onboarding: OnboardingFlow.Step?
    @State private var paywall = false
    @State private var trayVisible = false
    @State private var homeMomentID: Int?
    @State private var pendingJump: JumpReward?
    @State private var landingJump = false
    @State private var jumpTarget: JumpLanding?
    /** the last gem to land; Home has that gem from then on, while its sparks finish over the top */
    @State private var jumpImpact: JumpImpact?
    @State private var jumpLanded = false
    /** the states gallery's practice gems, which show on the ticket but are never saved */
    @State private var previewGems: PreviewGems?
    #if DEBUG
    @State private var publishedFixtureID: UUID?
    #endif
    @State private var states = false
    @State private var goldenTicketDemo = false
    @State private var life = false
    /** the very first welcome: drawn over home from the first frame, not slid up as a sheet */
    @State private var firstRun: Bool
    private let resumeWelcomeID: Int?

    enum Route: Hashable { case profile }

    private enum WelcomeAction: Equatable {
        case reveal(Int)
        case showPlans(Int)
    }

    enum TalkMode: String, Identifiable {
        case talk, previewTalk, micOff, keep
        var id: String { rawValue }
    }

    private static let screen: String? = {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-screen"), i + 1 < args.count else { return nil }
        return args[i + 1]
    }()

    private static var profileDefaults: UserDefaults {
        #if DEBUG
        let args = ProcessInfo.processInfo.arguments
        if let index = args.firstIndex(of: "-test-profile"),
           let key = args.dropFirst(index + 1).first.flatMap(UUID.init(uuidString:)),
           let defaults = UserDefaults(suiteName: "gush.profile-ui.\(key)") {
            return defaults
        }
        #endif
        return .standard
    }

    #if DEBUG
    private static let messagesPublishFixtureID: UUID? = {
        let args = ProcessInfo.processInfo.arguments
        guard args.contains("-test-journal"), let flag = args.firstIndex(of: "-test-messages-publish") else { return nil }
        return args.dropFirst(flag + 1).first.flatMap(UUID.init(uuidString:))
    }()
    #endif

    init() {
        let previewSamples = Self.screen.map { !["firstday", "onboarding", "moment"].contains($0) } ?? false
        let waitingFor: [TimeInterval] = switch Self.screen {
        case "waiting": [82, 116]
        case "ready": [-600]
        case "queue": [-60, 120]
        case "ticking": [6]
        default: []
        }
        let directory = ProcessInfo.processInfo.arguments.contains("-test-journal")
            ? FileManager.default.temporaryDirectory.appending(path: "gush-tests-\(UUID().uuidString)", directoryHint: .isDirectory)
            : RecordingLibrary.defaultDirectory
        let store = GushStore(previewSamples: previewSamples, showcase: Self.screen == "stickers",
                              waitingFor: waitingFor, directory: directory, profileDefaults: Self.profileDefaults)
        #if DEBUG
        if let id = Self.messagesPublishFixtureID { store.seedMessagesPublishFixture(id: id) }
        #endif
        _store = State(initialValue: store)
        _recordings = State(initialValue: RecordingLibrary(directory: directory))
        resumeWelcomeID = Self.screen == nil ? store.unplacedWelcomeSticker?.id : nil
        // the welcome is already on screen at the first frame, straight on from the launch screen
        _firstRun = State(initialValue: Self.screen == "onboarding" || (Self.screen == nil && !store.onboarded))
    }

    var body: some View {
        ZStack {
            home
                .scaleEffect(life ? 0.45 : 1)
                .opacity(life ? 0 : 1)
                .allowsHitTesting(!life && (!landingJump || jumpLanded))
            if life {
                LifeScreen(onToday: { withAnimation(zoom) { life = false } }, showMoment: Self.screen == "life-moment")
                    .transition(.scale(scale: 1.8).combined(with: .opacity))
                    .zIndex(1)
            }
        }
        .sensoryFeedback(.impact(weight: .medium), trigger: life)
        .overlay {
            if let slot = revealing {
                RevealScreen(slot: slot, allowsReplay: Self.screen == "reveal") { center, width in
                    // home takes it exactly where it's lying, so nothing moves
                    var still = Transaction()
                    still.disablesAnimations = true
                    withTransaction(still) { store.stick(slot.id, at: center, width: width) }
                } onDone: {
                    withAnimation(.timingCurve(0.23, 1, 0.32, 1, duration: 0.25)) { revealing = nil }
                }
                .transition(.opacity)
                .monitored("Peel", operation: "ui.peel")
            }
        }
        .overlay {
            if firstRun {
                OnboardingFlow(startAt: resumeWelcomeID == nil ? .name : .icon,
                               starterStickerID: resumeWelcomeID, onDone: finishOnboarding)
                .environment(store)
                .environment(recordings)
                .transition(.opacity)
            }
        }
        .overlay {
            if Self.screen == "export" { StickerExport() }
        }
        #if DEBUG
        .overlay(alignment: .bottomLeading) {
            if let publishedFixtureID {
                Text(publishedFixtureID.uuidString)
                    .font(.caption2)
                    .accessibilityIdentifier("publishedMessagesFixture")
                    .allowsHitTesting(false)
            }
        }
        #endif
        .overlay {
            if let pendingJump, landingJump {
                GeometryReader { geometry in
                    let origin = geometry.frame(in: .global).origin
                    let landing = jumpTarget.map {
                        JumpLanding(rect: $0.rect.offsetBy(dx: -origin.x, dy: -origin.y), cut: $0.cut,
                                    completesGoal: $0.completesGoal, day: $0.day, receives: $0.receives)
                    }
                    JumpSequence(reward: pendingJump, landing: landing, onContact: landJump, onFinished: finishJump)
                }
                .ignoresSafeArea()
            } else if let pendingJump {
                // Keep the recorder's loader visible under the cover as it dismisses.
                JumpLoadingScreen(startedAt: pendingJump.loadingStarted)
            }
        }
        .tint(Gush.accent)
        .environment(store)
        .environment(recordings)
        .fullScreenCover(item: $talk, onDismiss: { landingJump = pendingJump != nil }) { mode in
            TalkScreen(
                micOff: mode == .micOff,
                startKeeping: mode == .keep,
                isPreview: mode != .talk,
                onJumpSaved: { reward in
                    pendingJump = reward
                    // a real jump: practice gems shouldn't make its day look further along than it is
                    if reward.slotID != nil { previewGems = nil }
                }
            )
                .environment(store)
                .environment(recordings)
        }
        .fullScreenCover(item: $onboarding) { step in
            OnboardingFlow(startAt: step, startAtNudgeTimes: Self.screen == "nudge-times", onDone: finishOnboarding)
                .environment(store)
                .environment(recordings)
        }
        .sheet(isPresented: $paywall) {
            Paywall(onClose: { paywall = false }, onNext: { paywall = false })
                .environment(store)
                .presentationDetents([.fraction(0.84), .large])
                .presentationDragIndicator(.visible)
                .presentationBackground(OnboardingPaper.color)
        }
        .fullScreenCover(isPresented: $goldenTicketDemo) {
            GoldenTicketDemo()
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
        }
        .task { store.resumeGeneration(using: recordings) }
        .task(id: store.messagesStickers.map(\.id)) { await publishMessagesStickers() }
        .task(id: welcomeAction) { await presentNextWelcomeAction() }
        .alert("Saved moments", isPresented: Binding(
            get: { store.saveError != nil }, set: { if !$0 { store.saveError = nil } }
        )) {
            Button("OK", role: .cancel) { store.saveError = nil }
        } message: {
            Text(store.saveError ?? "")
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
                picked: $homeMomentID,
                onTalk: {
                    if jumpLanded { finishJump() }
                    talk = .talk
                },
                onProfile: { path.append(.profile) },
                onZoomOut: { withAnimation(zoom) { life = true } },
                isFront: isHomeInFront,
                onOpen: reveal,
                onTrayVisibility: { trayVisible = $0 },
                pendingJump: jumpLanded ? nil : pendingJump,
                previewGems: previewGems,
                jumpImpact: jumpImpact,
                onJumpTarget: { jumpTarget = $0 }
            )
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .profile:
                    ProfileScreen(onReplayOnboarding: { onboarding = .name }, onStates: { states = true })
                }
            }
        }
    }

    private func landJump(_ impact: JumpImpact) {
        if let pendingJump, pendingJump.slotID == nil {
            if let gems = previewGems, calendar.isDate(gems.day, inSameDayAs: impact.day) {
                previewGems?.count = gems.count + 1
            } else {
                previewGems = PreviewGems(day: impact.day, count: 1)
            }
        }
        jumpLanded = true
        jumpImpact = impact
    }

    private func finishJump() {
        pendingJump = nil
        landingJump = false
        jumpLanded = false
    }

    private var isHomeInFront: Bool {
        talk == nil && revealing == nil && onboarding == nil && !states && !goldenTicketDemo && !life && !firstRun && !trayVisible && !paywall && path.isEmpty
    }

    private var welcomeAction: WelcomeAction? {
        guard isHomeInFront, pendingJump == nil, homeMomentID == nil, scenePhase == .active, store.saveError == nil,
              let id = store.welcomeRevealID, let slot = store.welcomeSticker(id: id) else { return nil }
        if slot.isOpen { return .showPlans(id) }
        if let until = slot.until, until <= .now { return .reveal(id) }
        return nil
    }

    private func finishOnboarding(firstStickerID: Int?) {
        if firstRun || Self.screen == nil || firstStickerID != nil { store.finishWelcome(reveal: firstStickerID) }
        withAnimation(.smooth(duration: 0.35)) {
            firstRun = false
            onboarding = nil
            path.removeAll()
        }
    }

    private func presentNextWelcomeAction() async {
        switch welcomeAction {
        case let .reveal(id):
            if let sticker = store.welcomeSticker(id: id) { reveal(sticker) }
        case let .showPlans(id):
            // Reveal stays above Home for two beats after handoff; wait for its final fade, too.
            do { try await Task.sleep(for: .milliseconds(280)) } catch { return }
            guard welcomeAction == .showPlans(id) else { return }
            paywall = true
            store.didShowWelcomePaywall(for: id)
        case nil:
            break
        }
    }

    private func publishMessagesStickers() async {
        let args = ProcessInfo.processInfo.arguments
        guard let directory = MessagesStickerLibrary.directory else { return }
        #if DEBUG
        if args.contains("-test-messages-render") {
            // Smoke-test every renderer without writing sample art to the real Messages tray.
            let fixtures = GushStore.showcaseSlots.enumerated().map { index, slot in
                MessagesStickerSource(id: UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, UInt8(index))), kind: slot.kind)
            }
            await MessagesStickerPublisher.publish(fixtures, to: directory.deletingLastPathComponent()
                .appending(path: "MessagesStickerExportTest", directoryHint: .isDirectory))
            return
        }
        #endif
        if args.contains("-test-journal") {
            #if DEBUG
            if let id = Self.messagesPublishFixtureID, store.messagesStickers.contains(where: { $0.id == id }) {
                let isolated = directory.deletingLastPathComponent()
                    .appending(path: "MessagesStickerPublishTest", directoryHint: .isDirectory)
                await MessagesStickerPublisher.publish(store.messagesStickers, to: isolated)
                let png = MessagesStickerLibrary.imageURL(for: id, in: isolated)
                if UIImage(contentsOfFile: png.path)?.cgImage != nil { publishedFixtureID = id }
            }
            #endif
            return
        }
        await MessagesStickerPublisher.publish(store.messagesStickers, to: directory)
    }

    private var zoom: Animation { .spring(duration: 0.5, bounce: 0.15) }

    /** Open a sticker over home: it's off the countdown (and the pile) until it's stuck down. */
    private func reveal(_ slot: DaySlot) {
        guard revealing == nil else { return }
        store.opening = slot.id
        withAnimation(.timingCurve(0.23, 1, 0.32, 1, duration: 0.3)) { revealing = slot }
    }

    /** Open one screen or state by name (the states gallery and `-screen`). */
    private func open(_ name: String) {
        switch name {
        case "talk": talk = .previewTalk
        case "micoff": talk = .micOff
        case "keep": talk = .keep
        case "jump":
            Task {
                // Give the simulator launch screen time to clear before the visual fixture plays.
                do { try await Task.sleep(for: .seconds(1.5)) } catch { return }
                pendingJump = JumpReward(slotID: nil, loadingStarted: .now)
                landingJump = true
            }
        case "reveal":
            let slotID = UserDefaults.standard.string(forKey: "reveal-slot").flatMap(Int.init)
            reveal(store.slots.first { $0.id == slotID } ?? store.slots.first ?? GushStore.midDaySlots[0])
        case "profile": path = [.profile]
        case "life", "life-moment": life = true
        case "states": states = true
        case "golden-ticket": goldenTicketDemo = true
        case "onboarding": break // shown as the first-run welcome
        case "nudge-times": onboarding = .nudges
        case "paywall", "timeline", "trial": paywall = true
        case "youre-in": onboarding = .done
        case "home": path.removeAll()
        case "firstday", "stickers", "spread", "export", "waiting", "ready", "queue", "ticking": break
        default:
            if let step = OnboardingFlow.Step.allCases.first(where: { "\($0)" == name }) { onboarding = step }
        }
    }
}

extension OnboardingFlow.Step: Identifiable {
    var id: Int { rawValue }
}
