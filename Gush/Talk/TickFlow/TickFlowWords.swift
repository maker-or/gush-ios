import SwiftUI

/*
 * The words in the tick flow, ported from `android-exploration/.../coin/TickFlowScreen.kt`
 * (`SealWords`, `CoinWords`). Each element rises in, timed by the flow's clock rather than by
 * SwiftUI animation, so the labs can scrub them.
 */

private extension View {
    /// Rises in from `travel` points below, fading up, as `k` goes 0 → 1.
    func rises(_ k: Double, travel: Double) -> some View {
        opacity(k).offset(y: (1 - k) * travel)
    }
}

private let ink = ARGB.ink.color

/** Continue, let go: where it was on screen, how far across it the finger was, and the power it had built. */
struct ContinueTap {
    let button: CGRect
    let x: Double
    /// just full, unless it was held: VoiceOver only presses it
    var charge = Charge(power: 1)
}

/** The words over the sealing, and Continue: they come in once the chest has locked itself. */
struct SealWords: View {
    let since: Double
    let continueEnabled: Bool
    var showsContinue = true
    /// the hold on Continue; without one it's only a picture
    var hold: PowerHold?
    /// the states gallery: Continue is held by itself, a moment after it appears
    var pressesItself = false
    /// let go with enough power; hands over where the button is on screen, for the bolt it fires
    var onContinue: (ContinueTap) -> Void = { _ in }
    @State private var button = CGRect.zero
    @GestureState private var touching = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /** room around the button for its glow, shake and sparks */
    private static let room: CGFloat = 64
    /** how long it's held by itself: `-boltHold 3.3`, or a middling one */
    private static var pretendHold: Double {
        let set = UserDefaults.standard.double(forKey: "boltHold")
        return set > 0 ? set : 1.8
    }

    private func appear(_ at: Double) -> Double { CM.easeOutCubic(CM.remap(since, at, at + 0.4)) }

    var body: some View {
        GeometryReader { geo in
            // under the chest's feet, so the page reads straight down: the chest, that it's safe, when
            VStack(spacing: 10) {
                Text("Sealed & safe")
                    .font(.system(size: 38, weight: .heavy).width(.expanded))
                    .tracking(-0.8)
                    .foregroundStyle(ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .rises(appear(Flow.words), travel: 18)
                    .accessibilityAddTraits(.isHeader)
                Text("Yours to open in \(Text(Flow.clockText(since: since)).fontWeight(.heavy).foregroundStyle(ink))")
                    .font(.system(size: 20, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(SealColour.muted.color)
                    .rises(appear(Flow.clockIn), travel: 18)
            }
            .padding(.horizontal, 24)
            .padding(.top, geo.size.height * Flow.chestY + SealColour.chestWidth * Flow.chestPop * 0.47 + 40)
            .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
        }
        .ignoresSafeArea()
        .overlay(alignment: .bottom) {
            if showsContinue, since >= Flow.button {
                // sizes the button; `PowerPill` draws it
                Text("Hold to continue")
                    .font(.system(size: 18, weight: .bold))
                    .hidden()
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 17)
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { button = $0 }
                    .overlay {
                        Canvas { g, size in
                            let rect = CGRect(origin: .zero, size: size).insetBy(dx: Self.room, dy: Self.room)
                            PowerPill(rect: rect, x: (hold?.x ?? 0) - button.minX + Self.room, charge: hold?.charge ?? Charge(),
                                      refused: hold?.refused, still: reduceMotion).draw(g)
                        }
                        .padding(-Self.room)
                        .allowsHitTesting(false)
                    }
                    .contentShape(Capsule())
                    .gesture(DragGesture(minimumDistance: 0, coordinateSpace: .global)
                        .updating($touching) { _, touching, _ in touching = true }
                        .onChanged { touch in
                            if hold?.holding == true { hold?.move(x: touch.location.x) } else { hold?.begin(x: touch.location.x) }
                        }
                        .onEnded { _ in letGo() })
                    // a cancelled touch never reaches `onEnded`
                    .onChange(of: touching) { if !touching { hold?.cancel() } }
                    // VoiceOver, Switch Control and Voice Control just press it
                    .accessibilityRepresentation {
                        Button("Continue") { onContinue(ContinueTap(button: button, x: button.midX)) }
                            .disabled(!continueEnabled)
                    }
                    .padding(.horizontal, 28)
                    .padding(.bottom, 12)
                    .rises(appear(Flow.button), travel: 18)
                    .allowsHitTesting(continueEnabled)
                    .task {
                        guard pressesItself else { return }
                        do {
                            try await Task.sleep(for: .seconds(1.2))
                            hold?.begin(x: button.midX)
                            try await Task.sleep(for: .seconds(Self.pretendHold))
                        } catch { return }
                        letGo()
                    }
            }
        }
    }

    private func letGo() {
        guard let hold, hold.release() else { return }
        onContinue(ContinueTap(button: button, x: hold.x, charge: hold.charge))
    }
}
