import SwiftUI

/// The two glass panes and rising fill used by both Home buttons.
/// A square frame makes the same capsule a circle for the pocket timer.
struct TalkPillGlass: View {
    let surface: HomeSurface
    let matColor: Int
    let progress: CGFloat
    var scale: CGFloat = 1
    static let paneInset: CGFloat = 7

    private var tintColor: Color {
        switch surface {
        case .wall: Color(red: 0.86, green: 0.84, blue: 0.80)
        case .dusk, .sky: Color(red: 0.36, green: 0.53, blue: 0.70)
        case .mat: MatColor.color(matColor)
        }
    }

    var body: some View {
        if surface == .wall {
            ZStack {
                Capsule()
                    .fill(tintColor.opacity(0.26))
                    .glassEffect(.regular, in: .capsule)
                ZStack(alignment: .bottom) {
                    Capsule()
                        .fill(Color.white.opacity(0.45))
                        .overlay {
                            Capsule().strokeBorder(
                                LinearGradient(colors: [.white.opacity(0.95), .black.opacity(0.08)],
                                               startPoint: .top, endPoint: .bottom),
                                lineWidth: scale
                            )
                        }
                    risingFill
                }
                .shadow(color: .black.opacity(0.08), radius: 6 * scale, y: 3 * scale)
                .padding(Self.paneInset * scale)
            }
        } else {
            ZStack {
                pane(tint: 0.24, rim: 0.55)
                ZStack(alignment: .bottom) {
                    pane(tint: 0.42, rim: 0.72)
                    risingFill
                }
                .shadow(color: tintColor.opacity(0.32), radius: 8 * scale, y: 4 * scale)
                .padding(Self.paneInset * scale)
            }
        }
    }

    private var risingFill: some View {
        GeometryReader { geo in
            Rectangle()
                .fill(LinearGradient(colors: [Color(red: 0.44, green: 0.42, blue: 0.39), Color(red: 0.62, green: 0.60, blue: 0.56)],
                                     startPoint: .bottom, endPoint: .top))
                .frame(height: geo.size.height * progress)
                .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .clipShape(Capsule())
    }

    private func pane(tint: Double, rim: Double) -> some View {
        ZStack {
            Capsule().fill(.ultraThinMaterial)
            Capsule().fill(tintColor.opacity(tint))
            Capsule().fill(LinearGradient(colors: [.white.opacity(0.28), .clear, .clear],
                                          startPoint: .top, endPoint: .bottom))
            Capsule().strokeBorder(
                LinearGradient(colors: [.white.opacity(rim), .white.opacity(0.08), .white.opacity(rim * 0.45)],
                               startPoint: .top, endPoint: .bottom),
                lineWidth: 1.2 * scale
            )
        }
    }
}
