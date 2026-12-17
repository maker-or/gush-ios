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
uniform float intake;
uniform float boom;

float seed(float x) {
    float h = fract(x*0.1031);
    h *= h+33.33;
    return fract(h*(h+h));
}

float hash2(float2 p) {
    float3 a = fract(p.xyx*float3(0.1031,0.1030,0.0973));
    a += dot(a,a.yzx+33.33);
    return fract((a.x+a.y)*a.z);
}

float noise2(float2 p) {
    float2 i = floor(p);
    float2 f = fract(p);
    f = f*f*(3.0-2.0*f);
    return mix(
        mix(hash2(i),hash2(i+float2(1.0,0.0)),f.x),
        mix(hash2(i+float2(0.0,1.0)),hash2(i+float2(1.0,1.0)),f.x),
        f.y
    );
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
    float halfW = 0.5*frame.x/unit;
    float h = frame.y/unit;
    float2 p = (xy-float2(frame.x*0.5,0.0))/unit;
    float time = clock.x;
    float blast = clock.w;
    float clear = smoothstep(0.0,0.88,blast);

    // Vacuum throat sits just above the top-center edge.
    float2 throat = p+float2(0.0,0.02);
    float dist = length(throat);
    float ang = atan(throat.x, max(0.01, throat.y));
    float squeeze = pinch*(1.0-kick);
    float throb = sin(time*22.0);
    float pull = charge*(0.35+0.65*charge)+0.36*pinch+0.03*squeeze*throb;
    // Relax smoothly with the clearing blast instead of snapping back on the 0.12s launch kick.
    float suck = pull*(1.0-0.55*clear);
    float reach = 1.0/(1.0+1.05*dist*dist);

    float2 q = p;
    q.y += suck*(0.62*reach+0.58*exp(-2.2*dist));
    q.x += p.x*suck*(0.58*reach+1.45*exp(-2.4*dist));
    float2 curl = q-float2(0.27*sign(p.x),0.24-0.07*charge);
    float turn = -sign(p.x)*2.5*suck*exp(-14.0*dot(curl,curl))*smoothstep(0.0,0.14,abs(p.x));
    q += (cos(turn)-1.0)*curl+sin(turn)*float2(-curl.y,curl.x);
    float recoil = kick*(1.0-clear)*exp(-4.0*dist);
    q -= throat*(0.18*recoil);
    // Expanding sonic boom wave: physically shoves clouds radially outward as the ring passes, then lets them settle smoothly back.
    float shockR = 0.04+1.35*boom;
    float waveEnv = smoothstep(0.0,0.06,boom)*(1.0-smoothstep(0.55,1.0,boom));
    float delta = dist-shockR;
    float waveFront = exp(-delta*delta*55.0)*waveEnv;
    float settle = delta < 0.0 ? -0.026*smoothstep(0.0,0.08,-delta)*exp(delta*10.0)*waveEnv : 0.0;
    float2 radialDir = throat/max(dist,0.001);
    q -= radialDir*(0.16*waveFront+settle);

    // Match Podium.kt's sky behind the clouds in podium mode so parting clouds never reveal a color seam.
    float3 sky;
    if (podium > 0.5) {
        float v = clamp(p.y/h,0.0,1.0);
        sky = v < 0.4
            ? mix(float3(1.0),float3(0.8824,0.9569,1.0),v/0.4)
            : mix(float3(0.8824,0.9569,1.0),float3(0.5137,0.7922,0.9804),(v-0.4)/0.6);
    } else {
        float2 sun = p-float2(0.0,h*0.5+0.216);
        float r = length(sun);
        float sunAng = atan(sun.y,sun.x+0.00001);
        float ray = smoothstep(0.37,0.46,cos(sunAng*13.0+time*0.23+0.55*sin(sunAng*5.0)));
        sky = mix(float3(0.89,0.98,1.0),float3(0.19,0.64,0.94),smoothstep(0.21,0.81,p.y/h));
        sky = mix(sky,float3(1.0,0.96,0.75),reward*exp(-4.6*r)*0.96);
        sky += float3(0.11,0.09,0.045)*ray*reward*(1.0-smoothstep(0.05,0.72,r));
    }
    float3 rgb = sky;
    float cover = 0.0;
    float lag = (clock.y-p.y)/(1.3+0.54*speed)+blast*0.84;
    float wake = smoothstep(-0.008,0.16,lag);
    // The leading bank rises from the bottom. Each following pair rolls up
    // diagonally from the lower corners. Keep the last gap at the top.
    float lift = (1.0-clock.z)*(h+0.52);
    float wind = wake*(0.28+0.07*smoothstep(0.5,5.5,speed));
    float sweepOut = clear*(halfW+0.42);
    float funnelArch = 0.16*suck*exp(-4.2*p.x*p.x)*(1.0-clear);
    for (int i=0; i<9; ++i) {
        float k = float(i);
        float s = 13.31*k+2.1;
        float side = i==0 || i==3 || i==6 ? 0.0 : (i==1 || i==4 || i==7 ? -1.0 : 1.0);
        float size = 0.16+0.12*seed(s);
        float y = (i == 0 ? -0.11 : -0.04)+k*(h+0.62)/8.0-(i == 0 ? 0.07 : 0.13)*sin(time*0.71+s);
        bool keepLedge = (podium < 0.5 && i >= 5);
        float2 field = keepLedge ? mix(q,p,clear) : q;
        // Physically sweep the cloud billows outward past the screen edges instead of fading in place.
        float shift = wind*(0.82+0.25*seed(s)) + (keepLedge ? 0.0 : sweepOut*(0.88+0.24*seed(s)));
        float across = field.x-(smoothstep(-0.18,0.18,p.x)*2.0-1.0)*shift;
        float x = across-side*0.43*lift+0.13*sin(time*0.83+s*2.0)+0.05*time*cos(s)+k;
        float slope = side==0.0 ? 0.0 : side*p.x*0.64;
        y += lift-slope*(keepLedge ? (1.0-clear) : 1.0)-funnelArch*smoothstep(1.9,0.2,y);
        // Leave the lower tiers as a ledge under the coin after impact in lake mode.
        if (keepLedge) {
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
        // Part each bank along a puffy cloud-curtain edge that rides outward with `shift`.
        float wall = (crowns(field.y/(size*0.9),s+9.3,time*1.15)-0.55)*size*0.42;
        float edge = abs(p.x)-shift+wall;
        float clearKeep = keepLedge ? clear : 0.0;
        float openAmt = smoothstep(0.02,0.16,shift)*(1.0-clearKeep);
        float part = openAmt*(1.0-smoothstep(-0.015,0.025,edge));
        mask *= 1.0-part;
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

    // Swirling dark-whitish / dark-bluish cloud billows being sucked inward into a dark void.
    // Nothing emits light outward during suction; light only erupts on launch (kick).
    float voidZone = charge*(1.0-0.55*smoothstep(0.0,0.45,boom))*(1.0-clear);
    if (voidZone > 0.001) {
        float swirlSide = p.x/(abs(p.x)+0.16);
        float twist = ang-1.45*swirlSide*(1.0-exp(-2.0*dist));
        float lp = log(dist+0.08);
        float n1 = noise2(float2(lp*2.5+intake*1.25,twist*2.4));
        float n2 = noise2(float2(lp*4.4+intake*1.95+3.1,twist*4.1-0.8*swirlSide));
        float billow = smoothstep(0.28,0.78,n1*0.65+n2*0.35);
        float pullMask = voidZone*smoothstep(1.50,0.12,dist)*cover;
        float3 darkCloud = mix(float3(0.13,0.23,0.41),float3(0.55,0.66,0.76),billow);
        rgb = mix(rgb,darkCloud,0.58*pullMask);

        float pressure = 1.0+0.12*squeeze*throb;
        float sinkOuter = voidZone*exp(-dist*(2.5+3.2*squeeze))*pressure;
        float sinkCore = voidZone*exp(-dist*(6.0+5.5*squeeze))*pressure;
        rgb = mix(rgb,float3(0.11,0.21,0.42),min(0.84,1.05*sinkOuter));
        rgb = mix(rgb,float3(0.04,0.08,0.20),min(0.92,1.25*sinkCore));
    }

    // Release blast & traveling sonic boom ring aligned with the physical wave displacement.
    float flash = energy*kick;
    float shock = exp(-abs(delta)*26.0)*waveEnv*(0.75+0.25*energy);
    float flare = flash*exp(-length(p-float2(0.0,max(0.03,clock.y)))*3.2);
    float blastLight = max(flare,shock);
    if (blastLight > 0.001) {
        rgb += float3(0.08,0.16,0.22)*waveFront*cover;
        rgb = mix(rgb,float3(0.55,0.96,1.0),min(0.92,0.95*flare+0.82*shock));
        rgb += float3(0.45,0.48,0.50)*(flare*0.75+shock*0.78);
    }

    // Clouds stay opaque (`cover`) as they sweep off-screen; only clear the matching sky layer underneath.
    float skyAlpha = smoothstep(0.78,1.0,clock.z);
    if (podium > 0.5) {
        float approach = smoothstep(h*podium-0.72,h*podium-0.06,clock.y);
        float ground = smoothstep(h*podium-0.72,h*podium-0.06,p.y);
        float reveal = max(wake,approach*ground);
        float gapEdge = abs(p.x)-wind-0.34*approach*ground-0.7*blast;
        float gap = reveal*(1.0-smoothstep(-0.04,0.06,gapEdge));
        skyAlpha *= (1.0-gap)*(1.0-clear);
    }
    float alpha = max(cover,skyAlpha);
    return half4(clamp(rgb,0.0,1.0)*alpha,alpha);
}
"""
