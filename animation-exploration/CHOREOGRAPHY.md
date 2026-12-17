# Coin moment: choreography

The moment right after someone finishes a recording. It has to end the talk on a high (peak-end rule), so the last thing on screen is the coin, and it holds there.

Watch it: `localhost:8080/sketch.html` (line-only animatic, half speed, beat-by-beat pauses). Code: [src/sketch/main.js](src/sketch/main.js). Every timing lives in the `T` block at the top.

## The story in one line

Everything you poured in comes back to you as one coin: the coin is the last drop.

## Beats (3.3s)

| Time | Beat | What happens |
|---|---|---|
| 0.15 – 0.90 | 1 · Pour | A column of liquid falls in from above. Drip lines and bubbles run down inside it. It speeds up as it falls and gets a little thinner (stretch). |
| 0.90 – 1.50 | 2 · Splash | It hits the ground and **keeps pouring**. The crown splash churns, its peaks shift, and a small spray of droplets comes off every 0.12s. The ground trembles slightly the whole time. |
| 1.50 – 1.90 | 3 · Last drop | The pour stops. Its tail falls the rest of the way, and **the coin rides down inside it, tumbling end over end**. |
| 1.90 – 2.90 | 4 · Bounce → land | The coin hits the puddle with **its own, smaller splash**, a few droplets and a small bump. It bounces up; **its flips slow down so it comes down facing you**. It lands with a squash. **Ripples run out across the puddle**, then shine ticks appear. |
| 2.90 → | 5 · Settled | The puddle has calmed flat around the coin. It holds. |

## The details that make it work

These are what the user called out as loved. Keep them in any version, whatever it ends up looking like.

1. **Every motion has a cause.** Nothing rises, appears or moves without something physical making it. The earlier "gather" beat (the puddle pulling up into a teardrop) was cut because liquid has no reason to stand back up.
2. **The coin arrives with the pour, not after it.** It is the heaviest thing in the stream, so it falls with the tail and is the last thing to land. That makes the coin the end of the story, not a bonus added on.
3. **The flip starts inside the stream.** The coin is already tumbling as it falls, so the spin on the bounce continues motion that was already there instead of starting from nowhere.
4. **The flips slow down to land face-on.** The bounce eases the spin so the coin finishes facing the viewer, at the exact moment it lands. Slow-in, and the reward is fully readable at the end.
5. **The second splash is smaller.** The coin's hit echoes the first impact at a smaller scale (smaller crown, fewer droplets, smaller bump), so it reads as the same world.
6. **Ripples settle the scene.** After the landing, rings run out across the puddle and fade. They are the follow-through that tells you everything is coming to rest.
7. **The splash calms before the coin lands.** The crown spikes die down when the pour stops, so the puddle is flat and quiet for the coin's landing. The ending is still; the noise stays earlier.
8. **Squash and stretch carry the weight.** The column thins as it speeds up; the coin squashes on landing with a small decaying wobble.
9. **No glow.** It was tried (a peach light that followed the attention) and cut: the line work carries the moment on its own.

## How we work on it

- **Choreography first, line-only.** No colour while the motion is being worked out; colour pulls attention into details too early.
- **Judge it slowly.** Half speed and a pause at the end of each beat, so each beat can be read on its own.
- **Physics is the test.** If a beat can't be explained physically, cut it or replace it.

## Still open

- Final look and colour (the app is light-only; the mood board references are dark).
- What the coin face shows.
- Porting to the app (Metal/SwiftUI) once the choreography is locked.
