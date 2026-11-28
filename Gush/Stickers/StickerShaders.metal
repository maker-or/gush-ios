/**
 * The website's sticker shaders (website/src/components/candy.wgsl, glass.wgsl, puff.wgsl,
 * coming-soon.wgsl, jelly.wgsl) in Metal, as SwiftUI colour effects, so the iPhone's stickers are
 * lit exactly like the site's and the Expo app's. Each one reads its height map (StickerMaps.swift)
 * from the `maps` texture, works out the surface's slope and lights it: hard candy, glass with a
 * chrome rim, blown-up vinyl, chrome foil with black ink, or sugar-dusted rainbow sour gummy. BLANK
 * draws a sticker not earned yet. JELLY is the site's pink gummy microphone, drawn in 3D by
 * marching each pixel's ray into it.
 *
 * Shared arguments (after SwiftUI's own position and colour):
 *   size   the sticker's size in points (it's drawn exactly over its map)
 *   maps   the height map
 *   tilt   which way the light leans (the site moves it with the pointer; here, the phone's tilt)
 */

#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

constexpr sampler mapSampler(coord::normalized, address::clamp_to_zero, filter::linear);

namespace {

/** The map's slope at a point, from its height (R) either side, `reach` map pixels away. */
float2 slope(texture2d<half> maps, float2 uv, float reach) {
    float2 px = reach / float2(maps.get_width(), maps.get_height());
    float hx = maps.sample(mapSampler, uv + float2(px.x, 0)).r - maps.sample(mapSampler, uv - float2(px.x, 0)).r;
    float hy = maps.sample(mapSampler, uv + float2(0, px.y)).r - maps.sample(mapSampler, uv - float2(0, px.y)).r;
    return float2(hx, hy);
}

// the maps are built at half the website's resolution, so half the slope
constant float bump = 0.5;

float candySoftbox(float3 d) {
    float up = -d.y;
    float a = (d.x * 0.75 + up * 0.65 - 0.22) / 0.055;
    float b = (d.x * 0.6 - up * 0.8 + 0.38) / 0.045;
    float c = (up - 0.52) / 0.09;
    float e = (d.x + 0.62) / 0.05;
    return exp(-a * a) + exp(-b * b) * 0.55 + exp(-c * c) * 0.7 + exp(-e * e) * 0.35;
}

float glassStudio(float3 d) {
    float up = -d.y;
    float c = mix(0.38, 0.8, smoothstep(-0.6, 0.9, up));
    float h = (up + 0.2) / 0.16;
    c -= exp(-h * h) * 0.45;
    float s1 = (d.x * 0.8 + up * 0.6 - 0.1) / 0.07;
    float s2 = (d.x * 0.7 - up * 0.7 + 0.42) / 0.05;
    float s3 = (up - 0.6) / 0.13;
    c += exp(-s1 * s1) * 0.8 + exp(-s2 * s2) * 0.55 + exp(-s3 * s3) * 0.4;
    return c;
}

float vinylStudio(float3 d) {
    float up = -d.y;
    float c = 0.35 + 0.45 * smoothstep(-0.5, 0.9, up);
    float s1 = (d.x * 0.7 + up * 0.7 - 0.25) / 0.09;
    float s2 = (d.x * 0.8 - up * 0.5 + 0.45) / 0.07;
    c += exp(-s1 * s1) * 0.9 + exp(-s2 * s2) * 0.5;
    return c;
}

float chromeStudio(float3 d) {
    float up = -d.y;
    float c = mix(0.42, 0.82, smoothstep(-0.6, 0.9, up));
    float h = (up + 0.18) / 0.16;
    c -= exp(-h * h) * 0.5;
    float s1 = (d.x * 0.8 + up * 0.6 - 0.12) / 0.07;
    float s2 = (d.x * 0.7 - up * 0.7 + 0.42) / 0.05;
    float s3 = (d.x * 0.95 + up * 0.3 + 0.55) / 0.09;
    float s4 = (up - 0.62) / 0.14;
    c += exp(-s1 * s1) * 0.75 + exp(-s2 * s2) * 0.55 + exp(-s3 * s3) * 0.4 + exp(-s4 * s4) * 0.3;
    return c;
}

// the rainbow across a sour gummy: grape, raspberry, orange, lemon, lime, then a cool teal
float3 gummyRainbow(float t) {
    t = clamp(t, 0.0, 1.0) * 5.0;
    float3 c0 = float3(0.5, 0.18, 1.0);
    float3 c1 = float3(1.0, 0.16, 0.72);
    float3 c2 = float3(1.0, 0.42, 0.1);
    float3 c3 = float3(1.0, 0.86, 0.14);
    float3 c4 = float3(0.45, 1.0, 0.18);
    float3 c5 = float3(0.08, 0.86, 0.66);
    if (t < 1.0) return mix(c0, c1, t);
    if (t < 2.0) return mix(c1, c2, t - 1.0);
    if (t < 3.0) return mix(c2, c3, t - 2.0);
    if (t < 4.0) return mix(c3, c4, t - 3.0);
    return mix(c4, c5, t - 4.0);
}

} // namespace

