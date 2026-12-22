# Gush for iPhone

Gush is a sticker journal you talk to. Hold the mic to record a memory. Each saved recording earns one Gem and a sticker that reflects that memory. Open a sticker to replay the moment or share its artwork. The calendar icon opens Your Life, where you can revisit past days.

## Welcome film

Launch with `-screen onboarding` for the full welcome or `-screen promise` for the final invitation. The app bundles [V3](Gush/Onboarding/Welcome.mp4). [V1](Scripts/WelcomeFilm/v1/Welcome.mp4), [V2](Scripts/WelcomeFilm/v2/Welcome.mp4) and their source files stay outside the app target.

To rebuild V3 on macOS, install FFmpeg, Pillow, NumPy and opencv-python, then run `python3 Scripts/WelcomeFilm/render.py`. The sticker PNGs come from the named attachments in `StickerSharingTests`. The renderer uses 12 frames per beat at 24 fps.

## Try the v0 prototype

- Open `Gush.xcodeproj` in Xcode 27 (deployment target iOS 26). On a phone, select your team under Signing & Capabilities. The shaders require the Metal Toolchain.
- On an Apple Intelligence-capable phone with the model available, Gush prewarms a Foundation Models session at recording start, transcribes on-device, and uses StickerLab’s catalog and eligibility rules to generate the sticker. Home shows a processing status until it is ready.
- Your first onboarding sticker skips the wait. After you place it, your first Gem appears and lands on the ticket before the plans sheet opens. After that, peeling requires both finished artwork and two minutes since saving. A retry keeps the original deadline.
- Choose a daily commitment during onboarding. Reach it to earn one golden ticket for the day. The Home counter shows consecutive ticket days. It resets after a missed day. Extra recordings still earn Gems.
- Tap the chest at the top left of Home to start the animation. When a sticker is ready, tap the sealed chest to open it. Drag the sticker’s lower-right corner up and left or tap the card to peel it. Release to place it at the start of the Home grid. Launch with `-screen queue` to try the same flow with one ready sticker and one still counting down.
- Recordings and transcripts stay on device. Gush excludes the journal, local Messages artwork and performance summary from backup. Gush makes no analytics uploads.
- Run the fast [ticket streak checks](Scripts/check-ticket-streak.swift) using the command at the top of the file.
- **Profile → Show test stickers** toggles sample stickers and archive dates without changing saved moments. Other screenshot fixtures are listed in [`RootView.swift`](Gush/RootView.swift).

The primary icon is the jelly ring in `Gush/AppIcon.icon`, drawn by `python3 Scripts/render-logo.py`. The icon picker in Profile also offers the handwritten gush (`Scripts/Wordmark.icon`) in generated colorways. Edit their palette in `Scripts/generate-app-icons.js`, then run `node Scripts/generate-app-icons.js` to regenerate them and the previews. iOS applies the selected bundled icon when you tap "use this icon".

## Trying Gush on iPhone Duo

Use the [MacBook Air simulator](MACHINE.md) and Xcode 27.1 or later. Open the inner display in landscape to see the daily ticket beside the sticker sheet. Rotate to portrait to put the ticket above a four-column grid. The outer display and narrow Split View windows keep two columns.

Try `-screen life` to browse days beside their recordings, or `-screen talk` to preview the recorder without saving audio. Fold and rotate while a recording is paused or a moment is open. The same session should stay on screen. The layout checks in `AdaptiveLayoutUITests` run in the simulator’s current pose.

## Leaving Gush after recording

