import SwiftUI

/// Home's lavender sky bleeds from the status bar into the paper under the sticker sheet.
struct HomeBackdrop: View {
    var body: some View {
        GeometryReader { geometry in
            let headerHeight = geometry.size.height * 0.74
            Color.white
                .overlay(alignment: .top) {
                    Image(.lavenderSky)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: headerHeight)
                        .clipped()
                        .opacity(0.82)
                        .mask {
                            LinearGradient(stops: [
                                .init(color: .black, location: 0),
                                .init(color: .black.opacity(0.86), location: 0.36),
                                .init(color: .black.opacity(0.48), location: 0.77),
                                .init(color: .clear, location: 1)
                            ], startPoint: .top, endPoint: .bottom)
                        }
                }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