// MARK: - hard candy

[[ stitchable ]] half4 candy(float2 position, half4 color, float2 size, texture2d<half> maps, float2 tilt, float3 deep, float3 bright) {
    float2 uv = position / size;
    half4 m = maps.sample(mapSampler, uv);
    if (m.g < 0.004) return half4(0);
    float2 g = slope(maps, uv, 1.5);
    float3 n = normalize(float3(-g.x * 14.0 * bump, -g.y * 14.0 * bump, 1.0));
    float thick = m.r;

    float3 toLight = normalize(float3(-tilt.x * 0.8 - 0.3, -tilt.y * 0.8 - 0.55, 0.75));
    float through = clamp(1.0 - thick, 0.0, 1.0);
    float facing = clamp(dot(n, toLight), 0.0, 1.0);
    float3 col = mix(deep, bright, clamp(through * 0.75 + facing * 0.35 - 0.12, 0.0, 1.0));
    col *= 0.62 + 0.55 * facing;
    col += deep * 0.62 * pow(facing, 6.0) * thick;
    col = mix(col, col * 1.35 + float3(0.12, 0.05, 0.05), float(m.b) * 0.7);

    float2 p = (uv - 0.5) * float2(size.x / size.y, 1.0);
    float3 eye = normalize(float3(p * 0.9, -1.0));
    float3 r = reflect(eye, n);
    float3 d = normalize(r + float3(tilt * 0.95, 0.0));
    float fres = 0.08 + 0.92 * pow(1.0 - clamp(n.z, 0.0, 1.0), 2.2);
    float gloss = candySoftbox(d) * (0.45 + 0.55 * fres);
    col += float3(1.0, 0.96, 0.95) * gloss;

    float alpha = clamp(float(m.g) * mix(0.8, 0.97, thick) + gloss * 0.6 * float(m.g), 0.0, 1.0);
    return half4(half3(min(col, float3(1.0)) * alpha), half(alpha));
}

// MARK: - glass and chrome

[[ stitchable ]] half4 glass(float2 position, half4 color, float2 size, texture2d<half> maps, float2 tilt) {
    float2 uv = position / size;
    half4 m = maps.sample(mapSampler, uv);
    if (m.g < 0.004) return half4(0);
    float2 g = slope(maps, uv, 1.5);
    float3 n = normalize(float3(-g.x * 12.0 * bump, -g.y * 12.0 * bump, 1.0));

    float2 p = (uv - 0.5) * float2(size.x / size.y, 1.0);
    float3 eye = normalize(float3(p * 0.9, -1.0));
    float3 r = reflect(eye, n);
    float3 d = normalize(r + float3(tilt * 0.95, 0.0));
    float env = glassStudio(d);
    float fres = 0.1 + 0.9 * pow(1.0 - clamp(n.z, 0.0, 1.0), 2.0);

    float3 toLight = normalize(float3(-tilt.x * 0.8 - 0.3, -tilt.y * 0.8 - 0.55, 0.75));
    float facing = clamp(dot(n, toLight), 0.0, 1.0);
    float3 body = mix(float3(0.1, 0.34, 0.9), float3(0.6, 0.84, 1.0), clamp(facing * 0.85 + (1.0 - float(m.r)) * 0.3 - 0.1, 0.0, 1.0));
    body += float3(0.85, 0.94, 1.0) * pow(max(env - 0.5, 0.0) * 1.25, 2.0) * (0.35 + 0.65 * fres);

    float3 rim = float3(0.84, 0.9, 1.0) * env;
    rim += float3(1.0) * smoothstep(1.05, 1.5, env) * 0.3;

    float3 col = mix(body, rim, float(m.b));
    float alpha = float(m.g) * mix(0.9, 1.0, float(m.b));
    return half4(half3(min(col, float3(1.0)) * alpha), half(alpha));
}

