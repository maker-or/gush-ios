// swift-tools-version: 6.2
import PackageDescription

/**
 * An experiment, separate from the app: give Apple's on-device model a catalog of Gush stickers
 * through a tool, hand it a voice note, and see which sticker it picks, what it writes on it, how
 * long it takes and how much of its context it uses. `xcrun swift run -c release stickerlab` runs every
 * scenario three times and writes a report. Runs on a Mac with Apple Intelligence on (the simulator
 * has no model).
 */
let package = Package(
    name: "StickerLab",
    platforms: [.macOS("27.0")],
    targets: [
        .target(name: "StickerLabCore"),
        .executableTarget(name: "stickerlab", dependencies: ["StickerLabCore"]),
        .testTarget(name: "StickerLabCoreTests", dependencies: ["StickerLabCore"]),
    ]
)
