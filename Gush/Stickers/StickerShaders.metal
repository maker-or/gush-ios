/**
 * The website's sticker shaders (website/src/components/candy.wgsl, coming-soon.wgsl, jelly.wgsl)
 * in Metal, as SwiftUI colour effects, in the colours of the app's theme (StickerTheme.swift). Each
 * one reads its height map (StickerMaps.swift) from the `maps` texture, works out the surface's
 * slope and lights it: hard candy, or chrome foil with its ink. BLANK draws a sticker not earned
 * yet. JELLY is the site's pink gummy microphone, drawn in 3D by marching each pixel's ray into it.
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

} // namespace

// MARK: - hard candy

static inline half4 shadeCandy(float2 position, float2 size, texture2d<half> maps, float2 tilt, float3 deep, float3 bright) {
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

[[ stitchable ]] half4 candy(float2 position, half4 color, float2 size, texture2d<half> maps, float2 tilt, float3 deep, float3 bright) {
    return shadeCandy(position, size, maps, tilt, deep, bright);
}

// MARK: - chrome foil

static inline half4 shadeChrome(float2 position, float2 size, texture2d<half> maps, float2 tilt, float3 tint, float3 inkColor) {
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
    float3 foil = tint * env;
    foil = mix(foil, foil * (0.55 + 0.75 * rainbow), 0.12 * smoothstep(0.55, 1.0, env));
    foil += float3(1.0) * smoothstep(1.05, 1.5, env) * 0.3;
    // glossy black ink that still catches the strip lights
    float3 ink = inkColor + float3(0.4) * smoothstep(1.0, 1.5, env);

    float3 col = mix(foil, ink, float(m.b));
    return half4(half3(min(col, float3(1.0)) * float(m.g)), m.g);
}

[[ stitchable ]] half4 chrome(float2 position, half4 color, float2 size, texture2d<half> maps, float2 tilt, float3 tint, float3 inkColor) {
    return shadeChrome(position, size, maps, tilt, tint, inkColor);
}

// The Messages extension receives a flat PNG. Run the same two material shaders into a texture
// rather than snapshotting SwiftUI (ImageRenderer doesn't draw its Metal effects).
kernel void renderMessagesSticker(texture2d<half> maps [[texture(0)]],
                                  texture2d<half, access::write> image [[texture(1)]],
                                  constant float4 *parameters [[buffer(0)]],
                                  uint2 pixel [[thread_position_in_grid]]) {
    if (pixel.x >= image.get_width() || pixel.y >= image.get_height()) return;
    const float2 position = float2(pixel) + 0.5 - parameters[0].xy;
    const float2 size = parameters[0].zw;
    if (any(position < 0.0) || any(position >= size)) {
        image.write(half4(0), pixel);
        return;
    }
    const float2 tilt = parameters[1].xy;
    const float3 first = parameters[2].xyz;
    const float3 second = parameters[3].xyz;
    const half4 result = parameters[1].z > 0.5
        ? shadeChrome(position, size, maps, tilt, first, second)
        : shadeCandy(position, size, maps, tilt, first, second);
    image.write(result, pixel);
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
    // how much of the folded-back flap covers `p`: what casts its shadow
    auto folded = [&](float2 p) {
        float qq = dir * (line - p.y);
        if (qq >= 0.0) return 0.0;
        float a = M_PI_F * radius - qq;
        if (a > flap) return 0.0;
        return float(smoothstep(0.45, 0.85, float(layer.sample(float2(p.x, line - dir * a)).a)));
    };

    half4 result = stuck;
    // the folded flap stands a little off the sticker: a soft shadow round its edges, so on pale
    // backing paper it reads as a corner turned back, never as a corner missing
    if (q < 0.0 && folded(position) < 0.99) {
        float r = 3.5;
        float s = 0.0;
        s += folded(position + float2(r, 0.0));
        s += folded(position + float2(-r, 0.0));
        s += folded(position + float2(0.0, r));
        s += folded(position + float2(0.0, -r));
        s += folded(position + float2(r, r) * 0.707 * 2.0);
        s += folded(position + float2(-r, r) * 0.707 * 2.0);
        s += folded(position + float2(r, -r) * 0.707 * 2.0);
        s += folded(position + float2(-r, -r) * 0.707 * 2.0);
        float shadow = s / 8.0 * 0.32 * float(min(flap / (radius * 2.0), 1.0));
        result = over(half4(0, 0, 0, half(shadow)), result);
    }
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
            // folded right back over the stuck part, back up: in the curl's shade at the crease,
            // catching the light towards its tip
            float tip = smoothstep(0.0, max(flap - M_PI_F * radius, 1.0), -q);
            result = over(paper(from(a), 0.86 + 0.14 * tip), result);
        }
    }
    return result;
}

// MARK: - laying a sticker down

namespace {

/**
 * Where the point `s` points along the sticker's diagonal (from its top-left corner) is, side on:
 * how far along (x) and how high off the page (z). Behind `contact` it lies flat at `base`; past it
 * the sticker curves up round `radius` until it's at `angle`, then runs straight on.
 */
