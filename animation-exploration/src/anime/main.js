import { clamp01, easeInOutQuad, easeInQuad, easeOutBack, easeOutCubic, lerp, remap } from "../vfx/easing.js";

/**
 * Coin moment — anime final-boss style. Same choreography as the sketch
 * (CHOREOGRAPHY.md), with energy instead of water. Black and white only.
 *
 * Charge     0.15 – 0.75  The sky darkens. Energy rushes into an orb above,
 *                         a target ring opens on the ground (anticipation).
 * Strike     0.75 – 0.90  The beam fires down in a few frames.
 * Impact     0.90 – 1.50  Impact frames (black/white flips). The beam keeps
 *                         hitting: spiked energy crown, sparks, rocks, cracks
 *                         spreading, dust walls, shockwave rings, tremble.
 * Last beam  1.50 – 1.90  The beam thins to a thread. The orb, now the coin,
 *                         rides down the last of it, tumbling.
 * Bounce     1.90 – 2.90  A smaller strike (one impact frame, smaller ring).
 *                         The coin bounces, its flips slow, it lands face-on.
 *                         Ground rings run out, dust settles, light returns.
 * Settled    2.90 –       Back on paper: crater and cracks, the coin, a glint.
 */
const T = {
  charge: 0.15,
  fire: 0.75,
  impact: 0.9,
  pourEnd: 1.5, // the beam keeps hitting until here
  drainEnd: 1.9, // the last of the beam, with the coin, reaches the ground
  coinPeak: 2.22,
  coinLand: 2.52,
  total: 3.3,
};
const HOLD_AT_END = 1.2;
const BEAT_ENDS = [T.impact, T.pourEnd, T.drainEnd, T.coinLand + 0.4];
const BEAT_PAUSE = 1.1;

const PAPER = [251, 248, 242];
const NIGHT = [14, 13, 18];
const INK = [29, 27, 25];
const DESIGN = 760;
const GROUND = 230;
const SKY = -300; // where the orb charges
const BEAM_W = 92;
const COIN_R = 58;
const ANIM_FPS = 12; // "on twos"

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
  beatPause: 0,
  pausedAt: null,
  twos: true,
};

// ---------- helpers ----------

const hash = (a, b = 0) => {
  const s = Math.sin(a * 127.1 + b * 311.7) * 43758.5453;
  return s - Math.floor(s);
};
const mix = (a, b, u) => a.map((v, i) => Math.round(lerp(v, b[i], u)));
const css = (c, a = 1) => `rgba(${c[0]}, ${c[1]}, ${c[2]}, ${a})`;

let C = { fg: INK, bg: PAPER }; // current foreground / background
let flick = 0; // changes every animation frame; drives energy flicker

function path(points, closed = true) {
  ctx.beginPath();
  ctx.moveTo(points[0][0], points[0][1]);
  for (let i = 1; i < points.length; i++) ctx.lineTo(points[i][0], points[i][1]);
  if (closed) ctx.closePath();
}

function shape(points, { fill = null, stroke = null, width = 3, alpha = 1 } = {}) {
  if (points.length < 2) return;
  ctx.globalAlpha = alpha;
  path(points, true);
  if (fill) {
    ctx.fillStyle = css(fill);
    ctx.fill();
  }
  if (stroke) {
    ctx.lineWidth = width;
    ctx.strokeStyle = css(stroke);
    ctx.stroke();
  }
  ctx.globalAlpha = 1;
}

/** Ink stroke that tapers from w0 to a point: the anime line. */
function taper(x0, y0, x1, y1, w0, color = C.fg, alpha = 1) {
  const dx = x1 - x0;
  const dy = y1 - y0;
  const len = Math.hypot(dx, dy) || 1;
  const nx = (-dy / len) * w0 * 0.5;
  const ny = (dx / len) * w0 * 0.5;
  shape(
    [
      [x0 + nx, y0 + ny],
      [x1, y1],
      [x0 - nx, y0 - ny],
    ],
    { fill: color, alpha },
  );
}

function ellipse(cx, cy, rx, ry, { fill = null, stroke = null, width = 3, alpha = 1, start = 0, end = Math.PI * 2 } = {}) {
  if (rx <= 0 || ry <= 0) return;
  ctx.globalAlpha = alpha;
  ctx.beginPath();
  ctx.ellipse(cx, cy, rx, ry, 0, start, end);
  if (fill) {
    ctx.fillStyle = css(fill);
    ctx.fill();
  }
  if (stroke) {
    ctx.lineWidth = width;
    ctx.strokeStyle = css(stroke);
    ctx.stroke();
  }
  ctx.globalAlpha = 1;
}

