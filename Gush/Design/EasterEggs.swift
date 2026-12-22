import AVFoundation
import SwiftUI

/*
 * Small surprises hidden on things that are already there. None is explained, none is needed, and
 * each answers what a thumb would try anyway: run along the day bar, press the flame, shake the
 * chest, hold a day, flick your name, poke the icon. With Reduce Motion they stay still.
 */

/** Their sounds, loaded the first time one's found and put to rest soon after. */
@MainActor
enum EggSounds {
    private static let rig = TickFlowRig(only: ["sfx_note", "sfx_chest_knock"])
    private static var rest: Task<Void, Never>?

    static func play(_ sound: String, volume: Double, rate: Double = 1) {
        let session = AVAudioSession.sharedInstance()
        // never cut off someone's music for a joke
        if session.category == .soloAmbient { try? session.setCategory(.ambient, options: .mixWithOthers) }
        rig.play(sound, volume: volume, rate: rate)
        rest?.cancel()
        rest = Task {
            do { try await Task.sleep(for: .seconds(4)) } catch { return }
            rig.pause()
        }
    }

    /// The day bar's notes, up an E major chord: the key the bolt lands in.
    static func note(_ index: Int, volume: Double = 0.5) {
        let chord = [1, 1.25, 1.5, 2]
        play("sfx_note", volume: volume, rate: chord[min(index, chord.count - 1)])
    }
}

enum Egg {
    /// `-egg bar`, `flame`, `chest`, `day`, `name` or `icon` plays one by itself, to look at it on the simulator.
    static func demo(_ name: String) -> Bool {
        #if DEBUG
        UserDefaults.standard.string(forKey: "egg") == name
        #else
        false
        #endif
    }
}

// MARK: - Shaking the phone

extension Notification.Name {
    static let phoneShaken = Notification.Name("phoneShaken")
}

extension UIWindow {
    override open func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        super.motionEnded(motion, with: event)
        if motion == .motionShake { NotificationCenter.default.post(name: .phoneShaken, object: nil) }
    }
}

/** The chest, shaken like a present: something knocks about inside. Empty, it only rocks. */
struct Rattle: ViewModifier {
    let isFull: Bool
    let isActive: Bool
    @State private var shakes = 0
    /** each shake soon after the last is harder */
    @State private var strength = 1.0
    @State private var last = Date.distantPast
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Pose {
        var angle = 0.0
        var lift = 0.0
    }

    func body(content: Content) -> some View {
        content
            .keyframeAnimator(initialValue: Pose(), trigger: shakes) { [strength] chest, pose in
                chest.rotationEffect(.degrees(pose.angle * strength), anchor: .bottom).offset(y: -pose.lift * strength)
            } keyframes: { _ in
                KeyframeTrack(\.angle) {
                    CubicKeyframe(-13, duration: 0.07)
                    CubicKeyframe(13, duration: 0.10)
                    CubicKeyframe(-11, duration: 0.10)
                    CubicKeyframe(8, duration: 0.10)
                    CubicKeyframe(-4, duration: 0.10)
                    SpringKeyframe(0, duration: 0.3)
                }
                KeyframeTrack(\.lift) {
                    CubicKeyframe(5, duration: 0.09)
                    CubicKeyframe(0, duration: 0.09)
                    CubicKeyframe(4, duration: 0.09)
                    CubicKeyframe(0, duration: 0.09)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .phoneShaken)) { _ in shake() }
            .task {
                guard Egg.demo("chest") else { return }
                try? await Task.sleep(for: .seconds(3))
                for _ in 0..<3 {
                    shake()
                    try? await Task.sleep(for: .seconds(0.9))
                }
            }
    }

