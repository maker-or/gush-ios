import SwiftUI

/** Gush on iPhone: an on-device voice journal with a daily sticker sheet. */
@main
struct GushApp: App {
    init() {
        Monitoring.start()
        StickerFonts.register()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
