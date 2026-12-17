import { Container, FillGradient, Graphics } from "pixi.js";
import { easeInQuad, remap } from "../easing.js";
import { createStippleDissolveFilter } from "../filters.js";
import { STORY } from "../story.js";

/**
 * Pour (reference 2): bold colour streams fall from above the frame and
 * converge into a single point in the crater. Heads accelerate like falling
 * liquid (slow in, fast out); tails drain into the crater after impact
 * (follow-through), so the colour reads as having gone *into* it.
 */
export function createPour({ targetY }) {
  const root = new Container();
  root.label = "pour";

  const filter = createStippleDissolveFilter();
  root.filters = [filter];

  const TOP_Y = -720; // just above a landscape frame (a portrait phone needs more)
  const CREAM = 0xf6eed6;

  // x at the top of the frame, width there, colours top → bottom, stagger
  const streams = [
    { x: -560, w: 330, from: 0x5c00e6, to: 0x2629f0, delay: 0.0 },
    { x: -330, w: 300, from: 0xeb5987, to: 0xd98a77, delay: 0.07 },
    { x: -90, w: 260, from: 0x24c7e0, to: 0x1d75e8, delay: 0.12 },
    { x: 140, w: 320, from: 0xf2bf18, to: 0xeb5e00, delay: 0.03 },
    { x: 380, w: 290, from: 0x1f87ff, to: 0x6f96db, delay: 0.1 },
    { x: 590, w: 300, from: 0x99d918, to: 0x3ec41a, delay: 0.05 },
  ].map((s, i) => {
    const fill = new FillGradient({
      start: { x: 0, y: TOP_Y },
      end: { x: 0, y: targetY },
      textureSpace: "global",
      colorStops: [
        { offset: 0, color: s.from },
        { offset: 1, color: s.to },
      ],
    });
    const g = new Graphics();
    root.addChild(g);
    return { ...s, i, fill, g };
  });

  // Quadratic path from the top of the frame into the crater centre,
  // bowing outward first so the streams funnel rather than run straight.
  function pointAt(s, u) {
    const ax = s.x;
    const ay = TOP_Y;
    const cx = s.x * 0.85;
    const cy = targetY - 330;
    const bx = 0;
    const by = targetY;
    const m = 1 - u;
    return {
      x: m * m * ax + 2 * m * u * cx + u * u * bx,
      y: m * m * ay + 2 * m * u * cy + u * u * by,
    };
  }

  const SAMPLES = 36;
  const left = Array.from({ length: SAMPLES + 1 });
  const right = Array.from({ length: SAMPLES + 1 });

  function drawStream(s, tailU, headU, time) {
    const g = s.g.clear();
    if (headU - tailU < 0.004) return;

    for (let k = 0; k <= SAMPLES; k++) {
      const u = tailU + (headU - tailU) * (k / SAMPLES);
      const p = pointAt(s, u);
      const p2 = pointAt(s, Math.min(1, u + 0.01));
      let tx = p2.x - p.x;
      let ty = p2.y - p.y;
      const len = Math.hypot(tx, ty) || 1;
      tx /= len;
      ty /= len;

      // Liquid wobble, strongest mid-stream
      const wobble = Math.sin(u * 10 - time * 7 + s.i * 1.7) * 9 * u * (1 - u);
      // Narrow toward the point; the leading head is rounded off
      const headRound = Math.sqrt(Math.min(1, (headU - u) / 0.04));
      const half = (s.w * 0.5 * Math.pow(1 - u, 1.4) + 2.5) * headRound;
      // Each edge ripples on its own so the sheet reads as liquid
      const edgeL = 1 + Math.sin(u * 23 - time * 6 + s.i * 2.1) * 0.13;
      const edgeR = 1 + Math.sin(u * 19 - time * 5 + s.i * 1.3 + 1.5) * 0.13;

      const cx = p.x - ty * wobble;
      const cy = p.y + tx * wobble;
      left[k] = [cx - ty * half * edgeL, cy + tx * half * edgeL];
      right[k] = [cx + ty * half * edgeR, cy - tx * half * edgeR];
    }

    const pts = [];
    for (let k = 0; k <= SAMPLES; k++) pts.push(left[k][0], left[k][1]);
    for (let k = SAMPLES; k >= 0; k--) pts.push(right[k][0], right[k][1]);
    g.poly(pts).fill(s.fill).stroke({ width: 3, color: CREAM, alpha: 0.9 });

    // White bubbles riding down inside the stream
    for (let b = 0; b < 3; b++) {
      const u = headU - 0.1 - b * 0.17 - s.i * 0.013;
      if (u <= tailU + 0.02 || u <= 0) continue;
      const p = pointAt(s, u);
      const r = (9 - b * 2) * Math.pow(1 - u, 0.5);
      g.circle(p.x + Math.sin(s.i * 3 + b) * s.w * 0.18 * (1 - u), p.y, Math.max(1.5, r)).fill({
        color: CREAM,
        alpha: 0.95,
      });
    }
  }

  function update(t, ambientTime) {
    const { impact } = STORY;
    root.visible = t < impact + 0.5;
    if (!root.visible) return;

    for (const s of streams) {
      // Each stream's head arrives just before impact, staggered slightly
      // u^1.5: still accelerates like falling liquid, but enters the frame sooner
      const headU = Math.pow(remap(t, 0.0 + s.delay * 0.6, impact - s.delay * 0.25), 1.5);
      // Tail drains into the crater through the impact
      const tailU = easeInQuad(remap(t, impact - 0.45 + s.delay * 0.4, impact + 0.12 + s.delay * 0.3));
      drawStream(s, tailU, headU, ambientTime);
    }

    const u = filter.resources.stippleUniforms.uniforms;
    u.uTime = ambientTime;
    u.uGrainAmount = 0.12;
    u.uDissolve = 0;
    u.uCurl = 0;
  }

  return { root, update };
}
