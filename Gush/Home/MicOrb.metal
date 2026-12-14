#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

namespace {

float sdCapsule(float3 p, float3 a, float3 b, float r) {
    float3 pa = p - a, ba = b - a;
    float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
    return length(pa - ba * h) - r;
}

float sdRoundBox(float3 p, float3 b, float r) {
    float3 q = abs(p) - b;
    return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0) - r;
}

// Cylinder oriented along the X axis for the side gain/control dial.
float sdCylinderX(float3 p, float r, float halfLen) {
    float2 d = float2(length(p.yz) - r, abs(p.x) - halfLen);
    return min(max(d.x, d.y), 0.0) + length(max(d, 0.0));
}

float3 rotX(float3 p, float a) {
    float c = cos(a), s = sin(a);
    return float3(p.x, c * p.y - s * p.z, s * p.y + c * p.z);
}

float3 rotY(float3 p, float a) {
    float c = cos(a), s = sin(a);
    return float3(c * p.x + s * p.z, p.y, -s * p.x + c * p.z);
}

float3 toLocal(float3 pW) {
    // Mic leans slightly back and turns slightly left so the brushed side chamfer,
    // anodized side dial, and rear kickstand read cleanly in 3D.
    return rotX(rotY(pW, 0.32), 0.14);
}

float3 toWorld(float3 vL) {
    return rotY(rotX(vL, -0.14), -0.32);
}

struct MicDist {
    float body;
    float dial;
    float stand;
    float d;
};

MicDist evalMic(float3 pW) {
    float3 p = toLocal(pW);

    // Precision CNC aluminum monolith (chamfered rounded slab)
    float body = sdRoundBox(p, float3(0.205, 0.335, 0.072), 0.026);

    // Tiny anodized violet control wheel on the right machined edge
    float dial = sdCylinderX(p - float3(0.228, -0.055, 0.0), 0.044, 0.022) - 0.008;

    // Slim machined steel kickstand bracing from the upper-back down to desk level
    float stand = sdCapsule(p, float3(0.03, 0.01, -0.088), float3(0.09, -0.345, -0.255), 0.020);

    float d = min(body, min(dial, stand));
    return { body, dial, stand, d };
}

float3 micNormal(float3 pW) {
    float2 e = float2(0.0014, 0.0);
    return normalize(float3(
        evalMic(pW + e.xyy).d - evalMic(pW - e.xyy).d,
        evalMic(pW + e.yxy).d - evalMic(pW - e.yxy).d,
        evalMic(pW + e.yyx).d - evalMic(pW - e.yyx).d
    ));
}

float brushedGrain(float2 xy) {
    float line = fract(sin(floor(xy.y * 220.0) * 91.7) * 43758.5453);
    float micro = fract(sin(dot(floor(xy * 180.0), float2(12.9898, 78.233))) * 43758.5453);
    return (line - 0.5) * 0.032 + (micro - 0.5) * 0.014;
}

float studioEnv(float3 d) {
    float up = d.y;
    float c = 0.48 + 0.38 * smoothstep(-0.6, 0.85, up);
    float s1 = (d.x * 0.72 - up * 0.65 + 0.14) / 0.09;
    float s2 = (d.x * 0.55 + up * 0.82 - 0.50) / 0.08;
    float s3 = (d.x * 0.92 + up * 0.25 + 0.48) / 0.12;
    c += exp(-s1 * s1) * 0.55 + exp(-s2 * s2) * 0.40 + exp(-s3 * s3) * 0.28;
    return c;
}

} // namespace

