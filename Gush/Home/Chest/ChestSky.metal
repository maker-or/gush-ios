#include <metal_stdlib>
using namespace metal;

// Blue at the top, nearly white behind the chest so its blue lid stands out.
// The light stays in screen space, independent of the chest's jump and camera.
[[ stitchable ]] half4 chestSunlight(float2 position, float2 size, float time, float glow) {
    float y = position.y / size.y;
    float3 sky = mix(float3(20,112,236), float3(52,146,250), saturate(y / .17f));
    sky = mix(sky, float3(126,194,255), saturate((y-.17f)/.17f));
    sky = mix(sky, float3(214,236,255), saturate((y-.34f)/.14f));
    sky = mix(sky, float3(255), saturate((y-.48f)/.12f));

    float width = min(size.x,size.y)*.56f;
    float2 d = position - size*.5f;
    float2 ray = d + float2(0, width*.06f);
    if (ray.y < 0) {
        constexpr float3 rays[] = {{-156,7.5,.55},{-136,10.5,.85},{-113,8.5,.72},
            {-90,12,1},{-67,8.5,.72},{-44,10.5,.85},{-24,7.5,.55}};
        float angle = atan2(ray.y,ray.x)*(180.f/M_PI_F) - 2.2f*sin(.65f*time);
        float r = length(ray) / (size.y*.60f);
        float weight = 0;
        for (auto beam : rays) {
            float edge = abs(angle-beam.x) - beam.y*(1+.12f*glow);
            weight += beam.z*(1-smoothstep(-.18f,.18f,edge));
        }
        float3 tint = mix(float3(255,255,255), float3(226,243,255), saturate(r/.42f));
        tint = mix(tint, float3(190,226,255), saturate((r-.42f)/.38f));
        sky = mix(sky,tint,weight*.16f*(1+glow)*max(0.f,1.45f-1.45f*r));
    }
    float radius = width*.90f*(1+.04f*sin(time*2.2f)+.30f*glow);
    float a = length(d+float2(0,width*.04f))/radius;
    float3 sun = mix(float3(255,255,255),float3(222,241,255),saturate(a/.45f));
    float opacity = mix(.36f+.40f*glow,.24f+.22f*glow,saturate(a/.45f))*saturate((1-a)/.55f);
    return half4(half3(mix(sky,sun,opacity)/255.f),1);
}
