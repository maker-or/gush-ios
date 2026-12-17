import { clamp01, easeInCubic, easeInOutQuad, easeInQuad, easeOutBack, easeOutCubic, lerp, remap } from "../vfx/easing.js";

/**
 * Coin moment — line-only animatic. Choreography first, no colour.
 *
 * Pour       0.15 – 0.90  A column of liquid falls in, drip lines and bubbles
 *                         running down it, speeding up as it falls.
 * Splash     0.90 – 1.50  It hits the ground and keeps pouring: the crown
 *                         churns and droplets keep spraying.
 * Last drop  1.50 – 1.90  The pour stops. Its tail falls the rest of the way,
 *                         carrying the coin, tumbling, as the last of it.
 * Bounce     1.90 – 2.90  The coin hits the puddle (a second, smaller
 *                         splash), bounces up turning to face you, lands with
 *                         a squash; ripples run out, shine ticks.
 * Settled    2.90 –       The puddle calms around the coin. It holds.
 */
const T = {
  pourStart: 0.15,
  impact: 0.9,
  pourEnd: 1.5, // keeps pouring onto the splash until here
  drainEnd: 1.9, // the tail, with the coin, reaches the puddle
  coinPeak: 2.22, // top of the bounce
  coinLand: 2.52,
  total: 3.3,
};
const HOLD_AT_END = 1.2;
// Beat-by-beat mode: playback stops for a moment at the end of each beat
const BEAT_ENDS = [T.impact, T.pourEnd, T.drainEnd, T.coinLand + 0.4];
const BEAT_PAUSE = 1.1; // seconds of real time, not scaled by speed

const INK = "#1d1b19";
const PAPER = "#fbf8f2";
const DESIGN = 760; // square design space, origin at centre
const GROUND = 230;
const JITTER = 1.7;
const BOIL_FPS = 8;

const canvas = document.getElementById("c");
const ctx = canvas.getContext("2d");

const state = {
  t: 0,
  ambient: 0,
  playing: true,
  speed: 0.5,
  hold: 0,
  scrubbing: false,
  beats: true,
  material: "space", // "space" or "water": what the column is made of
  beatPause: 0,
  pausedAt: null,
};

// ---------- drawing helpers ----------

const hash = (a, b) => {
  const s = Math.sin(a * 127.1 + b * 311.7) * 43758.5453;
  return s - Math.floor(s);
};

let boilFrame = 0;
const jit = (i, seed) => (hash(i + seed * 17.3, boilFrame) - 0.5) * 2 * JITTER;

/** Hand-drawn line through points: boiling jitter + smoothed corners. */
function sketch(points, { closed = false, seed = 0, width = 3.2, fill = false, alpha = 1 } = {}) {
  const n = points.length;
  if (n < 2) return;
  const p = points.map(([x, y], i) => [x + jit(i * 2, seed), y + jit(i * 2 + 1, seed)]);
  const mid = (a, b) => [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2];

  ctx.beginPath();
  if (closed) {
    const start = mid(p[n - 1], p[0]);
    ctx.moveTo(start[0], start[1]);
    for (let i = 0; i < n; i++) {
      const m = mid(p[i], p[(i + 1) % n]);
      ctx.quadraticCurveTo(p[i][0], p[i][1], m[0], m[1]);
    }
    ctx.closePath();
  } else {
    ctx.moveTo(p[0][0], p[0][1]);
    for (let i = 1; i < n - 1; i++) {
      const m = mid(p[i], p[i + 1]);
      ctx.quadraticCurveTo(p[i][0], p[i][1], m[0], m[1]);
    }
    ctx.lineTo(p[n - 1][0], p[n - 1][1]);
  }
  ctx.globalAlpha = alpha;
  if (fill) {
    ctx.fillStyle = PAPER;
    ctx.fill();
  }
  ctx.lineWidth = width;
  ctx.strokeStyle = INK;
  ctx.stroke();
  ctx.globalAlpha = 1;
}

function ellipsePoints(cx, cy, rx, ry, rot = 0, count = 14) {
  const pts = [];
  const c = Math.cos(rot);
  const s = Math.sin(rot);
  for (let i = 0; i < count; i++) {
    const a = (i / count) * Math.PI * 2;
    const x = Math.cos(a) * rx;
    const y = Math.sin(a) * ry;
    pts.push([cx + x * c - y * s, cy + x * s + y * c]);
  }
  return pts;
}