Tapping **Done** starts a [limited background time request](https://developer.apple.com/documentation/uikit/extending-your-app-s-background-execution-time) before Gush saves the recording. The Gem confirms the save. The queue processes one sticker at a time and waits for serious or critical heat to subside. The model uses the session warmed at recording start. After speech recognition, Gush saves the transcript in the private journal before asking the model for artwork.

If iOS denies or ends background time, Gush can continue on return. Force-quitting ends the live session. When Gush becomes active, it picks up each unfinished saved recording once. It reuses any saved transcript and creates a new session for interrupted work. iOS decides how long background work can run, so a sticker can still be processing when you return.

Temporary speech and model errors in the background wait for the next activation. If the app stays active, Gush retries after 3 seconds and then 12 seconds. If the [speech recognizer fails to start](https://developer.apple.com/documentation/speech/sfspeechrecognitiontask/error), Gush makes just the first retry. A recording with no recognizable speech, missing speech assets or denied access skips retries.

Leaving and returning can bring the next attempt forward. If iOS supplies a [rate-limit reset date](https://developer.apple.com/documentation/foundationmodels/languagemodelerror/ratelimited/resetdate), Gush waits until at least that time, even across relaunches. Background interruptions don't spend those retries. After repeated foreground failures, or for a permanent issue such as a device without Apple Intelligence, Gush uses the recording time as the sticker.

## Measuring performance on iPhone

For a TestFlight run, open **Profile → performance report**. To isolate one problem, use **clear report**, reproduce it, then return and tap **share report**. The share sheet offers `Gush-performance.json`. The tester chooses the recipient. No account, server or Sentry SDK is involved.

Try scrolling a long sticker sheet, dragging a sticker, opening Your Life, then recording and peeling a sticker. Compare runs on the same app build, hardware and iOS version. Use the latest copy per test run. Clearing resets the counters and recent timings without touching the journal. App or iOS updates start a new summary.

### Checking what was ready on return

Save a short test recording, switch apps during the Gem animation, then return to Gush. Repeat with a longer recording and with the phone locked. For a separate relaunch check, force-quit after the save and reopen Gush. Compare **Profile → performance report → stickers on return** across these runs.

- Each unopened sticker counts once on the first return from the background or a fresh launch after saving. A permission prompt alone doesn't count. The JSON summary is `stickerReturns`. Divide `artworkReady` or `readyToPeel` by `checked` for the two rates. Both include time stickers. Subtract `timeStickersReady` from `artworkReady` to count personalized artwork.
- For unfinished artwork that completes before the next background transition, divide `totalWaitMS` and `totalPastTimerMS` by `completedWaits` for average generation time remaining and the portion that extended beyond the countdown. `leftBeforeReady` counts incomplete waits separately. Time spent away is excluded.
- Time until peeling uses the longer of remaining generation time and remaining countdown. Divide `totalPeelWaitMS` by `artworkReady - readyToPeel + completedWaits`. This measures availability even if the user chooses to peel later. A zero denominator means there is no sample.

### Reading an individual request

Open **Profile → performance report → recent sticker requests**. The report and exported `recentRequests` keep the latest 20 finished sticker requests, newest first. Totals still cover the entire reporting period. Each entry contains an outcome, a resume flag, elapsed milliseconds (`totalMS`) and timings for the stages that ran (`stagesMS`). No entry has a journal ID, request timestamp, prompt or generated text.

- `prewarmCall` measures how long [Apple’s prewarm call](https://developer.apple.com/documentation/foundationmodels/languagemodelsession/prewarm%28promptprefix%3A%29) takes to return at recording start. `prewarmLead` measures the time from that call to the first prompt on the same session. It can include recording, transcription and waiting. Apple provides no timestamp for when the model finishes loading.
- `transcription` covers on-device recognition after permission and availability checks. `transcriptSave` measures the journal write before inference. Both are skipped when a saved transcript exists. `modelResponse` covers the first request and parsing its answer. `modelRetry` measures a separate revision after a failed validation. `queueWait` and `thermalWait` help explain delays outside the model. Repeated waits for cooling are added together.
- `totalMS` starts at save for a fresh recording and at requeue for a resumed attempt. It ends when the attempt finishes, fails or is interrupted. A retry after an interruption, temporary failure or relaunch gets its own entry with `resumed` set. A force-quit can prevent the interrupted attempt from being logged. The head start can begin before the save, so it may exceed the total. Missing stages were skipped. A fallback can have no model timings at all.

For a developer check of actual loading, profile Gush on a supported iPhone using Apple’s [Foundation Models instrument](https://developer.apple.com/documentation/foundationmodels/optimizing-key-value-caching-in-language-model-sessions). Use a synthetic note, then inspect **Asset Loading** before the first request. Asset loads can overlap, so adding those durations would overstate the elapsed time. Instruments can include prompts in its trace. Keep the trace local and share only Gush’s JSON report.

### Reading the totals

- **Sticker motion** groups Home scrolls by fewer than 12 or at least 12 opened stickers. Look at the fraction of main-thread callback gaps over 25 ms and the worst gap. The over-100 ms count overlaps the over-25 ms count. Refresh rate and power mode can affect these samples. They cannot give an exact dropped-frame count.
- **Timings** include on-device transcription, model calls and retries, time waiting for other work or for the phone to cool, and rendering. Divide `totalMS` by `count` for the average. Save-to-artwork covers successful personalized stickers from the initial attempt and excludes the peel timer. The stages can overlap, so don't sum them.
- **Heat** comes from iOS for the whole phone. `hotAtFinish` counts operations ending under serious or critical thermal pressure. The counts alone cannot establish the cause. Low Power Mode can overlap any thermal state.
- **iOS reports** come from [MetricKit](https://developer.apple.com/documentation/metrickit). On a real device, iOS can deliver a summary of the previous 24 hours at most once a day. Check its date range and build, which can predate a clear or update. Missing fields mean no reading. Hitches use milliseconds per second of animation. Separate diagnostics can describe the same hangs. Gush's own measurements are available immediately.

For anonymized release trends, use **Xcode → Window → Organizer → Gush** and select a metric such as hitches, hangs, memory or battery use. [Organizer](https://developer.apple.com/documentation/Xcode/analyzing-the-performance-of-your-shipping-app) depends on sufficient participating devices. Apple handles that reporting separately from the tester's file.

The [report schema](Gush/Monitoring/PerformanceReport.swift) allows fixed categories, timings, totals, device model, OS and app versions, and the daily reporting period. It excludes names, unique identifiers, audio, transcripts, sticker text, raw errors and stack traces. Run the [performance report checks](Scripts/check-performance-report.swift) on macOS using the command at the top of that file.

## Gush in Messages

Open a moment and tap **Share sticker** to send a transparent PNG through the iOS share sheet. Apps such as WhatsApp can receive the image if their share extension accepts it. The sticker may contain words from the recording. The recording and full transcript stay in Gush.

After revealing and placing a sticker, open an iMessage conversation and choose **+ → Gush** (scroll the app menu if needed). The tray uses the native sticker browser: tap to put a sticker in the composer, or drag it onto a message. Previously placed stickers are exported the next time Gush opens. Only the transparent PNGs live in the shared container; audio and journal metadata stay in Gush.

For device builds, sign `Gush` and `GushMessages` with the same Apple team, both with the `group.dev.pipper.gush.stickers` App Group. Use a registered iPhone for development provisioning. The extension is bundled with the app. Its menu icon can be regenerated with `xcrun swift Scripts/generate-messages-icon.swift`.

The sticker catalog contains crayon, knit and pastel designs. Older journal stickers retain their words and recording links when displayed in the new styles. [`Experiments/StickerLab/`](Experiments/StickerLab/) contains the shared catalog, validation, style history, and macOS experiment runner.