    private func shake() {
        let now = Date.now
        guard isActive, now.timeIntervalSince(last) > 0.4 else { return }
        strength = !isFull ? 0.45 : now.timeIntervalSince(last) < 2.5 ? min(1.8, strength + 0.3) : 1
        last = now
        if !reduceMotion { shakes += 1 }
        let hard = strength
        Task {
            // the same few knocks whatever is inside, so it gives nothing away
            for (rate, gap) in isFull ? [(1.5, 0.11), (1.2, 0.09), (1.7, 0.13), (1.35, 0)] : [(0.8, 0)] {
                EggSounds.play("sfx_chest_knock", volume: min(0.7, 0.32 * hard), rate: rate)
                UIImpactFeedbackGenerator(style: .rigid).impactOccurred(intensity: min(1, 0.5 * hard))
                try? await Task.sleep(for: .seconds(gap))
            }
        }
    }
}

// MARK: - The flame

/** Press the streak's flame and it flares; the longer it's held, the bigger the burst when it's let go. */
struct Stoked: ViewModifier {
    /** a flourish on the day bar sets it off too */
    var flare = 0
    @State private var pressed: Date?
    @State private var burst: (at: Date, heat: Double)?
    @State private var crackle: Task<Void, Never>?
    @GestureState private var touching = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /** seconds of holding to its biggest */
    private static let most = 1.8
    private static let embers = [Color(red: 0.95, green: 0.32, blue: 0.04), Color(red: 0.96, green: 0.72, blue: 0.48),
                                 Color(red: 0.99, green: 0.68, blue: 0.74)]

    func body(content: Content) -> some View {
        TimelineView(.animation(paused: pressed == nil && burst == nil)) { timeline in
            let now = timeline.date
            let since = burst.map { now.timeIntervalSince($0.at) } ?? 0
            let heat = pressed.map { Self.heat(now.timeIntervalSince($0)) }
                ?? burst.map { $0.heat * exp(-since * 7) * cos(since * 16) } ?? 0
            let shake = sin(now.timeIntervalSinceReferenceDate * 42) * 6 * max(0, heat)
            content
                .scaleEffect(x: 1 + 0.45 * heat, y: 1 + 0.8 * heat, anchor: .bottom)
                .rotationEffect(.degrees(shake), anchor: .bottom)
                .overlay {
                    if let burst {
                        Canvas { g, size in Self.throwEmbers(g, size: size, since: since, heat: burst.heat) }
                            .frame(width: 260, height: 260)
                            .allowsHitTesting(false)
                    }
                }
        }
        .contentShape(.rect.inset(by: -8))
        .gesture(DragGesture(minimumDistance: 0)
            .updating($touching) { _, touching, _ in touching = true }
            .onChanged { _ in if pressed == nil { press() } })
        .onChange(of: touching) { if !touching { letGo() } }
        .onChange(of: flare) { throwBurst(0.75) }
        .onDisappear { crackle?.cancel() }
        .task {
            guard Egg.demo("flame") else { return }
            try? await Task.sleep(for: .seconds(3))
            press()
            try? await Task.sleep(for: .seconds(2))
            letGo()
        }
    }

    /// Even a quick poke does something.
    private static func heat(_ held: Double) -> Double { 1 - 0.82 * pow(1 - min(1, held / most), 2) }

    private func press() {
        guard !reduceMotion else { return }
        burst = nil
        pressed = .now
        crackle?.cancel()
        crackle = Task {
            while !Task.isCancelled, let pressed {
                let heat = Self.heat(Date.now.timeIntervalSince(pressed))
                UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.25 + 0.6 * heat)
                do { try await Task.sleep(for: .seconds(0.13)) } catch { return }
            }
        }
    }

    private func letGo() {
        guard let held = pressed else { return }
        pressed = nil
        crackle?.cancel()
        throwBurst(Self.heat(Date.now.timeIntervalSince(held)))
    }

    private func throwBurst(_ heat: Double) {
        guard !reduceMotion else { return }
        UIImpactFeedbackGenerator(style: heat > 0.7 ? .heavy : .light).impactOccurred()
        let at = Date.now
        burst = (at, heat)
        Task {
            try? await Task.sleep(for: .seconds(1.4))
            if burst?.at == at { burst = nil }
        }
    }

    private static func throwEmbers(_ g: GraphicsContext, size: CGSize, since t: Double, heat: Double) {
        for i in 0..<Int(4 + 26 * heat) {
            let n = Double(i)
            let life = 0.6 + 0.7 * CM.hash(n, 1)
            guard t < life else { continue }
            let angle = -Double.pi / 2 + (CM.hash(n, 2) - 0.5) * 3.4
            let speed = (60 + 190 * CM.hash(n, 3)) * (0.5 + 0.7 * heat)
            let drag = (1 - exp(-t * 3)) / 3
            let at = CGPoint(x: size.width / 2 + cos(angle) * speed * drag + sin(t * 9 + n) * 3,
                             y: size.height / 2 - 12 + sin(angle) * speed * drag + 90 * t * t)
            let r = (1.6 + 2.6 * CM.hash(n, 4)) * (1 - t / life)
            g.fill(Path(ellipseIn: CGRect(x: at.x - r, y: at.y - r, width: r * 2, height: r * 2)),
                   with: .color(embers[i % embers.count]))
        }
    }
}