// ---------- beats ----------

const COLUMN_W = 80;
const COLUMN_TOP = -560;
const HEAD_START = -500; // the head starts just above the frame, so its slow start is visible

/** 0 → 1 while the pour keeps hitting: everything builds toward the cut-off. */
const intensity = (t) => easeInQuad(remap(t, T.impact, T.pourEnd));

/** How fast the contents stream down, relative: slow as the pour starts,
 * speeding up as it falls, faster still as the intensity builds. */
const flowRate = (t) => {
  if (t < T.pourStart) return 0.2;
  if (t < T.impact) return lerp(0.2, 1, easeInQuad(remap(t, T.pourStart, T.impact)));
  return 1 + 0.7 * intensity(t);
};

/** Distance the contents have travelled: the integral of flowRate. */
function flowDist(t) {
  const STEP = 0.01;
  let d = 0;
  for (let x = 0; x < t; x += STEP) d += flowRate(x) * Math.min(STEP, t - x);
  return d;
}

/** Water: wavy drip lines and bubbles. */
function drawWaterInside(t, W, topY, headY) {
  for (let k = 0; k < 10; k++) {
    const y = COLUMN_TOP - 60 + ((k * 150 + flowDist(t) * 760) % 1500);
    if (y < topY - 30 || y > headY + 30) continue;
    const band = [];
    for (let x = -W + 4; x <= W - 4; x += 8) {
      band.push([x, y + 15 * Math.sin(x * 0.09 + k * 2) + 8 * Math.sin(x * 0.23 + k)]);
    }
    sketch(band, { seed: 10 + k, width: 2.8 });
  }
  for (let k = 0; k < 4; k++) {
    const y = COLUMN_TOP + ((k * 370 + flowDist(t) * 900) % 1500);
    const x = [-36, 28, -6, 44][k] * (W / COLUMN_W);
    sketch(ellipsePoints(x, y, 9, 7, 0.4, 8), { closed: true, seed: 30 + k, width: 2.6 });
  }
}

/** Space: stars and specks streaming down at three depths (parallax). */
function drawSpaceInside(t, W, topY, headY) {
  const layers = [
    { count: 12, speed: 500, kind: "dot", size: 3.5 }, // far
    { count: 7, speed: 820, kind: "star", size: 12 }, // middle
    { count: 4, speed: 1150, kind: "star", size: 22 }, // near
  ];
  layers.forEach((L, li) => {
    for (let k = 0; k < L.count; k++) {
      const y = COLUMN_TOP - 60 + ((hash(k, li + 1) * 1500 + flowDist(t) * L.speed) % 1500);
      if (y < topY - 20 || y > headY + 20) continue;
      const x = lerp(-W + 10, W - 10, hash(k, li + 7));
      if (L.kind === "dot") {
        sketch(ellipsePoints(x, y, L.size, L.size, 0, 6), { closed: true, seed: 300 + li * 20 + k, width: 2.2 });
        continue;
      }
      // Four-point star that twinkles as it falls
      const r = L.size * (0.75 + 0.25 * Math.sin(t * 9 + k * 2.3));
      const pts = [];
      for (let i = 0; i < 8; i++) {
        const a = (i / 8) * Math.PI * 2 - Math.PI / 2;
        const rr = i % 2 === 0 ? r : r * 0.3;
        pts.push([x + Math.cos(a) * rr, y + Math.sin(a) * rr]);
      }
      sketch(pts, { closed: true, seed: 300 + li * 20 + k, width: 2.4 });
    }
  });
  // A few speed streaks so it reads as moving fast
  for (let k = 0; k < 3; k++) {
    const y = COLUMN_TOP + ((k * 520 + flowDist(t) * 1400) % 1500);
    if (y < topY || y > headY) continue;
    const x = lerp(-W * 0.6, W * 0.6, hash(k, 40));
    sketch(
      [
        [x, y],
        [x, y + 46],
      ],
      { seed: 360 + k, width: 2 },
    );
  }
}