float2 layBend(float s, float contact, float base, float angle, float radius) {
    float a = s - contact;
    if (a <= 0.0) return float2(s, base);
    float arc = radius * angle;
    if (a <= arc) {
        float phi = a / radius;
        return float2(contact + radius * sin(phi), base + radius * (1.0 - cos(phi)));
    }
    float straight = a - arc;
    return float2(contact + radius * sin(angle) + straight * cos(angle),
                  base + radius * (1.0 - cos(angle)) + straight * sin(angle));
}

} // namespace

/**
 * A sticker in the air, or being laid down from its top-left corner. Seen side on along its
 * diagonal, it's flat on the page up to `contact` and lifted `base` off it, then curves up (see
 * layBend). What's higher is nearer: it's drawn larger by `depth` per point of height. The light is
 * in front, so what lies flat (on the page or held flat above it) is in full colour, and what's
 * tilted up turns away from it, greying and darkening the steeper it is, with a glint where it
 * first rolls off the page. Its shadow is drawn here too: the same as home's under what's stuck down, further
 * out and softer under what's in the air. `shadow` is its
 * resting shadow's colour. Applied as a layer effect over the sticker drawn without its own shadow,
 * padded by `inset` on every side so there's room for it to grow and for the shadow.
 */
[[ stitchable ]] half4 laySticker(float2 position, SwiftUI::Layer layer, float2 size, float inset,
                                  float base, float contact, float angle, float radius, float depth,
                                  half4 shadow) {
    const float2 along = float2(M_SQRT1_2_F);
    const float2 across = float2(M_SQRT1_2_F, -M_SQRT1_2_F);
    float2 local = position - inset;
    float u = dot(local, along);
    float v = dot(local, across);
    float span = dot(size, along);
    float2 centre = float2(span * 0.5, dot(size * 0.5, across));
    radius = max(radius, 1.0);

    // the face: find the point on the sticker that lands on this pixel. Seen in perspective it
    // moves monotonically along the diagonal, so it can be searched for.
    auto seen = [&](float s) {
        float2 p = layBend(s, contact, base, angle, radius);
        return centre.x + (p.x - centre.x) * (1.0 + depth * p.y);
    };
    half4 face = half4(0);
    if (u >= seen(0.0) && u <= seen(span)) {
        float lo = 0.0, hi = span;
        for (int i = 0; i < 16; i++) {
            float mid = (lo + hi) * 0.5;
            if (seen(mid) < u) lo = mid; else hi = mid;
        }
        float s = (lo + hi) * 0.5;
        float height = layBend(s, contact, base, angle, radius).y;
        float across0 = centre.y + (v - centre.y) / (1.0 + depth * height);
        face = layer.sample(inset + s * along + across0 * across);
        // tilted away from the light it greys and darkens, with a glint where it rolls off the page
        float phi = s > contact ? min((s - contact) / radius, angle) : 0.0;
        float away = smoothstep(0.0, 0.75, phi);
        float glint = 0.1 * smoothstep(0.0, 0.08, phi) * (1.0 - smoothstep(0.08, 0.28, phi));
        half grey = dot(face.rgb, half3(0.3h, 0.59h, 0.11h));
        face.rgb = mix(face.rgb, half3(grey), half(0.6 * away)) * half(1.0 - 0.38 * away) + face.a * half(glint);
        face.rgb = min(face.rgb, half3(face.a));
    }

    // the shadow: where each point's shadow falls on the page, searched for the same way
    float restDrop = size.y * 0.04;
    float2 rest = float2(dot(float2(0.0, restDrop), along), dot(float2(0.0, restDrop), across));
    float2 perHeight = float2(dot(float2(0.25, 1.0), along), dot(float2(0.25, 1.0), across)) * 0.55;
    auto cast = [&](float s) {
        float2 p = layBend(s, contact, base, angle, radius);
        return p.x + rest.x + p.y * perHeight.x;
    };
    float s = 0.0;
    float beyond = 0.0;
    float first = cast(0.0), last = cast(span);
    if (u <= first) {
        beyond = u - first;
    } else if (u >= last) {
        s = span;
        beyond = u - last;
    } else {
        float lo = 0.0, hi = span;
        for (int i = 0; i < 16; i++) {
            float mid = (lo + hi) * 0.5;
            if (cast(mid) < u) lo = mid; else hi = mid;
        }
        s = (lo + hi) * 0.5;
    }
    float height = layBend(s, contact, base, angle, radius).y;
    float2 source = inset + (s + beyond) * along + (v - rest.y - height * perHeight.y) * across;
    float blur = size.y * 0.035 + height * 0.14;
    float cover = 0.0;
    for (int i = 0; i < 12; i++) {
        float r = blur * sqrt((float(i) + 0.5) / 12.0);
        float t = float(i) * 2.39996;
        cover += float(layer.sample(source + r * float2(cos(t), sin(t))).a);
    }
    cover *= 1.0 / 12.0;
    // fainter the higher it is
    cover /= 1.0 + height / (span * 0.3);

    return face + shadow * half(cover) * (1.0h - face.a);
}

