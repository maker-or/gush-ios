# Coin moment: haptics and sound

Which sense carries each moment. The rule: **haptics are for weight and contact**
(something lands, something pushes), **sound is for texture and air** (liquid,
whoosh, sparkle). Both only where a moment is a peak, and there each says
something different. Silence in one channel is a tool too: it makes the next
hit feel bigger.

| Time | Moment | Haptic | Sound | Why |
|---|---|---|---|---|
| 0.15 – 0.90 | Pour falls in, accelerating | — | rising pour / whoosh | Nothing touches anything yet. Keep the hand still so the impact lands from silence (anticipation). |
| 0.90 | **Impact** | **hard hit** (45 ms, full) decaying into the rumble | boom + splash | Biggest peak of the piece: both channels. |
| 0.90 – 1.50 | Keeps pouring, intensity builds | **pressure** that grows with intensity until it's stronger than the impact itself (mirrors the camera tremble) | churning splash, rising | Haptic = pressure on the body; sound = the liquid. |
| ↳ each sonic boom | Shock waves | **kick** above the rumble, escalating with it | — (the rumble sound covers it) | Booms are air pressure: felt more than heard. Haptic only. |
| ↳ droplet sprays | Droplets fly | — | tiny patters | Too many, too small to feel. Sound only. |
| 1.50 | Pour cuts off | **rumble stops dead** | pour tails off, gurgle | The sudden stillness in the hand is the signal. |
| 1.50 – 1.90 | Last drop: coin tumbles down | — | spinning whoosh / tinkle | Anticipation again: nothing in the hand before the coin hits. |
| 1.90 | Coin hits the puddle | **small sharp tap** (22 ms) | small splash / plip | Echo of the impact at a smaller scale, same as the visuals. |
| 1.90 – 2.22 | Bounce up | — | — | Weightless. Silence in both. |
| 2.52 | **Coin lands** | **firm click** + one small wobble tap | **coin clink** | The reward. The clink is the payoff sound; the wobble tap matches the squash. |
| 2.62 – 2.92 | Shine ticks | — | sparkle "ting" | Light, not weight. Sound only, so it doesn't muddy the landing in the hand. |
| 2.52 – 3.4 | Ripples run out | — | soft water lap (optional) | Quiet follow-through. |
| 2.9 – | Settled | — | — | End on stillness. |

**Exploration-screen controls** (pills, tap to replay, scrubbing): haptic only,
light system ticks. Scrubbing across a beat boundary ticks, so you can feel the
beats under your thumb. No UI sounds.

**Speed:** at 0.25× / 0.5× the haptic timeline stretches with the picture (the
rumble lasts longer), but each hit stays the same length, so a hit never turns
into a buzz.

**Hardware:** this phone (Nothing, A142) has no amplitude control and no haptic
primitives, only predefined effects (heavy click, click, tick, texture tick,
double click). A long waveform plays as one flat full-strength buzz, so every
haptic here is a predefined click, and the "rumble" is a stream of ticks that
comes faster (texture ticks, then ticks) as the intensity builds. On phones
with richer motors (Pixel, iPhone) the rumble can become a true swelling
vibration.

| Moment | Effect |
|---|---|
| Impact | heavy click |
| Keeps pouring | pressure climbs past the impact: texture tick → tick → click → heavy click → full-power pulses growing 25 → 40 ms; 75 ms → 45 ms apart |
| Each sonic boom | one level above the pressure around it: heavy click, then a 50 ms pulse once the pour is at its strongest |
| Coin hits puddle | click |
| Coin lands | heavy click, then a tick 0.21 s later (squash rebound) |

## Sounds

Synthesised by `tools/make_sfx.py` into `app/src/main/res/raw/` (no samples, so
nothing to license; change a number and rerun to tune). Played by `CoinSound.kt`.
One-shots play at normal speed even in slow motion; the two loops follow the
timeline every frame and stop when playback stops.

| Moment | File | Made of |
|---|---|---|
| Pour falling in, space beam | `sfx_pour_space_loop` (loop) + `sfx_pour_space_tail` | smooth tones only: a deep 55 Hz swell, a slowly phasing octave hum, a soft pad of 48 quiet tones for air; set in a big dark reverb (2.6 s). When the pour stops, the tail plays at the pour's last pitch, so the space rings on into the impact. Tried and cut: a chord with bell twinkles (cartoonish), noise with crackle (sounded like pouring sand). |
| Pour falling in, water beam | `sfx_pour_loop` (loop) | airy band-passed hiss + small bubbles; louder and higher as the head accelerates |
| Impact | `sfx_impact` (at 75%, so the pour's reverb shows through) | thump gliding 120 → 36 Hz, a bright crack, a splash tail with bubbles |
| Keeps pouring | `sfx_churn_loop` (loop, lowered to 30-75%) | thick low wash + dense bubbles; louder and higher with intensity, cut dead at the pour's end |
| Droplet sprays | `sfx_patter` | a few tiny bright plinks, louder as the intensity builds |
| Pour cuts off | `sfx_gurgle` | four low bloops, the last swallow |
| Coin tumbling down | `sfx_tumble` | metal pings coming closer together over a rising whoosh |
| Coin hits the puddle | `sfx_plip` + `sfx_lap` | a water-drop bloop (480 → 1500 Hz), then a soft wash |
| Coin lands | `sfx_clink` + `sfx_lap` | struck-metal partials (1.87–7.7 kHz, detuned twins for shimmer) + a softer second touch at the squash rebound |
| Shine ticks | `sfx_sparkle` (at 32%) | three bell notes rising, E6 → G#6 → B6, ringing out in a 1.8 s reverb |