function drawColumn(t) {
  if (t < T.pourStart || t > T.drainEnd) return;
  // Head accelerates like falling liquid; the tail drains after impact
  // Starts slow just above the frame, then accelerates hard (slow in)
  const headY = lerp(HEAD_START, GROUND - 12, easeInCubic(remap(t, T.pourStart, T.impact)));
  const topY = lerp(COLUMN_TOP - 40, GROUND - 12, easeInQuad(remap(t, T.pourEnd, T.drainEnd)));
  if (headY - topY < 6) return;

  // Falling fast stretches it thinner; once it's hitting, it swells as the
  // intensity builds
  const W =
    t < T.impact
      ? COLUMN_W * lerp(1, 0.82, easeInQuad(remap(t, T.pourStart, T.impact)))
      : COLUMN_W * lerp(0.82, 1.1, intensity(t));

  const bottom = t < T.impact ? headY - 18 : headY;
  const left = [];
  const right = [];
  for (let y = topY; y < bottom; y += 12) {
    left.push([ropeEdge(y, -1, t, W), y]);
    right.push([ropeEdge(y, 1, t, W), y]);
  }
  left.push([ropeEdge(bottom, -1, t, W), bottom]);
  right.push([ropeEdge(bottom, 1, t, W), bottom]);

  // Contents flowing down inside, clipped to the twisted silhouette
  ctx.save();
  ctx.beginPath();
  ctx.moveTo(left[0][0], left[0][1]);
  for (const [x, y] of left) ctx.lineTo(x, y);
  ctx.lineTo(right.at(-1)[0], headY + 30);
  ctx.lineTo(left.at(-1)[0], headY + 30);
  for (let i = right.length - 1; i >= 0; i--) ctx.lineTo(right[i][0], right[i][1]);
  ctx.closePath();
  ctx.clip();
  if (state.material === "space") drawSpaceInside(t, W, topY, headY);
  else drawWaterInside(t, W, topY, headY);
  drawRopeSeams(t, W, topY, bottom);
  ctx.restore();

  // Side walls: the strands bulge out as they twist past the edge
  sketch(left, { seed: 41 });
  sketch(right, { seed: 40 });

  // Rounded leading front while falling
  if (t < T.impact) {
    const xl = ropeEdge(bottom, -1, t, W);
    const xr = ropeEdge(bottom, 1, t, W);
    const front = [];
    for (let i = 0; i <= 10; i++) {
      const u = i / 10;
      front.push([lerp(xl, xr, u), bottom + 22 * Math.sin(Math.PI * u) + 5 * Math.sin(u * 13 + t * 20)]);
    }
    sketch(front, { seed: 42 });
  }
}

/*
 * The pour is a rope of three strands twisting around each other (see the
 * reference: a twisted ribbon of light). The silhouette at any height is the
 * outermost strand there, so the edge bulges where a strand swings out and
 * pinches where two cross. Irregular, but every bulge comes from the same
 * twist, so it stays consistent. The twist travels down with the flow.
 */
const STRANDS = [
  { r: 0.5, phase: 0 }, // thick
  { r: 0.36, phase: (Math.PI * 2) / 3 }, // thin
  { r: 0.43, phase: (Math.PI * 4) / 3 },
];
const TWIST = (Math.PI * 2) / 380; // one full turn per 380px of pour
const ORBIT = 0.5; // how far each strand's centre swings from the axis, × W

function twistAngle(y, t) {
  return (y - flowDist(t) * 820) * TWIST;
}

function ropeEdge(y, side, t, W) {
  if (state.material === "water") return waterEdge(y, side, t, W);
  const a = twistAngle(y, t);
  let edge = 0;
  for (const s of STRANDS) {
    const x = side * ORBIT * W * Math.sin(a + s.phase) + s.r * W;
    edge = Math.max(edge, x);
  }
  // a slow sway along the whole length, so it isn't a perfect spring
  return side * edge + 6 * Math.sin(y * 0.011 + t * 1.3);
}

/*
 * Water has no strands: a single stream with soft swellings travelling down its
 * surface, both sides together, like a pour from a jug. Rounder and calmer than
 * the twisted space beam, so the two read as different materials.
 */
function waterEdge(y, side, t, W) {
  const d = y - flowDist(t) * 760;
  const swell = 0.09 * Math.sin(d * 0.024) + 0.05 * Math.sin(d * 0.061 + 1.3);
  const lean = 5 * Math.sin(y * 0.008 + t * 2); // the whole stream sways a little
  return side * W * (0.86 + swell) + lean;
}