// MARK: - gum left on the backing paper

namespace {

float gumHash(float2 p) { return fract(sin(dot(p, float2(127.1, 311.7))) * 43758.5453); }

/** smooth value noise */
float gumNoise(float2 p) {
    float2 i = floor(p);
    float2 f = fract(p);
    float2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(gumHash(i), gumHash(i + float2(1, 0)), u.x),
               mix(gumHash(i + float2(0, 1)), gumHash(i + float2(1, 1)), u.x), u.y);
}

} // namespace

/**
 * The gum a sticker leaves on its backing paper where it's been peeled off. Not its outline: gum
 * tears, so it's torn patches, big and small, here and there and nowhere else, bunched darker at
 * their rims, grainy inside, with stray specks between. It stays a few points inside the sticker's
 * edge, so its cut shape never shows. `seed` makes each sticker's gum its own. What's only just been
 * bared, right behind the curl, is still wet: darker and amber; it dries paler further from the curl.
 * The peel runs from the bottom-right corner along the diagonal: the line is `flap` points in, the
 * curl `radius` round, so the gum is bared up to `flap - radius`. Applied as a layer effect over the
 * sticker itself, drawn underneath it on the paper.
 */
[[ stitchable ]] half4 gumMark(float2 position, SwiftUI::Layer layer, float2 size, float flap, float radius, float seed) {
    // well inside the sticker only
    const float inset = 5.0;
    float inside = float(layer.sample(position).a);
    inside = min(inside, float(layer.sample(position + float2(inset, 0)).a));
    inside = min(inside, float(layer.sample(position - float2(inset, 0)).a));
    inside = min(inside, float(layer.sample(position + float2(0, inset)).a));
    inside = min(inside, float(layer.sample(position - float2(0, inset)).a));
    float cover = smoothstep(0.5, 0.95, inside);
    if (cover <= 0.0) return half4(0);

    float2 at = position + seed * float2(37.3, 91.7);
    // torn patches: big blobs broken up by smaller ones
    float field = 0.55 * gumNoise(at / 22.0) + 0.3 * gumNoise(at / 9.0 + 5.2) + 0.15 * gumNoise(at / 4.0 + 9.1);
    const float edge = 0.6;
    float patch = smoothstep(edge, edge + 0.03, field);
    // gum bunches up at a patch's rim
    float rim = patch * (1.0 - smoothstep(edge + 0.02, edge + 0.09, field));
    // stray specks between them
    float2 cell = floor(at / 2.5);
    float speck = gumHash(cell + 3.7) > 0.985 ? 1.0 : 0.0;

    float grain = gumNoise(at / 2.5);
    float alpha = patch * (0.13 + 0.12 * grain) + rim * 0.12 + speck * (1.0 - patch) * 0.22;

    // freshly bared, it's wet
    float d = dot(size - position, float2(M_SQRT1_2_F));
    float bared = flap - radius;
    float fresh = d < bared ? exp(-(bared - d) / max(radius * 2.5, 10.0)) : 0.0;
    alpha *= 1.0 + 0.7 * fresh;
    float3 colour = mix(float3(0.42, 0.38, 0.32), float3(0.7, 0.5, 0.25), 0.8 * fresh);

    alpha = min(alpha, 0.5) * cover;
    return half4(half3(colour * alpha), half(alpha));
}
