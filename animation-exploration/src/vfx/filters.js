import { Filter, defaultFilterVert } from "pixi.js";

/**
 * Stipple Grain + Curl + Dissolve filter for Bloom petals & Scatter elements.
 * Adds tactile risograph stippled shading and dissolves shapes into moving grain.
 */
export function createStippleDissolveFilter() {
  const fragment = `
in vec2 vTextureCoord;
out vec4 finalColor;

uniform sampler2D uTexture;
uniform highp vec4 uInputSize;
uniform highp vec4 uOutputFrame;
uniform highp vec4 uInputClamp;

uniform float uTime;
uniform float uGrainAmount;
uniform float uDissolve;
uniform float uCurl;

float hash12(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

float valueNoise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * (3.0 - 2.0 * f);
  float a = hash12(i);
  float b = hash12(i + vec2(1.0, 0.0));
  float c = hash12(i + vec2(0.0, 1.0));
  float d = hash12(i + vec2(1.0, 1.0));
  return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void main() {
  vec2 local = vTextureCoord * uInputSize.xy / uOutputFrame.zw;

  // Subtle upward tip curl wave near the end of Phase 3
  float tipMask = smoothstep(0.55, 0.08, local.y);
  float curlOffset = sin(local.y * 16.0 - uTime * 9.0) * 14.0 * uCurl * tipMask;
  vec2 sampleUv = clamp(
    vTextureCoord + vec2(curlOffset * uInputSize.z, -uCurl * 6.0 * tipMask * uInputSize.w),
    uInputClamp.xy,
    uInputClamp.zw
  );

  vec4 c = texture(uTexture, sampleUv);
  if (c.a <= 0.001) {
    finalColor = vec4(0.0);
    return;
  }

  // Screen-space pixel coordinates for crisp moving stipple grain
  vec2 px = vTextureCoord * uInputSize.xy;
  vec2 drift = vec2(floor(uTime * 24.0) * 1.37, floor(uTime * 19.0) * 0.91);
  float fineGrain = hash12(floor(px * 0.85) + drift);
  float coarseGrain = valueNoise(px * 0.08 + vec2(uTime * 1.4, -uTime * 2.1));

  // Un-premultiply for clean color grading, then re-premultiply
  vec3 rgb = c.rgb / max(c.a, 1e-4);

  // Tactile stippled highlight/shadow grain matching Ref 1
  float stippleTone = (fineGrain - 0.5) * uGrainAmount + (coarseGrain - 0.5) * (uGrainAmount * 0.45);
  rgb = clamp(rgb + stippleTone, 0.0, 1.0);

  // Grainy stipple dissolve (breaks edges & tips into speckled dots first)
  float ditherThreshold = mix(fineGrain, coarseGrain, 0.35);
  float edgeBias = mix(0.0, 0.35, 1.0 - c.a);
  float dissolveMask = smoothstep(uDissolve - 0.12, uDissolve + 0.08, ditherThreshold - edgeBias);
  float newAlpha = c.a * dissolveMask;

  finalColor = vec4(rgb * newAlpha, newAlpha);
}
`;

  return Filter.from({
    gl: { vertex: defaultFilterVert, fragment },
    resources: {
      stippleUniforms: {
        uTime: { value: 0, type: "f32" },
        uGrainAmount: { value: 0.16, type: "f32" },
        uDissolve: { value: 0, type: "f32" },
        uCurl: { value: 0, type: "f32" },
      },
    },
    resolution: "inherit",
    padding: 28,
  });
}

/**
 * Full-stage post VFX filter:
 *  - Subtle continuously drifting stipple/film grain across the navy canvas
 *  - Glitchy horizontal + vertical chromatic aberration during Phase 2 & impacts
 *  - Soft edge vignette so neon colors pop against dark navy
 */
export function createPostVfxFilter() {
  const fragment = `
in vec2 vTextureCoord;
out vec4 finalColor;

uniform sampler2D uTexture;
uniform highp vec4 uInputSize;
uniform highp vec4 uOutputFrame;
uniform highp vec4 uInputClamp;

uniform float uTime;
uniform float uGrain;
uniform float uChroma;

float hash12(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

void main() {
  vec2 local = vTextureCoord * uInputSize.xy / uOutputFrame.zw;

  // Horizontal glitch scanline jitter when chromatic aberration is active
  float band = hash12(vec2(floor(local.y * 42.0), floor(uTime * 30.0)));
  float glitchShift = (band > 0.72 ? (band - 0.72) * 2.5 : 0.0) * uChroma;

  vec2 chromaOffset = vec2((uChroma * 7.5 + glitchShift * 14.0) * uInputSize.z, uChroma * 1.5 * uInputSize.w);

  vec4 base = texture(uTexture, vTextureCoord);
  vec4 rSample = texture(uTexture, clamp(vTextureCoord - chromaOffset, uInputClamp.xy, uInputClamp.zw));
  vec4 bSample = texture(uTexture, clamp(vTextureCoord + chromaOffset, uInputClamp.xy, uInputClamp.zw));

  vec3 col = vec3(
    mix(base.r, rSample.r, step(0.001, uChroma)),
    base.g,
    mix(base.b, bSample.b, step(0.001, uChroma))
  );
  float alpha = max(base.a, max(rSample.a, bSample.a) * 0.65);

  // Alive animated grain across the entire frame (subtle on navy background, crisp on light)
  vec2 px = vTextureCoord * uInputSize.xy;
  vec2 grainStep = vec2(floor(uTime * 22.0) * 3.1, floor(uTime * 17.0) * 1.7);
  float n = hash12(floor(px * 0.9) + grainStep) - 0.5;
  col += n * uGrain * alpha;

  // Subtle dark navy vignette
  float dist = distance(local, vec2(0.5));
  float vig = 1.0 - smoothstep(0.36, 0.85, dist) * 0.28;
  col *= vig;

  finalColor = vec4(clamp(col, 0.0, alpha), alpha);
}
`;

  return Filter.from({
    gl: { vertex: defaultFilterVert, fragment },
    resources: {
      postUniforms: {
        uTime: { value: 0, type: "f32" },
        uGrain: { value: 0.055, type: "f32" },
        uChroma: { value: 0, type: "f32" },
      },
    },
    resolution: "inherit",
    padding: 0,
  });
}
