package dev.pipper.gush.explore.coin

import android.graphics.RuntimeShader
import android.os.Build
import androidx.compose.ui.graphics.ShaderBrush
import androidx.compose.ui.graphics.drawscope.DrawScope
import kotlin.math.min

/**
 * The shader-driven sky and cloud fill behind the beam and splash. Falls back to null
 * below API 33 where [drawCloudWake] runs instead.
 */
internal fun gasWake(clouds: Boolean = true, podium: Boolean = true): (DrawScope.(Double, Double) -> Unit)? {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return null
    val shader = RuntimeShader(if (clouds) CLOUDS else GAS)
    val brush = ShaderBrush(shader)
    return { out, t ->
        shader.setFloatUniform("frame", size.width, size.height)
        val unit = size.minDimension.toDouble()
        val top = sceneTop(size.height * BEAM_DESIGN / unit, podium)
        val nose = (beamHeadY(t, top) + 16 - top) / BEAM_DESIGN
        val c = Flow.charge(out)
        val onset = easeInOutQuad(remap(out, Flow.CHARGE, Flow.CHARGE + 0.28))
        // Let the light travel with the actual nose instead of fading on a timer.
        val energy = (0.18 * onset + 0.82 * c) * (1 - easeInOutQuad(remap(nose, 0.0, 0.53)))
        shader.setFloatUniform("energy", energy.toFloat())
        // Catch the moving smoke quickly, then sustain the accelerating draw.
        shader.setFloatUniform("charge", (0.26 * onset + 0.74 * c).toFloat())
        if (clouds) {
            val chargeDur = Flow.COMPRESS - Flow.CHARGE
            val buildDur = Flow.RELEASE - Flow.COMPRESS
            val p = remap(out, Flow.COMPRESS, Flow.RELEASE)
            val intake = if (out <= Flow.CHARGE) 0.0
            else 0.5 * c * c * chargeDur + (p - 0.35 * p * p) * buildDur + maxOf(0.0, out - Flow.RELEASE) * 0.3
            shader.setFloatUniform("intake", intake.toFloat())
            shader.setFloatUniform("boom", remap(out, Flow.RELEASE, Flow.RELEASE + 0.42).toFloat())
        }
        shader.setFloatUniform("pinch", Flow.compression(out).toFloat())
        shader.setFloatUniform("kick", Flow.launch(out).toFloat())
        val flightSpeed = (CMTime.IMPACT - Flow.ENTRY) / Flow.FLIGHT
        val flightT = min(t, CMTime.IMPACT)
        val speed = (beamHeadY(flightT, top) - beamHeadY(flightT - 0.005, top)) * flightSpeed / (0.005 * BEAM_DESIGN)
        shader.setFloatUniform("speed", speed.toFloat())
        shader.setFloatUniform("reward", easeOutCubic(remap(t, CMTime.COIN_LAND - 0.14, CMTime.COIN_LAND + 0.2)).toFloat())
        shader.setFloatUniform("podium", if (podium) ((Choreo.GROUND - top) / BEAM_DESIGN).toFloat() else 0f)
        shader.setFloatUniform(
            "clock",
            out.toFloat(),
            nose.toFloat(),
            easeInOutQuad(remap(out, 0.0, Flow.COVERED)).toFloat(),
            easeInOutQuad(remap(t, CMTime.IMPACT - 0.06, CMTime.IMPACT + 0.42)).toFloat(),
        )
        drawRect(brush)
    }
}