// ---------- world state helpers ----------

/** 0 = paper, 1 = night. The fight happens in the dark; light returns with the coin. */
function darkness(t) {
  const fall = easeInOutQuad(remap(t, T.charge, T.charge + 0.45));
  const rise = easeInOutQuad(remap(t, T.coinLand, T.coinLand + 0.45));
  return fall * (1 - rise);
}

/** Impact frames: the picture flips black/white for a frame or two. */
function inverted(t) {
  const frames = [
    [T.impact, T.impact + 0.04],
    [T.impact + 0.08, T.impact + 0.12],
    [T.drainEnd, T.drainEnd + 0.04],
  ];
  return frames.some(([a, b]) => t >= a && t < b);
}

function beamTop(t) {
  return lerp(SKY, GROUND - 12, easeInQuad(remap(t, T.pourEnd, T.drainEnd)));
}

function beamWidth(t) {
  const thin = easeInQuad(remap(t, T.pourEnd, T.drainEnd));
  const pulse = 1 + 0.08 * (hash(flick, 3) - 0.5);
  return lerp(BEAM_W, 10, thin) * pulse;
}

// ---------- beats ----------

function drawSpeedLines(t) {
  // Converging on the orb while it charges
  if (t >= T.charge && t < T.fire + 0.05) {
    const u = remap(t, T.charge, T.fire);
    for (let i = 0; i < 26; i++) {
      if (hash(i, flick) < 0.25) continue;
      const a = (i / 26) * Math.PI * 2 + hash(i) * 0.2;
      const travel = (hash(i, 7) + t * 2.2) % 1; // rushes inward
      const r0 = lerp(420, 60, travel) * lerp(1, 0.75, u);
      const len = lerp(70, 20, travel);
      taper(
        Math.cos(a) * (r0 + len),
        SKY + Math.sin(a) * (r0 + len),
        Math.cos(a) * r0,
        SKY + Math.sin(a) * r0,
        5,
        C.fg,
        0.85,
      );
    }
  }
  // Radiating from the strike point while the beam hits, and on the coin's hit
  const burst = (t >= T.impact && t < T.pourEnd + 0.1) || (t >= T.drainEnd && t < T.drainEnd + 0.2);
  if (burst) {
    const strong = t < T.pourEnd + 0.1 ? 1 : 0.6;
    for (let i = 0; i < 44; i++) {
      if (hash(i, flick + 11) < 0.35) continue;
      const a = (i / 44) * Math.PI * 2 + hash(i, 5) * 0.12;
      const r1 = lerp(330, 470, hash(i, flick)) * strong + (1 - strong) * 200;
      taper(
        Math.cos(a) * 900,
        GROUND - 40 + Math.sin(a) * 900,
        Math.cos(a) * r1,
        GROUND - 40 + Math.sin(a) * r1,
        lerp(6, 16, hash(i, 9)),
        C.fg,
        0.9,
      );
    }
  }
}

function drawTarget(t) {
  // A ground ring opens where the beam will land (anticipation)
  if (t < T.charge + 0.15 || t > T.impact) return;
  const u = easeOutCubic(remap(t, T.charge + 0.15, T.fire));
  const rx = lerp(10, 120, u);
  ellipse(0, GROUND, rx, rx * 0.22, { stroke: C.fg, width: 2, alpha: 0.5 + 0.5 * hash(flick, 1) });
  ellipse(0, GROUND, rx * 0.55, rx * 0.55 * 0.22, { stroke: C.fg, width: 1.5, alpha: 0.6 });
}

function drawOrb(t) {
  // The gathered energy. At pourEnd it leaves the sky as the coin.
  if (t < T.charge + 0.05 || t >= T.pourEnd) return;
  const grow = easeOutBack(remap(t, T.charge + 0.05, T.fire), 1.6);
  const r = lerp(4, 28, grow) * (1 + 0.1 * (hash(flick, 2) - 0.5));
  // Spiky corona, re-drawn every animation frame
  for (let i = 0; i < 10; i++) {
    const a = (i / 10) * Math.PI * 2 + hash(i, flick) * 0.5;
    const len = r * lerp(1.2, 2.6, hash(i + 4, flick));
    taper(
      Math.cos(a) * r * 0.8,
      SKY + Math.sin(a) * r * 0.8,
      Math.cos(a) * (r + len),
      SKY + Math.sin(a) * (r + len),
      r * 0.45,
    );
  }
  ellipse(0, SKY, r, r, { fill: C.fg });
  ellipse(0, SKY, r * 0.45, r * 0.45, { fill: C.bg });
}