/** Folds where the strands meet, curving across the front like the reference. */
function drawRopeSeams(t, W, topY, bottom) {
  if (state.material === "water") return; // water has no strands
  for (let k = 0; k < STRANDS.length; k++) {
    let run = [];
    const flush = () => {
      if (run.length > 2) sketch(run, { seed: 70 + k, width: 2.2, alpha: 0.75 });
      run = [];
    };
    for (let y = topY; y <= bottom; y += 10) {
      const a = twistAngle(y, t) + STRANDS[k].phase + Math.PI / 3;
      // only the seams on the near side of the rope are visible
      if (Math.cos(a) > 0.15) run.push([ORBIT * W * 1.15 * Math.sin(a), y]);
      else flush();
    }
    flush();
  }
}

function splashShape(t) {
  // Crown: bursts wide on impact, then the puddle calms to a smaller rest
  const burst = easeOutCubic(remap(t, T.impact, T.impact + 0.3));
  const calm = easeInOutQuad(remap(t, T.drainEnd, T.coinLand + 0.4));
  const I = intensity(t);
  const rx = lerp(lerp(70, 250, burst) + 70 * I, 205, calm);
  // Spikes shoot up on impact, keep churning while the pour keeps hitting,
  // and fall back once the tail has drained
  const up = easeOutCubic(remap(t, T.impact, T.impact + 0.2));
  const down = 1 - easeInQuad(remap(t, T.pourEnd + 0.1, T.drainEnd));
  // Churns faster and higher as the intensity builds
  const churn = (1 + 0.2 * Math.sin(t * (17 + 12 * I)) + 0.12 * Math.sin(t * (29 + 14 * I) + 1)) * lerp(0.65, 1.45, I);
  // The coin's own, smaller splash when it hits
  const coinHit = 85 * Math.sin(Math.PI * remap(t, T.drainEnd, T.drainEnd + 0.32));
  return { rx, spikes: 150 * up * down * churn + coinHit };
}

function drawSplash(t) {
  if (t < T.impact) return;
  const { rx, spikes } = splashShape(t);
  const pts = [];
  const N = 30;
  for (let i = 0; i <= N; i++) {
    const u = (i / N) * 2 - 1; // -1..1
    const edge = 1 - u * u;
    const dance = Math.sin(t * 7) * 0.35; // crown peaks shift while it churns
    const crown = Math.pow(Math.abs(Math.sin(u * Math.PI * 1.7 + 0.5 + dance)), 3) * edge;
    pts.push([u * rx, GROUND - 8 - 16 * edge - spikes * crown]);
  }
  for (let i = N - 1; i > 0; i--) {
    const u = (i / N) * 2 - 1;
    pts.push([u * rx, GROUND + 12 * Math.sqrt(1 - u * u)]);
  }
  sketch(pts, { closed: true, seed: 50, fill: true });
}

function makeDroplets(seed, count, origin, spread, speedRange) {
  return Array.from({ length: count }, (_, i) => {
    const a = lerp(spread[0], spread[1], i / (count - 1)) + (hash(i, seed) - 0.5) * 0.3;
    const sp = lerp(speedRange[0], speedRange[1], hash(i + 9, seed));
    return {
      x0: origin[0] + Math.cos(a) * 40,
      y0: origin[1],
      vx: Math.cos(a) * sp,
      vy: Math.sin(a) * sp,
      size: lerp(10, 18, hash(i + 3, seed)),
      seed: seed + i,
    };
  });
}

// Upward fan, angles in radians (screen y points down, so -PI/2 is up)
const impactDroplets = makeDroplets(60, 10, [0, GROUND - 20], [-2.85, -0.3], [520, 820]);
// Smaller sprays every 0.12s while the pour keeps hitting the ground
// Sprays come faster, bigger and further as the intensity builds
const sprays = [];
for (let t0 = T.impact + 0.14; t0 < T.pourEnd + 0.05; t0 += lerp(0.14, 0.06, intensity(t0))) {
  const I = intensity(t0);
  const count = 3 + Math.round(5 * I);
  const boost = 1 + 0.5 * I;
  sprays.push({
    t0,
    list: makeDroplets(200 + sprays.length * 13, count, [0, GROUND - 20], [-2.8, -0.35], [380 * boost, 640 * boost]),
  });
}
const coinHitDroplets = makeDroplets(300, 7, [0, GROUND - 25], [-2.6, -0.55], [380, 620]);