private const val GAS = """
uniform float2 frame;
uniform float4 clock;
uniform float energy;
uniform float charge;
uniform float pinch;
uniform float kick;
uniform float speed;
uniform float reward;
uniform float podium;

float hash21(float2 p) {
    float3 a = fract(p.xyx*float3(0.1031,0.1030,0.0973));
    a += dot(a,a.yzx+33.33);
    return fract((a.x+a.y)*a.z);
}

float noise2(float2 p) {
    float2 i = floor(p);
    float2 f = fract(p);
    f = f*f*(3.0-2.0*f);
    return mix(
        mix(hash21(i),hash21(i+float2(1.0,0.0)),f.x),
        mix(hash21(i+float2(0.0,1.0)),hash21(i+float2(1.0,1.0)),f.x),
        f.y
    );
}

float fbm(float2 p) {
    float v = 0.0;
    float a = 0.52;
    for (int i=0; i<4; ++i) {
        v += a*noise2(p);
        p = float2(p.x*1.65-p.y*1.2,p.x*1.2+p.y*1.65)+11.7;
        a *= 0.5;
    }
    return v;
}

half4 main(float2 xy) {
    float unit = min(frame.x,frame.y);
    float h = frame.y/unit;
    float2 p = (xy-float2(frame.x*0.5,0.0))/unit;
    float time = clock.x;
    float blast = clock.w;
    float2 throat = p+float2(0.0,0.025);
    float dist = length(throat);
    float suction = charge*(0.42+0.58*charge)+0.19*pinch;
    float2 q = p + throat*(2.15*suction*exp(-3.8*dist));
    float2 curl = p-float2(0.255*sign(p.x),0.19);
    float turn = -sign(p.x)*2.8*suction*exp(-43.0*dot(curl,curl))*smoothstep(0.0,0.13,abs(p.x));
    q += (cos(turn)-1.0)*curl+sin(turn)*float2(-curl.y,curl.x);

    float2 sun = p-float2(0.0,h*0.5+0.216);
    float r = length(sun);
    float ang = atan(sun.y,sun.x+0.00001);
    float ray = smoothstep(0.37,0.46,cos(ang*13.0+time*0.23+0.55*sin(ang*5.0)));
    float3 sky = mix(float3(0.89,0.98,1.0),float3(0.19,0.64,0.94),smoothstep(0.21,0.81,p.y/h));
    sky = mix(sky,float3(1.0,0.96,0.75),reward*exp(-4.6*r)*0.96);
    sky += float3(0.11,0.09,0.045)*ray*reward*(1.0-smoothstep(0.05,0.72,r));

    float lag = (clock.y-p.y)/(1.3+0.54*speed)+blast*0.84;
    float wake = smoothstep(-0.008,0.16,lag);
    float clear = smoothstep(0.0,0.88,blast);
    float wind = wake*(0.27+0.07*smoothstep(0.5,5.5,speed));
    float2 field = mix(q,p,clear);
    float across = field.x-clamp(p.x*9.0,-1.0,1.0)*wind*1.12;
    float2 drift = float2(across*2.25+0.06*time,field.y*1.9-time*0.18);
    float vapor = fbm(drift+fbm(drift*1.45-time*0.14)*0.85);
    float mist = fbm(drift*2.4+float2(0.0,-time*0.35));
    float rise = clamp((1.0-clock.z)*(h+0.42),0.0,h+0.5);
    float cover = smoothstep(rise-0.36,rise+0.08,p.y+0.14*(vapor-0.5));
    cover *= 1.0-wake*(1.0-smoothstep(-0.075,0.08,abs(p.x)-wind+0.16*(vapor-0.5)));
    cover *= mix(1.0,smoothstep(h*0.5+0.46,h*0.5+0.88,p.y+0.18*(vapor-0.5)),clear);
    float3 bank = mix(float3(0.75,0.95,1.0),float3(0.95,0.99,1.0),smoothstep(0.28,0.68,vapor));
    bank = mix(float3(0.32,0.72,0.92),bank,smoothstep(0.22,0.76,mist*0.65+vapor*0.35));
    bank = mix(bank,float3(0.14,0.39,0.73),smoothstep(0.68,0.2,vapor)*0.45);
    float glow = energy*exp(-dist*(3.3+3.0*pinch*(1.0-kick)));
    bank = mix(bank,float3(0.14,0.4,0.8),glow*0.86);
    bank += float3(0.84,0.98,1.0)*energy*exp(-length(p-float2(0.0,max(0.0,clock.y)))*8.5);
    float3 rgb = mix(sky,bank,clamp(cover,0.0,1.0));
    float alpha = max(clamp(cover,0.0,1.0),smoothstep(0.92,1.0,clock.z));
    if (podium > 0.5) {
        float approach = smoothstep(h*podium-0.72,h*podium-0.06,clock.y);
        float ground = smoothstep(h*podium-0.72,h*podium-0.06,p.y);
        float reveal = max(wake,approach*ground);
        float edge = abs(p.x)-wind-0.34*approach*ground-0.7*blast;
        float gap = reveal*(1.0-smoothstep(-0.08,0.12,edge+0.041*cos(22.0*p.y+time)));
        alpha *= (1.0-gap)*(1.0-clear);
    }
    return half4(clamp(rgb,0.0,1.0)*alpha,alpha);
}
"""