function drawBeam(t) {
  if (t < T.fire || t >= T.drainEnd) return;
  const front = lerp(SKY, GROUND - 10, easeInQuad(remap(t, T.fire, T.impact)));
  const top = beamTop(t);
  if (front - top < 4) return;
  const W = beamWidth(t) / 2;

  // Jagged, flickering edges
  const left = [];
  const right = [];
  for (let y = top; y <= front; y += 22) {
    const k = Math.round(y / 22);
    left.push([-W - hash(k, flick) * 9, y]);
    right.push([W + hash(k + 50, flick) * 9, y]);
  }
  left.push([-W * 0.7, front]);
  right.push([W * 0.7, front]);

  // Outer aura line
  const aura = (pts, s) => pts.map(([x, y]) => [x + s * (12 + hash(y, flick + 3) * 10), y]);
  ctx.globalAlpha = 0.7;
  path(aura(left, -1), false);
  ctx.lineWidth = 2;
  ctx.strokeStyle = css(C.fg);
  ctx.stroke();
  path(aura(right, 1), false);
  ctx.stroke();
  ctx.globalAlpha = 1;

  // Body
  shape([...left, ...right.reverse()], { fill: C.fg });

  // Streaks racing down inside the beam
  const len = front - top;
  for (let k = 0; k < 7; k++) {
    const y0 = top + (((k * 137 + t * 2600) % len) + len) % len;
    const x = lerp(-W * 0.6, W * 0.6, hash(k, 21));
    taper(x, y0, x, Math.min(front, y0 + 90), Math.max(2, W * 0.18), C.bg, 0.9);
  }

  // Blunt, blown-out front while it travels down
  if (t < T.impact) {
    ellipse(0, front, W * 1.15, W * 0.5, { fill: C.fg });
  }
}

function crownSpikes(t) {
  const up = easeOutCubic(remap(t, T.impact, T.impact + 0.1));
  const down = 1 - easeInQuad(remap(t, T.pourEnd, T.drainEnd));
  const coinHit = Math.sin(Math.PI * remap(t, T.drainEnd, T.drainEnd + 0.25)) * 0.45;
  return Math.max(up * down, coinHit);
}

function drawCrown(t) {
  const s = crownSpikes(t);
  if (s <= 0.01) return;
  const n = 15;
  for (let i = 0; i < n; i++) {
    const a = -Math.PI + (i / (n - 1)) * Math.PI; // upward half
    const len = s * lerp(70, 190, hash(i, flick)) * (0.6 + 0.4 * Math.sin((i / (n - 1)) * Math.PI));
    taper(Math.cos(a) * 30, GROUND - 14, Math.cos(a) * (40 + len * 0.9), GROUND - 14 + Math.sin(a) * len, 26 * s + 6);
  }
  ellipse(0, GROUND - 12, 70 * s + 20, 22 * s + 8, { fill: C.fg });
}

// Ground: crater and cracks stay after the fight, like scars
const cracks = Array.from({ length: 8 }, (_, i) => {
  const a = (i / 8) * Math.PI * 2 + hash(i, 40) * 0.5;
  const len = lerp(150, 330, hash(i, 41));
  const pts = [];
  const steps = 6;
  for (let k = 0; k <= steps; k++) {
    const r = 70 + (len * k) / steps;
    const jag = (hash(i * 10 + k, 42) - 0.5) * 0.35;
    pts.push([Math.cos(a + jag) * r, Math.sin(a + jag) * r * 0.24]);
  }
  return pts;
});