/// Teenage Engineering CM-15 inspired machined aluminum & violet capsule mic for `MicOrb`.
[[ stitchable ]] half4 micGlyph(float2 position, half4 color, float2 size, float charge) {
    float halfH = 0.62;
    float2 uv = position / max(size, float2(1.0));
    float2 centered = (uv - 0.5) * float2(size.x / max(size.y, 1.0), 1.0) * 2.0 * halfH;
    float2 view = float2(centered.x - 0.015, -centered.y);

    if (abs(view.x) > 0.42 || abs(view.y) > 0.46) {
        return half4(0);
    }

    float3 ro = float3(view.x, view.y, 0.70);
    float3 rd = float3(0.0, 0.0, -1.0);

    float t = 0.25;
    float nearest = 1e9;
    float bestT = t;
    bool hit = false;
    for (int i = 0; i < 48; i++) {
        float d = evalMic(ro + rd * t).d;
        if (d < nearest) {
            nearest = d;
            bestT = t;
        }
        if (d < 0.0008) {
            hit = true;
            bestT = t;
            break;
        }
        t += d * 0.9;
        if (t > 1.25) break;
    }

    float px = 2.0 * halfH / max(size.y, 1.0);
    float alpha = hit ? 1.0 : 1.0 - smoothstep(0.0, px * 0.95, nearest);
    if (alpha < 0.003) return half4(0);

    float3 pW = ro + rd * bestT;
    float3 pL = toLocal(pW);
    MicDist m = evalMic(pW);
    float3 nW = micNormal(pW);
    float3 nL = toLocal(nW);

    float3 toLight = normalize(float3(-0.46, 0.70, 0.68));
    float3 viewDir = float3(0.0, 0.0, 1.0);
    float3 refl = reflect(-viewDir, nW);
    float env = studioEnv(refl);
    float wrap = clamp((dot(nW, toLight) + 0.35) / 1.35, 0.0, 1.0);
    float fresnel = pow(1.0 - clamp(dot(nW, viewDir), 0.0, 1.0), 2.5);

    float3 violetTop = float3(0.75, 0.68, 1.00);
    float3 violetMid = float3(0.45, 0.30, 0.96);
    float3 violetDeep = float3(0.21, 0.11, 0.64);

    float3 col;
    if (m.dial <= m.body && m.dial <= m.stand) {
        // Anodized violet side control wheel
        float knurl = 0.92 + 0.08 * sin(atan2(pL.z, pL.y + 0.055) * 18.0);
        col = mix(violetDeep, violetMid, smoothstep(0.1, 0.7, wrap)) * knurl;
        col = mix(col, violetTop, smoothstep(0.65, 1.0, wrap) * 0.65);
        col += float3(0.95, 0.92, 1.0) * pow(max(dot(nW, normalize(toLight + viewDir)), 0.0), 28.0) * 0.35;
    } else if (m.stand < m.body) {
        // Slim brushed titanium-steel kickstand
        float3 steel = float3(0.58, 0.59, 0.65);
        col = steel * (0.46 + 0.56 * env) + float3(0.18) * fresnel;
    } else {
        // Brushed silver/titanium CNC aluminum chassis
        float3 silver = float3(0.84, 0.85, 0.90) + brushedGrain(pL.xy);
        float3 metal = silver * (0.56 + 0.48 * env);
        // Subtle cool-lavender bounce on the lower-right bevel
        metal += float3(0.10, 0.07, 0.22) * fresnel * (1.0 - wrap);
        // Crisp bright specular along chamfered edges
        float bevel = 1.0 - smoothstep(0.0, 0.32, abs(nL.z - 0.707));
        metal += float3(0.26) * bevel * wrap;
        col = metal;

        // Front face features
        if (nL.z > 0.6 && pL.z > 0.070) {
            // 1. Iconic circular violet acoustic capsule grille
            float2 gPos = pL.xy - float2(0.0, 0.125);
            float gR = length(gPos);
            float capsuleR = 0.152;
            float inCapsule = 1.0 - smoothstep(capsuleR - 0.008, capsuleR + 0.006, gR);

            // Machined recessed chamfer ring framing the capsule
            float bezel = exp(-pow((gR - (capsuleR + 0.011)) / 0.009, 2.0));
            col *= 1.0 - 0.24 * bezel;

            if (inCapsule > 0.001) {
                // Domed violet acoustic capsule with fine perforated mesh holes
                float2 domeNorm2D = gPos / capsuleR;
                float domeZ = sqrt(max(0.08, 1.0 - dot(domeNorm2D, domeNorm2D) * 0.65));
                float3 domeN = normalize(toWorld(float3(domeNorm2D * 0.55, domeZ)));
                float dWrap = clamp((dot(domeN, toLight) + 0.38) / 1.38, 0.0, 1.0);
                float3 capCol = mix(violetDeep, violetMid, smoothstep(0.05, 0.58, dWrap));
                capCol = mix(capCol, violetTop, smoothstep(0.55, 1.0, dWrap) * 0.75);
                capCol += float3(0.95, 0.92, 1.0) * pow(max(dot(domeN, normalize(toLight + viewDir)), 0.0), 24.0) * 0.28;

                // Precision acoustic perforation pattern (clean hex grid inside r < 0.136)
                float2 gp = gPos * float2(24.0, 27.7);
                float2 f1 = fract(gp) - 0.5;
                float2 f2 = fract(gp + 0.5) - 0.5;
                float holeD = min(length(f1), length(f2));
                float hole = (1.0 - smoothstep(0.20, 0.30, holeD)) * (1.0 - smoothstep(0.118, 0.138, gR));
                capCol = mix(capCol, float3(0.11, 0.05, 0.36), hole * 0.78);

                // Inner rim shadow around the recessed capsule edge
                float innerAO = smoothstep(capsuleR - 0.025, capsuleR, gR);
                capCol *= 1.0 - 0.22 * innerAO;

                col = mix(col, capCol, inCapsule);
            }

            // 2. Tiny glowing violet status LED (bottom-left of front plate)
            float ledD = length(pL.xy - float2(-0.112, -0.175));
            float ledRing = 1.0 - smoothstep(0.017, 0.024, ledD);
            float ledGlow = exp(-pow(ledD / 0.032, 2.0));
            float3 ledCol = mix(float3(0.56, 0.42, 1.0), float3(0.86, 0.78, 1.0), clamp(charge, 0.0, 1.0));
            col = mix(col, ledCol, ledRing);
            col += float3(0.52, 0.38, 1.0) * ledGlow * (0.14 + 0.35 * clamp(charge, 0.0, 1.0));

            // 3. Subtle machined horizontal slot (bottom-right of front plate)
            float2 slotQ = abs(pL.xy - float2(0.048, -0.175)) - float2(0.078, 0.011);
            float slotD = length(max(slotQ, 0.0)) + min(max(slotQ.x, slotQ.y), 0.0) - 0.008;
            float inSlot = 1.0 - smoothstep(-0.004, 0.005, slotD);
            col = mix(col, float3(0.26, 0.25, 0.34), inSlot * 0.85);
        }
    }

    // Subtle charge brightness when holding to talk
    col = mix(col, min(col * 1.08 + float3(0.04, 0.03, 0.08), float3(1.0)), clamp(charge, 0.0, 1.0) * 0.55);
    col = min(col, float3(1.0));
    return half4(half3(col * alpha), half(alpha));
}
