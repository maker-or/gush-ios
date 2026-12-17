import { Container, FillGradient, Graphics } from "pixi.js";
import { clamp01, easeOutBack, easeOutCubic, lerp, remap } from "../easing.js";

// Timeline in seconds *relative to the pour's impact* (negative = before).
export const BLOOM_TIMING = {
  craterOpen: -0.55, // crater starts opening under the falling pour
  riseStart: 0.0, // petals erupt on impact
  riseEnd: 0.6, // petals fully open
  swirlStart: 0.0,
  swirlEnd: 1.7, // swirl lands on the reference composition
  swirlTurns: 0.5, // turns the swirl makes before landing
};
import { createStippleDissolveFilter } from "../filters.js";

/**
 * Splash crown (reference 1), timed from the pour's impact:
 * - The crater opens a little under the falling pour (anticipation).
 * - Impact: flash, the crater snaps wide, petals erupt and swirl half a turn
 *   counterclockwise, slowing until they land on the reference composition.
 * - The coin (added to swirlGroup by the caller) sits in the middle.
 */
export function createPhase3Bloom() {
  const root = new Container();
  root.label = "ref1-bloom";

  const glowRoot = new Container();
  glowRoot.label = "ref1-bloom-glow";

  const CENTER_Y = 165;

  // 1. Dark shockwave crater dip
  const craterGroup = new Container();
  craterGroup.position.set(0, CENTER_Y + 6);

  const craterRing = new Graphics()
    .ellipse(0, 0, 265, 58)
    .fill({ color: 0x070a29, alpha: 0.96 })
    .stroke({ width: 2.5, color: 0x3b58c4, alpha: 0.65 })
    .ellipse(0, 4, 215, 42)
    .fill({ color: 0x05071f, alpha: 0.95 });

  craterGroup.addChild(craterRing);

  // 2. Shared Stipple Grain + Curl + Dissolve Filter for back & front petal rings
  const stippleFilter = createStippleDissolveFilter();

  // One depth-sorted layer for the petals and the orb, so petals pass in
  // front of the orb along the bottom of the swirl and behind it at the top.
  const swirlGroup = new Container();
  swirlGroup.position.set(0, CENTER_Y);
  swirlGroup.sortableChildren = true;

  // Back-left tall splash crown (purple -> indigo -> blue -> cyan)
  const leftBackGrad = new FillGradient({
    start: { x: -300, y: -150 },
    end: { x: -40, y: 0 },
    textureSpace: "global",
    colorStops: [
      { offset: 0, color: 0x5c00e6 },
      { offset: 0.35, color: 0x2629f0 },
      { offset: 0.68, color: 0x1d75e8 },
      { offset: 1, color: 0x24c7e0 },
    ],
  });

  const leftBackPetal = new Graphics()
    .moveTo(-252, -8)
    .bezierCurveTo(-290, -54, -335, -138, -304, -156)
    .bezierCurveTo(-280, -172, -252, -124, -238, -110)
    .bezierCurveTo(-225, -132, -206, -130, -196, -104)
    .bezierCurveTo(-185, -76, -174, -56, -162, -62)
    .bezierCurveTo(-148, -70, -148, -136, -130, -138)
    .bezierCurveTo(-110, -140, -104, -76, -92, -64)
    .bezierCurveTo(-78, -50, -60, -70, -50, -56)
    .bezierCurveTo(-36, -38, -42, -18, -68, -12)
    .bezierCurveTo(-132, -2, -205, -2, -252, -8)
    .closePath()
    .fill(leftBackGrad)
    .ellipse(-258, -158, 12, 7)
    .fill(0x2835f2)
    .ellipse(-180, -150, 9, 13)
    .fill(0x1f87ff);

  // Back-right tall splash crown (orange -> golden yellow -> lime green)
  const rightBackGrad = new FillGradient({
    start: { x: 40, y: 0 },
    end: { x: 310, y: -150 },
    textureSpace: "global",
    colorStops: [
      { offset: 0, color: 0xeb5e00 },
      { offset: 0.45, color: 0xf2bf18 },
      { offset: 0.78, color: 0x99d918 },
      { offset: 1, color: 0x3ec41a },
    ],
  });

  const rightBackPetal = new Graphics()
    .moveTo(48, -10)
    .bezierCurveTo(46, -24, 62, -48, 86, -42)
    .bezierCurveTo(108, -36, 114, -74, 134, -76)
    .bezierCurveTo(154, -78, 158, -36, 174, -44)
    .bezierCurveTo(192, -54, 246, -156, 276, -148)
    .bezierCurveTo(304, -140, 274, -68, 250, -40)
    .bezierCurveTo(270, -52, 294, -46, 290, -28)
    .bezierCurveTo(286, -10, 248, -2, 188, 2)
    .bezierCurveTo(132, 4, 72, -2, 48, -10)
    .closePath()
    .fill(rightBackGrad)
    .ellipse(308, -126, 17, 10)
    .fill(0x45c71c);


  // Front-left sweeping curved petal (coral-pink -> muted rose -> golden-amber)
  const leftFrontGrad = new FillGradient({
    start: { x: -315, y: -55 },
    end: { x: -16, y: 48 },
    textureSpace: "global",
    colorStops: [
      { offset: 0, color: 0xeb5987 },
      { offset: 0.45, color: 0xd98a77 },
      { offset: 1, color: 0xd4b24e },
    ],
  });

  const leftFrontPetal = new Graphics()
    .moveTo(-22, 54)
    .bezierCurveTo(-132, 54, -252, 26, -322, -32)
    .bezierCurveTo(-338, -46, -324, -62, -304, -52)
    .bezierCurveTo(-288, -44, -276, -20, -256, -22)
    .bezierCurveTo(-240, -24, -242, -78, -214, -84)
    .bezierCurveTo(-188, -90, -172, -28, -152, -16)
    .bezierCurveTo(-132, -4, -106, -14, -92, 6)
    .bezierCurveTo(-78, 26, -32, 34, -14, 42)
    .bezierCurveTo(-8, 46, -12, 54, -22, 54)
    .closePath()
    .fill(leftFrontGrad)
    .ellipse(-338, -74, 12, 6)
    .fill(0xe65080);

  // Front-right sweeping curved petal (teal-cyan -> periwinkle -> lavender-pink)
  const rightFrontGrad = new FillGradient({
    start: { x: 16, y: 48 },
    end: { x: 315, y: -62 },
    textureSpace: "global",
    colorStops: [
      { offset: 0, color: 0x4db8cf },
      { offset: 0.48, color: 0x6f96db },
      { offset: 0.82, color: 0xb670d9 },
      { offset: 1, color: 0xe65794 },
    ],
  });

  const rightFrontPetal = new Graphics()
    .moveTo(20, 56)
    .bezierCurveTo(132, 54, 248, 26, 318, -36)
    .bezierCurveTo(334, -50, 322, -68, 300, -56)
    .bezierCurveTo(282, -46, 274, -20, 254, -24)
    .bezierCurveTo(234, -28, 232, -80, 202, -84)
    .bezierCurveTo(174, -88, 160, -28, 140, -14)
    .bezierCurveTo(120, 0, 96, -10, 78, 10)
    .bezierCurveTo(60, 30, 26, 36, 12, 44)
    .bezierCurveTo(6, 48, 10, 56, 20, 56)
    .closePath()
    .fill(rightFrontGrad);



  const petals = [leftBackPetal, rightBackPetal, leftFrontPetal, rightFrontPetal];
  for (const petal of petals) petal.filters = [stippleFilter];
  swirlGroup.addChild(...petals);

  root.addChild(craterGroup, swirlGroup);

  // Swirl orbit: an ellipse around the crater. Each petal is anchored at a
  // point on it (its home angle = where it sits in the reference frame) and
  // travels counterclockwise on screen: right-to-left across the back, down
  // the left side, left-to-right across the front, up the right side.
  const ORBIT_RX = 165;
  const ORBIT_RY = 30;
  const ORBIT_CY = 4;
  const HOME_OFFSET = Math.acos(140 / ORBIT_RX); // ~0.56 rad
  const swirlPetals = [
    { g: leftBackPetal, home: Math.PI + HOME_OFFSET, tilt: 0.28 },
    { g: rightBackPetal, home: -HOME_OFFSET, tilt: -0.28 },
    { g: leftFrontPetal, home: Math.PI - HOME_OFFSET, tilt: 0.22 },
    { g: rightFrontPetal, home: HOME_OFFSET, tilt: -0.22 },
  ];
  for (const p of swirlPetals) {
    p.homeCos = Math.cos(p.home);
    p.g.pivot.set(ORBIT_RX * p.homeCos, ORBIT_CY + ORBIT_RY * Math.sin(p.home));
  }

  // Additive glow layer
  const orbGlowGrad = new FillGradient({
    type: "radial",
    center: { x: 0.5, y: 0.5 },
    outerRadius: 0.5,
    colorStops: [
      { offset: 0, color: 0xffffff },
      { offset: 0.4, color: 0x96e0ff },
      { offset: 1, color: 0x1e2c8f },
    ],
  });
  const orbGlow = new Graphics().circle(0, 0, 125).fill(orbGlowGrad);
  orbGlow.position.set(0, CENTER_Y - 2);

  const leftPetalGlow = new Graphics()
    .ellipse(0, 0, 130, 85)
    .fill({ color: 0x5c3dff, alpha: 0.34 });
  leftPetalGlow.position.set(-185, CENTER_Y - 45);

  const rightPetalGlow = new Graphics()
    .ellipse(0, 0, 130, 85)
    .fill({ color: 0xffaa24, alpha: 0.34 });
  rightPetalGlow.position.set(185, CENTER_Y - 45);

  glowRoot.addChild(leftPetalGlow, rightPetalGlow, orbGlow);

  function update(tb, ambientTime) {
    const T = BLOOM_TIMING;
    const bloomOpen = easeOutBack(remap(tb, T.riseStart, T.riseEnd), 1.1);

    // Crater: opens a little before impact, snaps wide on it
    const pre = easeOutCubic(remap(tb, T.craterOpen, -0.05));
    const snap = easeOutBack(remap(tb, 0, 0.3), 1.5);
    const craterSize = lerp(lerp(0.1, 0.45, pre), 1.05, snap);
    craterGroup.scale.set(craterSize, craterSize * lerp(0.6, 0.95, snap));
    craterGroup.alpha = clamp01(remap(tb, T.craterOpen, T.craterOpen + 0.2));

    // Impact flash: peaks as the pour hits, settles to a low halo
    const flash = tb < 0 ? easeOutCubic(remap(tb, -0.12, 0)) : Math.exp(-tb * 4);
    orbGlow.scale.set(lerp(0.4, 1.5, flash) + (tb > 0 ? 0.2 : 0));
    orbGlow.alpha = clamp01(flash * 0.95 + (tb > 0 ? 0.18 : 0));

    // Swirl: starts fast and slows (slow-in) until every petal lands on its
    // home spot at swirlEnd, then keeps a slight drift so it never dead-stops.
    const swirlProgress = easeOutCubic(remap(tb, T.swirlStart, T.swirlEnd));
    const drift = Math.max(0, tb - T.swirlEnd) * 0.06;
    const sweep = (1 - swirlProgress) * T.swirlTurns * Math.PI * 2 - drift;

    const petalsAlpha = clamp01(remap(tb, T.riseStart, T.riseStart + 0.08));
    const expandX = lerp(0.2, 1.04, bloomOpen);
    const expandY = lerp(0.12, 1.02, bloomOpen);

    for (const p of swirlPetals) {
      // Angle decreases over time = counterclockwise on screen (y points down)
      const phi = p.home + sweep;
      const cos = Math.cos(phi);
      const sin = Math.sin(phi);

      p.g.position.set(ORBIT_RX * cos, ORBIT_CY + ORBIT_RY * sin);

      // Petals are radial sheets on a turntable: widest at the sides,
      // edge-on as they pass the front/back, mirrored on the far side.
      const facing = Math.max(-1.15, Math.min(1.15, cos / p.homeCos));
      const depth = 1 + sin * 0.08; // nearer = slightly bigger
      p.g.scale.set(expandX * facing * depth, expandY * depth);
      p.g.rotation = lerp(p.tilt, 0, bloomOpen) * Math.sign(facing || 1);
      p.g.zIndex = sin; // in front of the coin (zIndex 0) along the bottom
      p.g.alpha = petalsAlpha;
    }

    const uniforms = stippleFilter.resources.stippleUniforms.uniforms;
    uniforms.uTime = ambientTime;
    uniforms.uGrainAmount = 0.22;
    uniforms.uCurl = 0;
    uniforms.uDissolve = 0;

    // Coloured glows ride along with the back petals
    const glowScale = lerp(0.3, 1.08, bloomOpen);
    const glowAlpha = clamp01(remap(tb, T.riseStart, T.riseStart + 0.25));
    for (const [glow, p] of [
      [leftPetalGlow, swirlPetals[0]],
      [rightPetalGlow, swirlPetals[1]],
    ]) {
      const phi = p.home + sweep;
      const cos = Math.cos(phi);
      glow.scale.set(glowScale);
      glow.position.set(
        ORBIT_RX * cos * 1.05,
        CENTER_Y + ORBIT_CY + ORBIT_RY * Math.sin(phi) - 45 * glowScale,
      );
      glow.alpha = glowAlpha * (0.6 + 0.4 * Math.abs(cos));
    }
  }

  return { root, glowRoot, swirlGroup, CENTER_Y, update };
}
