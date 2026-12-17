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
   locks, the camera pulls back to the whole chest, and a 2-hour countdown (`2h : 00m`) winds up
   around it, holds for 2 seconds, then clicks and starts draining to `1h : 59m`. The words say
   today's thoughts are sealed & safe and that only you can open this. Then a **Continue** button
   appears.
2. **The coin.** Continue triggers cartoon cloud banks sweeping in to cover the seal, sucking into
   a swirling vacuum throat at the top-center, and launching a bright blue cel-shaded comic beam
   onto a two-tier pink podium. The beam splashes and cuts off; a gold **clover coin** drops from
   the top edge inside the beam's tapering comet-plume tail, bounces off the podium, and lands
   with sparkles and a sunlit sky sunburst behind it.
3. **The cheer.** Once the coin lands: `"Nice one! 🎉"`, how many of today's talks are done
   (`"1 of 2 talks done today"`), a row of clover-green progress coins, what's left, and
   `"Tap anywhere to talk again"`.

## 2. Where things are

**Android, the source of truth.** All paths are under
`android-exploration/app/src/main/kotlin/dev/pipper/gush/explore/coin/`.

| File | What it holds |
|---|---|
| `TickFlowScreen.kt` | The whole flow: `Flow` timings & `coinTime()`, recording screen, `VoiceDrawing`, `drawSeal()`, `drawDial()`, `clockHM()`, `SealWords`, `CoinWords`, frame loop |
| `SealFeedback.kt` | The seal's sound and haptic cue track |
| `CoinMomentScene.kt` | The coin moment: `CMTime`, `Choreo`, `sceneShakeOffset()`, `beamHeadY()`, `BeamHead.Comic`, `CoinPalette.Colour`, comic contact & blast effects |
| `ComicBeam.kt` | `drawComicBeam()`: 5-band blue/cyan cel beam, leading teeth, speed streaks, tapered comet-plume `tailCap` |
| `Podium.kt` | `drawPodium()`, `PODIUM_Y`, `sceneTop()`: two-tier pink podium, sky backdrop, 3D-projected dynamic coin shadow |
| `CloverCoin.kt` | `cloverCoinPose()`, `drawCloverCoin()`: gold clover coin projection, off-screen descent inside tail core, bounce, sparkles |
| `CartoonClouds.kt` | `CLOUDS` AGSL fragment shader (port to Metal on iOS): 3-bank cartoon clouds, vacuum curl, blast parting, sky sunburst |
| `GasWake.kt` | `gasWake()`: uniform bindings for `CLOUDS` (and legacy `GAS` smoke shader) |
| `CloudWake.kt` | `drawCloudWake()` & `drawVapor()`: non-shader fallback (iOS uses Metal, so port `CLOUDS`) |
| `CoinSound.kt`, `CoinHaptics.kt` | Cloud charge, launch, podium-mode & lake-mode sound and haptic tracks |
| `VoiceLevel.kt` | The live mic level that drives the voice drawing |
| `SealLabScreen.kt`, `CoinMomentScreen.kt` | Debug labs to replay each animation, with a scrubber, toggles and speed control |
| `ScreenMenu.kt` | The lab navigation menu (debug only) |
| `android-exploration/FEEDBACK.md` | Original design rationale for lake-mode coin beats (see `CoinSound.kt`/`CoinHaptics.kt` for `podium = true` and cloud charging additions) |
| `android-exploration/tools/make_sfx.py` | Synthesises every sound from scratch |
| `android-exploration/app/src/main/res/raw/sfx_*.wav` | The 21 rendered sounds |

**iOS, where it goes:**
- `Gush/Talk/CoinMoment/` already has an **older** Metal port of the coin moment
  (`CoinMomentScene.swift`, `CoinMomentRenderer.swift`, `CoinMomentView.swift`).
  `Gush/Talk/TalkScreen.swift` shows it after recording. Update that port to match Android; don't
  start a second one. Section 4.3 lists everything that changed since.
- The chest's geometry comes from `Gush/Home/HomeControls.swift` (`ChestOutline`), the chest on
  Home. The chest in this flow must end exactly as Home draws it.

Read the Android files in full before writing anything. Section 3 onwards summarises them so you
know what to look for; it doesn't replace them.

