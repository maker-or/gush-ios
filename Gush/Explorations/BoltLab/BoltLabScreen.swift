#if DEBUG
import SwiftUI

/**
 * The bolt lab: holding Continue and what letting go does, on its own, to slow down, scrub and step through. It
 * plays the app's own pieces (`BoltReturnView` and `DayBar` on the real Home), so what you see here
 * is exactly what ships. The beats are set in `BoltBeats`.
 * Launch argument `-screen bolt-lab`, or Profile. Debug builds only.
 */
struct BoltLabScreen: View {
    let onClose: () -> Void
    @State private var model = BoltLabModel()
    @State private var store = GushStore(previewSamples: true, waitingFor: [7140],
                                         directory: FileManager.default.temporaryDirectory.appending(path: "gush-bolt-lab"))
    /** the screen at its real size, with the controls out of the way */
    @State private var fullSize = false

    var body: some View {
        GeometryReader { geo in
            let insets = geo.safeAreaInsets
            let screen = CGSize(width: geo.size.width + insets.leading + insets.trailing,
                                height: geo.size.height + insets.top + insets.bottom)
            let scale = fullSize ? 1 : 0.66
            ZStack(alignment: .top) {
                Color(white: 0.88)
                HomeScreen(picked: .constant(nil), showingChest: .constant(false),
                           bolt: model.bolt, previewDay: (model.talk, model.goal))
                    .environment(store)
                    .safeAreaPadding(insets)
                    .frame(width: screen.width, height: screen.height)
                    .background(HomeScreen.page)
                    .clipShape(.rect(cornerRadius: fullSize ? 0 : 54))
                    .allowsHitTesting(false)
                    .overlay {
                        // hold the picture's Continue, and let go. At full size, a tap above the
                        // button brings the controls back.
                        Color.clear.contentShape(.rect).gesture(DragGesture(minimumDistance: 0)
                            .onChanged { touch in
                                if touch.startLocation.y >= model.bolt.button.minY - 30 { model.press(x: touch.location.x) }
                            }
                            .onEnded { touch in
                                if touch.startLocation.y >= model.bolt.button.minY - 30 {
                                    model.letGo()
                                } else if fullSize {
                                    withAnimation(.smooth(duration: 0.3)) { fullSize = false }
                                }
                            })
                    }
                    .scaleEffect(scale, anchor: .top)
                    .offset(y: fullSize ? 0 : insets.top + 4)
                    .accessibilityHidden(!fullSize)
                    .accessibilityAction(named: "Show the controls") { fullSize = false }
                if !fullSize {
                    controls
                        .padding(.horizontal, 12)
                        .padding(.bottom, max(8, insets.bottom - 12))
                        .frame(maxHeight: .infinity, alignment: .bottom)
                }
            }
            .frame(width: screen.width, height: screen.height)
            .ignoresSafeArea()
            .onAppear { model.place(button: CGRect(x: 28, y: screen.height - insets.bottom - 12 - 56,
                                                   width: screen.width - 56, height: 56)) }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onDisappear { model.stop() }
        .accessibilityAction(.escape, onClose)
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(model.beat.name).font(.system(size: 17, weight: .bold))
                Text(model.beat.what).font(.system(size: 13)).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.7)
                Spacer(minLength: 4)
                Text(String(format: "%.2fs", model.t)).font(.system(size: 13, weight: .semibold)).monospacedDigit()
            }
            Slider(value: Binding(get: { model.t }, set: { model.scrub(to: $0) }), in: -model.lead...BoltBeats.total)
                .tint(ARGB.ink.color)
                .accessibilityLabel("Time")
            HStack(spacing: 6) {
                LabPill(model.playing ? "Pause" : "Play", on: true) { model.togglePlay() }
                LabPill("Replay") { model.replay() }
                LabPill("− frame") { model.step(-1) }
                LabPill("+ frame") { model.step(1) }
            }
            HStack(spacing: 6) {
                ForEach(BoltLabModel.speeds, id: \.self) { speed in
                    LabPill(speed == 1 ? "1×" : "\(speed.formatted())×", on: model.speed == speed) { model.speed = speed }
                }
            }
            FlowLayout(spacing: 6) {
                LabPill("Talk \(model.talk) of \(model.goal)") { model.nextTalk() }
                LabPill("Holds \(model.held.formatted())s") { model.nextHold() }
                LabPill("Goal \(model.goal)") { model.nextGoal() }
                LabPill("Sound", on: model.output.soundOn) { model.output.soundOn.toggle() }
                LabPill("Haptics", on: model.output.hapticsOn) { model.output.hapticsOn.toggle() }
                LabPill("Full size") {
                    withAnimation(.smooth(duration: 0.3)) { fullSize = true }
                    model.replay()
                }
                LabPill("Close", action: onClose)
            }
        }
        .foregroundStyle(ARGB.ink.color)
        .padding(12)
        .background(.white, in: .rect(cornerRadius: 22))
    }
}

