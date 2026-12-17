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
            if Self.coinMomentExploration {
                CoinMomentScreen()
            } else {
                root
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
    /** `-screen coin-moment` opens the coin moment exploration (Metal) on its own, outside the user flow. */
    private static let coinMomentExploration: Bool = {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-screen"), i + 1 < args.count else { return false }
        return args[i + 1] == "coin-moment"
    }()
    #endif
}