## 3. Timing

**Units.** All seal timings are real seconds from the tick press, and cloud-charge timings (`out`)
are real seconds from pressing Continue. They live in `Flow` in `TickFlowScreen.kt`. Several are
derived values, recomputed from tunable ones. Current values:

| Name | Value (s) | What happens |
|---|---|---|
| `CLOSE` | 0.05 | the two wooden halves start moving in |
| `SHUT` = CLOSE + `closeLen` (0.45) | 0.50 | they meet and shut |
| `LOCK` = SHUT + `lockGap` (0.2) | 0.70 | the lock starts coming in |
| `LOCKED` = LOCK + `lockLen` (0.22) | 0.92 | the lock lands on the wood |
| `ZOOM` = LOCKED + `hold` (0.3) | 1.22 | the camera starts pulling back |
| `ZOOMED` = ZOOM + `zoomLen` (1.3) | 2.52 | the whole chest is in place |
| `RING_IN` = ZOOMED + 0.05 | 2.57 | the ring sweeps on and the clock rolls up |
| `RING_DONE` = RING_IN + 0.9 | 3.47 | the clock reads `2h : 00m`, ring full |
| `TWO_HOUR_HOLD` | 2.0 | how long `2h : 00m` sticks before draining |
| `DRAIN_START` = RING_DONE + `TWO_HOUR_HOLD` | 5.47 | sharp tick + haptic; clock drops to `1h : 59m` and ring drains |
| `WORDS` = ZOOMED − 0.2 | 2.32 | the headline rises in |
| `BODY` = RING_DONE | 3.47 | the line under the clock rises in |
| `BUTTON` = RING_DONE + 0.25 | 3.72 | Continue rises in and becomes tappable |

**Post-Continue (`out`, real seconds from Continue):**

| Name | Value (s) | What happens |
|---|---|---|
| `COVERED` | 2.45 | clouds fill the screen; remove the seal under solid cloud, show podium |
| `CHARGE` = COVERED + 0.12 | 2.57 | cloud suction & rising charge loop begin |
| `COMPRESS` = CHARGE + 4.0 | 6.57 | vacuum throat squeezes; heavier pulses build off-screen |
| `COIN` = RELEASE − 0.96 | 6.86 | `coinTime(out)` starts advancing above viewport |
| `RELEASE` = COMPRESS + 1.25 | 7.82 | beam launches (`LAUNCHED = RELEASE + 0.12` = 7.94) |
| `FLIGHT` | 0.50 | visible beam flight duration (`ENTRY → IMPACT`) |
| `ENTRY` = (RELEASE − COIN) · PACE | 0.48 | beam enters top edge |

**`Flow.coinTime(out)` mapping:**
- `out < RELEASE`: `(out − COIN) · CMTime.PACE`
- `out < RELEASE + FLIGHT`: `lerp(ENTRY, CMTime.IMPACT, (out − RELEASE) / FLIGHT)` (sped up so visible flight takes 0.50 real seconds)
- `out ≥ RELEASE + FLIGHT`: `CMTime.IMPACT + (out − RELEASE − FLIGHT) · CMTime.PACE`

**The coin moment's timeline.** `CMTime` in `CoinMomentScene.kt`: `POUR_START` 0.15, `IMPACT` 0.9,
`POUR_END` 1.5, `DRAIN_END` 1.9, `COIN_PEAK` 2.22, `COIN_LAND` 2.52, `TOTAL` 3.3.

**`CMTime.PACE = 0.5` is baked in.** After impact (and during the off-screen windup before `RELEASE`),
the coin moment plays at half its timeline rate (`0.5×`), while the visible descent (`RELEASE →
RELEASE + FLIGHT`) is compressed into `FLIGHT = 0.50` s. Both flow and lab share `Flow.coinTime` /
`Flow.elapsed` so scrubbing and audio stay aligned.

**Frame clock.** Use `CADisplayLink`, or the existing renderer's per-frame tick. Clamp `dt` to
≤ 0.05 s, as Android does. Everything is a pure function of `since` (seal), `out` (post-Continue)
or `coinT` (coin), so scrubbing in a lab is just setting the time.

