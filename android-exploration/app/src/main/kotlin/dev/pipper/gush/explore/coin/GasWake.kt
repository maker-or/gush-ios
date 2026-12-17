package dev.pipper.gush.explore.coin

import android.graphics.RuntimeShader
import android.os.Build
import androidx.annotation.RequiresApi
import androidx.compose.ui.graphics.ShaderBrush
import androidx.compose.ui.graphics.drawscope.DrawScope

/** Keep the shader alive between frames. Older phones use the Canvas transition. */
internal fun gasWake(clouds: Boolean = true, podium: Boolean = true): (DrawScope.(Double, Double) -> Unit)? =
    if (Build.VERSION.SDK_INT >= 33) createGasWake(clouds, podium) else null

@RequiresApi(33)
private fun createGasWake(clouds: Boolean, podium: Boolean): DrawScope.(Double, Double) -> Unit {
    val shader = RuntimeShader(if (clouds) CLOUDS else GAS)
    if (clouds) shader.setFloatUniform("podium", if (podium) PODIUM_Y.toFloat() else 0f)
    val brush = ShaderBrush(shader)
    return { out, t ->
        if ((clouds && !podium) || t < CMTime.IMPACT + 0.42) {
            if (clouds) shader.setFloatUniform("reward",
                easeInOutQuad(remap(t, CMTime.DRAIN_END, CMTime.COIN_LAND + 0.15)).toFloat())
            val top = sceneTop(size.height * BEAM_DESIGN / size.minDimension, podium)
            val nose = (beamHeadY(t, top) + 16 - top) / BEAM_DESIGN
            // Let the light travel with the actual nose instead of fading on a timer.
            val energy = Flow.charge(out) * (1 - easeInOutQuad(remap(nose, 0.0, 0.53)))
            shader.setFloatUniform("energy", energy.toFloat())
            // Catch the moving smoke quickly, then sustain the accelerating draw.
            val onset = easeInOutQuad(remap(out, Flow.CHARGE, Flow.CHARGE + 0.28))
            shader.setFloatUniform("charge", (0.26 * onset + 0.74 * Flow.charge(out)).toFloat())
            shader.setFloatUniform("pinch", Flow.compression(out).toFloat())
            shader.setFloatUniform("kick", Flow.launch(out).toFloat())
            val flightSpeed = (CMTime.IMPACT - Flow.ENTRY) / Flow.FLIGHT
            // Carry the final velocity into the splash so the wake never snaps shut.
            val flightT = minOf(t, CMTime.IMPACT)
            val speed = (beamHeadY(flightT, top) - beamHeadY(flightT - 0.005, top)) * flightSpeed / (0.005 * BEAM_DESIGN)
            shader.setFloatUniform("speed", speed.toFloat())
            shader.setFloatUniform("frame", size.width, size.height)
            shader.setFloatUniform("clock", out.toFloat(), nose.toFloat(),
                remap(out, 0.0, Flow.COVERED).toFloat(),
                remap(t, CMTime.IMPACT, CMTime.IMPACT + 0.42).toFloat())
            drawRect(brush)
        }
    }
}