// MARK: - puffy vinyl

[[ stitchable ]] half4 vinyl(float2 position, half4 color, float2 size, texture2d<half> maps, float2 tilt) {
    float2 uv = position / size;
    half4 m = maps.sample(mapSampler, uv);
    if (m.g < 0.004) return half4(0);
    float2 g = slope(maps, uv, 2.0);
    float h = m.r;
    float3 n = normalize(float3(-g.x * 9.0 * bump, -g.y * 9.0 * bump, 1.0));

    float2 p = uv - 0.5;
    float3 eye = normalize(float3(p * 0.8, -1.0));
    float3 r = reflect(eye, n);
    float3 d = normalize(r + float3(tilt * 0.9, 0.0));
    float env = vinylStudio(d);
    float facing = clamp(dot(n, normalize(float3(-0.35 - tilt.x * 0.5, -0.55 - tilt.y * 0.5, 0.75))), 0.0, 1.0);
    float grazing = pow(1.0 - clamp(n.z, 0.0, 1.0), 1.6);

    float3 col = mix(float3(0.7, 0.16, 0.0), float3(1.0, 0.5, 0.1), facing * 0.9);
    col *= 0.55 + 0.45 * smoothstep(0.0, 0.35, h);
    col = mix(col, float3(1.0, 0.78, 0.5), grazing * 0.4 * smoothstep(0.05, 0.4, h));
    col += float3(1.0, 0.95, 0.88) * max(env - 0.7, 0.0) * 0.75;
    float spec = pow(max(dot(r, normalize(float3(-0.45, -0.6, 0.65))), 0.0), 40.0);
    col += float3(1.0) * spec * 1.1;

    return half4(half3(min(col, float3(1.0)) * float(m.g)), m.g);
}

// MARK: - chrome foil

[[ stitchable ]] half4 chrome(float2 position, half4 color, float2 size, texture2d<half> maps, float2 tilt) {
    float2 uv = position / size;
    half4 m = maps.sample(mapSampler, uv);
    if (m.g < 0.004) return half4(0);
    float2 g = slope(maps, uv, 1.5);
    float3 n = normalize(float3(-g.x * 11.0 * bump, -g.y * 11.0 * bump, 1.0));

    float2 p = (uv - 0.5) * float2(size.x / size.y, 1.0);
    float3 eye = normalize(float3(p * 0.9, -1.0));
    float3 r = reflect(eye, n);
    float3 d = normalize(r + float3(tilt * 0.95, 0.0));
    float env = chromeStudio(d);

    // silver foil with a thin rainbow that shifts with the angle, glints past white
    float hue = dot(d.xy, float2(1.6, -1.1)) + dot(uv, float2(1.4, 0.8)) + tilt.x * 0.4;
    float3 rainbow = 0.5 + 0.5 * cos(6.28318 * (hue + float3(0.0, 0.33, 0.67)));
    float3 foil = float3(0.94, 0.95, 0.98) * env;
    foil = mix(foil, foil * (0.55 + 0.75 * rainbow), 0.12 * smoothstep(0.55, 1.0, env));
    foil += float3(1.0) * smoothstep(1.05, 1.5, env) * 0.3;
    // glossy black ink that still catches the strip lights
    float3 ink = float3(0.035) + float3(0.4) * smoothstep(1.0, 1.5, env);

    float3 col = mix(foil, ink, float(m.b));
    return half4(half3(min(col, float3(1.0)) * float(m.g)), m.g);
}

// MARK: - sour gummy