function drawDroplets(t, list, t0) {
  const dt = t - t0;
  if (dt < 0 || dt > 1.2) return;
  const G = 2000;
  for (const d of list) {
    const x = d.x0 + d.vx * dt;
    const y = d.y0 + d.vy * dt + 0.5 * G * dt * dt;
    if (y > GROUND + 4 && dt > 0.1) continue; // landed back in the puddle
    const vy = d.vy + G * dt;
    const rot = Math.atan2(vy, d.vx);
    const stretch = 1 + Math.min(0.8, Math.hypot(d.vx, vy) / 1400);
    sketch(ellipsePoints(x, y, d.size * stretch, d.size * 0.55, rot, 10), {
      closed: true,
      seed: d.seed,
      width: 2.6,
      fill: true,
    });
  }
}

/** Ripples running out across the puddle from where the coin hits and lands. */
function drawRipples(t) {
  for (const [t0, seed] of [
    [T.drainEnd, 140],
    [T.coinLand, 142],
    [T.coinLand + 0.18, 144],
  ]) {
    const u = remap(t, t0, t0 + 0.9);
    if (u <= 0 || u >= 1) continue;
    const rx = lerp(40, 185, easeOutCubic(u));
    sketch(ellipsePoints(0, GROUND - 4, rx, rx * 0.11, 0, 18), {
      closed: true,
      seed,
      width: 2.4,
      alpha: 1 - u,
    });
  }
}

// ---------- the coin ----------

const COIN_R = 58;
const REST_Y = GROUND - 66;
const HIT_Y = GROUND - 34;
const TUMBLE = 15; // rad/s while it falls with the tail

function tailY(t) {
  return lerp(COLUMN_TOP - 40, GROUND - 12, easeInQuad(remap(t, T.pourEnd, T.drainEnd)));
}

/**
 * tilt = the coin's flip around its horizontal axis. 0 (or any multiple of
 * PI) is face-on to the viewer; PI/2 is edge-on.
 */
function coinPose(t) {
  const hitTilt = T.drainEnd * TUMBLE;
  if (t < T.drainEnd) {
    // Riding down inside the last of the pour, tumbling
    // (it stops at the puddle surface, where the hit picks it up)
    return { y: Math.min(tailY(t) + 70, HIT_Y), tilt: t * TUMBLE, squash: 0 };
  }
  // Bounce: up and back down, the flips slowing so it lands face-on
  const faceOn = Math.ceil(hitTilt / Math.PI) * Math.PI + Math.PI * 2;
  const tilt = lerp(hitTilt, faceOn, easeOutCubic(remap(t, T.drainEnd, T.coinLand)));
  let y;
  if (t < T.coinPeak) {
    y = lerp(HIT_Y, GROUND - 260, easeOutCubic(remap(t, T.drainEnd, T.coinPeak)));
  } else {
    y = lerp(GROUND - 260, REST_Y, easeInQuad(remap(t, T.coinPeak, T.coinLand)));
  }
  const land = remap(t, T.coinLand, T.coinLand + 0.35);
  const squash = t >= T.coinLand ? Math.sin(land * Math.PI * 2.5) * (1 - land) * 0.22 : 0;
  return { y, tilt, squash };
}

function drawCoin(t) {
  if (t < T.pourEnd) return;
  const { y, tilt, squash } = coinPose(t);
  const open = Math.max(0.12, Math.abs(Math.cos(tilt))); // 1 = face-on
  const rx = COIN_R * (1 + squash * 0.9);
  const ry = COIN_R * open * (1 - squash);
  const yy = y + COIN_R * squash; // squash keeps its bottom on the puddle

  // Thickness peeks out while it's tilted
  if (open < 0.92) {
    const off = Math.sin(tilt) * 7;
    sketch(ellipsePoints(0, yy + off, rx, ry, 0, 16), { closed: true, seed: 120, fill: true, width: 3 });
  }
  sketch(ellipsePoints(0, yy, rx, ry, 0, 16), { closed: true, seed: 121, fill: true });
  if (open > 0.45) {
    sketch(ellipsePoints(0, yy, rx * 0.66, ry * 0.66, 0, 14), {
      closed: true,
      seed: 122,
      width: 2.4,
      alpha: clamp01((open - 0.45) * 2.5),
    });
  }

  // Shine ticks once it has landed
  const shine = easeOutBack(remap(t, T.coinLand + 0.1, T.coinLand + 0.4), 2);
  if (shine > 0) {
    [-0.9, -0.45, 0].forEach((a, i) => {
      const ang = -Math.PI / 4 + a;
      const r0 = COIN_R + 16;
      const len = 22 * shine * (i === 1 ? 1.3 : 1);
      sketch(
        [
          [Math.cos(ang) * r0, yy + Math.sin(ang) * r0],
          [Math.cos(ang) * (r0 + len), yy + Math.sin(ang) * (r0 + len)],
        ],
        { seed: 130 + i, width: 3 },
      );
    });
  }
}

