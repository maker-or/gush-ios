#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// The screen as something soft. `depth` above 0 is a dimple that draws what's on the surface down
// into its middle, turning it by `twist`; below 0 it swells up instead. `ripple` is a wave running
// out from the centre: seconds since it started, and how far it moves things.
[[ stitchable ]] half4 jumpSurface(
    float2 position, SwiftUI::Layer layer, float2 center, float depth, float radius, float twist, float2 ripple
) {
    float2 away = position - center;
    float r = length(away);
    float2 out = away / max(r, 0.001);
    float x = r / radius;
    float well = exp(-2.2 * x * x);

    float pull = depth > 0.0 ? depth * well * radius * 0.40 : depth * well * r * 0.42;

    float since = ripple.x - r / 640.0;
    float swing = since > 0.0 ? ripple.y * exp(-4.6 * since) * exp(-r / 420.0) * smoothstep(0.0, 40.0, r) : 0.0;
    float wave = swing * sin(14.0 * since);
    // eased in, so its front edge is soft
    float waveSlope = swing * cos(14.0 * since) * 0.055 * smoothstep(0.0, 0.16, since);

    float turn = twist * well;
    float2 from = float2(out.x * cos(turn) - out.y * sin(turn), out.x * sin(turn) + out.y * cos(turn));
    half4 color = layer.sample(center + from * max(0.0, r + pull) + out * wave);

    // lit from the upper left, like everything else in Gush
    float facing = dot(-out, normalize(float2(-0.5, -0.86)));
    float slope = depth * x * well * 2.1 + waveSlope;
    float lit = facing * slope;
    half3 shade = half3(0.50h, 0.40h, 0.88h);
    color.rgb = lit > 0.0 ? mix(color.rgb, half3(color.a), half(min(0.85, lit * 0.85)))
                          : mix(color.rgb, shade * color.a, half(min(0.45, -lit * 0.42)));

    if (depth > 0.0) {
        // the mouth it opens: a soft pale hollow, like a button pressed into a cushion
        float mouth = radius * 0.25 * smoothstep(0.12, 0.75, depth);
        float q = r / max(mouth, 1.0);
        half open = half(smoothstep(0.12, 0.40, depth));
        half inside = half(1.0 - smoothstep(0.62, 1.12, q));
        half3 throat = mix(half3(0.60h, 0.48h, 0.94h), half3(0.88h, 0.80h, 1.0h), half(saturate(0.42 + 0.55 * facing * min(q, 1.0))));
        color.rgb = mix(color.rgb, throat * color.a, inside * open * 0.82h);
        float lip = (q - 1.22) / 0.20;
        color.rgb = mix(color.rgb, half3(color.a), half(exp(-lip * lip) * (0.48 - 0.32 * facing)) * open);
    } else if (depth < 0.0) {
        // what it swallowed, pushing back up under the skin: the ring's own jelly, rounded and glossy
        float size = radius * 0.56 * sqrt(-depth);
        float q = r / max(size, 1.0);
        float dome = 1.0 - smoothstep(0.86, 1.06, q);
        float height = sqrt(saturate(1.0 - q * q));
        float3 normal = normalize(float3(out * min(q, 1.0), height + 0.25));
        float3 light = normalize(float3(-0.48, -0.72, 0.62));
        float shine = dot(normal, normalize(light + float3(0, 0, 1)));
        half3 jelly = mix(half3(0.66h, 0.53h, 0.97h), half3(0.90h, 0.83h, 1.0h), half(saturate(dot(normal, light))));
        jelly = mix(jelly, half3(1.0h, 0.80h, 0.96h), half(0.5 * saturate(dot(normal, normalize(float3(0.5, 0.8, 0.2))))));
        jelly = mix(jelly, half3(1.0h), half(smoothstep(0.965, 0.99, shine) * 0.8));
        color.rgb = mix(color.rgb, jelly * color.a, half(dome * smoothstep(0.0, 0.35, -depth) * 0.88));
    }
    return color;
}

// A ring of jelly, fat at its head and thin at its tail, chasing itself round. `flow` is the slow
// slosh along it.
[[ stitchable ]] half4 jellyRing(float2 position, half4 source, float2 size, float spin, float flow) {
    float2 d = position - size * 0.5;
    float unit = size.x / 200.0;
    float r = length(d) / unit;
    float around = atan2(d.y, d.x);
    float a = around - spin;

    float thick = 10.5 + 5.0 * cos(a) + 1.3 * sin(3.0 * a + flow);
    float middle = 48.0 + 2.4 * sin(2.0 * a - flow * 0.8);
    float q = (r - middle) / thick;
    float edge = (abs(r - middle) - thick) * unit;
    float body = saturate(0.5 - edge);

    // its colours are the sky's, and go round with it
    float turn = 0.5 + 0.5 * cos(a - 0.5);
    float side = 0.5 + 0.5 * sin(a * 2.0 + 0.8);
    float3 base = mix(float3(0.62, 0.74, 1.0), float3(0.57, 0.43, 0.95), smoothstep(0.0, 0.7, turn));
    base = mix(base, float3(0.95, 0.60, 0.90), side * (1.0 - turn) * 0.85);

    float height = sqrt(saturate(1.0 - q * q));
    float2 out = d / max(length(d), 0.001);
    float3 normal = normalize(float3(out * q, height + 0.12));
    float3 light = normalize(float3(-0.48, -0.72, 0.62));
    float diffuse = saturate(dot(normal, light));
    // light goes through jelly: the far side glows instead of going dark
    float through = saturate(dot(normal, normalize(float3(0.45, 0.75, 0.25))));
    float3 rgb = base * (0.74 + 0.34 * diffuse) + 0.30 * through * through * mix(base, float3(1.0, 0.86, 1.0), 0.6);
    float3 halfway = normalize(light + float3(0, 0, 1));
    float gloss = pow(saturate(dot(normal, halfway)), 70.0);
    float sheen = smoothstep(0.80, 0.94, dot(normal, halfway)) * 0.26;
    rgb = mix(saturate(rgb), float3(1), saturate(gloss * 0.95 + sheen));

    // a soft lavender shadow under it
    float2 below = d - float2(0, 9.0 * unit);
    float under = (abs(length(below) / unit - middle) - thick * 0.7) / 13.0;
    float shadow = 0.26 * (1.0 - smoothstep(-0.6, 1.0, under));
    float alpha = body + shadow * (1.0 - body);
    float3 premultiplied = rgb * body + float3(0.38, 0.28, 0.72) * shadow * (1.0 - body);
    return half4(half3(premultiplied), half(alpha)) * source.a;
}