/** Playback for the bolt lab: it drives the app's own `BoltReturn`. */
@Observable
final class BoltLabModel {
    /// Time runs from letting go of Continue; before that it's held by itself, from here…
    var press: Double { -held }
    /// …after the sealed screen on its own for a moment
    var lead: Double { held + 0.3 }
    /// how long it holds itself: short, just full, and longer
    static let holds = [0.4, 0.9, 1.8, 3.3]
    private(set) var held = 1.8
    static let speeds = [1, 0.5, 0.25, 0.1]
    static let frame = 1.0 / 60

    private(set) var bolt: BoltReturn
    private(set) var playing = true
    var speed = 1.0
    private(set) var talk = 2
    private(set) var goal = 4
    let output: LabOutput
    @ObservationIgnored let power: PowerHold
    /// a real finger is on Continue, or has just let go too soon
    private(set) var byHand = false

    @ObservationIgnored private var hold = 0.0
    @ObservationIgnored private lazy var ticker = FrameTicker { [weak self] dt in self?.tick(dt) }

    init(output: (any FeedbackOutput)? = nil) {
        let output = LabOutput(output ?? TickFlowRig())
        self.output = output
        power = PowerHold(output: output)
        bolt = Self.bolt(.zero, output)
    }

    private static func bolt(_ button: CGRect, _ output: LabOutput) -> BoltReturn {
        let bolt = BoltReturn(sealed: Flow.button + 1, tap: ContinueTap(button: button, x: button.midX), output: output)
        bolt.seek(-10)
        bolt.charge = Charge()
        return bolt
    }

    var t: Double { bolt.t }

    var beat: (name: String, what: String) {
        if byHand { return ("Hold", "\(Int((power.charge.power * 100 + power.charge.over * 90).rounded()))% power") }
        return switch t {
        case ..<press: ("Sealed", "before you hold Continue")
        case ..<min(0, press + Charge.fill): ("Build", "lightning fills the button")
        case ..<0: ("Hold", "full, and stronger the longer you hold")
        case ..<BoltBeats.fire: ("Release", "you let go")
        case ..<BoltBeats.hit: ("Fire", "the bolt climbs to the bar")
        case ..<BoltBeats.letGo: ("Hit", "the piece jumps and fills")
        case ..<BoltBeats.gone: ("Leave", "the tail is pulled into the bar")
        default: ("Calm", "the bar stops crackling")
        }
    }

    func place(button: CGRect) {
        if UserDefaults.standard.double(forKey: "boltLabHold") > 0 { held = UserDefaults.standard.double(forKey: "boltLabHold") }
        bolt = Self.bolt(button, output)
        replay()
        ticker.start()
        // `-boltLabAt 0.7` opens it paused at that moment, `-boltLabTap 360` pressed there, `-boltLabHold 3.3` held that long, for screenshots
        if UserDefaults.standard.object(forKey: "boltLabTap") != nil { bolt.tapX = UserDefaults.standard.double(forKey: "boltLabTap") }
        if UserDefaults.standard.object(forKey: "boltLabAt") != nil { scrub(to: UserDefaults.standard.double(forKey: "boltLabAt")) }
    }

    func stop() {
        ticker.stop()
        output.silence()
    }

    /// A finger is on Continue, this far across the screen.
    func press(x: Double) {
        if power.holding, byHand { power.move(x: x) } else {
            power.reset()
            byHand = true
            playing = true
            hold = 0
            bolt.seek(press)
            power.begin(x: x)
        }
        show()
    }

    /// The finger let go: fire, or if that was too soon, drain and wait.
    func letGo() {
        guard byHand, power.release() else { return }
        byHand = false
        show()
        bolt.seek(0)
    }

    /// The bolt draws Continue too: hand it the hold as it stands.
    private func show() {
        bolt.tapX = power.x
        bolt.charge = power.charge
        bolt.refused = power.refused
    }

    func replay() {
        quiet()
        bolt.seek(-lead)
        bolt.charge = Charge()
        hold = 0
        playing = true
    }

    private func quiet() {
        byHand = false
        power.reset()
        bolt.refused = nil
        output.silence()
    }

