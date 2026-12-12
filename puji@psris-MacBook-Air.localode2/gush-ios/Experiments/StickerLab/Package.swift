// swift-tools-version: 6.2
import PackageDescription

/**
 * The CLI experiment and the sticker catalog, history and validation shared with Gush.
 * Give Apple's on-device model a voice note and measure what it picks, writes, and how
 * long it takes and how much of its context it uses. `xcrun swift run -c release stickerlab` runs every
 * scenario three times and writes a report. Runs on a Mac with Apple Intelligence on (the simulator
 * has no model).
 */
let package = Package(
    name: "StickerLab",
    platforms: [.macOS("27.0"), .iOS(.v26)],
    products: [.library(name: "StickerLabCore", targets: ["StickerLabCore"])],
    targets: [
        .target(name: "StickerLabCore"),
        .executableTarget(name: "stickerlab", dependencies: ["StickerLabCore"]),
        .testTarget(name: "StickerLabCoreTests", dependencies: ["StickerLabCore"]),
    ]
)
