import SwiftUI

/// Glass with a rising fill, shaped for Talk or the tray timer.
struct TalkPillGlass: View {
    let surface: HomeSurface
    let progress: CGFloat
    var scale: CGFloat = 1
    var isSmiling = false
    static let paneInset: CGFloat = 7

    static let smileInk = Color(light: Color(red: 0.25, green: 0.25, blue: 0.51),
                                dark: Color(red: 0.90, green: 0.89, blue: 1))

    private var tintColor: Color {
        switch surface {
        case .white: Color(red: 0.86, green: 0.84, blue: 0.80)
        case .dark: Color(white: 0.30)
        case .sky: Color(red: 0.36, green: 0.53, blue: 0.70)
        }
    }

    var body: some View {
        if isSmiling {
            Color.clear
                .glassEffect(.clear, in: TalkArch())
                .overlay { smileFinish }
                .overlay { risingFill(in: TalkArch()) }
        } else if surface == .white {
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
                    risingFill(in: Capsule())
                }
                .shadow(color: .black.opacity(0.08), radius: 6 * scale, y: 3 * scale)
                .padding(Self.paneInset * scale)
            }
        } else {
            ZStack {
                pane(tint: 0.24, rim: 0.55)
                ZStack(alignment: .bottom) {
                    pane(tint: 0.42, rim: 0.72)
                    risingFill(in: Capsule())
                }
                .shadow(color: tintColor.opacity(0.32), radius: 8 * scale, y: 4 * scale)
                .padding(Self.paneInset * scale)
            }
        }
    }

    private var smileFinish: some View {
        TalkArch()
            .fill(.linearGradient(stops: [
                .init(color: Color(red: 0.61, green: 0.76, blue: 0.98), location: 0),
                .init(color: Color(red: 0.91, green: 0.98, blue: 1), location: 0.48),
                .init(color: Color(red: 0.69, green: 0.72, blue: 0.97), location: 0.84),
                .init(color: Color(red: 0.91, green: 0.78, blue: 0.97), location: 1)
            ], startPoint: .bottomLeading, endPoint: .topTrailing))
            .opacity(surface == .dark ? 0.29 : 0.55)
            .overlay {
                TalkArch()
                    .stroke(Color(red: 0.54, green: 0.57, blue: 0.82).opacity(0.43), lineWidth: 0.8)
            }
    }

    private func risingFill(in shape: some Shape) -> some View {
        GeometryReader { geo in
            Rectangle()
                .fill(LinearGradient(colors: [Color(red: 0.44, green: 0.42, blue: 0.39), Color(red: 0.62, green: 0.60, blue: 0.56)],
                                     startPoint: .bottom, endPoint: .top))
                .frame(height: geo.size.height * progress)
                .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .clipShape(shape)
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