/*
 * Energy swirl at the splash (reference: a ring of sweeping strokes wrapping
 * the impact, with tall crescents tearing up out of it and hooking over at the
 * tips). Only the ring is kept (the crescents were tried and cut): tapered
 * arcs circling the impact, flat in perspective, spinning the same way as the
 * bloom swirl (left to right across the front). The back halves hide behind
 * the splash, the front halves sit over it.
 */

/** Closed outline of a stroke along `line`, fattest in the middle, sharp at both ends. */
function taper(line, maxW, bias = 0.5) {
  const n = line.length;
  const L = [];
  const R = [];
  for (let i = 0; i < n; i++) {
    const a = line[Math.max(0, i - 1)];
    const b = line[Math.min(n - 1, i + 1)];
    const dx = b[0] - a[0];
    const dy = b[1] - a[1];
    const len = Math.hypot(dx, dy) || 1;
    const u = i / (n - 1);
    // swell peaks at `bias` along the stroke, sharp at both ends
    const k = u < bias ? u / bias : (1 - u) / (1 - bias);
    const w = maxW * Math.sin((Math.PI / 2) * k) ** 0.8;
    L.push([line[i][0] - (dy / len) * w, line[i][1] + (dx / len) * w]);
    R.push([line[i][0] + (dy / len) * w, line[i][1] - (dx / len) * w]);
  }
  return [...L, ...R.reverse()];
}

const RING_ARCS = [
  { r: 1.0, a0: 0.2, len: 2.6, w: 18 },
  { r: 1.14, a0: 2.6, len: 2.2, w: 13 },
  { r: 0.88, a0: 4.4, len: 2.0, w: 11 },
  { r: 1.24, a0: 1.3, len: 1.7, w: 9 },
  { r: 1.06, a0: 3.7, len: 2.6, w: 15 },
  { r: 0.95, a0: 5.6, len: 1.4, w: 8 },
];

function ringStrength(t) {
  if (t < T.impact) return 0;
  const on = easeOutCubic(remap(t, T.impact, T.impact + 0.18));
  const coin = 0.5 * Math.sin(Math.PI * remap(t, T.drainEnd, T.drainEnd + 0.4));
  const off = 1 - easeInQuad(remap(t, T.pourEnd, T.drainEnd + 0.2));
  return Math.max(on * off * lerp(0.75, 1.25, intensity(t)), coin);
}

/** part: "back" draws arcs whose middle is behind the impact, "front" the rest. */
function drawEnergyRing(t, part) {
  const s = ringStrength(t);
  if (s <= 0.02) return;
  const { rx } = splashShape(t);
  // spins faster as the intensity builds; decreasing angle = left to right across the front
  const spin = -(t - T.impact) * (5 + 4 * intensity(t));
  RING_ARCS.forEach((arc, i) => {
    const a0 = arc.a0 + spin * (1 + i * 0.12);
    const mid = a0 + arc.len / 2;
    const isFront = Math.sin(mid) > 0;
    if ((part === "front") !== isFront) return;
    const R = rx * arc.r * lerp(0.7, 1, s);
    const line = [];
    for (let k = 0; k <= 16; k++) {
      const a = a0 + (arc.len * k) / 16;
      line.push([Math.cos(a) * R, GROUND - 6 + Math.sin(a) * R * 0.22 - 10 * s]);
    }
    sketch(taper(line, arc.w * s, 0.35), { closed: true, seed: 500 + i, width: 2.4, fill: true });
  });
}

/*
 * Sonic booms: the blast pushes the air out in a shock wave. Each boom is a
 * pressure dome over the impact and a ring racing out across the ground, both
 * thin, fast and broken into dashes (it's air, not liquid), gone in a third of
 * a second. One big boom on impact, smaller ones thumping out faster as the
 * pour builds, and a small one when the coin hits. They're far bigger and
 * faster than the puddle ripples, which stay slow and quiet for the ending.
 */
