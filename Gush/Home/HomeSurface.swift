import SwiftUI

/**
 * The three themes: plain white, plain black, and the sky photo. The theme sets Home's background
 * and the light or dark appearance of every screen. Sky reads as a light theme: white paper and
 * dark ink everywhere but Home.
 */
enum HomeSurface: String, CaseIterable, Identifiable {
    /** stored as "wall" so people who picked the old wall land on White */
    case white = "wall", dark, sky

    static let storageKey = "homeSurfaceV2"

    var id: Self { self }

    var title: String {
        switch self {
        case .white: "White"
        case .dark: "Dark"
        case .sky: "Sky"
        }
    }

    var colorScheme: ColorScheme { self == .dark ? .dark : .light }
}

struct HomeSurfaceBackground: View {
    let surface: HomeSurface

    var body: some View {
        Group {
            switch surface {
            case .white:
                Color.white
            case .dark:
                Color.black
            case .sky:
                Color(red: 0.68, green: 0.81, blue: 0.92)
                    .overlay {
                        GeometryReader { geometry in
                            Image(.homeSky)
                                .resizable()
                                .scaledToFill()
                                .frame(width: geometry.size.width, height: geometry.size.height)
                                .clipped()
                        }
                    }
                    .overlay {
                        LinearGradient(
                            stops: [.init(color: .white.opacity(0.25), location: 0),
                                    .init(color: .clear, location: 0.42),
                                    .init(color: .white.opacity(0.35), location: 1)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
                    .overlay(Color.black.opacity(0.12))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
