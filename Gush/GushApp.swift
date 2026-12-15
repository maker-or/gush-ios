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
            RootView()
                // every SF Symbol is drawn filled wherever it has a filled version
                .symbolVariant(.fill)
        }
    }
}
