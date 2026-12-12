import SwiftUI

/** Gush on iPhone: an on-device voice journal with a daily sticker sheet. */
@main
struct GushApp: App {
    init() {
        // Leave remote diagnostics disabled. Generation timing stays on the device.
        StickerFonts.register()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