function drawGround(t) {
  if (t < T.impact) return;
  const open = easeOutCubic(remap(t, T.impact, T.impact + 0.25));
  const rx = 150 * open;
  // Crater: a dark dish with a lit rim
  ellipse(0, GROUND + 2, rx, rx * 0.24, { fill: mix(C.bg, [0, 0, 0], 0.35), stroke: C.fg, width: 3 });
  ellipse(0, GROUND + 6, rx * 0.65, rx * 0.65 * 0.24, { stroke: C.fg, width: 1.5, alpha: 0.6 });
  // Cracks grow out while the beam keeps hitting
  const grow = easeOutCubic(remap(t, T.impact, T.pourEnd));
  ctx.lineWidth = 3;
  ctx.strokeStyle = css(C.fg);
  for (const pts of cracks) {
    const visible = Math.max(1, Math.round(grow * (pts.length - 1)));
    for (let k = 0; k < visible; k++) {
      const w = lerp(4, 1, k / (pts.length - 1));
      ctx.lineWidth = w;
      ctx.beginPath();
      ctx.moveTo(pts[k][0], GROUND + 2 + pts[k][1]);
      ctx.lineTo(pts[k + 1][0], GROUND + 2 + pts[k + 1][1]);
      ctx.stroke();
    }
  }
}

function drawShockwaves(t) {
  const rings = [
    [T.impact, 1, true],
    [T.impact + 0.1, 0.75, false],
    [T.drainEnd, 0.5, true],
    [T.coinLand, 0.38, false],
    [T.coinLand + 0.14, 0.28, false],
  ];
  for (const [t0, size, dome] of rings) {
    const u = remap(t, t0, t0 + 0.65);
    if (u <= 0 || u >= 1) continue;
    const rx = lerp(40, 560 * size, easeOutCubic(u));
    const w = lerp(9, 1, u);
    ellipse(0, GROUND, rx, rx * 0.26, { stroke: C.fg, width: w, alpha: 1 - u * 0.8 });
    if (dome) {
      ellipse(0, GROUND, rx * 0.8, rx * 0.55, { stroke: C.fg, width: w * 0.6, alpha: (1 - u) * 0.8, start: Math.PI, end: Math.PI * 2 });
    }
  }
}

// Sparks: short tapered streaks, emitted every animation frame while it hits
function drawSparks(t) {
  const G = 900;
  const from = T.impact;
  const to = T.pourEnd;
  for (let e = 0; e < Math.ceil((to - from) * ANIM_FPS); e++) {
    const t0 = from + e / ANIM_FPS;
    const dt = t - t0;
    if (dt < 0 || dt > 0.4) continue;
    for (let i = 0; i < 5; i++) {
      const a = lerp(-Math.PI + 0.25, -0.25, hash(e * 7 + i, 60));
      const sp = lerp(900, 1500, hash(e * 7 + i, 61));
      const vx = Math.cos(a) * sp;
      const vy = Math.sin(a) * sp + G * dt;
      const x = vx * dt;
      const y = GROUND - 20 + Math.sin(a) * sp * dt + 0.5 * G * dt * dt;
      const len = 0.04;
      taper(x, y, x - vx * len, y - vy * len, 5, C.fg, 1 - dt / 0.4);
    }
  }
}

const makeRocks = (seed, n, speed) =>
  Array.from({ length: n }, (_, i) => {
    const a = lerp(-Math.PI + 0.35, -0.35, (i + hash(i, seed)) / n);
    const sp = lerp(speed[0], speed[1], hash(i, seed + 1));
    const r = lerp(8, 20, hash(i, seed + 2));
    const verts = Array.from({ length: 5 }, (_, k) => {
      const ang = (k / 5) * Math.PI * 2;
      const rr = r * lerp(0.6, 1.1, hash(k + i * 5, seed + 3));
      return [Math.cos(ang) * rr, Math.sin(ang) * rr];
    });
    return { vx: Math.cos(a) * sp, vy: Math.sin(a) * sp, spin: lerp(-12, 12, hash(i, seed + 4)), verts };
  });

const impactRocks = makeRocks(70, 12, [600, 1050]);
const hitRocks = makeRocks(90, 6, [380, 650]);

function drawRocks(t, rocks, t0) {
  const dt = t - t0;
  if (dt < 0 || dt > 1.4) return;
  const G = 2000;
  for (const r of rocks) {
    const x = r.vx * dt;
    const y = GROUND - 20 + r.vy * dt + 0.5 * G * dt * dt;
    if (y > GROUND + 30) continue;
    const c = Math.cos(r.spin * dt);
    const s = Math.sin(r.spin * dt);
    const pts = r.verts.map(([vx, vy]) => [x + vx * c - vy * s, y + vx * s + vy * c]);
    shape(pts, { fill: C.bg, stroke: C.fg, width: 2.5 });
  }
}

