import SwiftUI

/** Gush on iPhone: an on-device voice journal with a daily sticker sheet. */
@main
struct GushApp: App {
    init() {
        SystemMetrics.start()
        StickerFonts.register()
    }

    var body: some Scene {
        WindowGroup {
            #if DEBUG
            switch activeLab {
            case "coin-moment": CoinMomentScreen()
            case "seal-lab":
                SealLabScreen()
                    .overlay(alignment: .topLeading) {
                        CloseButton { activeLab = nil }
                            .padding(.leading, 16)
                            .padding(.top, 8)
                    }
                    .accessibilityAction(.escape) { activeLab = nil }
            case "chest-lab": ChestLabScreen()
            default: root
            }
            #else
            root
            #endif
        }
    }

    private var root: some View {
        RootView()
            // every SF Symbol is drawn filled wherever it has a filled version
            .symbolVariant(.fill)
    }

    #if DEBUG
    @State private var activeLab = GushApp.lab

    /** `-screen coin-moment`, `-screen seal-lab` and `-screen chest-lab` open the labs on their own, outside the user flow. */
    private static let lab: String? = {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-screen"), i + 1 < args.count else { return nil }
        return args[i + 1]
    }()
    #endif
}
