# Brief: port the tick flow from Android to iOS

You are porting a finished animation flow from the Android exploration app in this repo to the
real iOS app. This is a native rebuild in Swift, with SwiftUI for the screens and Metal where the
iOS app already draws with Metal. Nothing is wrapped, embedded or translated mechanically. The
Android version is the reference: it has been tuned by hand, beat by beat, on a real phone, so
every timing, curve, colour, sound cue and haptic below is a decision. Match them exactly.
Where this brief and the Android source disagree, **the source wins**.

## 1. What you're building

When someone finishes talking on the recording screen and presses the tick, three things happen
in order:

1. **The seal.** The chest's front closes over the screen. The thoughts are sealed in, the chest
   locks, the camera pulls back to the whole chest, and a 2-hour countdown winds up around it.
   The words say the thoughts are safe and that this chest opens in 2 hours with a sticker
   inside. Then a **Continue** button appears.
2. **The coin.** Continue clears the screen, a beam of blue energy pours in, splashes, and ends
   on a gold coin landing.
3. **The cheer.** Once the coin lands: "Nice one! 🎉", how many of today's talks are done
   ("1 of 2 talks done today"), a row of progress coins, and what's left.

## 2. Where things are

**Android, the source of truth.** All paths are under
`android-exploration/app/src/main/kotlin/dev/pipper/gush/explore/coin/`.

| File | What it holds |
|---|---|
| `TickFlowScreen.kt` | The whole flow: the `Flow` timings object, the recording screen, `VoiceDrawing`, `drawSeal()` (the seal animation), `drawDial()` (the chest + ring + clock), `SealWords`, `CoinWords`, the frame loop |
| `SealFeedback.kt` | The seal's sound and haptic cue track |
| `CoinMomentScene.kt` | The coin moment: `CMTime` timeline, the `Energy` colours, `BeamHead.Shield`, `CoinPalette.Colour`, every drawing step |
| `CoinSound.kt`, `CoinHaptics.kt` | The coin moment's sound and haptic tracks |
| `VoiceLevel.kt` | The live mic level that drives the voice drawing |
| `SealLabScreen.kt`, `CoinMomentScreen.kt` | Debug labs to replay each animation, with a scrubber and speed control |
| `ScreenMenu.kt` | The lab navigation menu (debug only) |
| `android-exploration/FEEDBACK.md` | Why each coin moment beat is sound, haptic, or both |
| `android-exploration/tools/make_sfx.py` | Synthesises every sound from scratch |
| `android-exploration/app/src/main/res/raw/sfx_*.wav` | The rendered sounds |

**iOS, where it goes:**
- `Gush/Talk/CoinMoment/` already has an **older** Metal port of the coin moment
  (`CoinMomentScene.swift`, `CoinMomentRenderer.swift`, `CoinMomentView.swift`).
  `Gush/Talk/TalkScreen.swift` shows it after recording. Update that port to match Android; don't
  start a second one. Section 5 lists what changed since.
- The chest's geometry comes from `Gush/Home/HomeControls.swift` (`ChestOutline`), the chest on
  Home. The chest in this flow must end exactly as Home draws it.

Read the Android files in full before writing anything. Section 3 onwards summarises them so you
know what to look for; it doesn't replace them.

## 3. Timing

**Units.** All seal timings are real seconds from the tick press. They live in `Flow` in
`TickFlowScreen.kt`. Several are derived values, recomputed from tunable ones. Current values:

| Name | Value (s) | What happens |
|---|---|---|
| `CLOSE` | 0.05 | the two wooden halves start moving in |
| `SHUT` = CLOSE + `closeLen` (0.45) | 0.50 | they meet and shut |
| `LOCK` = SHUT + `lockGap` (0.2) | 0.70 | the lock starts coming in |
| `LOCKED` = LOCK + `lockLen` (0.22) | 0.92 | the lock lands on the wood |
| `ZOOM` = LOCKED + `hold` (0.3) | 1.22 | the camera starts pulling back |
| `ZOOMED` = ZOOM + `zoomLen` (1.3) | 2.52 | the whole chest is in place |
| `RING_IN` = ZOOMED + 0.05 | 2.57 | the ring sweeps on and the clock rolls up |
| `RING_DONE` = RING_IN + 0.9 | 3.47 | the clock reads ~2:00:00 and counts down |
| `WORDS` = ZOOMED − 0.2 | 2.32 | the headline rises in |
| `BODY` = RING_DONE | 3.47 | the line under the clock rises in |
| `BUTTON` = RING_DONE + 0.25 | 3.72 | Continue rises in and becomes tappable |
| `OUT` | 0.4 after Continue | the seal clears |
| `COIN` | 0.25 after Continue | the coin moment starts |