[[ stitchable ]] half4 gummy(float2 position, half4 color, float2 size, texture2d<half> maps, float2 tilt) {
    float2 uv = position / size;
    half4 m = maps.sample(mapSampler, uv);
    if (m.g < 0.004) return half4(0);
    float2 g = slope(maps, uv, 1.5);
    float h = m.r;
    float sugar = m.b;
    // the tube is round: its height is the normal's z, and it leans away from the middle line
    float2 away = length(g) > 0.0001 ? -normalize(g) : float2(0.0);
    float3 n = normalize(float3(away * sqrt(max(1.0 - h * h, 0.0)), max(h, 0.02)));

    float3 base = gummyRainbow(uv.x * 0.95 + uv.y * 0.25 - 0.2 + tilt.x * 0.05);

    // light from the top left: deep and saturated where the tube turns away, glowing where it faces
    float3 toLight = normalize(float3(-0.45 - tilt.x * 0.6, -0.6 - tilt.y * 0.6, 0.65));
    float lit = pow(clamp(dot(n, toLight) * 0.5 + 0.5, 0.0, 1.0), 1.7);
    float3 deep = base * base * 0.22;
    float3 bright = mix(base, float3(1.0), 0.3);
    float3 col = lit < 0.5 ? mix(deep, base, lit * 2.0) : mix(base, bright, (lit - 0.5) * 2.0);
    // light caught inside the gummy shows as a glow along its edges, strongest on the shaded side
    float rim = pow(1.0 - h, 3.0);
    col += base * rim * 0.45 * smoothstep(0.15, 0.6, lit);
    // a broad soft sheen (the sugar keeps it from going glassy)
    float3 halfway = normalize(toLight + float3(0.0, 0.0, 1.0));
    col += mix(base, float3(1.0), 0.6) * pow(max(dot(n, halfway), 0.0), 18.0) * 0.28;

    // the sugar crust: fine grit everywhere, and white grains that sparkle even in the shade
    col *= 0.88 + 0.24 * sugar;
    float sparkle = smoothstep(0.8, 0.95, sugar) * (0.45 + 0.55 * lit);
    col = mix(col, float3(1.0, 0.98, 0.95), sparkle * 0.8);

    return half4(half3(min(col, float3(1.0)) * float(m.g)), m.g);
}

// MARK: - blank (not earned yet)

[[ stitchable ]] half4 blank(float2 position, half4 color, float2 size, texture2d<half> maps, float fill, float ready) {
    float2 uv = position / size;
    half4 mask = maps.sample(mapSampler, uv);
    if (mask.g < 0.004) return half4(0);

    // Printed paper backing. The cut line is broken on an empty slot and solid once sealed.
    float amount = saturate(fill);
    float sealed = smoothstep(0.0, 0.025, amount);
    float dash = smoothstep(0.34, 0.53, fract(dot(position, float2(0.15, 0.11))));
    float edge = float(mask.b) * mix(dash * 0.42, 0.55, max(sealed, ready));

    float3 paper = mix(float3(0.95, 0.94, 0.88), float3(1.0, 0.94, 0.83), sealed);
    float progress = smoothstep(1.0 - amount - 0.008, 1.0 - amount + 0.008, uv.y) * sealed;
    float stripe = smoothstep(0.18, 0.34, fract((position.x + position.y) * 0.13));
    float3 printed = float3(0.95, 0.68, 0.53) + stripe * float3(0.035, 0.075, 0.09);
    paper = mix(paper, printed, progress);

    float3 readyPaper = mix(float3(1.0, 0.91, 0.60), float3(1.0, 0.82, 0.42), uv.y);
    paper = mix(paper, readyPaper, ready);
    // A restrained ink edge and fine paper grain keep the backing matte.
    float3 ink = mix(float3(0.38, 0.40, 0.31), float3(0.62, 0.39, 0.17), max(sealed, ready));
    float grain = fract(sin(dot(floor(position * 2.0), float2(12.9898, 78.233))) * 43758.5453);
    paper += (grain - 0.5) * 0.035 - uv.y * 0.035;
    float3 result = mix(paper, ink, edge);
    float alpha = float(mask.g) * mix(0.84, 1.0, max(sealed, ready));
    return half4(half3(result * alpha), half(alpha));
}

// MARK: - the paste roller

/**
 * A real paint roller for pasting a sticker down: a white, fuzzy roller cover lying sideways (it
 * rolls up and down the screen), a bent metal frame out of its right end, and a black handle
 * trailing below. Matte, not candy. `spin` turns the cover's nap as it rolls.
 */
