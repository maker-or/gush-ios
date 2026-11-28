#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// Apply one axis at a time so the blur can soften the grid with fewer samples per pixel.
[[ stitchable ]] half4 matFadeBlur(
    float2 position, SwiftUI::Layer layer, float4 bounds, float2 direction
) {
    float height = max(bounds.w, 1.0);
    float progress = smoothstep(0.61, 0.96, (position.y - bounds.y) / height);
    if (progress <= 0.0) {
        return layer.sample(position);
    }

    float2 lower = bounds.xy + 0.5;
    float2 upper = max(lower, bounds.xy + bounds.zw - 0.5);
    float2 step = direction * (4.0 * progress);
    float offsets[] = {1.0, 2.0, 3.0};
    half weights[] = {0.234375h, 0.09375h, 0.015625h};
    half4 result = layer.sample(position) * 0.3125h;

    for (int i = 0; i < 3; i++) {
        float2 delta = step * offsets[i];
        result += layer.sample(clamp(position + delta, lower, upper)) * weights[i];
        result += layer.sample(clamp(position - delta, lower, upper)) * weights[i];
    }
    return result;
}
