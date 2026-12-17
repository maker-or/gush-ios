import { Container, FillGradient, Graphics } from "pixi.js";
import { clamp01, easeInQuad, easeOutBack, easeOutCubic, lerp, remap } from "../easing.js";
import { STORY } from "../story.js";

/**
 * The coin: pops up out of the crater spinning, slows to face the viewer at
 * the top of its arc, falls back in and lands with a squash, then a glint
 * runs across it. It lives inside the bloom's depth-sorted swirl layer, so
 * the front petals overlap it like in reference 1.
 */
export function createCoin() {
  const R = 30;
  const REST_Y = -6;

  const root = new Container();
  root.label = "coin";
  root.zIndex = 0;

  // Body (squash/stretch + spin are applied here)
  const body = new Container();
  root.addChild(body);

  // Thickness: a darker disc that peeks out sideways while the coin is
  // edge-on during the spin.
  const edge = new Graphics().circle(0, 0, R).fill(0x9a5a0a);

  const faceGrad = new FillGradient({
    type: "radial",
    center: { x: 0.38, y: 0.32 },
    outerRadius: 0.75,
    colorStops: [
      { offset: 0, color: 0xfff6c4 },
      { offset: 0.45, color: 0xf7c545 },
      { offset: 1, color: 0xc77a10 },
    ],
  });

  const face = new Container();
  const disc = new Graphics()
    .circle(0, 0, R)
    .fill(faceGrad)
    .stroke({ width: 3, color: 0xa8620c })
    .circle(0, 0, R - 9)
    .stroke({ width: 2.5, color: 0xfff1b8, alpha: 0.85 })
    .circle(0, 0, R - 11.5)
    .stroke({ width: 1.5, color: 0xb87414, alpha: 0.6 })
    .ellipse(-9, -11, 8, 4.5)
    .fill({ color: 0xffffff, alpha: 0.75 });

  // Glint: a white bar swept across the face, clipped to the disc
  const glintMask = new Graphics().circle(0, 0, R - 1.5).fill(0xffffff);
  const glint = new Graphics()
    .poly([-7, -R * 1.4, 7, -R * 1.4, 18, R * 1.4, 4, R * 1.4])
    .fill({ color: 0xffffff, alpha: 0.85 });
  glint.mask = glintMask;

  face.addChild(disc, glint, glintMask);
  body.addChild(edge, face);

  // Additive warm glow (goes in the glow layer)
  const glowGrad = new FillGradient({
    type: "radial",
    center: { x: 0.5, y: 0.5 },
    outerRadius: 0.5,
    colorStops: [
      { offset: 0, color: 0xffe9a0 },
      { offset: 0.5, color: 0xffb330 },
      { offset: 1, color: 0x3a1a00 },
    ],
  });
  const glow = new Graphics().circle(0, 0, 90).fill(glowGrad);

  function update(t, centerY) {
    const tc = t - STORY.coinPop;
    const visible = tc >= 0;
    root.visible = visible;
    glow.visible = visible;
    if (!visible) return;

    const riseEnd = STORY.coinRise;
    const fallEnd = riseEnd + STORY.coinFall;

    // Position: up out of the crater, then gravity back down
    let y;
    let stretch = 0;
    if (tc < riseEnd) {
      const u = remap(tc, 0, riseEnd);
      y = lerp(16, -100, easeOutCubic(u));
      stretch = (1 - u) * 0.16; // fast at launch → stretched
    } else {
      const u = remap(tc, riseEnd, fallEnd);
      y = lerp(-100, REST_Y, easeInQuad(u));
      stretch = u * 0.12; // speeds up as it falls
    }

    // Landing squash, a quick decaying wobble
    const land = remap(tc, fallEnd, fallEnd + 0.4);
    const squash = tc >= fallEnd ? Math.sin(land * Math.PI * 2.5) * (1 - land) * 0.2 : 0;

    // Spin: two full turns that slow to face-on at the top of the arc
    const spin = (1 - easeOutCubic(remap(tc, 0, riseEnd + 0.08))) * Math.PI * 4;
    const facing = Math.cos(spin);

    const grow = lerp(0.45, 1, easeOutBack(remap(tc, 0, 0.3), 1.6));

    root.position.set(0, y);
    body.scale.set(grow * (1 - stretch * 0.6 + squash * 0.9), grow * (1 + stretch - squash));
    face.scale.x = facing;
    edge.scale.x = Math.max(Math.abs(facing), 0.12);
    edge.x = Math.sin(spin) * 5;
    root.alpha = clamp01(remap(tc, 0, 0.06));

    // Glint sweeps once after landing
    const g = remap(tc, fallEnd + 0.15, fallEnd + 0.55);
    glint.visible = g > 0 && g < 1;
    glint.x = lerp(-R * 1.6, R * 1.6, easeOutCubic(g));

    // Glow: flares on landing, then settles to a warm halo
    const flare = Math.exp(-Math.max(0, tc - fallEnd) * 5) * (tc >= fallEnd ? 1 : 0);
    glow.position.set(0, centerY + y);
    glow.scale.set(lerp(0.5, 1, grow) * (1 + flare * 0.5));
    glow.alpha = clamp01(remap(tc, 0, 0.2)) * (0.38 + flare * 0.5);
  }

  return { root, glow, update };
}
