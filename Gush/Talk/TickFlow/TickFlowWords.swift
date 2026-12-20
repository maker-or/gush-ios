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

/** The words over the sealing, and Continue: they come in once the chest has locked itself. */
struct SealWords: View {
    let since: Double
    let continueEnabled: Bool
    let onContinue: () -> Void

    private func appear(_ at: Double) -> Double { CM.easeOutCubic(CM.remap(since, at, at + 0.4)) }

    var body: some View {
        GeometryReader { geo in
            let chestY = geo.size.height * Flow.chestY
            ZStack(alignment: .top) {
                // sits just above the ring (its top is 105 above the chest's centre)
                VStack(spacing: 0) {
                    // first: what you said is safe
                    Text("Today's thoughts are")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(ink)
                        .rises(appear(Flow.words), travel: 18)
                    Text("sealed & safe")
                        .font(.system(size: 36, weight: .black))
                        .foregroundStyle(SealColour.ringTop.color)
                        .rises(appear(Flow.words + 0.12), travel: 18)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, chestY - 205)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)

                // then: yours alone, and it'll wait here. No time or sticker here: the timer
                // above already says when.
                Text("\(Text("Only you").fontWeight(.black).foregroundStyle(ink)) can open this.\nIt'll be here when you come back.")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(SealColour.muted.color)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 28)
                    .padding(.top, chestY + 105 * Flow.ringPop / 1.7 + 62)
                    .rises(appear(Flow.body), travel: 18)
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
        }
        .ignoresSafeArea()
        .overlay(alignment: .bottom) {
            if since >= Flow.button {
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onContinue()
                } label: {
                    Text("Continue")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(ARGB.paper.color)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 17)
                        .background(ink, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 28)
                .padding(.bottom, 12)
                .rises(appear(Flow.button), travel: 18)
                .disabled(!continueEnabled)
                .allowsHitTesting(continueEnabled)
            }
        }
    }
}

/// Daily progress stays on the red field after the beam recedes.
struct CoinWords: View {
    let t: Double
    let done: Int
    let of: Int
    var showsHint = true
    @Environment(\.verticalSizeClass) private var heightClass

    @ScaledMetric(relativeTo: .largeTitle) private var headlineSize: CGFloat = 58
    private let yellow = ComicBeamPalette.blast.body.color
    private func rise(_ at: Double) -> Double { CM.easeOutCubic(CM.remap(t, at, at + 0.2)) }

    var body: some View {
        let start = CMTime.cheer + 0.12
        let left = of - done
        VStack(spacing: 12) {
            Text(left <= 0 ? "TODAY’S DONE!" : "MEMORY KEPT")
                .font(Font(StickerFonts.font(.block, size: headlineSize)))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .shadow(color: ARGB(0xFF710016).color, radius: 0, y: 4)
                .rises(rise(start), travel: 16)
                .accessibilityAddTraits(.isHeader)
            Text("\(Text("\(done) of \(of)").fontWeight(.black).foregroundStyle(yellow)) talks done today")
                .font(.system(size: 22, weight: .semibold))
                .rises(rise(start + 0.06), travel: 16)
            Group {
                if left <= 0 {
                    Text("Every talk today, kept")
                } else {
                    Text("\(left == 1 ? "One more" : "\(left) more") and today is complete")
                }
            }
            .font(.system(size: 18, weight: .semibold))
            .rises(rise(start + 0.12), travel: 16)
            if showsHint {
                Text("Tap anywhere to talk again")
                    .font(.system(size: 15, weight: .medium))
                    .padding(.top, 8)
                    .rises(rise(CMTime.cheer + 0.55), travel: 16)
            }
        }
        .foregroundStyle(.white)
        .multilineTextAlignment(.center)
        .padding(.horizontal, 24)
        .padding(.bottom, heightClass == .compact ? 0 : 56)
        .allowsHitTesting(false)
    }
}
