import SwiftUI
import UIKit

/// The jelly ring is the primary icon; the rest are the handwritten gush in different colours.
enum AppIconStyle: String, CaseIterable, Identifiable {
    case jelly, coral, amber, sky, lilac, pink

    var id: Self { self }
    var title: String { rawValue }
    var alternateName: String? { self == .jelly ? nil : "AppIcon\(rawValue.capitalized)" }
    var previewName: String { "IconPreview\(rawValue.capitalized)" }

    static var current: Self {
        allCases.first { $0.alternateName == UIApplication.shared.alternateIconName } ?? .jelly
    }
}

/// Preview the bundled artwork that iOS uses, not a second drawing of the icon.
struct GushIcon: View {
    let style: AppIconStyle
    let size: CGFloat

    var body: some View {
        Image(style.previewName)
            .resizable()
            .interpolation(.high)
            .frame(width: size, height: size)
            .clipShape(.rect(cornerRadius: size * 0.225, style: .continuous))
            .accessibilityHidden(true)
    }
}
