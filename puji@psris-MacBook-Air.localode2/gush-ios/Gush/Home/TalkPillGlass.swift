import SwiftUI

/// Glass with a rising fill, shaped for Talk or the tray timer.
struct TalkPillGlass: View {
    let progress: CGFloat
    var scale: CGFloat = 1
    static let paneInset: CGFloat = 7

    private static let tint = Color(red: 0.86, green: 0.84, blue: 0.80)

    var body: some View {
        ZStack {
            Capsule()
                .fill(Self.tint.opacity(0.26))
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
}