const BOOMS = [{ t0: T.impact, size: 1, seed: 0 }];
for (let t0 = T.impact + 0.22, k = 1; t0 < T.pourEnd; t0 += lerp(0.22, 0.12, intensity(t0)), k++) {
  BOOMS.push({ t0, size: lerp(0.55, 0.85, intensity(t0)), seed: k });
}
BOOMS.push({ t0: T.drainEnd, size: 0.5, seed: 99 });

const BOOM_LIFE = 0.34;

/** Dashed ellipse arc from angle a0 to a1: `dashes` strokes with gaps between. */
function dashedArc(cx, cy, rx, ry, a0, a1, dashes, seed, width, alpha) {
  const step = (a1 - a0) / dashes;
  for (let d = 0; d < dashes; d++) {
    const s0 = a0 + step * (d + 0.12);
    const s1 = a0 + step * (d + 0.88);
    const pts = [];
    for (let k = 0; k <= 5; k++) {
      const a = lerp(s0, s1, k / 5);
      pts.push([cx + Math.cos(a) * rx, cy + Math.sin(a) * ry]);
    }
    sketch(pts, { seed: seed + d, width, alpha });
  }
}

/** part: "back" = far half of the ground ring, "front" = near half + the dome. */
function drawBooms(t, part) {
  for (const b of BOOMS) {
    const u = (t - b.t0) / BOOM_LIFE;
    if (u < 0 || u > 1) continue;
    const grow = easeOutCubic(u);
    const R = lerp(110, 400, grow) * b.size;
    const fade = 1 - u;
    const width = lerp(3.4, 1.2, u);
    const seed = 800 + b.seed * 20;
    // ground ring, flat in perspective; a second, thinner ring trails just inside
    const [a0, a1] = part === "back" ? [Math.PI, Math.PI * 2] : [0, Math.PI];
    dashedArc(0, GROUND - 4, R, R * 0.2, a0, a1, 7, seed, width, fade);
    dashedArc(0, GROUND - 4, R * 0.86, R * 0.86 * 0.2, a0, a1, 6, seed + 9, width * 0.6, fade * 0.7);
    if (part === "front") {
      // pressure dome over the blast
      dashedArc(0, GROUND - 4, R * 0.92, R * 0.75, Math.PI, Math.PI * 2, 8, seed + 15, width, fade * 0.85);
    }
  }
}

// ---------- frame ----------

function shake(t) {
  if (t >= T.impact && t < T.impact + 0.16) return (1 - remap(t, T.impact, T.impact + 0.16)) * 7;
  if (t >= T.impact && t < T.pourEnd) return lerp(1, 5, intensity(t)); // tremble builds while it keeps pouring
  if (t >= T.drainEnd && t < T.drainEnd + 0.12) return (1 - remap(t, T.drainEnd, T.drainEnd + 0.12)) * 4;
  if (t >= T.coinLand && t < T.coinLand + 0.1) return (1 - remap(t, T.coinLand, T.coinLand + 0.1)) * 3;
  return 0;
}

function draw() {
  const t = state.t;
  const w = canvas.width;
  const h = canvas.height;
  boilFrame = Math.floor(state.ambient * BOIL_FPS);

  ctx.setTransform(1, 0, 0, 1, 0, 0);
  ctx.fillStyle = PAPER;
  ctx.fillRect(0, 0, w, h);

  const scale = Math.min(w, h) / DESIGN;
  const s = shake(t);
  ctx.setTransform(
    scale,
    0,
    0,
    scale,
    w / 2 + Math.sin(state.ambient * 90) * s * scale,
    h / 2 + Math.cos(state.ambient * 113) * s * scale,
  );
  ctx.lineCap = "round";
  ctx.lineJoin = "round";

  drawColumn(t);
  if (t < T.drainEnd) drawCoin(t); // inside the tail while it falls
  drawBooms(t, "back");
  drawEnergyRing(t, "back");
  drawSplash(t);
  drawEnergyRing(t, "front");
  drawBooms(t, "front");
  drawRipples(t);
  drawDroplets(t, impactDroplets, T.impact);
  for (const spray of sprays) drawDroplets(t, spray.list, spray.t0);
  drawDroplets(t, coinHitDroplets, T.drainEnd);
  if (t >= T.drainEnd) drawCoin(t); // after the hit it sits in front of the puddle

  // Beat caption, top left in screen space
  const dpr = window.devicePixelRatio || 1;
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  ctx.fillStyle = INK;
  ctx.font = "600 28px -apple-system, system-ui, sans-serif";
  ctx.fillText(beat(t), 28, 52);
  ctx.font = "15px -apple-system, system-ui, sans-serif";
  ctx.globalAlpha = 0.55;
  const note = state.beatPause > 0 ? "end of beat · next one in a moment" : `${t.toFixed(2)}s · ${state.speed}x`;
  ctx.fillText(note, 28, 76);
  ctx.globalAlpha = 1;
}

