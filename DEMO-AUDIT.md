# Gush · End-to-end demo audit

12 December 2026 · Source review of `demo/end-to-end` at `5a94de6`. I traced the SwiftUI routes, storage, generation, extension and UI tests. I did not run a build or inspect the rendered screens. The checkboxes are proposed work or verification steps. Visual fit, animation feel and device failures still need hands-on review.

## What the demo should prove

Record something real, understand what was saved, see the daily ticket advance, come back for the sticker, peel it and hear the original voice again. **End the demo by replaying the note after a cold launch.** That proves the sticker belongs to a lasting journal.

Keep the existing audio capture, model prewarming, local journal, generation resumption, gem flight, peel gestures, grid reordering, playback and Messages renderer. The main gaps are in how these pieces connect.

### Product rules

| Question | Decision |
| --- | --- |
| What is a Gem? | Each successfully saved recording earns one Gem, including the first. Peeling and replaying never earn another. |
| What is a sticker? | A reflection of the memory someone shared. Tap it later to hear the original recording. |
| When can I peel? | The first onboarding sticker is ready as soon as its artwork exists. Every later sticker needs both saved artwork and **two minutes from save**. Choose between two minutes and two hours after measuring generation on real phones. |
| What earns a ticket? | Choose 2–5 recordings a day during onboarding. Five recordings for a commitment of five earn a golden ticket. Extra recordings still earn Gems and stickers. Only one ticket per day. |
| What does the counter show? | Consecutive days earning tickets. Yesterday’s streak stays visible while today is in progress. If today ends at three of five, tomorrow starts at zero. The next completed day starts a new streak at one. |
| What stays private? | Recordings, transcripts and sticker generation stay on the device. No cloud processing or journal sync. Only sticker images are available locally to the Messages extension. Sending one is a user action. |

## P0 · ✅ ~~Make the walkthrough coherent~~

The core walkthrough is complete from a product design perspective. The acceptance checklist below tracks verification separately.

- [x] ~~Keep birthday between name and the welcome reveal. Choose 2–5 recordings a day, select times and confirm the commitment.~~
- [x] ~~Record, choose an icon, peel the first sticker as soon as its artwork is ready, place it, then see the first Gem land before plans.~~
- [x] ~~Earn a Gem on later saves, track the next peel in the Home control and tray, then open a placed sticker to replay the recording.~~

- [x] ~~Later Gem reveals say “sticker ready at 3:42 PM” under “+1 Gem”, so the wait is explained when it first appears.~~
- [x] ~~After the first Gem lands, three skippable coach marks point at the ticket, a sticker and the mic. Plans open when they close.~~

**Before calling the demo verified** — On a supported iPhone, record two real notes, close the app during the wait, then reopen and replay both. Check that the artwork reflects the recordings and that the ticket, countdown and audio survive.

## Walkthrough details and follow-ups

Checked items describe the current app. Open items are follow-ups or ideas to consider separately from the P0 decision.

### 1. First launch and onboarding