// MARK: - Your name

/** Flick it sideways and it spins, more times the harder it's flicked. A really good one is celebrated. */
struct Spinnable: ViewModifier {
    var onGreatSpin: () -> Void = {}
    @State private var angle = 0.0
    @State private var from: Double?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .rotation3DEffect(.degrees(angle), axis: (0, 1, 0), perspective: 0.35)
            .contentShape(.rect)
            .simultaneousGesture(DragGesture(minimumDistance: 10)
                .onChanged { drag in
                    // up and down is the list scrolling
                    guard !reduceMotion, from != nil || abs(drag.translation.width) > abs(drag.translation.height) else { return }
                    let start = from ?? angle
                    from = start
                    angle = start + drag.translation.width * 0.7
                }
                .onEnded { drag in
                    guard from != nil else { return }
                    from = nil
                    spin(drag.velocity.width)
                })
            .task {
                guard Egg.demo("name") else { return }
                try? await Task.sleep(for: .seconds(3))
                spin(2600)
            }
    }

    private func spin(_ velocity: Double) {
        let turns = min(6, (abs(velocity) / 450).rounded(.down))
        // always comes to rest facing you
        let rest = ((angle / 360).rounded() + (velocity < 0 ? -turns : turns)) * 360
        let seconds = 0.6 + 0.28 * turns
        withAnimation(.spring(duration: seconds, bounce: turns > 0 ? 0.12 : 0.35)) { angle = rest }
        guard turns > 0 else { return }
        Task {
            // a tick for each turn, slowing with it
            for turn in 0..<Int(turns) {
                UIImpactFeedbackGenerator(style: .light).impactOccurred(intensity: 1 - 0.1 * Double(turn))
                try? await Task.sleep(for: .seconds(seconds / turns * (0.4 + 0.25 * Double(turn))))
            }
            if turns >= 5 {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                onGreatSpin()
            }
        }
    }
}

// MARK: - The app icon

/** Poke it and it wobbles; keep poking and it wobbles more. */
struct Wobble: ViewModifier {
    @State private var pokes = 0
    @State private var strength = 1.0
    @State private var last = Date.distantPast
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .keyframeAnimator(initialValue: 0.0, trigger: pokes) { [strength] icon, squash in
                icon.scaleEffect(x: 1 + squash * strength, y: 1 - squash * strength)
            } keyframes: { _ in
                CubicKeyframe(0.13, duration: 0.09)
                CubicKeyframe(-0.11, duration: 0.13)
                CubicKeyframe(0.08, duration: 0.13)
                CubicKeyframe(-0.05, duration: 0.13)
                CubicKeyframe(0.025, duration: 0.13)
                CubicKeyframe(0, duration: 0.14)
            }
            .onTapGesture { poke() }
            .task {
                guard Egg.demo("icon") else { return }
                try? await Task.sleep(for: .seconds(3))
                for _ in 0..<4 {
                    poke()
                    try? await Task.sleep(for: .seconds(0.5))
                }
            }
    }

    private func poke() {
        guard !reduceMotion else { return }
        strength = Date.now.timeIntervalSince(last) < 1 ? min(2, strength + 0.25) : 1
        last = .now
        pokes += 1
        UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: min(1, 0.5 * strength))
    }
}
