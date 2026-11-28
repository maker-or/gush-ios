import SwiftUI

/**
 * Gush on iPhone: a native SwiftUI visual exploration of the whole app, with made-up data
 * (Model/GushStore.swift). Recording and model processing are simulated. The stickers are drawn
 * live with Metal: the words become a height map (Stickers/StickerMaps.swift) and a shader lights
 * it as the website's materials
 * (Stickers/StickerShaders.metal).
 */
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