**Easing.**
- Copy `easeInQuad`, `easeInOutQuad`, `easeInCubic`, `easeOutCubic`, `easeInOutCubic`, `easeOutBack`, `remap`, `lerp` exactly.
- `remap` clamps to 0–1.
- `easeInOutCubic(t) = t < .5 ? 4t³ : 1 − (−2t+2)³/2`.

## 4. Screens, step by step

### 4.1 Recording screen (Talking)

**Layout, top to bottom:**
- the recording clock, `m:ss`, 20pt semibold, Ink at 62%
- the question `"What made today\nfeel like today?"`, 32pt bold, line height 36, centred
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
- Keep no audio, and keep listening until `SHUT`.
- If mic permission is denied, use the pretend `voice(t)` function.
- On iOS, coordinate with the real recording pipeline rather than opening a second session.
  Recording is already running there, so tap the level from it.

### 4.2 The seal (`drawSeal`, `SealWords`)

**What's on screen when:**
- The recording screen stays visible until `SHUT`, then is removed.
- The seal draws on top from the moment the tick is pressed.
- After Continue, the seal stays visible underneath the incoming clouds and is removed once
  `out >= Flow.COVERED` (2.45 s).

**Close-up.**
- The chest is drawn by `drawDial` at pop `bigPop = screenWidth · closeW(2.8) / unit`, where
  `unit = 124 · 0.74 · 46/62` pt (the chest's width at pop 1).
- It's centred so the seam (`SEAM = 0.4575` of chest height, the middle of the gold band) sits
  at screen centre. At that size the screen is all wood, with the band across the middle.

**Closing, `CLOSE → SHUT`.** The two halves rush in from off-screen.
- `close = easeInCubic(remap(since, CLOSE, SHUT))`.
- `apart = (1 − close) · screenHeight · 0.75`.
- The top half is the chest translated up by `apart`, then clipped to above the seam.
- The bottom half is the chest translated down by `apart`, then clipped to below the seam.
- **Translate first, then clip.** The reverse order makes the halves pass through each other.
- The lock isn't drawn while closing.

**Jolts.**
- `jolt(at, amount)`: `k = remap(since, at, at + 0.28)`, then `sin(50k)·(1−k)·amount` pt, applied
  vertically.
- 7 pt at `SHUT`, 4 pt at `LOCKED`.

**Lock, `LOCK → LOCKED`.** It pops in from outside the phone, towards the wood.
- Its scale goes `lerp(lockFrom 1.3, 1.0, easeInCubic(lk))`.
- After landing it bumps once: `1 + 0.06·sin(πk)·(1−k)` over 0.25 s.
- It's drawn at **`LOCK_SIZE = 0.75`** of the Home lock's size. The user tuned this. It's smaller
  than Home on purpose.
- It scales about the lock's own centre.

**Pull back, `ZOOM → ZOOMED`.**
- `zoom = easeInOutCubic(remap(…))`.
- Interpolate the pop in **log space**: `pop = exp(lerp(ln bigPop, ln smallPop, zoom))`, so the
  move reads as one steady move away.
- `smallPop = RING_POP = 210/124`. The chest centre ends at `(W/2, H·CHEST_Y 0.47)`.
- The centre moves in step with the scale: `zk = (bigPop − pop)/(bigPop − smallPop)`.
- **Nothing breathes or pulses once it's in place.** This was removed on purpose: no breathing
  scale and no per-second bead pulse.

**Ring and clock (`clockHM`).**
- From `RING_IN`, the ring sweep goes `easeInOutCubic(remap(RING_IN, RING_DONE)) · fractionLeft`.
- The clock text fades in over 0.2 s.
- While the ring winds (`since < RING_DONE`), the time shown rolls up as `clockHM(remaining · ringEase)` (`roundUp = true`).
- From `RING_DONE → DRAIN_START` (`2.0` s hold), the clock freezes at **`2h : 00m`** (`clockRemaining` with `roundUp = true`) and the ring stays full.
- At `DRAIN_START`, `clockRemaining` switches to `roundUp = false` (flooring whole minutes so it drops immediately to **`1h : 59m`**) and the ring begins draining.
- Format (`clockHM`): `"%dh : %02dm"` — digits at `30pt × pop` bold (900), letters `h` and `m` at `0.62×` size on the same baseline, `#A85429`, **no seconds**.
- **Glint:** a light runs over the gold every 3.2 s, starting after `BUTTON`.

**`drawDial` geometry and colours.** Port it exactly. It's the Home chest:
- **Frame, lid boards, body boards, band:** from `ChestOutline` (normalised points are in the
  Kotlin).
- **Lock:** an octagon, left 0.342, right 0.658, top 0.284, bottom 0.609, cuts 0.085/0.088, with
  a keyhole.
- **Ring:** open at the bottom with a 100° gap; the arc starts at 140° and sweeps 260°. It's a
  gradient from `RingTop` to `RingBottom` over a track of `RingBottom` at 18%.
- **Colours:** `RingTop` `#D65C12`, `RingBottom` `#FFAD00`, `ChestGold` `#FFC900`, `ChestGoldDeep` `#DB9E00`,
  `ChestWood` `#B05729`, `ChestWoodLight` `#D47036`, `ChestInk` `#4D2108`, `Muted` `#8C8580`, `Ink` `#1D1B19`,
  `Paper` `#FBF8F2`.

**Words (`SealWords`).** Each element rises in over 0.4 s: `easeOutCubic`, 18pt travel, alpha from 0. Copy them exactly.

| Text | Style |
|---|---|
| `"Today's thoughts are"` | `Ink`, 28pt bold |
| `"sealed & safe"` | `RingTop`, 36pt black |
| `"Only you can open this.\nIt'll be here when you come back."` | 18pt semibold, centred. `"Only you"` in `Ink` black, the rest in `Muted` (deliberately no time or sticker text here) |

- The headline group sits at `chestY − 205pt` (`chestY = maxHeight · CHEST_Y`). The first line rises at `WORDS`, the second 0.12 s later.
- The body sits at `chestY + 105·RING_POP/1.7 + 62` pt and rises at `BODY`.
- Continue is a full-width black pill, 28pt side margins, 12pt bottom margin above safe area, `"Continue"` in `Paper`, 18pt bold, 17pt vertical padding. It rises at `BUTTON` and is only tappable from `BUTTON` on.

### 4.3 The coin moment (`CartoonClouds`, `Podium`, `ComicBeam`, `CloverCoin`, `CoinMomentScene`)

**Settings:** `space = true`, `palette = CoinPalette.Colour`, `head = BeamHead.Comic`, `cartoon = true`,
`podium = true`, `Paper` background (`#FBF8F2`).

**Design space & camera:** `BEAM_DESIGN = 760` units, origin at X centre, ground at `Choreo.GROUND = 230`
(contact surface at `GROUND − 8 = 222`). With `podium = true`, `sceneTop(height, true) = GROUND − 8 − height · PODIUM_Y`
(`PODIUM_Y = 0.68`) and `columnTop = min(−560, frameTop − 300)`. Both podium and scene share `sceneShakeOffset(coinT, ambient, unit)`.

**What changed since the older iOS Metal port:**
1. **Cartoon cloud intake & sky reveal (`CartoonClouds.kt` + `GasWake.kt`):**
   - Port the `CLOUDS` AGSL fragment shader to Metal.
   - Uniforms: `frame`, `clock` (`out`, `nose`, `cover`, `blast`), `energy`, `charge`, `pinch`, `kick`, `speed`, `reward`, `podium`, `intake`, `boom`.
   - Phases: three layered cloud banks rush in to cover the seal (`0 → COVERED`), swirl/stretch toward a throat above top-center (`CHARGE → RELEASE`) with a compression throb, recoil slightly on launch, and part on blast (`IMPACT − 0.06 → IMPACT + 0.42`) to reveal a bright blue sky gradient and rotating golden sunbeams (`reward` around `COIN_LAND`).
2. **Two-tier pink podium & dynamic coin shadow (`Podium.kt`):**
   - Draw `drawPodium(coinT, shake)` behind the clouds once `out >= Flow.COVERED` (sky backdrop `White → #E1F4FF → #83CAFA` blends behind the parting clouds).
   - Two magenta/pink oval tiers centred at `y = height · PODIUM_Y` with diagonal highlights (`#CA0056`, `#FF4388`, `#FF4287`, `#FF9BC2`, `#FF96BB`, `#890044`) and soft floor shadow under the lower tier.
   - When `coinT >= POUR_END` and `pose.rise < 320`, project a two-layer shadow (`#4D0024` penumbra + `#290012` contact umbra) onto the podium top ellipse using `cloverCoinPose`'s height, `roll`, `face`, and `angle`.
3. **Cel-shaded comic beam (`ComicBeam.kt` + `CoinMomentScene.kt`):**
   - Replace the old Shield head with `BeamHead.Comic` (`drawComicBeam`): five nested cyan/blue bands (`#068CE1`, `#1FBBFA`, `#61D2FF`, `#A3E4FF`, `#E7F9FF`), inner speed streaks, leading flare fins & cutaway teeth, and a tapered comet-plume `tailCap` with trailing sparks/wisps.
   - Clip the column bottom at `GROUND − 8` (`podium && t in IMPACT..<DRAIN_END`) so the beam's foot stays locked on the podium top without spilling underneath.
   - Smoothly taper beam `drain` to `0` across `[DRAIN_END − 0.06, DRAIN_END]` (`tailShrink`) so it vanishes cleanly at `DRAIN_END` instead of popping off.
   - Remove the cyan radial `drawStrike` glow at the podium impact point (`drawComicContact` handles the comic impact blast, splash, and cel-shaded ring arcs).
   - Notice `CloudWake.kt` is only Android's API < 33 fallback; iOS runs the Metal equivalent of `CLOUDS`.
4. **Clover coin descending from top edge (`CloverCoin.kt`):**
   - Replace the plain coin with `drawCloverCoin(t, ambient, podium)` + `cloverCoinPose(t, aspectHeight, podium)`: gold rim/chamfer (`#FFC900` / `#FFF3B0` / `#9E6000`), forest & neon-green four-leaf clover emblem (`#074C33`, `#29A63B`, `#7AE324`, `#AEF741`).
   - **Descent sync:** For `t < DRAIN_END`, `rise` tracks `tailStart` from `startTop = min(−560, frameTop − 300) − 40` (above the top edge of the screen) at compact scale (`0.38 → 0.56`) wrapped inside a soft radial cyan sheath (`fade` out over `[DRAIN_END − 0.06, DRAIN_END]`), so the coin enters from the very top inside the beam tail rather than popping in mid-frame.
   - At `DRAIN_END`, it hits the podium (`rise = 0`), bounces (`COIN_PEAK = 2.22`, scale `0.56 → 1.08`), lands (`COIN_LAND = 2.52`) with wobble, and pops three 4-point twinkling sparkles (`land + 0.08 .. land + 0.37`, then gentle `sin(ambient * 4.5)` twinkle).
5. **Removed sonic booms/ripples:** No drawn shockwaves (`Choreo.booms` remains for timing/haptics only).

### 4.4 The cheer (`CoinWords`)

**Timing and motion.** Starting at `COIN_LAND + 0.12` in coin time, four rows rise in, each over
0.2 s of coin time with 16pt travel (`easeOutCubic`). Stagger them by `0, 0.06, 0.1, 0.16`. A fifth
hint row rises at `COIN_LAND + 0.55`.

**Placement:** at the top, status bar + 64pt, with 28pt side margins.

| Row | Not done yet (e.g. 1 of 2) | All done (e.g. 2 of 2) |
|---|---|---|
| 1 | `"Nice one! 🎉"` | `"Today's done! 🎉"` |
| 2 | `"**1 of 2** talks done today"` | `"**2 of 2** talks done today"` |
| 3 | progress coins | all coins clover-green |
| 4 | `"**One more** and today is **complete** ✨"` (`"N more"` when `> 1` left) | `"Every talk today, **kept** ✨"` |
| 5 | `"Tap anywhere to talk again"` | `"Tap anywhere to talk again"` |

**Styles:**
- Row 1: `Ink` (`#1D1B19`), 36pt black.
- Row 2: 22pt semibold. `"N of X"` in `#9D004B` black, `" talks done today"` in `#48213F`.
- Row 3: one 22pt circle per daily talk, 10pt apart. An earned talk is `#93F71B` inside `#087128`
  (78% inner radius, matching the clover coin). A talk still to do is `#48213F` at 45% alpha, 2pt stroke.
- Row 4: 18pt semibold. `"One more"`/`"N more"` (or `"kept"`) in `Ink` black and `"complete"` in `#9D004B` black. Everything else in `#48213F`.
- Row 5: `"Tap anywhere to talk again"` in `#48213F` at 55% alpha, 13pt medium, rising at `COIN_LAND + 0.55`.

**Real data.** Android hard-codes 1 of 2. On iOS, wire it to the real daily commitment count:
two or more talks a day, and Home already shows what is still owed today.

**After `coinT >= COIN_LAND + 0.45`,** a tap anywhere starts a new talk.

## 5. Sound

**Reuse the WAVs as they are.** Every sound is synthesised by `tools/make_sfx.py`, from code and
not from licensed samples. Add all `sfx_*.wav` files to the iOS bundle unchanged. Retune a sound
by editing the script and re-running `python3 tools/make_sfx.py`.

**Playback.**
- One-shots always play at normal speed, even in slow motion.
- The continuous loops (`charge`, `pour`, `churn` / `podium_burn`) follow the timeline every frame.
  Their volume and rate change, so use `AVAudioEngine` with `AVAudioUnitVarispeed` (or `AVAudioUnitTimePitch`).
- Pausing, scrubbing or replaying silences everything at once.
- Fire a cue when playback **crosses** its time going forward: `prev < t ≤ now`.
- Use an audio session category that plays with the ring/silent switch the way the rest of the
  app's feedback does. Check what `TalkScreen` uses.

**Seal cues** (`SealFeedback.kt`; times are `since`):

| Time | Sound | Volume | Rate | Notes |
|---|---|---|---|---|
| `CLOSE → SHUT` | — | | | **silent on purpose**, so the shut hits out of nowhere |
| `SHUT` | `sfx_seal_slam` | 1.0 | 1 | two metal plates slapped flat together; a tiny second slap 18 ms later |
| `LOCKED` | `sfx_seal_lock` | 0.9 | 1 | metal clack, then the latch catching 75 ms later |
| `ZOOM` | `sfx_seal_settle` | 1.0 | `1.3 / zoomLen` | a warm chord sliding up into tune, landing as the chest stops, with a soft thum. Pitched above 300 Hz on purpose: phone speakers drop anything lower |
| `RING_IN → RING_DONE` | `sfx_seal_wind` × 21 | 0.45 → 0.8 | 0.9 → 1.35 | one ratchet click per step of the eased clock roll: click *i* of 21 (`i = 1..21` of 22) sits at `RING_IN + (RING_DONE−RING_IN) · inverseEaseInOutCubic(i/22)` |
| `RING_DONE → DRAIN_START` | — | | | silent 2 s hold on `2h : 00m` |
| `DRAIN_START` | `sfx_seal_wind` | 1.0 | 1.35 | one sharp ratchet click as the timer drops to `1h : 59m` and begins draining |
| after `DRAIN_START` | — | | | no per-second tick |

*(Note: `sfx_seal_set.wav` remains in `res/raw/`, unused in the current flow.)*

**Cloud charge & release cues** (`CoinSound.kt`; times are `out` / `Flow.ENTRY`):

| Time | Sound | Volume / Rate |
|---|---|---|
| `0.25 → CHARGE → RELEASE + 0.12` | `sfx_charge_loop` | Gentle swell `0.08` across `0.25..CHARGE`, then rises via `easeOutCubic(energy) * (0.22 + 0.55 * energy)` with a 42% breath dip (`RELEASE − 0.13 .. RELEASE − 0.04`) and fades out over `RELEASE .. RELEASE + 0.12`. Rate `0.62 → 0.82` pre-charge, then `0.82 → 1.68` + `0.28 · compression − 0.36 · launch` |
| `Flow.ENTRY` | `sfx_launch` | 0.82 (one-shot when beam enters) |

**Coin cues — Podium mode (`podium = true`, used in Flow; times are `coinT`):**

| Time | Sound | Volume | Notes |
|---|---|---|---|
| `visibleStart → IMPACT` | `sfx_pour_space_loop` | 0.12 → 0.7 | rate `0.85 → 1.35` on `easeInQuad`, × `slow(speed)` (`visibleStart = Flow.ENTRY` in Flow, `POUR_START` without clouds) |
| when the pour stops | `sfx_pour_space_tail` | last vol / rate | lets the space reverb ring on into the hit |
| `IMPACT` | `sfx_plaza_impact` | 0.92 | crisp cel podium strike |
| `IMPACT → POUR_END` | `sfx_podium_burn_loop` | 0.36 → 0.68 | rate `0.86 → 1.24` by `intensity(t)` — dedicated plasma/podium burn texture (distinct from `sfx_charge_loop`) |
| `POUR_END + 0.02` | `sfx_tumble` | 0.7 | coin tumbling down inside tail |
| `DRAIN_END` | `sfx_clink` | 0.38 | coin striking & bouncing off the podium |
| `COIN_LAND` | `sfx_clink` | 1.0 | full landing clink |
| `COIN_LAND + 0.1` | `sfx_sparkle` | 0.32 | three rising bell notes in reverb |

**Coin cues — Lake fallback (`podium = false`, lab toggle only):** `sfx_impact` (0.75) at `IMPACT`, `sfx_patter` (0.18–0.45) at each `Choreo.sprays` time, `sfx_churn_loop` (0.3–0.75 vol, 0.9–1.45 rate × `slow(speed)`) over `IMPACT → POUR_END`, `sfx_gurgle` (0.8) at `POUR_END`, `sfx_tumble` (0.7) at `POUR_END + 0.02`, `sfx_plip` (0.85) at `DRAIN_END`, `sfx_lap` (0.35) at `DRAIN_END + 0.05`, `sfx_clink` (1.0) at `COIN_LAND`, `sfx_lap` (0.3) at `COIN_LAND + 0.05`, `sfx_sparkle` (0.32) at `COIN_LAND + 0.1`.

`slow(speed) = lerp(0.8, 1, speed)` clamped to `0.5..2.0`. In the flow, speed is `1` (`CMTime.PACE` is already baked into `out` → `coinT`).

## 6. Haptics

**Use Core Haptics (`CHHapticEngine`).** Android (`A142`) only had predefined clicks, so each
Android effect maps to an iOS transient. Tune these numbers by feel on a real iPhone, but keep the
ordering and the restraint:

| Android | Core Haptics transient |
|---|---|
| Texture tick | intensity 0.3, sharpness 0.4 |
| Tick | 0.5, 0.6 |
| Click | 0.75, 0.7 |
| Heavy click | 1.0, 0.85 (sharp: these are the "metal slap" hits) |
| Pulse (raw buzz, N ms) | continuous event, intensity 1.0, sharpness 0.5, duration N ms |

**Rule:** in any one frame only the strongest crossed haptic plays.

**Seal haptics (`SealFeedback.kt`):**

| Time | Haptic |
|---|---|
| `CLOSE → SHUT` | **nothing**; silence before the slap |
| `SHUT` | one Heavy: a single sharp hit, like two metal plates slapping. Not a burst, not a rebound |
| `LOCKED` | one Heavy, exactly the same as the shut |
| `ZOOM → ZOOMED` | 11 Texture ticks (`i = 1..11` of 12) at `ZOOM + zoomLen · inverseEaseInOutCubic(i/12)`: closest together mid-move, spreading as it slows |
| `ZOOMED` | one Click, the chest coming to rest |
| `RING_IN → RING_DONE` | a Texture tick with each of the 21 ratchet clicks |
| `DRAIN_START` | one Click with the sharp tick as the countdown begins |
| Continue tap | the system's light button tap |

**Cloud charge & release haptics (`CoinHaptics.kt`, `charging`, times are `out`):**
- Early drift/fill pulses: Texture at `0.45`, `0.98`; Tick at `1.48`, `1.95`.
- `CHARGE + 0.08 → COMPRESS − 0.055`: escalating `pressure(u * 0.66)` taps spaced `lerp(0.245, 0.062, u)` s apart.
- `COMPRESS`: Heavy kick.
- `COMPRESS + 0.16 → RELEASE − 0.13`: escalating internal throbs (`Click → Heavy → 20..48 ms Pulse`) spaced `max(lerp(0.18, 0.115, v), ms/1000 + 0.055)` s apart, followed by a 130 ms peak-pressure breathless pause.
- `RELEASE`: 54 ms Pulse kick, then 4 decaying taps down the shaft (`Click` at `+0.17·FLIGHT`, `Tick` at `+0.34·FLIGHT` and `+0.51·FLIGHT`, `Texture` at `+0.70·FLIGHT`), leaving the final approach quiet before impact.
- **On iPhone:** replace the discrete `charging` & `track` pulse trains with smooth Core Haptics swelling continuous curves + sharp boom transients on top.

**Coin haptics (`CoinHaptics.kt`, `track`, times are `coinT`):**
- **`IMPACT`:** Heavy.
- **`IMPACT + 0.06 → POUR_END`:** pressure rumble (`pressure(t, intensity(t))`: Texture `< 0.25`, Tick `< 0.5`, Click `< 0.7`, Heavy `< 0.85`, 25–40 ms Pulse `≥ 0.85`) spaced `max(lerp(0.075, 0.045, i), ms/1000 + 0.025)` s.
- **Each `Choreo.booms` time between `IMPACT` and `POUR_END`:** Heavy (`i < 0.7`) or 50 ms Pulse (`i ≥ 0.7`).
- **`POUR_END`:** nothing. The rumble stopping dead is the signal.
- **`DRAIN_END`:** Click.
- **`COIN_LAND`:** Heavy, then a Tick at `COIN_LAND + 0.21`.

## 7. Debug labs

Port the **seal lab**, and update the existing coin exploration screen, as debug-only screens
behind a launch argument. Use whatever mechanism `RootView` already uses for screen names.

**Seal lab (`SealLabScreen.kt`):**
- plays from `-0.6s` (recording screen lead-in) to `Flow.DRAIN_START + 2.5s` (long enough to see `2h : 00m`, the tick at `DRAIN_START`, and the ring draining at `1h : 59m`), then holds 1.6 s and loops
- Play/Pause, Replay, scrubber (silences sound & haptics while dragging), Speed (`1×`, `0.5×`, `0.25×`), Sound & Haptics toggles
- draws the recording screen behind the seal until `SHUT`

**Coin lab (`CoinMomentScreen.kt`):**
- plays from `-Flow.COIN * CMTime.PACE` (when Clouds/Smoke on) through `CMTime.TOTAL`, with `1.2 s` end hold and optional `1.1 s` beat pauses
- Play/Pause, Replay, scrubber (ticks across beat boundaries, silences audio), Speed (`0.5×`, `1×`, `2×`), `Clouds` / `Smoke` toggles, `Podium` / `Lake` toggle, `Beats`, `Beam: space/water`, `Look: colour/line`, `Head` (`round`/`comet`/`dissolve`/`comic`/`shield`), `Haptics`, `Sound`

Anything you tune goes into `Flow`, so the real flow and the lab play the same thing.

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

1. The flow plays end to end on iOS: talk, tick, seal, Continue, cloud intake, launch, podium & coin, cheer, tap to talk again.
2. Side-by-side recordings of iOS and Android, sampled at 10 fps, match beat for beat.
   - In the seal: halves meeting at the band, small lock landing, log-space pull back ending on the Home chest, `2h : 00m` hold then `DRAIN_START` drop to `1h : 59m`, `"sealed & safe"` & `"Only you"` copy.
   - In the coin: `CLOUDS` Metal intake/recoil/parting & sunburst, two-tier pink podium with dynamic coin shadow, 5-band comic beam & tapered comet tail (no cyan `drawStrike` glow), clover coin falling from top edge inside the beam tail & landing, `CoinWords` with clover-green progress circles & plum accents.
3. Unit tests check that the seal cue list (`SealFeedback`) and the coin/charge cue lists (`CoinSound`, `CoinHaptics`) fire at the times in sections 5 and 6, and that each cue fires once when playback crosses it. Scrubbing must fire nothing.
4. On a real iPhone, the user confirms the shut and lock feel like one sharp metal slap, the zoom out rolls under the thumb, the settle chord is audible, the cloud charge & launch swell smoothly without breath discontinuities, and the podium burn sounds distinct from the charge loop.
5. Nothing from Android is left out silently. List anything you couldn't match, and why.