function drawDust(t) {
  if (t < T.impact) return;
  const spread = easeOutCubic(remap(t, T.impact, T.impact + 1.3));
  const fade = 1 - clamp01(remap(t, T.coinLand - 0.1, T.coinLand + 0.5));
  if (fade <= 0) return;
  // Billowing walls of dust rolling out on both sides. Drawn as one cloud:
  // stroke every puff thick, then fill them all, so only the outer
  // silhouette keeps a line.
  const puffs = [];
  for (const side of [-1, 1]) {
    for (let i = 0; i < 9; i++) {
      const along = lerp(90, 340, spread) + i * 26 * spread;
      const r = lerp(10, lerp(26, 52, hash(i, side + 80)), spread) * lerp(1, 0.55, i / 8);
      const lift = hash(i, side + 81) * 26 * spread + Math.sin(state.ambient * 2 + i) * 2;
      puffs.push([side * along, GROUND - r * 0.6 - lift, r]);
    }
  }
  ctx.globalAlpha = fade;
  ctx.fillStyle = css(C.fg);
  for (const [x, y, r] of puffs) {
    ctx.beginPath();
    ctx.arc(x, y, r + 3, 0, Math.PI * 2);
    ctx.fill();
  }
  ctx.fillStyle = css(C.bg);
  for (const [x, y, r] of puffs) {
    ctx.beginPath();
    ctx.arc(x, y, r, 0, Math.PI * 2);
    ctx.fill();
  }
  ctx.globalAlpha = 1;
}

// ---------- the coin ----------

const TUMBLE = 15;

function coinPose(t) {
  const hitTilt = T.drainEnd * TUMBLE;
  if (t < T.drainEnd) {
    return { y: beamTop(t), tilt: t * TUMBLE, squash: 0 };
  }
  const faceOn = Math.ceil(hitTilt / Math.PI) * Math.PI + Math.PI * 2;
  const tilt = lerp(hitTilt, faceOn, easeOutCubic(remap(t, T.drainEnd, T.coinLand)));
  const REST = GROUND - COIN_R - 6;
  let y;
  if (t < T.coinPeak) {
    y = lerp(GROUND - 34, GROUND - 270, easeOutCubic(remap(t, T.drainEnd, T.coinPeak)));
  } else {
    y = lerp(GROUND - 270, REST, easeInQuad(remap(t, T.coinPeak, T.coinLand)));
  }
  const land = remap(t, T.coinLand, T.coinLand + 0.35);
  const squash = t >= T.coinLand ? Math.sin(land * Math.PI * 2.5) * (1 - land) * 0.22 : 0;
  return { y, tilt, squash };
}

function drawCoin(t) {
  if (t < T.pourEnd) return;
  const { y, tilt, squash } = coinPose(t);
  // Grows out of the orb as it leaves the sky
  const R = COIN_R * easeOutBack(remap(t, T.pourEnd, T.pourEnd + 0.18), 1.6);
  const open = Math.max(0.12, Math.abs(Math.cos(tilt)));
  const rx = R * (1 + squash * 0.9);
  const ry = R * open * (1 - squash);
  const yy = y + R * squash;

  // Energy still clinging to it on the way down
  if (t < T.drainEnd + 0.1) {
    for (let i = 0; i < 8; i++) {
      const a = (i / 8) * Math.PI * 2 + hash(i, flick) * 0.6;
      const len = R * lerp(0.4, 1.2, hash(i + 3, flick));
      taper(Math.cos(a) * rx, yy + Math.sin(a) * ry, Math.cos(a) * (rx + len), yy + Math.sin(a) * (ry + len), 8);
    }
  }
  if (open < 0.92) {
    ellipse(0, yy + Math.sin(tilt) * 7, rx, ry, { fill: PAPER, stroke: INK, width: 3 });
  }
  ellipse(0, yy, rx, ry, { fill: PAPER, stroke: INK, width: 3.5 });
  if (open > 0.45) {
    ellipse(0, yy, rx * 0.66, ry * 0.66, { stroke: INK, width: 2.4, alpha: clamp01((open - 0.45) * 2.5) });
  }

  // Anime sparkle once it has landed
  const glint = easeOutBack(remap(t, T.coinLand + 0.12, T.coinLand + 0.4), 2.2);
  if (glint > 0) {
    const gx = R * 0.62;
    const gy = yy - R * 0.62;
    const s = 34 * glint * (1 + 0.08 * Math.sin(state.ambient * 6));
    const star = [];
    for (let k = 0; k < 8; k++) {
      const a = (k / 8) * Math.PI * 2 - Math.PI / 2;
      const r = k % 2 === 0 ? s : s * 0.16;
      star.push([gx + Math.cos(a) * r, gy + Math.sin(a) * r]);
    }
    shape(star, { fill: PAPER, stroke: INK, width: 2.5 });
  }
}