private const val GAS = """
uniform float2 frame;
uniform float4 clock;
uniform float energy;
uniform float charge;
uniform float speed;
uniform float pinch;
uniform float kick;

float hash21(float2 p) {
    float3 a = fract(p.xyx * float3(0.1031, 0.1030, 0.0973));
    a += dot(a, a.yzx + 33.33);
    return fract((a.x + a.y) * a.z);
}
float noise2(float2 p) {
    float2 i = floor(p);
    float2 f = fract(p);
    f = f*f*(3.0-2.0*f);
    return mix(mix(hash21(i),hash21(i+float2(1,0)),f.x),
               mix(hash21(i+float2(0,1)),hash21(i+float2(1,1)),f.x),f.y);
}
float mist(float2 p) {
    float v = 0.0;
    float weight = 0.53;
    for (int i=0; i<4; ++i) {
        v += weight * noise2(p);
        p = float2(1.67*p.x-1.23*p.y,1.23*p.x+1.67*p.y) + 7.8;
        weight *= 0.5;
    }
    return v;
}
half4 main(float2 xy) {
    float unit = min(frame.x,frame.y);
    float2 p = (xy - float2(frame.x*0.5,0.0))/unit;
    float sec = clock.x;
    float behind = clock.y - p.y;
    float burst = clock.w;
    // Air near the axis moves first. The wake fans outward only after the
    // nose passes, with a longer, narrower opening at higher speeds.
    float pressure = smoothstep(0.5,5.5,speed);
    float lag = behind / (1.3+0.54*speed) + burst*0.84;
    float spread = smoothstep(-0.008,0.16,lag);
    float side = sign(p.x);
    float edge = abs(p.x);
    float arrival = clock.z;
    float radius = (0.24+0.10*pressure)*spread + 0.68*burst*burst;

    float2 source = p - float2(0.0, max(-0.055,clock.y));
    float range = length(source);
    float focus = energy*(0.58+0.42*energy);

    // Trace the smoke back through two opposed rolls. The inner edges feed
    // upward together, bending the banks into the space just above the glass.
    float pull = charge*charge*(0.36+0.64*charge);
    // Displace the existing folds instead of reversing the entire field.
    float2 origin = p + float2(0.0,0.035);
    float2 q = p + origin*0.52*pinch*exp(-3.6*length(origin));
    float entrain = spread*exp(-4.5*edge);
    q.x -= clamp(p.x*9.0,-1.0,1.0)*radius*exp(-1.8*edge);
    q.y -= 0.19*entrain;
    for (int i=0; i<2; ++i) {
        float hand = i==0 ? -1.0 : 1.0;
        float2 pivot = float2(hand*(0.29-0.10*charge),0.22-0.11*charge+0.025*hand);
        float2 d = q-pivot;
        float angle = -hand*(0.65*charge+3.7*pull)*exp(-30.0*dot(d,d));
        q = pivot + cos(angle)*d + sin(angle)*float2(-d.y,d.x);
    }
    // Radial inflow speeds up near the throat. Keep the displacement after
    // release so the folds don't unwind as the glow travels down the beam.
    float2 throat = q+float2(0.0,0.055);
    float r2 = dot(throat,throat);
    float draw = (0.045*charge+0.52*pull)/(1.0+2.6*r2);
    q += throat*(sqrt(1.0+draw/(r2+0.008))-1.0);
    q.x += clamp(q.x*8.0,-1.0,1.0)*0.21*arrival;
    // Maintain upward drift through coverage and charge, including at the edges.
    q.y += sec*0.26;
    float spin = 15.0*q.y - sec*4.3 + 2.2*side;
    float roll = spread * exp(-18.0*abs(edge-radius));
    q += 0.048*roll*float2(side*cos(spin), sin(spin));
    float2 bend = float2(noise2(q*3.2 + sec*0.32),noise2(q*3.8 - sec*0.23))-0.5;
    float2 flow = q*float2(3.3,2.4) + bend*1.85;
    float density = mist(flow);
    float thread = mist(flow*2.3 + density*3.8 + float2(0.0,sec*0.41));
    float turbulence = (density-0.5)*0.27 + (thread-0.5)*0.09;
    float lip = edge - radius + turbulence;
    float hollow = (1.0-smoothstep(-0.08,0.09,lip))*max(spread,smoothstep(0.0,0.4,burst));
    // Wisps rise from the lower corners ahead of the denser body of smoke.
    float bottom = xy.y/frame.y;
    float bank = edge*2.0*unit/frame.x;
    float reach = 0.46*bottom + 0.32*bank + 0.10*sin(p.y*4.0+sec+p.x*3.0);
    float front = reach + 1.93*arrival - 1.19;
    float wisps = smoothstep(-0.22,0.34,front + turbulence*1.6);
    float body = smoothstep(-0.06,0.49,front + turbulence);
    float veil = mix(wisps,body,0.67);
    // Fully opaque before removing the chest, even in the thinnest eddies.
    veil = mix(veil,1.0,smoothstep(0.88,1.0,arrival))*smoothstep(0.0,0.12,arrival);
    float light = smoothstep(0.18,0.74,density*0.65+thread*0.35);
    float3 smoke = mix(float3(0.78,0.80,0.83),float3(1.0,1.0,0.995),light);
    float rim = exp(-12.0*abs(lip))*spread;
    smoke = mix(smoke,float3(0.62,0.77,1.0),0.48*rim);
    // Keep moving streaks visible through the light.
    float squeeze = pinch*(1.0-kick);
    float halo = energy*exp(-(4.6+4.0*squeeze)*range)*(0.55+0.85*(1.0-light));
    float core = focus*(1.0+0.55*pinch)*exp(-length(source*float2(12.0,8.0))*(1.0+0.65*squeeze));
    core += 0.52*energy*kick*exp(-5.0*range);
    smoke = mix(smoke,float3(0.25,0.47,0.98),min(0.86,1.65*halo));
    smoke = mix(smoke,float3(0.93,1.0,1.0),min(1.0,1.9*core));
    float alpha = veil*(1.0-hollow)*(1.0-smoothstep(0.0,1.0,burst));
    return half4(smoke*alpha,alpha);
}
"""