namespace {

float3x3 rotX(float a) { float c = cos(a); float s = sin(a); return float3x3(float3(1, 0, 0), float3(0, c, s), float3(0, -s, c)); }
float3x3 rotY(float a) { float c = cos(a); float s = sin(a); return float3x3(float3(c, 0, -s), float3(0, 1, 0), float3(s, 0, c)); }

float3 rollerStudioLight(float3 d) {
    float up = d.y;
    float c = 0.4 + 0.5 * smoothstep(-0.5, 0.85, up);
    float s1 = (d.x * 0.75 - up * 0.6 + 0.15) / 0.09;
    float s2 = (d.x * 0.6 + up * 0.8 - 0.55) / 0.07;
    c += exp(-s1 * s1) * 0.6 + exp(-s2 * s2) * 0.5;
    return float3(c);
}

constant float2 ROLLER_CENTRE = float2(0.11, -0.41);

float segment(float3 p, float3 a, float3 b, float r) {
    float3 pa = p - a, ba = b - a;
    float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
    return length(pa - ba * h) - r;
}

float rollerBody(float3 p) {
    float2 d = float2(length(p.yz) - 0.15, abs(p.x) - 0.74);
    return min(max(d.x, d.y), 0.0) + length(max(d, 0.0)) - 0.035;
}

float rollerArm(float3 p) {
    float d = segment(p, float3(0.72, 0, 0), float3(0.95, 0, 0), 0.028);
    d = min(d, segment(p, float3(0.95, 0, 0), float3(0.95, -0.34, 0.04), 0.028));
    return min(d, segment(p, float3(0.95, -0.34, 0.04), float3(0.42, -0.62, 0.08), 0.028));
}

float rollerHandle(float3 p) {
    return segment(p, float3(0.42, -0.62, 0.08), float3(0.14, -1.0, 0.12), 0.075);
}

float roller(float3 p) {
    return min(rollerBody(p), min(rollerArm(p), rollerHandle(p)));
}

float3 rollerNormal(float3 p) {
    float2 e = float2(0.0015, 0.0);
    return normalize(float3(
        roller(p + e.xyy) - roller(p - e.xyy),
        roller(p + e.yxy) - roller(p - e.yxy),
        roller(p + e.yyx) - roller(p - e.yyx)));
}

float hash21(float2 q) {
    q = fract(q * float2(123.34, 456.21));
    q += dot(q, q + 45.32);
    return fract(q.x * q.y);
}

} // namespace

[[ stitchable ]] half4 pasteRoller(float2 position, half4 color, float2 size, float2 tilt, float spin) {
    float yaw = -0.18 + tilt.x * 0.2;
    float pitch = 0.32 - tilt.y * 0.12;
    float3x3 R = rotX(pitch) * rotY(yaw);
    float3x3 Ri = rotY(-yaw) * rotX(-pitch);
    float halfH = 0.8;
    float2 uv = position / size;
    float px = 2.0 * halfH / size.y;
    float2 view = (uv - 0.5) * float2(size.x / size.y, 1.0) * 2.0 * halfH;
    float3 rdV = float3(0.0, 0.0, -1.0);
    float3 ro = Ri * float3(view.x + ROLLER_CENTRE.x, -view.y + ROLLER_CENTRE.y, 6.0);
    float3 rd = Ri * rdV;

    float t = 3.5;
    float nearest = 1e9;
    bool hit = false;
    for (int i = 0; i < 90; i++) {
        float d = roller(ro + rd * t);
        nearest = min(nearest, d);
        if (d < 0.0015) { hit = true; break; }
        t += d * 0.85;
        if (t > 9.0) break;
    }
    float alpha = 1.0;
    if (!hit) {
        alpha = 1.0 - smoothstep(0.0, px * 1.5, nearest);
        if (alpha < 0.003) return half4(0);
    }
    float3 p = ro + rd * t;
    float3 n = rollerNormal(p);
    float3 nV = R * n;
    float3 toLight = normalize(float3(-0.35, 0.7, 0.62));
    float lambert = clamp(dot(nV, toLight), 0.0, 1.0);
    float3 reflV = reflect(rdV, nV);
    float spec = pow(max(dot(reflV, toLight), 0.0), 60.0);

    float body = rollerBody(p);
    float arm = rollerArm(p);
    float handle = rollerHandle(p);
    float3 col;
    if (arm <= body && arm <= handle) {
        // bare metal: brushed steel
        col = rollerStudioLight(reflV) * 0.9 + float3(0.05) + float3(spec * 1.2);
    } else if (handle < body) {
        // black plastic grip, a soft sheen
        col = float3(0.05) + float3(0.1) * lambert + rollerStudioLight(reflV) * 0.12 + float3(spec * 0.35);
    } else {
        // the cover: matte white nap, fuzzy, turning as it rolls
        float around = atan2(p.z, p.y) + spin;
        float fibre = hash21(float2(floor(around * 60.0), floor(p.x * 90.0)));
        float streak = 0.5 + 0.5 * sin(around * 46.0 + fibre * 6.0);
        float3 base = float3(0.95, 0.94, 0.91) * (0.9 + 0.1 * fibre) * (0.94 + 0.06 * streak);
        float wrap = clamp((dot(nV, toLight) + 0.35) / 1.35, 0.0, 1.0);
        col = base * (0.42 + 0.62 * wrap);
        // the fuzz catches light softly at the rim instead of a shiny highlight
        float rim = pow(1.0 - abs(dot(nV, -rdV)), 3.0);
        col += float3(0.08) * rim;
        alpha *= 1.0 - smoothstep(0.55, 1.0, rim) * 0.35;
    }
    return half4(half3(min(col, float3(1.0)) * alpha), half(alpha));
}

