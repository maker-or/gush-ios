# Gush for iPhone

Gush is a SwiftUI voice journal. Hold the talk pill, record a moment, choose a mood color, then flip and peel your sticker and place it on Home. The calendar icon opens Your Life, where you can revisit past days and play saved recordings.

## Try the v0 prototype

- Open `Gush.xcodeproj` in Xcode 27 (deployment target iOS 26). On a phone, select your team under Signing & Capabilities. The shaders require the Metal Toolchain.
- On an Apple Intelligence-capable phone with the model available, Gush prewarms a Foundation Models session at recording start, transcribes on-device, and uses StickerLab’s catalog and eligibility rules to generate the sticker. Home shows a processing status until it is ready.
- If the model or local transcription isn't available, Gush picks from the same eligible styles and uses test copy. This path has a two-minute wait in v0. The planned shipping wait is two hours.
- The first onboarding recording skips the test countdown. Pick a background and icon, then flip, peel, and place its sticker on Home. The plans sheet appears after the sticker lands; purchases are still simulated.
- Tap the small timer beside Talk to see exact times and ready stickers in the tray. Launch with `-screen queue` to see one ready and one waiting without recording. Open a ready card, peel the sticker, and place it. Tap the pile to spread it, then tap the sticker to play the note. Relaunch to check that the moment and placement survived.
- **Profile → Show test stickers** toggles sample stickers and archive dates without changing saved moments. Other screenshot fixtures are listed in [`RootView.swift`](Gush/RootView.swift).

The primary icon is the jelly ring in `Gush/AppIcon.icon`, drawn by `python3 Scripts/render-logo.py` along with the launch screen's ring. The onboarding icon picker also offers the handwritten gush (`Scripts/Wordmark.icon`) in generated colorways. Edit their palette in `Scripts/generate-app-icons.js`, then run `node Scripts/generate-app-icons.js` to regenerate them and the previews. iOS applies the selected bundled icon when you tap Continue.

## Gush in Messages

After revealing and placing a sticker, open an iMessage conversation and choose **+ → Gush** (scroll the app menu if needed). The tray uses the native sticker browser: tap to put a sticker in the composer, or drag it onto a message. Previously placed stickers are exported the next time Gush opens. Only the transparent PNGs live in the shared container; audio and journal metadata stay in Gush.

For device builds, sign `Gush` and `GushMessages` with the same Apple team, both with the `group.dev.pipper.gush.stickers` App Group. Use a registered iPhone for development provisioning. The extension is bundled with the app. Its menu icon can be regenerated with `xcrun swift Scripts/generate-messages-icon.swift`.

Candy and chrome stickers use Metal height maps with tilt-driven lighting. The other styles are drawn as vectors. [`Experiments/StickerLab/`](Experiments/StickerLab/) contains the shared catalog, validation, style history, and macOS experiment runner.
