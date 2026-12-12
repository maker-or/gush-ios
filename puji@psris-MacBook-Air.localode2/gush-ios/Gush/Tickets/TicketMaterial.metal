#include <metal_stdlib>
using namespace metal;

static float ticketHash(float2 p) {
    float3 q = fract(float3(p.xyx) * float3(0.1031, 0.1030, 0.0973));
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

static float ticketNoise(float2 p) {
    float2 cell = floor(p);
    float2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(ticketHash(cell), ticketHash(cell + float2(1, 0)), f.x),
               mix(ticketHash(cell + float2(0, 1)), ticketHash(cell + 1.0), f.x), f.y);
}

[[ stitchable ]] half4 ticketMaterial(
    float2 position, half4 source, float2 size, float4 geometry,
    float4 state, float4 lightGeometry, float4 stops, half4 gold0, half4 gold1,
    half4 gold2, half4 gold3, half4 gold4, half4 gold5, half4 goldStain, half4 paperStain
) {
    if (source.a == 0.0h) return source;

    // geometry = points per unit, overscan, scallop amplitude, scallop wavelength
    // state = goal, fractional filled strips, full foil, inexpensive static material
    float2 p = position / geometry.x - geometry.y;
    float pitch = size.x / state.x;
    float strip = floor(p.x / pitch);
    float wipe = saturate(state.y - strip);
    float localX = p.x - strip * pitch;
    float foil = state.z;
    half3 rgb = source.rgb / source.a;
    if (foil < 1.0 && state.y > 0.0 && strip >= 0.0 && strip < state.x && wipe > 0.0) {
        float edge = (pitch - lightGeometry.z) * wipe;
        foil = 1.0 - smoothstep(edge - 0.5 / geometry.x, edge + 0.5 / geometry.x, localX);
        float t = saturate(dot(p, size) / dot(size, size));
        half3 gold;
        if (t < stops.x) gold = mix(gold0.rgb, gold1.rgb, half(t / stops.x));
        else if (t < stops.y) gold = mix(gold1.rgb, gold2.rgb, half((t - stops.x) / (stops.y - stops.x)));
        else if (t < stops.z) gold = mix(gold2.rgb, gold3.rgb, half((t - stops.y) / (stops.z - stops.y)));
        else if (t < stops.w) gold = mix(gold3.rgb, gold4.rgb, half((t - stops.z) / (stops.w - stops.z)));
        else gold = mix(gold4.rgb, gold5.rgb, half((t - stops.w) / (1.0 - stops.w)));
        rgb = mix(rgb, gold, half(foil));
    }

    float2 mottling = p * 0.035;
    float wear = 0.55 * ticketNoise(mottling) + 0.27 * ticketNoise(2.0 * mottling + 9.0);
    if (state.w < 0.5) {
        wear += 0.12 * ticketNoise(4.0 * mottling - 13.0);
        wear += 0.06 * ticketNoise(8.0 * mottling + 23.0);
    } else {
        wear /= 0.82;
    }
    half worn = half(smoothstep(0.5, 0.85, wear) * mix(0.14, 0.25, foil));
    rgb = mix(rgb, mix(paperStain.rgb, goldStain.rgb, half(foil)), worn);
    float grain = ticketHash(floor(p * 0.9)) - 0.5;
    rgb += half(grain * mix(0.09, 0.14, foil));

    float2 boundary = min(p, size - p);
    if (min(boundary.x, boundary.y) < 16.0) {
        float2 wave = geometry.z * sin(p.yx * (2.0 * M_PI_F / geometry.w));
        float2 fromNear = p - wave;
        float2 fromFar = size - p + wave;
        float2 litEdge = exp2(-0.46 * max(fromNear, 0.0));
        float2 farEdge = exp2(-0.46 * max(fromFar, 0.0));
        // At rest the light leans equally into the top and left edges. Tilt turns
        // the edge light on foil, while the flat face receives no specular term.
        float2 direction = float2(-0.7071, -0.7071) + lightGeometry.xy * (3.0 * foil);
        float light = saturate(dot(litEdge, max(-direction, 0.0)) + dot(farEdge, max(direction, 0.0)));
        rgb = mix(rgb, half3(1.0h, 0.978h, 0.91h), half(light * 0.22 * cos(lightGeometry.w)));
    }
    return half4(saturate(rgb) * source.a, source.a);
}

// A knock on the paper: one ring of ripples running out from `origin` and dying away.
[[ stitchable ]] float2 ticketRipple(float2 position, float2 origin, float time, float amplitude) {
    float2 away = position - origin;
    float distance = length(away);
    float since = max(0.0, time - distance / 560.0);
    float wave = amplitude * sin(17.0 * since) * exp(-6.5 * since) * smoothstep(0.0, 26.0, distance);
    return position + wave * away / max(distance, 1.0);
}