// ---------- frame ----------

function shake(t) {
  if (t >= T.impact && t < T.impact + 0.2) return (1 - remap(t, T.impact, T.impact + 0.2)) * 14;
  if (t >= T.impact && t < T.pourEnd) return 3.5;
  if (t >= T.drainEnd && t < T.drainEnd + 0.15) return (1 - remap(t, T.drainEnd, T.drainEnd + 0.15)) * 7;
  if (t >= T.coinLand && t < T.coinLand + 0.1) return (1 - remap(t, T.coinLand, T.coinLand + 0.1)) * 3;
  return 0;
}

function draw() {
  // Animate on twos: the picture only changes 12 times a second
  const t = state.twos ? Math.floor(state.t * ANIM_FPS) / ANIM_FPS : state.t;
  flick = state.twos ? Math.floor(state.ambient * ANIM_FPS) : Math.floor(state.ambient * 60);

  const d = darkness(t);
  C = { fg: mix(INK, PAPER, d), bg: mix(PAPER, NIGHT, d) };
  if (inverted(t)) C = { fg: C.bg, bg: C.fg };

  const w = canvas.width;
  const h = canvas.height;
  ctx.setTransform(1, 0, 0, 1, 0, 0);
  ctx.fillStyle = css(C.bg);
  ctx.fillRect(0, 0, w, h);

  const scale = Math.min(w, h) / DESIGN;
  const s = shake(t);
  const sx = (hash(flick, 91) - 0.5) * 2 * s;
  const sy = (hash(flick, 92) - 0.5) * 2 * s;
  ctx.setTransform(scale, 0, 0, scale, w / 2 + sx * scale, h / 2 + sy * scale);
  ctx.lineCap = "round";
  ctx.lineJoin = "round";

  drawSpeedLines(t);
  drawTarget(t);
  drawShockwaves(t);
  drawGround(t);
  drawDust(t);
  drawOrb(t);
  drawBeam(t);
  if (t < T.drainEnd) drawCoin(t); // riding the last of the beam
  drawCrown(t);
  drawSparks(t);
  drawRocks(t, impactRocks, T.impact);
  drawRocks(t, hitRocks, T.drainEnd);
  if (t >= T.drainEnd) drawCoin(t);

  // Beat caption
  const dpr = window.devicePixelRatio || 1;
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  ctx.fillStyle = css(C.fg);
  ctx.font = "600 28px -apple-system, system-ui, sans-serif";
  ctx.fillText(beat(state.t), 28, 52);
  ctx.font = "15px -apple-system, system-ui, sans-serif";
  ctx.globalAlpha = 0.6;
  const note = state.beatPause > 0 ? "end of beat · next one in a moment" : `${state.t.toFixed(2)}s · ${state.speed}x`;
  ctx.fillText(note, 28, 76);
  ctx.globalAlpha = 1;
}

function beat(t) {
  if (t < T.impact) return "1 · Charge → strike";
  if (t < T.pourEnd) return "2 · Impact";
  if (t < T.drainEnd) return "3 · Last of the beam";
  if (t < T.coinLand + 0.4) return "4 · Bounce → land";
  return "5 · Settled";
}

// ---------- HUD + loop ----------

const hud = document.getElementById("hud");
const playBtn = document.getElementById("play");
const scrubber = document.getElementById("scrubber");
const readout = document.getElementById("readout");
const speedBtns = [...document.querySelectorAll(".speed")];
const beatsBtn = document.getElementById("beats");
const twosBtn = document.getElementById("twos");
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
beatsBtn.onclick = () => {
  state.beats = !state.beats;
  state.beatPause = 0;
  beatsBtn.classList.toggle("active", state.beats);
};
twosBtn.onclick = () => {
  state.twos = !state.twos;
  twosBtn.classList.toggle("active", state.twos);
};
window.addEventListener("keydown", (e) => {
  if (e.code === "Space") {
    e.preventDefault();
    playBtn.click();
  } else if (e.key === "r" || e.key === "R") replay();
  else if (e.key === "h" || e.key === "H") hud.classList.toggle("hidden");
  else if (e.key === "b" || e.key === "B") beatsBtn.click();
  else if (e.key === "t" || e.key === "T") twosBtn.click();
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
