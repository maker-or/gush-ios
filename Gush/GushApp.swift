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
            case "bolt-lab": BoltLabScreen { activeLab = nil }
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

    /** `-screen bolt-lab` opens the lab on its own, outside the user flow. */
    private static let lab: String? = {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-screen"), i + 1 < args.count else { return nil }
        return args[i + 1]
    }()
    #endif
}