function beat(t) {
  if (t < T.impact) return "1 · Pour";
  if (t < T.pourEnd) return "2 · Splash";
  if (t < T.drainEnd) return "3 · Last drop";
  if (t < T.coinLand + 0.4) return "4 · Bounce → land";
  return "5 · Settled";
}

// ---------- HUD + loop ----------

const hud = document.getElementById("hud");
const playBtn = document.getElementById("play");
const scrubber = document.getElementById("scrubber");
const readout = document.getElementById("readout");
const speedBtns = [...document.querySelectorAll(".speed")];
scrubber.max = String(T.total);

const syncHud = () => {
  playBtn.textContent = state.playing ? "Pause" : "Play";
  if (!state.scrubbing) scrubber.value = state.t.toFixed(2);
  readout.textContent = `${state.t.toFixed(2)}s · ${beat(state.t)}`;
};

const replay = () => {
  state.t = 0;
  state.hold = 0;
  state.beatPause = 0;
  state.pausedAt = null;
  state.playing = true;
};

playBtn.onclick = () => {
  if (!state.playing && state.t >= T.total) replay();
  else state.playing = !state.playing;
};
document.getElementById("replay").onclick = replay;
canvas.onclick = replay;
scrubber.addEventListener("pointerdown", () => {
  state.scrubbing = true;
  state.playing = false;
});
scrubber.addEventListener("input", () => {
  state.t = parseFloat(scrubber.value);
  state.hold = 0;
  state.beatPause = 0;
  state.pausedAt = null;
});
window.addEventListener("pointerup", () => (state.scrubbing = false));
for (const b of speedBtns) {
  b.onclick = () => {
    state.speed = parseFloat(b.dataset.speed);
    for (const o of speedBtns) o.classList.toggle("active", o === b);
  };
}
const beatsBtn = document.getElementById("beats");
beatsBtn.onclick = () => {
  state.beats = !state.beats;
  state.beatPause = 0;
  beatsBtn.classList.toggle("active", state.beats);
};
const materialBtn = document.getElementById("material");
materialBtn.onclick = () => {
  state.material = state.material === "space" ? "water" : "space";
  materialBtn.textContent = state.material === "space" ? "Beam: space" : "Beam: water";
};
window.addEventListener("keydown", (e) => {
  if (e.code === "Space") {
    e.preventDefault();
    playBtn.click();
  } else if (e.key === "r" || e.key === "R") replay();
  else if (e.key === "h" || e.key === "H") hud.classList.toggle("hidden");
  else if (e.key === "m" || e.key === "M") materialBtn.click();
  else if (e.key === "b" || e.key === "B") beatsBtn.click();
});

const resize = () => {
  const dpr = window.devicePixelRatio || 1;
  canvas.width = Math.round(window.innerWidth * dpr);
  canvas.height = Math.round(window.innerHeight * dpr);
};
window.addEventListener("resize", resize);
resize();

let last = performance.now();
function frame(now) {
  const dt = Math.min(0.05, (now - last) / 1000);
  last = now;
  state.ambient += dt;
  if (state.playing) {
    if (state.hold > 0) {
      state.hold -= dt * state.speed;
      if (state.hold <= 0) replay();
    } else if (state.beatPause > 0) {
      state.beatPause -= dt;
    } else {
      const prev = state.t;
      state.t += dt * state.speed;
      if (state.beats) {
        const end = BEAT_ENDS.find((e) => e !== state.pausedAt && prev < e && state.t >= e);
        if (end !== undefined) {
          // Stop just short of the boundary so the caption names the beat
          // that just finished
          state.t = end - 0.0005;
          state.pausedAt = end;
          state.beatPause = BEAT_PAUSE;
        }
      }
      if (state.t >= T.total) {
        state.t = T.total;
        state.hold = HOLD_AT_END;
      }
    }
  }
  draw();
  syncHud();
  requestAnimationFrame(frame);
}
requestAnimationFrame(frame);