// MARK: - peeling

/**
 * Part of a sticker that hasn't taken, rolled up off the screen like a curling label. Everything on
 * the `dir` side of `line` (1: above it, -1: below it) is loose, `flap` points long; it wraps round a
 * cylinder of `radius` lying on the screen along the line and folds back over the stuck part, with
 * a soft shadow under the curl. Its back is the sticker's own colour seen through the adhesive side,
 * paler and softly lit (`back` is the tint it's washed towards, near white), not grey paper. A huge
 * radius is all but flat; a small one is rolled tight. Applied as a layer effect over the sticker.
 */
[[ stitchable ]] half4 peel(float2 position, SwiftUI::Layer layer, float line, float radius, float dir, float flap, half4 back) {
    float q = dir * (line - position.y); // how far onto the loose side this pixel is
    half4 stuck = q > 0.0 ? half4(0) : layer.sample(position);
    if (flap <= 0.5) return layer.sample(position);

    auto from = [&](float a) { return layer.sample(float2(position.x, line - dir * a)); };
    auto over = [](half4 top, half4 under) { return top + under * (1.0h - top.a); };
    auto paper = [&](half4 src, float shade) {
        half a = half(smoothstep(0.45, 0.85, float(src.a)));
        // unpremultiply, wash towards the adhesive's near-white, keep the sheen bright
        half3 own = src.a > 0.01h ? src.rgb / src.a : half3(1);
        half3 seen = mix(own, back.rgb, 0.42h) * half(shade);
        return half4(min(seen, half3(1)) * a, a);
    };

    half4 result = stuck;
    // the curl's shadow on the screen, darkest at the line
    float shadowReach = radius * 1.2;
    if (q < 0.0 && q > -shadowReach * 2.0) {
        float s = exp(q / shadowReach) * 0.22 * float(min(flap / (radius * 3.0), 1.0));
        result = over(half4(0, 0, 0, half(s) * stuck.a), result);
    }
    if (q >= 0.0 && q <= radius) {
        float phi1 = asin(clamp(q / radius, 0.0, 1.0));
        float a1 = phi1 * radius;
        float a2 = (M_PI_F - phi1) * radius;
        if (a1 <= flap) {
            // the near side of the curl: the sticker's face, turning away from the light
            half4 face = from(a1);
            float shade = 0.82 + 0.18 * cos(phi1);
            result = over(half4(face.rgb * half(shade), face.a), result);
        }
        if (a2 <= flap) {
            // the far side, rolled over the top: the paper back
            result = over(paper(from(a2), 0.94 + 0.12 * sin(phi1)), result);
        }
    } else if (q < 0.0) {
        float a = M_PI_F * radius - q;
        if (a <= flap) {
            // folded right back over the stuck part, back up
            result = over(paper(from(a), 1.04), result);
        }
    }
    return result;
}