**The coin moment's timeline.** `CMTime` in `CoinMomentScene.kt`: POUR_START 0.15, IMPACT 0.9,
POUR_END 1.5, DRAIN_END 1.9, COIN_PEAK 2.22, COIN_LAND 2.52, TOTAL 3.3.

**`CMTime.PACE = 0.5` is baked in.** The coin moment plays at half its timeline rate, so
`coinT += dt * 0.5` and it takes 6.6 real seconds. This is the approved speed: in the flow it
always plays at PACE.

**Frame clock.** Use `CADisplayLink`, or the existing renderer's per-frame tick. Clamp `dt` to
≤ 0.05 s, as Android does. Everything is a pure function of `since` (seal) or `coinT` (coin), so
scrubbing in a lab is just setting the time.

**Easing.**
- Copy `easeInCubic`, `easeOutCubic`, `easeInOutCubic`, `easeOutBack`, `remap`, `lerp` exactly.
- `remap` clamps to 0–1.
- `easeInOutCubic(t) = t < .5 ? 4t³ : 1 − (−2t+2)³/2`.

## 4. Screens, step by step

### 4.1 Recording screen (Talking)

**Layout, top to bottom:**
- the recording clock, `m:ss`, 20pt semibold, Ink at 62%
- the question "What made today\nfeel like today?", 32pt bold, line height 36, centred
- the voice drawing, centred in the remaining space
- three buttons: cross, tick (glassy green), pause

**Voice drawing** (`VoiceDrawing`): 3 concentric ink loops in a 300pt square, 48 points each.
- Each loop's radius: `min·(0.3 − ring·0.06)·(1 + 0.18·level·(1 − ring·0.25))`.
- Wobble: `level·0.18·sin(5a + 7·ambient + ring) + 0.04·sin(3a − 4·ambient + 2·ring) + 0.012·sin(boil·12.9 + 7.3i + ring)`, where `boil = floor(ambient·8)`. The boil gives a hand-drawn shimmer at 8 fps.
- Stroke: `3.2 − 0.6·ring` pt, Ink at alpha `1 − 0.3·ring`, round joins.

**Mic level** (`VoiceLevel.kt`). Use `AVAudioEngine`'s input tap.
- Compute RMS, then dBFS.
- Map with `target = clamp((db + 50) / 35)`.
- Smooth each frame: `level += (target − level) · (target > level ? 0.6 : 0.15)`.
- Keep no audio, and keep listening until SHUT.
- If mic permission is denied, use the pretend `voice(t)` function.
- On iOS, coordinate with the real recording pipeline rather than opening a second session.
  Recording is already running there, so tap the level from it.

### 4.2 The seal (`drawSeal`, `SealWords`)

**What's on screen when:**
- The recording screen stays visible until SHUT, then is removed.
- The seal draws on top from the moment the tick is pressed.

