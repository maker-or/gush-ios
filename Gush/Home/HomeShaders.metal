/**
 * Home's small paint effects. GRAIN gives a flat fill the speckled, printed texture of the streak
 * flame: each channel of each pixel is nudged by its own fixed noise, so the specks pick up a little
 * colour (yellow, pink) as well as light and dark, and never shimmer.
 *
 *   amount  how far a speck can stray from the fill, as a fraction of its brightness
 */

#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

static float grainHash(float2 p) {
    return fract(sin(dot(p, float2(12.9898, 78.233))) * 43758.5453);
}

[[ stitchable ]] half4 grain(float2 position, half4 color, float amount) {
    float2 cell = floor(position * 3.0);
    float light = grainHash(cell) - 0.5;
    float3 tint = float3(grainHash(cell + 17.0), grainHash(cell + 41.0), grainHash(cell + 73.0)) - 0.5;
    float3 nudge = 1.0 + light * amount + tint * amount * 0.6;
    half3 rgb = clamp(color.rgb * half3(nudge), half3(0), half3(color.a));
    return half4(rgb, color.a);
}
