# Gush for iPhone (visual exploration)

The native SwiftUI twin of `gush-android`. Only home exists: the day's sticker sheet. Nothing records yet.

- **Stickers are drawn live with Metal.** The words become a height map (`Gush/Stickers/StickerMaps.swift`, the same builders as the website, the Expo app and `Maps.kt`). A SwiftUI colour-effect shader (`Gush/Stickers/StickerShaders.metal`) then lights it as hard candy, glass, puffy vinyl, chrome foil or sour gummy.
- **The light follows the phone's tilt** (Core Motion). It stays still when Reduce Motion is on, and in the simulator.
- **On home:**
  - Swipe the date to roll the days.
  - Press and hold a sticker to pick it up and drag it; stickers it covers hop out of the way.
  - Hold "hold to talk" until it fills to open the talk screen.
  - The two Liquid Glass buttons don't go anywhere yet.

Open `Gush.xcodeproj` in Xcode 27 (iOS 26+). The project uses synchronized folders, so any file added under `Gush/` is picked up automatically. The Debug build is optimised (`-O`) so the map builders stay quick. Building the shaders needs the Metal Toolchain (`xcodebuild -downloadComponent MetalToolchain`).

To run it on a phone, pick your team under Signing & Capabilities.
