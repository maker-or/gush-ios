import SwiftUI

/** How the coin moment looks. The flow always uses `flow`; the lab can change each one. */
struct CoinLook: Equatable {
    var space = true
    var palette = CoinPalette.colourful
    var head = BeamHead.comic
    /// the clouds (or the smoke) are on
    var smoke = true
    /// cartoon clouds rather than the older smoke
    var clouds = true
    var podium = true

    /// The other combinations are alternate experiments in Coin Lab.
    var isBlast: Bool { podium && space && palette.colour && head == .comic }

    static let flow = CoinLook()
}

/**
 * The clouds cover the seal, then the blast takes over the whole frame.
 *
 * `out` is real seconds since Continue (nil without the clouds), `t` the coin moment's own time.
 */
struct CoinMomentStage: View {
    let t: Double
    let out: Double?
    let ambient: Double
    var look = CoinLook.flow
    /// The clouds have covered the seal.
    var revealed = true
    var shake = true

    var body: some View {
        ZStack {
            if revealed && look.isBlast {
                Color(red: 0.86, green: 0.06, blue: 0.11)
            } else if revealed && look.podium {
                Canvas { g, size in
                    let unit = min(size.width, size.height) / beamDesign
                    drawPodium(g, size: size, t: t, shake: shake ? sceneShakeOffset(t, ambient: ambient, unit: unit) : .zero)
                }
            }
            if look.smoke, let out, !look.isBlast || t < CMTime.impact {
                GeometryReader { geo in
                    Rectangle()
                        .fill(.white)
                        .colorEffect(CloudWake(clouds: look.clouds, podium: look.podium).shader(size: geo.size, out: out, t: max(0, t)))
                }
            }
            if revealed {
                Canvas { g, size in
                    CoinMomentScene(t: t, ambient: ambient, space: look.space, shake: shake, palette: look.palette,
                                    head: look.head, cartoon: look.clouds && look.smoke, podium: look.podium)
                        .draw(g, size: size, paintPaper: false)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