    func togglePlay() {
        if !playing, t >= BoltBeats.total { replay(); return }
        playing.toggle()
        hold = 0
        if !playing { quiet() }
    }

    /// Scrubbing fires nothing: silence, and jump.
    func scrub(to: Double) {
        playing = false
        hold = 0
        quiet()
        bolt.seek(min(BoltBeats.total, max(-lead, to)))
        bolt.charge = .after(min(t, 0) - press)
    }

    /// One 60th of a second, snapped so stepping back and forth lands on the same frames.
    func step(_ by: Int) { scrub(to: ((t / Self.frame).rounded() + Double(by)) * Self.frame) }

    func nextHold() {
        held = Self.holds[((Self.holds.firstIndex(of: held) ?? 0) + 1) % Self.holds.count]
        replay()
    }

    func nextTalk() {
        talk = talk % goal + 1
        replay()
    }

    func nextGoal() {
        goal = goal == GushStore.dailyTalkGoals.upperBound ? GushStore.dailyTalkGoals.lowerBound : goal + 1
        talk = min(talk, goal)
        replay()
    }

    /// Advance by `dt` real seconds, once per frame; rest a moment at the end, then go again.
    func tick(_ dt: Double) {
        guard playing else { return }
        if hold > 0 {
            hold -= dt
            if hold <= 0 { replay() }
            return
        }
        if byHand {
            power.tick(dt * speed)
            show()
            // let go too soon: once it has shaken its head, back to the loop
            if !power.holding, power.charge.power == 0, power.refused == nil { replay() }
            return
        }
        bolt.tick(dt * speed)
        if t < 0, t >= press {
            if !power.holding { power.begin(x: bolt.tapX, after: t - press) }
            power.tick(dt * speed)
            show()
        } else if t >= 0, power.holding {
            _ = power.release()
        }
        if bolt.finished { hold = 1.2 }
    }
}

/** The real speaker and Taptic Engine, each with a switch. */
@Observable
final class LabOutput: FeedbackOutput {
    var soundOn = true { didSet { if !soundOn { output.silence() } } }
    var hapticsOn = true
    @ObservationIgnored private let output: any FeedbackOutput

    init(_ output: any FeedbackOutput) { self.output = output }

    func play(_ sound: String, volume: Double, rate: Double) { if soundOn { output.play(sound, volume: volume, rate: rate) } }
    func loop(_ key: String, sound: String, on: Bool, volume: Double, rate: Double) {
        output.loop(key, sound: sound, on: on && soundOn, volume: volume, rate: rate)
    }
    func haptic(_ cue: HapticCue) { if hapticsOn { output.haptic(cue) } }
    func rumble(_ level: (intensity: Float, sharpness: Float)?) { output.rumble(hapticsOn ? level : nil) }
    func silence() { output.silence() }
}

/** A lab control: ink outline, filled when on. */
struct LabPill: View {
    let title: String
    var on = false
    let action: () -> Void

    init(_ title: String, on: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.on = on
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(on ? ARGB.paper.color : ARGB.ink.color)
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
                .background(on ? ARGB.ink.color : ARGB.paper.color, in: Capsule())
                .overlay(Capsule().stroke(ARGB.ink.color, lineWidth: 1.2))
        }
        .buttonStyle(.plain)
    }
}

/** Wraps its children onto as many rows as they need (Compose's FlowRow). */
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = rows(subviews, width: proposal.width ?? .infinity)
        let height = rows.map(\.height).reduce(0, +) + spacing * CGFloat(max(0, rows.count - 1))
        let width = rows.map(\.width).max() ?? 0
        return CGSize(width: proposal.width ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in rows(subviews, width: bounds.width) {
            var x = bounds.minX
            for i in row.items {
                let size = subviews[i].sizeThatFits(.unspecified)
                subviews[i].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += row.height + spacing
        }
    }

    private func rows(_ subviews: Subviews, width: CGFloat) -> [(items: [Int], width: CGFloat, height: CGFloat)] {
        var rows: [(items: [Int], width: CGFloat, height: CGFloat)] = []
        var current: (items: [Int], width: CGFloat, height: CGFloat) = ([], 0, 0)
        for i in subviews.indices {
            let size = subviews[i].sizeThatFits(.unspecified)
            let next = current.items.isEmpty ? size.width : current.width + spacing + size.width
            if next > width && !current.items.isEmpty {
                rows.append(current)
                current = ([i], size.width, size.height)
            } else {
                current = (current.items + [i], next, max(current.height, size.height))
            }
        }
        if !current.items.isEmpty { rows.append(current) }
        return rows
    }
}
#endif
