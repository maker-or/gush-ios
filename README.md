# Gush for iPhone

Gush is a SwiftUI voice journal. Hold the mic to record a memory. Each saved recording earns one Gem and a sticker that reflects that memory. The calendar icon opens Your Life, where you can revisit past days and play saved recordings.

## Try the v0 prototype

- Open `Gush.xcodeproj` in Xcode 27 (deployment target iOS 26). On a phone, select your team under Signing & Capabilities. The shaders require the Metal Toolchain.
- On an Apple Intelligence-capable phone with the model available, Gush prewarms a Foundation Models session at recording start, transcribes on-device, and uses StickerLab’s catalog and eligibility rules to generate the sticker. Home shows a processing status until it is ready.
- Your first onboarding sticker skips the wait. After you place it, your first Gem appears and lands on the ticket before the plans sheet opens. After that, peeling requires both finished artwork and two minutes since saving. The final wait depends on real-device measurements. If the model or transcription is unavailable, a sticker shows the recording time.
- Choose a daily commitment during onboarding. Reach it to earn one golden ticket for the day. The Home counter shows consecutive ticket days. It resets after a missed day. Extra recordings still earn Gems.
- Tap the center control to open the sticker tray. Swipe up on it to preview later timers. Launch with `-screen queue` to add a ready and a waiting example. Peel a ready sticker, then tap it in the Home grid to listen.
- Recordings and transcripts stay on device. Gush excludes the journal and local Messages artwork from backup. Remote reporting is disabled. The local StickerTiming log measures save-to-artwork time for successful model generations.
- Run the fast [ticket streak checks](Scripts/check-ticket-streak.swift) using the command at the top of the file.
- **Profile → Show test stickers** toggles sample stickers and archive dates without changing saved moments. Other screenshot fixtures are listed in [`RootView.swift`](Gush/RootView.swift).

The primary icon is the jelly ring in `Gush/AppIcon.icon`, drawn by `python3 Scripts/render-logo.py` along with the launch screen's ring. The icon picker in Profile also offers the handwritten gush (`Scripts/Wordmark.icon`) in generated colorways. Edit their palette in `Scripts/generate-app-icons.js`, then run `node Scripts/generate-app-icons.js` to regenerate them and the previews. iOS applies the selected bundled icon when you tap "use this icon".

## Gush in Messages

After revealing and placing a sticker, open an iMessage conversation and choose **+ → Gush** (scroll the app menu if needed). The tray uses the native sticker browser: tap to put a sticker in the composer, or drag it onto a message. Previously placed stickers are exported the next time Gush opens. Only the transparent PNGs live in the shared container; audio and journal metadata stay in Gush.

For device builds, sign `Gush` and `GushMessages` with the same Apple team, both with the `group.dev.pipper.gush.stickers` App Group. Use a registered iPhone for development provisioning. The extension is bundled with the app. Its menu icon can be regenerated with `xcrun swift Scripts/generate-messages-icon.swift`.

Candy and chrome stickers use Metal height maps with tilt-driven lighting. The other styles are drawn as vectors. [`Experiments/StickerLab/`](Experiments/StickerLab/) contains the shared catalog, validation, style history, and macOS experiment runner.