**Close-up.**
- The chest is drawn by `drawDial` at pop `bigPop = screenWidth · closeW(2.8) / unit`, where
  `unit = 124 · 0.74 · 46/62` pt (the chest's width at pop 1).
- It's centred so the seam (`SEAM = 0.4575` of chest height, the middle of the gold band) sits
  at screen centre. At that size the screen is all wood, with the band across the middle.

**Closing, CLOSE → SHUT.** The two halves rush in from off-screen.
- `close = easeInCubic(remap(since, CLOSE, SHUT))`.
- `apart = (1 − close) · screenHeight · 0.75`.
- The top half is the chest translated up by `apart`, then clipped to above the seam.
- The bottom half is the chest translated down by `apart`, then clipped to below the seam.
- **Translate first, then clip.** The reverse order makes the halves pass through each other.
- The lock isn't drawn while closing.

**Jolts.**
- `jolt(at, amount)`: `k = remap(since, at, at + 0.28)`, then `sin(50k)·(1−k)·amount` pt, applied
  vertically.
- 7 pt at SHUT, 4 pt at LOCKED.

**Lock, LOCK → LOCKED.** It pops in from outside the phone, towards the wood.
- Its scale goes `lerp(lockFrom 1.3, 1.0, easeInCubic(lk))`.
- After landing it bumps once: `1 + 0.06·sin(πk)·(1−k)` over 0.25 s.
- It's drawn at **`LOCK_SIZE = 0.75`** of the Home lock's size. The user tuned this. It's smaller
  than Home on purpose.
- It scales about the lock's own centre.

**Pull back, ZOOM → ZOOMED.**
- `zoom = easeInOutCubic(remap(…))`.
- Interpolate the pop in **log space**: `pop = exp(lerp(ln bigPop, ln smallPop, zoom))`, so the
  move reads as one steady move away.
- `smallPop = RING_POP = 210/124`. The chest centre ends at `(W/2, H·CHEST_Y 0.47)`.
- The centre moves in step with the scale: `zk = (bigPop − pop)/(bigPop − smallPop)`.
- **Nothing breathes or pulses once it's in place.** This was removed on purpose: no breathing
  scale and no per-second bead pulse.

**Ring and clock.**
- From RING_IN, the ring sweep goes `easeInOutCubic(remap(RING_IN, RING_DONE)) · fractionLeft`.
- The clock text fades in over 0.2 s.
- While the ring winds, the time shown rolls up as `remaining · eased`. After that it's the live
  countdown.
- Format: `h:mm:ss`, using `ceil` of the seconds left.
- **Glint:** a light runs over the gold every 3.2 s, starting after BUTTON. The user hasn't
  objected to it.

**`drawDial` geometry and colours.** Port it exactly. It's the Home chest:
- **Frame, lid boards, body boards, band:** from `ChestOutline` (normalised points are in the
  Kotlin).
- **Lock:** an octagon, left 0.342, right 0.658, top 0.284, bottom 0.609, cuts 0.085/0.088, with
  a keyhole.
- **Ring:** open at the bottom with a 100° gap; the arc starts at 140° and sweeps 260°. It's a
  gradient from RingTop to RingBottom over a track of RingBottom at 18%.
- **Clock:** 30pt × pop, drawn in the gap.
- **Colours:** RingTop `#D65C12`, RingBottom `#FFAD00`, gold `#FFC900`, goldDeep `#DB9E00`,
  wood `#B05729`, woodLight `#D47036`, chestInk `#4D2108`, Muted `#8C8580`, Ink `#1D1B19`,
  Paper `#FBF8F2`.

**Words** (`SealWords`). Each element rises in over 0.4 s: easeOutCubic, 18pt travel, alpha from
0. Copy them exactly.

| Text | Style |
|---|---|
| "Today's thoughts are" | Ink, 28pt bold |
| "sealed & safe 🔒" | RingTop, 36pt black |
| "Come back and **open this chest**\nin **2 hours**. A **sticker** is waiting ✨" | 18pt semibold, centred. Body in Muted; the **bold** parts in Ink black, except "sticker", which is RingTop black |

- The headline group sits at status bar + 56pt. The first line rises at WORDS, the second 0.12 s
  later.
- The body sits at `chestY + 105·RING_POP/1.7 + 62` pt and rises at BODY.
- Continue is a full-width black pill, 28pt side margins, "Continue" in Paper, 18pt bold,
  17pt vertical padding. It rises at BUTTON and is only tappable from BUTTON on.
- After Continue, everything leaves over OUT (`outU = easeInCubic(remap(out, 0, 0.4))`). The
  words fade and drift up 30pt, and the chest shrinks by `0.7·outU`.

### 4.3 The coin moment

**Settings:** `space = true`, `palette = CoinPalette.Colour`, `head = BeamHead.Shield`, Paper
background.

**Changes since the current iOS port.** Diff `CoinMomentScene.kt` against
`CoinMomentScene.swift` to find all of them, and check at least these:
- **Colour.** The beam is a blue energy material: night `#04061A`, deep `#0A1450`,
  royal `#2338E0`, blue `#3F6BFF`, ice `#9FC4FF`. The lake and rings are blue too. The core glow
  is toned down, at alpha 0.12/0.2/0.12.
- **Shield head, the default.** Ten ribbons wound by `twistAngle(y) + phase` along the rope edge,
  drawn in two passes: the far side dim, the near side bright. Strokes in blue/ice/white with a
  slow shimmer. They reach 30–40% down the beam. The user loves this spiral. Match it carefully
  and with no jitter.
- **Removed: the sonic booms and the ripples.** Their drawing is deleted. `Choreo.booms` stays
  only because the haptics use its times.
- **Full-frame fills.** Fills that cover the whole frame use an explicit huge rect (-3000 to 3000
  around the centred design space), not a quarter-frame rect.
- **Pace.** PACE 0.5, as described in section 3.

**Design space:** 760 units, origin at the frame centre, ground at +230. The coin rests at
`ground − 66`, in the lower middle of the screen.

### 4.4 The cheer (`CoinWords`)

**Timing and motion.** Starting at `COIN_LAND + 0.12` in coin time, four rows rise in, each over
0.2 s of coin time with 16pt travel. Stagger them by 0, 0.06, 0.1 and 0.16.

**Placement:** at the top, status bar + 64pt, with 28pt side margins.

| Row | Not done yet (e.g. 1 of 2) | All done (e.g. 2 of 2) |
|---|---|---|
| 1 | "Nice one! 🎉" | "Today's done! 🎉" |
| 2 | "**1 of 2** talks done today" | "**2 of 2** talks done today" |
| 3 | progress coins | all coins gold |
| 4 | "**One more** and today is **complete** ✨" ("N more" when more than one is left) | "Every talk today, **kept** ✨" |

**Styles:**
- Row 1: Ink, 36pt black.
- Row 2: 22pt semibold. "N of X" in RingTop black, the rest in Muted.
- Row 3: one 22pt circle per daily talk, 10pt apart. An earned talk is gold `#FFC900` inside
  goldDeep (78% inner radius). A talk still to do is a Muted 45% ring, 2pt stroke.
- Row 4: 18pt semibold. "One more"/"N more" in Ink black and "complete" in RingTop black. In the
  done version, "kept" is in Ink black. Everything else in Muted.

**Real data.** Android hard-codes 1 of 2. On iOS, wire it to the real daily commitment count:
two or more talks a day, and Home already shows what is still owed today.

**After it settles,** a tap anywhere starts a new talk.

## 5. Sound

**Reuse the WAVs as they are.** Every sound is synthesised by `tools/make_sfx.py`, from code and
not from licensed samples. Add the `sfx_*.wav` files to the iOS bundle unchanged. Retune a sound
by editing the script and re-running `python3 tools/make_sfx.py`.

**Playback.**
- One-shots always play at normal speed, even in slow motion.
- The two loops (the pour and the churn) follow the timeline every frame. Their volume and rate
  change, so use `AVAudioEngine` with `AVAudioUnitVarispeed` (or `AVAudioUnitTimePitch`).
- Pausing, scrubbing or replaying silences everything at once.
- Fire a cue when playback **crosses** its time going forward: `prev < t ≤ now`.
- Use an audio session category that plays with the ring/silent switch the way the rest of the
  app's feedback does. Check what `TalkScreen` uses.

**Seal cues** (`SealFeedback.kt`; times are `since`):

| Time | Sound | Volume | Rate | Notes |
|---|---|---|---|---|
| CLOSE → SHUT | — | | | **silent on purpose**, so the shut hits out of nowhere |
| SHUT | `sfx_seal_slam` | 1.0 | 1 | two metal plates slapped flat together; a tiny second slap 18 ms later |
| LOCKED | `sfx_seal_lock` | 0.9 | 1 | metal clack, then the latch catching 75 ms later |
| ZOOM | `sfx_seal_settle` | 1.0 | `1.3 / zoomLen` | a warm chord sliding up into tune, landing as the chest stops, with a soft thum. Pitched above 300 Hz on purpose: phone speakers drop anything lower |
| RING_IN → RING_DONE | `sfx_seal_wind` × 21 | 0.45 → 0.8 | 0.9 → 1.35 | one ratchet click per step of the eased clock roll: click *i* of 22 sits at `RING_IN + (RING_DONE−RING_IN) · inverseEaseInOutCubic(i/22)`, so they speed up and slow down with the ring |
| RING_DONE | `sfx_seal_set` | 0.8 | 1 | two soft wooden notes, G5 then D6 |
| after RING_DONE | — | | | no per-second tick |

**Coin cues** (`CoinSound.kt`; times are `coinT`):

| Time | Sound | Volume |
|---|---|---|
| POUR_START → IMPACT | space-pour loop | volume 0.12 → 0.7 and rate 0.85 → 1.35, both on easeInQuad |
| when the pour stops | `sfx_pour_space_tail` | at the loop's last volume and rate |
| IMPACT | `impact` | 0.75 |
| each `Choreo.sprays` time | `patter` | 0.18–0.45 by intensity |
| IMPACT → POUR_END | churn loop | volume 0.3 → 0.75 and rate 0.9 → 1.45 by intensity |
| POUR_END | `gurgle` | 0.8 |
| POUR_END + 0.02 | `tumble` | 0.7 |
| DRAIN_END | `plip` | 0.85 |
| DRAIN_END + 0.05 | `lap` | 0.35 |
| COIN_LAND | `clink` | 1.0 |
| COIN_LAND + 0.05 | `lap` | 0.3 |
| COIN_LAND + 0.1 | `sparkle` | 0.32 |

The loops' rates are also multiplied by `slow(speed) = lerp(0.8, 1, speed)`. In the flow, speed
is 1.

## 6. Haptics

**Use Core Haptics (`CHHapticEngine`).** Android only had predefined clicks, so each Android
effect maps to an iOS transient. Tune these numbers by feel on a real iPhone, but keep the
ordering and the restraint:

| Android | Core Haptics transient |
|---|---|
| Texture tick | intensity 0.3, sharpness 0.4 |
| Tick | 0.5, 0.6 |
| Click | 0.75, 0.7 |
| Heavy click | 1.0, 0.85 (sharp: these are the "metal slap" hits) |
| Pulse (raw buzz, N ms) | continuous event, intensity 1.0, sharpness 0.5, duration N ms |

**Rule:** in any one frame only the strongest crossed haptic plays.

**Seal haptics:**

| Time | Haptic |
|---|---|
| CLOSE → SHUT | **nothing**; the user asked for silence here |
| SHUT | one Heavy: a single sharp hit, like two metal plates slapping. Not a burst, not a rebound |
| LOCKED | one Heavy, exactly the same as the shut |
| ZOOM → ZOOMED | 11 Texture ticks at `ZOOM + zoomLen · inverseEaseInOutCubic(i/12)`: closest together mid-move, spreading as it slows |
| ZOOMED | one Click, the chest coming to rest |
| RING_IN → RING_DONE | a Texture tick with each ratchet click |
| RING_DONE | one Click |
| Continue tap | the system's light button tap |

**Coin haptics** (`CoinHaptics.kt`, `FEEDBACK.md`):
- **IMPACT:** Heavy.
- **IMPACT + 0.06 → POUR_END:** a pressure rumble. Each step is chosen by intensity: Texture
  below 0.25, Tick below 0.5, Click below 0.7, Heavy below 0.85, and above that a 25–40 ms
  pulse. Steps come every `lerp(0.075, 0.045, i)` s, with room left after a pulse.
  **On iPhone, make this a real swelling continuous event** driven by intensity, with the boom
  kicks as transients on top. The Android tick stream was only a workaround for a weak motor.
- **Each boom time between IMPACT and POUR_END:** Heavy, or a 50 ms pulse once intensity is past
  0.7.
- **POUR_END:** nothing. The rumble stopping dead is the signal.
- **DRAIN_END:** Click.
- **COIN_LAND:** Heavy, then a Tick at COIN_LAND + 0.21.

## 7. Debug labs

Port the **seal lab**, and update the existing coin exploration screen, as debug-only screens
behind a launch argument. Use whatever mechanism `RootView` already uses for screen names.

Each lab needs:
- the animation looping: a 0.6 s lead-in, then a 1.6 s hold at the end
- Play/Pause and Replay
- a scrubber that silences sound and haptics while you drag
- speed at 1×, 0.5× and 0.25×
- Sound and Haptics toggles

The seal lab draws the recording screen behind the seal until SHUT. Anything you tune goes into
`Flow`, so the real flow and the lab play the same thing.

## 8. Rules for this repo

- **Read `AGENTS.md` and `MACHINE.md` first.**
  - All simulator work happens on the MacBook Air through `Scripts/air.sh`. Never run a simulator
    on the main Mac.
  - The simulator was put on hold on 2026-12-14 because the Air was overloaded. **Ask the user
    before using it**, and do compile-only checks until they say yes.
- **Commits.** Stage files by name, never with `git add -A`, `git add .` or `git commit -a`.
  Check `git show --stat HEAD` before pushing. Don't commit unless the user asks.
- **Design rules:**
  - Light only.
  - Never describe the mechanic ("you talk, you get a sticker").
  - No hints of the sticker before the reveal.
  - Motion follows Disney's principles: a physical cause for every move.
  - Every element must earn its place.
  - Don't add anything that isn't in the Android version. If something seems missing or wrong,
    ask instead of inventing it.
- **Leave the Android app alone.** It stays the reference.

## 9. Done means

1. The flow plays end to end on iOS: talk, tick, seal, Continue, coin, cheer, tap to talk again.
2. Side-by-side recordings of iOS and Android, sampled at 10 fps, match beat for beat.
   - In the seal: the halves meeting at the band, the lock landing small, the log-space pull
     back ending on the Home chest, the ring and clock roll, the words.
   - In the coin: the shield spiral, the blue lake, no booms or ripples, the coin landing and the
     cheer.
3. Unit tests check that the seal cue list and the coin cue list fire at the times in sections 5
   and 6, and that each cue fires once when playback crosses it. Scrubbing must fire nothing.
4. On a real iPhone, the user confirms the shut and the lock feel like one sharp metal slap, the
   zoom out rolls under the thumb, and the settle chord is audible through the phone speaker.
5. Nothing from Android is left out silently. List anything you couldn't match, and why.
