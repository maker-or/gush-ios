package dev.pipper.gush.explore.coin

/** Distances in short screen edges. The three banks all rise toward the source above the screen. */
internal const val CLOUDS = """
uniform float2 frame;
uniform float4 clock;
uniform float energy;
uniform float charge;
uniform float pinch;
uniform float kick;
uniform float speed;
uniform float reward;
uniform float podium;

float seed(float x) {
    float h = fract(x*0.1031);
    h *= h+33.33;
    return fract(h*(h+h));
}

// Overlap neighboring arcs to give each tier a continuous, sunlit crest.
float crowns(float x, float phase, float time) {
    float cell = floor(x);
    float peak = -1.0;
    for (int j=-1; j<=1; ++j) {
        float id = cell+float(j);
        float n = seed(id+phase);
        float dx = x-id-0.5+0.21*(n-0.5);
        float r = 0.56+0.18*seed(id+phase+7.6);
        peak = max(peak, sqrt(max(0.0,r*r-dx*dx))+0.28*n+0.09*sin(time+id*3.1));
    }
    return peak;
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

    // The sky revealed by the beam stays behind the coin. Leave the top
    // light and quiet for the cheer, and let daylight fan out at the landing.
    float2 sun = p-float2(0.0,h*0.5+0.216);
    float r = length(sun);
    float ang = atan(sun.y,sun.x+0.00001);
    float ray = smoothstep(0.37,0.46,cos(ang*13.0+time*0.23+0.55*sin(ang*5.0)));
    float3 sky = mix(float3(0.89,0.98,1.0),float3(0.19,0.64,0.94),smoothstep(0.21,0.81,p.y/h));
    sky = mix(sky,float3(1.0,0.96,0.75),reward*exp(-4.6*r)*0.96);
    sky += float3(0.11,0.09,0.045)*ray*reward*(1.0-smoothstep(0.05,0.72,r));
    float3 rgb = sky;
    float cover = 0.0;
    float lag = (clock.y-p.y)/(1.3+0.54*speed)+blast*0.84;
    float wake = smoothstep(-0.008,0.16,lag);
    // The leading bank rises from the bottom. Each following pair rolls up
    // diagonally from the lower corners. Keep the last gap at the top.
    float lift = (1.0-clock.z)*(h+0.52);
    float clear = smoothstep(0.0,0.88,blast);
    float wind = wake*(0.27+0.07*smoothstep(0.5,5.5,speed));
    for (int i=0; i<9; ++i) {
        float k = float(i);
        float s = 13.31*k+2.1;
        float side = i==0 || i==3 || i==6 ? 0.0 : (i==1 || i==4 || i==7 ? -1.0 : 1.0);
        float size = 0.16+0.12*seed(s);
        float y = -0.04+k*(h+0.62)/8.0-0.13*sin(time*0.71+s);
        float2 field = mix(q,p,clear);
        // Push the same silhouettes sideways as the nose passes their height.
        float shift = wind*(0.82+0.25*seed(s));
        float across = field.x-clamp(p.x*9.0,-1.0,1.0)*shift;
        float x = across-side*0.43*lift+0.13*sin(time*0.83+s*2.0)+0.05*time*cos(s)+k;
        float slope = side==0.0 ? 0.0 : side*p.x*0.64;
        y += lift-slope*(1.0-clear);
        // Leave the lower tiers as a ledge under the coin after impact.
        if (i>=5) {
            float ledge = h*0.5+0.66+(k-5.0)*0.24-0.46*abs(p.x);
            y = mix(y,ledge+0.036*sin(time+s),clear);
        }
        float d = field.y-y+0.066*cos(6.4*x+s)-0.04*sin(3.1*x-time+s);
        if (d < -0.55) continue;
        float big = crowns(x/size,s,time*1.35)*size;
        float small = crowns(x/(size*0.46),s+12.1,time*1.7)*size*0.46;
        float depth = d+max(big,0.42*big+small);
        float shelf = d + crowns((x+0.115)/(size*0.85),s+4.5,time*1.35)*size*0.82;
        float mask = smoothstep(-0.003,0.004,depth);
        // Each layer has its own trailing edge. The opening follows the head
        // instead of expanding from a fixed point in the middle of the screen.
        float edge = abs(p.x)-shift+0.04*sin(15.0*p.y+s)+0.025*cos(29.0*p.y+time);
        float part = wake*(1.0-smoothstep(-0.075,0.04,edge));
        mask *= 1.0-mix(part,i<5 ? 1.0 : 0.0,clear);
        float light = 0.48+0.24*cos(s+time*0.37)+0.28*cos(x*7.0+s);
        float3 crest = mix(float3(0.34,0.81,0.94),float3(0.84,1.0,1.0),light);
        float3 middle = mix(float3(0.16,0.61,0.86),float3(0.46,0.88,0.96),light);
        float3 shade = mix(float3(0.10,0.36,0.69),float3(0.16,0.67,0.87),light);
        float3 bank = mix(crest,middle,0.38*smoothstep(0.0,0.14,depth)+0.62*smoothstep(0.035,0.05,shelf));
        bank = mix(bank,shade,0.32*smoothstep(0.145,0.166,d+small)+0.5*smoothstep(0.08,0.38,depth));
        bank += float3(0.13,0.09,0.055)*(1.0-smoothstep(0.0,0.032,depth));
        rgb = mix(rgb,bank,mask);
        cover = max(cover,mask);
    }
    // Lift the veil at the foot of the beam just before contact, then
    // carry the last banks away across the floor with the impact.
    float glow = energy*exp(-dist*(3.3+3.0*pinch*(1.0-kick)));
    rgb = mix(rgb,float3(0.82,1.0,1.0),glow);
    rgb += float3(0.42,0.44,0.4)*energy*exp(-length(p-float2(0.0,max(0.0,clock.y)))*9.0);
    float alpha = max(cover,smoothstep(0.92,1.0,clock.z));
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