[OnboardingFlow](Gush/Onboarding/OnboardingFlow.swift#L43) · [RootView](Gush/RootView.swift#L134) · [TalkButton](Gush/Home/TalkButton.swift#L18)

- [ ] Replace the generic introduction with a short demonstration using the actual ticket, gem, mic and sticker sheet. Explain “Talk now. Earn a Gem. Peel a sticker and tap it to listen again.”
- [x] ~~Replace simulated Apple sign-in and the new-phone recovery promise with on-device privacy information.~~
- [x] ~~Keep the commitment and time selection steps. Continue stays visible, and confirmation uses a checkmark and the selected daily count.~~
- [ ] Teach the control people will use again. The welcome uses the default glass Talk pill and Home uses the mic variant. Reuse the Home variant, hold feedback and wording in both.
- [ ] Offer a way to explore Home without recording. Denying the mic currently returns the user to a mandatory recording step. Keep Settings recovery and make the first real save eligible for the welcome treatment later.
- [ ] Move icon customization to Profile or after the first replay. Today it separates the save from the reward and can bring up a system dialog.
- [x] ~~Let the first recording play the same gem sequence as subsequent recordings. Give the first Gem its own reveal after sticker placement. Hold its ticket slot empty until the Gem lands, then present plans.~~
- [ ] Explain the exception with “Your first sticker is ready” once it really is. If artwork is still processing, show that state before starting the reveal.
- [x] ~~Consider a one-time “Tap to hear your moment” hint. Covered by the coach marks before plans.~~

### 2. Recording, save and reward

[TalkScreen](Gush/Talk/TalkScreen.swift#L57) · [GemReveal](Gush/Talk/GemReveal.swift#L85) · [RootView](Gush/RootView.swift#L155) · [GushStore](Gush/Model/GushStore.swift#L291)

- [ ] Distinguish requesting permission, connecting the microphone, actively recording, paused and saving. Show recording feedback only after capture actually starts.
- [ ] Explain that the checkmark saves immediately. The close button dismisses and discards. Confirm discard once someone has recorded meaningful audio.
- [ ] Persist promptly on Done. The settling screen currently sleeps for 320 ms or 1 s before calling save, and waits for an active scene. Let the animation run independently of durability.
- [x] ~~Prewarm at capture start, reuse the session for the transcript, and grant the Gem only after a successful save.~~
- [x] ~~Grant one Gem for each saved recording and animate it into the ticket.~~
- [ ] For a later recording show “Moment saved” and “Peel in 2 minutes” with the actual local ready time. Update from the saved deadline if the app was interrupted. For an overdue job say “Finishing your sticker.”
- [x] ~~Keep the next countdown on Home and the exact unlock time in the tray.~~
- [ ] Sequence speech permission, reward, first reveal and any system dialogs so two never compete. The speech request currently happens inside post-save generation.
- [ ] If the app closes during the animation, restore the saved moment, correct gem count and pending sticker exactly once. A missed celebration must never block the next recording.

### 3. One timer policy for every device

[GushStore](Gush/Model/GushStore.swift#L370) · [StickerGeneration](Gush/Model/StickerGeneration.swift#L40) · [ReadyNotice](Gush/Model/ReadyNotice.swift#L14)

- [x] ~~Apply the two-minute minimum to model and fallback stickers after onboarding.~~
- [x] ~~Save the deadline with the recording. Keep it through generation, retries and relaunch.~~
- [ ] Derive the status once for the reward, Home, tray, reveal and notifications. Before the deadline show time left. After it, allow peeling only if the artwork is saved. Handle a genuinely failed job separately.
- [x] ~~Keep the first sticker instant when generation finishes. Avoid auto-opening a second reveal over recording, playback, Profile or the archive.~~
- [x] ~~Replace unrelated random test phrases on real notes. If personalization fails, use intentional neutral artwork, such as the recording time, and keep the original audio playable. Never imply the user spoke sample text.~~
- [ ] Preserve a usable transcript when only artwork generation fails. The no-model path currently bypasses transcription entirely. Show an audio-only state when words are unavailable.
- [ ] Give slow or failed generation a recovery path. Work is serialized, so one stalled model request can hold up later notes. Bound the wait, allow retry and keep the same recording ID.

### 4. Home navigation and the center control

[HomeScreen](Gush/Home/HomeScreen.swift#L218) · [StickerPocket](Gush/Home/StickerPocket.swift#L14)

**Original proposal**

The center control currently combines the next timer, “Peel” and a plus count based on all remaining items. With one ready and two waiting, the timer belongs to a different sticker than the action. Use one message at a time. Tapping always opens the tray.

| Queue | Proposed center label | Tray behavior |
| --- | --- | --- |
| Empty | Hide the control | No blank pill |
| Processing only, no known time | Making… | Explain progress |
| One waiting | 1:42 | Show exact ready time |
| Several waiting | Next 1:42 | Sort by deadline and show totals inside |
| One ready, any number waiting | Peel 1 | Ready first, later timers below |
| Several ready | Peel 3 | Count only peelable stickers |
| Recoverable failure only | Retry | Open the affected row |

- [x] ~~Remove “0:00”, “–:––” and the ambiguous “+N”. Keep the label width stable as seconds change. Use meaningful hours and minutes for long waits.~~
  **Home center control completed.** The pill shows the earliest countdown or a lavender glass **Peel** when any sticker is ready. A smaller circle shows **+N** for the other stickers. Swipe up to preview later timers, swipe down or wait three seconds to return, and tap either part to open the tray.
- [ ] Keep the ticket, calendar and Profile reachable with large text, long times and two-digit counts. Use the full breakdown in the accessibility value.
- [ ] Retain the existing ready pulse when Home is visible. Also handle newly generated ready items and returning from the background without repeated haptics.
- [ ] Give an empty sheet a useful next step. Differentiate no recordings today, a saved moment still waiting and all stickers peeled. Keep Talk available in each state.
- [ ] Explain the leading ticket count or hide it. It looks like the other controls but is currently static text.

### 5. ✅ ~~Sticker tray redesign~~

[PendingStickers](Gush/Home/PendingStickers.swift#L9) · [HomeScreen](Gush/Home/HomeScreen.swift#L209)

- [x] ~~Replace the flat list with **Ready to peel** and **Coming up**. Omit empty sections. Show counts in the headings and lead with the next action.~~
- [x] ~~Give each ready item a face-down piece of sticker paper and a clear Peel action. Show a tappable recording ticket with a perforated Peel strip. Keep the artwork hidden until reveal.~~
- [x] ~~Identify the note by recording time and duration. Include “Yesterday” or a date across days. Today real rows only identify the recording by time of day.~~
- [x] ~~Give waiting rows an absolute unlock time plus quieter progress. Show a live countdown only for the next sticker and a violet sparkle on the progress scale.~~

**Remaining states and verification**

- [ ] Make processing, delayed and retry rows visually distinct.
- [ ] Move a row into Ready in place when it unlocks, preserve scroll position and announce the change once. Keep focus stable for VoiceOver.
- [x] ~~After one peel, keep the next ready sticker accessible from Home. Hide the control when the queue is empty.~~
- [ ] Cover one item, many items and mixed states at both sheet heights. Prevent a double tap during dismissal from opening the wrong recording.

### 6. Daily ticket and the return to the journal

[GushStore](Gush/Model/GushStore.swift#L81) · [SheetDate](Gush/Home/SheetDate.swift#L145) · [RevealScreen](Gush/Reveal/RevealScreen.swift#L127) · [MomentSheet](Gush/Life/MomentSheet.swift#L36)

- [x] ~~Replace the fixed four-recording count with consecutive days meeting the daily Gem goal.~~
- [x] ~~Use save time for both Gems and ticket streaks. Keep the recording date for journal history.~~
- [ ] Show readable progress such as “1 of 2 Gems” alongside the sockets. Explain gold when earned and the existing bonus gem multiplier on later recordings.
- [x] ~~Support flip, corner peel, tap alternatives and automatic placement into the first grid cell.~~
- [ ] On placement failure, return the item to a clearly available retry state. Verify it never counts as placed or publishes to Messages prematurely.
- [ ] Show an audio-only message when the transcript is missing. Play and duration are already available.
- [ ] Make a missing audio file distinguishable from a missing transcript. Preserve any surviving text or art and provide a clear way back.

## P1 · Before handing the demo to testers

### Reminders and returning from a notification

[OnboardingFlow](Gush/Onboarding/OnboardingFlow.swift#L1037) · [ProfileScreen](Gush/Profile/ProfileScreen.swift#L13) · [ReadyNotice](Gush/Model/ReadyNotice.swift)

- [ ] Use one persisted reminder schedule. Onboarding saves routine times, Profile starts with its own three selections, and only sticker-ready notices are scheduled.
- [ ] Let users edit the daily goal independently of reminders. Make zero reminders valid for every goal.
- [ ] Implement scheduling, edits and cancellation before exposing reminders. Handle permission denial, time-zone changes and turning reminders off.
- [ ] Remove the temporary personal-nudge and lock-screen toggles until they control real behavior. Default to generic notification text.
- [ ] Route a ready notification to its sticker or the tray after cold and warm launches. Handle an already peeled sticker and defer navigation while recording.
- [ ] Reconcile pending and delivered notices on launch. Unique request identifiers currently live in memory, so cancellation after relaunch can miss an earlier notice.
- [ ] Reconcile when generation finishes late or the app is suspended. Never promise a peel based solely on an elapsed timer.

### Recording reliability and control

[RecordingLibrary](Gush/Recordings/RecordingLibrary.swift) · [TalkScreen](Gush/Talk/TalkScreen.swift#L92) · [StickerGeneration](Gush/Model/StickerGeneration.swift#L145)

- [ ] Exercise permission denied, Settings return, no speech permission, unsupported language, offline use and unavailable model assets independently.
- [ ] Exercise pause/resume, background Keep or Let it go, calls, headset removal and audio route changes. Confirm the saved duration excludes pauses and the mic stops on exit.
- [ ] Decide what to do with silence, accidental short clips and very long recordings. The model prompt uses the first 6,000 transcript characters. Check how representative the resulting sticker is.
- [ ] Avoid losing a draft on a save error. Closing the error flow can remove the temporary file. Explain the consequence and offer retry or recovery.
- [ ] Add immediate retry for failed sticker persistence. The existing alert asks users to reopen the app. Check corrupt journal and low-storage behavior without overwriting existing notes.
- [ ] Decide whether waiting should block listening. The archive currently lists opened stickers only. A useful option is “Play recording” in the tray while the art stays hidden.
- [ ] Decide whether to keep the old mood and transcript-review concepts. Done currently saves directly. Remove outdated references if this remains the intended flow.

### Archive, playback and day boundaries

[LifeScreen](Gush/Life/LifeScreen.swift#L89) · [MomentSheet](Gush/Life/MomentSheet.swift#L103) · [HomeScreen](Gush/Home/HomeScreen.swift#L401)

- [ ] Explain Your Life after the first placement. Keep the calendar button as the discoverable alternative to pinching. Give empty history and pending-only days meaningful feedback.
- [ ] Test midnight while Home stays visible. The date ticket refreshes every minute while the grid reads the current date separately. Verify both advance together on foreground and time-zone changes.
- [ ] Preserve the existing overnight behavior. A late peel lands on today's Home and remains in the original recording day's archive. Show enough date context to explain it.
- [ ] Make busy days scrollable or otherwise reachable. The archive compresses all rows into a fixed area. Check 1, 2, 10 and 20 moments, wide artwork and small phones.
- [ ] Ensure closing playback, opening another note or entering the archive stops competing audio. Add an accessible close action to the moment sheet.
- [ ] Word highlighting currently estimates position by elapsed fraction. Use speech timings or simplify the effect if it visibly drifts during pauses.
- [ ] Check that grid swaps survive relaunch and new sticker insertion. Provide an accessible reorder alternative and avoid triggering rearrangement during scrolling.

### Profile, privacy and demo cleanup

[ProfileScreen](Gush/Profile/ProfileScreen.swift#L60) · [RootView](Gush/RootView.swift#L200) · [MessagesStickerPublisher](Gush/Stickers/MessagesStickerPublisher.swift) · [MessagesViewController](GushMessages/MessagesViewController.swift)

- [ ] Keep name editing, icon selection, goal, real notification preferences and build number. Remove the rolling free-week dates and hardcoded weekly price.
- [ ] Gate sample history, every-screen gallery, practice rewards and replay onboarding behind development tools. Replaying onboarding can save a real welcome note and change settings.
- [ ] Provide a dedicated disposable demo journal and profile. Reset only that data between walkthroughs. Isolate preferences, notices and Messages exports as well as recordings.
- [ ] Explain that placed sticker images are automatically exported to Messages and may contain personal words. Add a choice to opt out and remove existing exports. The extension should never receive audio or journal metadata.
- [ ] Test Messages with the signed App Group, an empty tray, a newly placed sticker, a reopened conversation and failed exports. Distinguish configuration failure from a legitimately empty tray.
- [ ] Add deletion for a real moment with confirmation. Remove its audio, transcript, artwork, queue entry, pending job, placement, notice and shared PNG. Decide explicitly whether deleting changes earned progress.
- [x] ~~Update the [README](README.md) to describe the current recording, ticket, sticker and playback flow.~~

## P2 · Before public release

- [x] ~~Keep the journal on device without cloud recovery or account sign-in.~~
- [ ] Either keep the product free or implement real purchases, products, eligibility, entitlement restoration, cancellation and billing states. Today both paywall actions dismiss, and Restore, Terms and Privacy have empty handlers.
- [ ] Provide working privacy and terms destinations. Document audio, transcripts, on-device generation, shared images, backup behavior, diagnostics and deletion in plain language.
- [ ] Verify file protection, backup policy, export and recovery for a private journal. Test migrations with real older journal fixtures and partial audio loss.
- [x] ~~Lock the daily goal at the first save each day. Older entries use the current goal until their next save persists it.~~
- [x] ~~Disable remote diagnostics and record successful model timing locally under StickerTiming.~~
- [ ] Profile a large journal. The store rewrites journal JSON on changes and the archive filters entries per day. Measure save latency, startup, memory, Messages loading and scrolling before optimizing.
- [ ] Review every screen with large text, VoiceOver, Reduce Motion, increased contrast and small display sizes. Check focus after modal transitions, touch targets, countdown announcements and non-gesture alternatives.
- [ ] Validate artwork across styles, long names, multilingual notes and sensitive transcripts. Check legibility, clipping, repeated styles and whether a sticker misrepresents what was said.
- [ ] Check signed device builds, extension provisioning, model availability, Metal effects, heat, interrupted installs and upgrade persistence. Keep the release wait configurable independently of demo fixtures.

## Acceptance checklist

These are proposed tests, not recorded passes. Existing [UI tests](GushUITests) cover pieces including hold, welcome placement, queue, reorder, profile, playback transitions and Messages publishing. The welcome test starts at the recording step and checks placement, the first Gem reveal and plans.

| Run | Pass condition |
| --- | --- |
| 1. Clean install | No launch fixture. Set a goal of two recordings, pick two times, record, choose an icon, peel and place the first sticker, see one Gem land, close plans and tap to hear the note. |
| 2. Second recording | Confirm the deadline, see +1 Gem and gold, then verify the tray is waiting even after successful on-device generation. |
| 3. Close and return | Terminate during the wait. Reopen with the original deadline, two gems and no duplicate note. Unlock, flip, peel and replay. |
| 4. Prove persistence | Swap the two stickers. Cold-launch again. Verify grid order, audio, ticket and empty queue. Open Your Life and return. |
| 5. Mixed queue | One ready, two waiting, one processing. Home shows Peel and +3. Unlock another with the tray open. Peel one and verify the remaining count. |
| 6. Device differences | Repeat with and without the model, with speech denied and with slow generation. Same wait rule, honest artwork, playable audio. |
| 7. Failure and interruption | Deny mic, recover in Settings, pause, background, discard, retry a failed save and retry failed placement. Count only successful saves. |
| 8. Goal boundaries | Test goals 2 and 5, an extra Gem, a goal change and a recording spanning midnight. Check the ticket, counter and archive together. |
| 9. Notifications | Test foreground, background, killed app, denied alerts and stale taps. No premature peel or duplicate reveal. |
| 10. Real hardware | Verify speech, model output, haptics, animation pacing and Messages on a signed phone. Use the MacBook Air for simulator tests. |

**Next priority** — Verify the two-recording walkthrough on a supported iPhone, then address the P1 tester checklist.
