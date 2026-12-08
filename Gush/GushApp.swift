import SwiftUI

/** Gush on iPhone: an on-device voice journal with a daily sticker sheet. */
@main
struct GushApp: App {
    init() {
        StickerFonts.register()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
