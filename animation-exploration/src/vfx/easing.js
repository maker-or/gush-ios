export const clamp01 = (v) => Math.max(0, Math.min(1, v));

export const lerp = (a, b, t) => a + (b - a) * t;

export const remap = (value, inMin, inMax) => {
  if (inMax === inMin) return 0;
  return clamp01((value - inMin) / (inMax - inMin));
};

export const easeInQuad = (t) => t * t;
export const easeOutQuad = (t) => 1 - (1 - t) * (1 - t);
export const easeInOutQuad = (t) =>
  t < 0.5 ? 2 * t * t : 1 - Math.pow(-2 * t + 2, 2) / 2;

export const easeOutCubic = (t) => 1 - Math.pow(1 - t, 3);
export const easeInCubic = (t) => t * t * t;
export const easeInBack = (t, overshoot = 1.70158) => {
  const c3 = overshoot + 1;
  return c3 * t * t * t - overshoot * t * t;
};

export const easeOutQuart = (t) => 1 - Math.pow(1 - t, 4);
export const easeOutExpo = (t) => (t === 1 ? 1 : 1 - Math.pow(2, -10 * t));

export const easeOutBack = (t, overshoot = 1.70158) => {
  const c3 = overshoot + 1;
  return 1 + c3 * Math.pow(t - 1, 3) + overshoot * Math.pow(t - 1, 2);
};

export const TOTAL_DURATION = 3.6;

// Kept as an identity mapping: the bloom now settles on its own at the end of
// the swirl, so it no longer needs a frozen hold.
export function remapWithPeakHolds(rawTime) {
  return Math.max(0, Math.min(TOTAL_DURATION, rawTime));
}
