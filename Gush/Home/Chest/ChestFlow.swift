import SwiftUI

/// The sky stays behind the backing paper until the sticker comes free.
struct ChestFlow: View {
    let origin: CGPoint
    let finish: () -> Void
    @Environment(GushStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @State private var motion: ChestMotion
    @State private var lastFrame: Double?
    @State private var rig: TickFlowRig?
    @State private var reward: DaySlot?
    @State private var lifted = false

    init(origin: CGPoint, reduced: Bool, finish: @escaping () -> Void) {
        self.origin = origin
        self.finish = finish
        _motion = State(initialValue: ChestMotion(reduced: reduced))
    }

    var body: some View {
        ZStack {
            sky
                .opacity(lifted ? 0 : 1)
                .animation(.easeOut(duration: 0.3), value: lifted)
            if let reward {
                RevealScreen(slot: reward, chestEntrance: ChestCardEntrance(pose: motion.pose, reduced: motion.reduced),
                             onLift: { lifted = true }) { center, width in
                    await store.stick(reward.id, at: center, width: width)
                } onDone: {
                    finish()
                }
                .allowsHitTesting(motion.phase == .ready)
                .accessibilityHidden(motion.phase != .ready)
            } else {
                controls
            }
        }
        .accessibilityAction(.escape) { dismiss() }
        .onAppear {
            rig = TickFlowRig(chestOnly: true)
            if scenePhase == .active { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
        }
        .onChange(of: scenePhase) {
            lastFrame = nil
            if scenePhase != .active { rig?.silence() }
        }
        .onDisappear { rig?.silence() }
    }

    private var sky: some View {
        GeometryReader { geometry in
            let frame = geometry.frame(in: .global)
            let scene = ChestScene(motion: motion,
                                   origin: CGPoint(x: origin.x - frame.minX, y: origin.y - frame.minY))
            TimelineView(.animation(paused: scenePhase != .active || motion.phase == .ready)) { timeline in
                Canvas { context, size in scene.draw(context, size: size) }
                    .onChange(of: timeline.date) { tick() }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var controls: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let slots = store.waiting
            let ready = slots.first { ($0.until ?? .distantFuture) <= timeline.date }
            let wait = slots.first.map { StickerWaitState(slot: $0, now: timeline.date) }
            let hint = ready != nil ? "Tap to open!" : wait?.status ?? "Record a moment to earn a sticker"
            let bob = motion.reduced ? 0 : sin(motion.ambient * 3)
            Button {
                guard motion.phase == .idle else { return }
                guard let ready else {
                    dismiss()
                    return
                }
                reward = ready
                store.opening = ready.id
                play(motion.tap())
            } label: {
                Text(hint)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(SealColour.chestInk.color)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .opacity(motion.pose.hint * (0.86 + 0.14 * bob))
                    .offset(y: (1 - motion.pose.hint) * 14 + bob * 3.5)
                    .padding(.bottom, 56)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(ready == nil ? hint : "Open chest")
            .accessibilityHint(ready == nil ? "Returns to Home" : "Reveals your sticker")
            .accessibilityIdentifier("chestFlow")
            .task(id: ready?.kind) {
                if let ready { await StickerArt.shared.prepare(ready.kind) }
            }
        }
    }

    private func dismiss() {
        guard !lifted else { return }
        if let reward, store.opening == reward.id { store.opening = nil }
        finish()
    }

    private func tick() {
        guard scenePhase == .active, motion.phase != .ready else { return }
        let now = CACurrentMediaTime()
        let dt = now - (lastFrame ?? now)
        lastFrame = now
        play(motion.advance(seconds: dt))
    }

    private func play(_ cue: ChestMotion.Cue?) {
        guard let cue, scenePhase == .active else { return }
        func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
            UIImpactFeedbackGenerator(style: style).impactOccurred()
        }
        switch cue {
        case .land:
            rig?.play("sfx_chest_land", volume: 0.56, rate: 1)
            impact(.medium)
        case .hop(let pair):
            rig?.play("sfx_chest_glow", volume: pair == 0 ? 0.46 : 0.29, rate: pair.isMultiple(of: 2) ? 1 : 1.1892)
            impact(.light)
        case .reply(let pair):
            rig?.play("sfx_chest_answer", volume: pair == 0 ? 0.39 : 0.25, rate: 1)
            UISelectionFeedbackGenerator().selectionChanged()
        case .unlock:
            rig?.silence()
            rig?.play("sfx_seal_lock", volume: 0.34, rate: 1.18)
            impact(.rigid)
        case .reveal:
            rig?.play("sfx_chest_reveal", volume: 0.65, rate: 1)
        }
    }
}
