#include <metal_stdlib>
using namespace metal;

struct Stroke {
    float4 bounds;
    float4 ink;
    float4 note;
    float4 points[57];
};
struct Frame {float4 clock; float4 bloom; Stroke strokes[16];};
float hash(float2 p) {
    float3 k=fract(p.xyx*float3(.1031,.1030,.0973));
    k+=dot(k,k.yzx+33.33);
    return fract((k.x+k.y)*k.z);
}
float noise(float2 p) {
    float2 q=floor(p), a=fract(p); a=a*a*(3.-2.*a);
    return mix(mix(hash(q),hash(q+float2(1,0)),a.x),
               mix(hash(q+float2(0,1)),hash(q+1.),a.x),a.y);
}
float2 rotate2(float2 v,float a){return float2(cos(a)*v.x-sin(a)*v.y,sin(a)*v.x+cos(a)*v.y);}
float sat(float x){return clamp(x,0.f,1.f);}
float cover(float d){return 1.-smoothstep(-.86f,.86f,d);}
float ellipse(float2 p,float2 r){return (length(p/r)-1.f)*min(r.x,r.y);}
float segment(float2 p,float2 a,float2 b){
    float2 v=b-a;
    return length(p-a-v*sat(dot(p-a,v)/max(dot(v,v),.001f)));
}
float3 ink(float3 c,float d,float3 tint){return mix(c,tint,cover(d));}
float3 candy(int k) {
    constexpr float3 colors[]={float3(1,.26,.21),float3(1,.54,.19),float3(1,.66,.81),
        float3(.05,.37,.78),float3(.01,.23,.58),float3(1,.98,1),float3(.99,.27,.19),
        float3(1,.57,.72)};
    return colors[k%8];
}
float3 studio(float3 base,float2 n,float2 pos,float t,float i,float r) {
    // Round, lacquered cross-section under a moving softbox and a narrow rim light.
    float a=min(.999f,length(n));
    float3 N=normalize(float3(n,sqrt(1.-a*a)));
    float h=.8*sin(t*2.2+i*3.1)+.8*sin(pos.y*.010+i)+.55*cos(pos.x*.009-t*2.);
    float hue=smoothstep(-.45f,.57f,h+n.x*.77);
    float3 foil=mix(base,mix(float3(.99,.19,.59),float3(1,.81,.08),step(.5f,fract(i*.37))),hue*.84);
    foil=mix(foil,float3(.17,.45,1),.78*smoothstep(1.1f,1.93f,-h+n.y*.8));
    float f=pow(a,5.f);
    float3 k=foil*(1.01-.47*n.x-.23*n.y-.17*f);
    k=mix(k,float3(1,.67,.94),.53*smoothstep(.63f,.96f,n.x));
    k+=float3(.27,.21,.18)*exp(-34.*powr(abs(a-.84),1.42f));
    float3 light=normalize(float3(-.36+.21*sin(t*3.+pos.y*.007),-.38+.22*cos(pos.x*.02+t),1.));
    float s=sat(dot(N,light));
    k+=float3(.37,.39,.44)*powr(s,9.f)+float3(.98,.97,1)*powr(s,92.f);
    float strip=abs(n.x+.54+.11*sin(pos.y*.013+t*4.));
    k+=.79*exp(-strip*strip*350.)*smoothstep(-.4f,.93f,sin(pos.y*.028+pos.x*.01+t*3.));
    k+=.36*float3(1,.9,.48)*powr(sat(dot(N,normalize(float3(.8,.36,.48)))),21.f);
    return mix(k,float3(.45,.16,.19),.6*smoothstep(.95f,1.f,a));
}
float3 scoreLines(float3 c,float2 p,float t,float bc,float cd) {
    float3 pen=float3(.042,.20,.072);
    for(int j=0;j<3;j++){
        float phase=j*3.4;
        float y=258+643*j+4*sin(p.x*.009+phase)+2*noise(float2(p.x*.04,j));
        float wave=148*sin(p.x*.005+phase+t*.97)+39*cos(p.x*.011+phase-t*.78);
        float dist=p.y-y-(1-cd)*(wave+145);
        float width=(1.-cd)*(41.+7.*sin(.035*p.x+phase+t*2.))*bc;
        float spacing=cd*41.;
        float dy=abs(dist-clamp(round(dist/max(spacing,.01f)),-2.f,2.f)*spacing);
        if(dy<width+6 && bc>0.001){
            float3 col=j==0?float3(.34,.78,.24):(j==1?float3(1,.82,.05):float3(1,.52,.68));
            float3 stroke=ink(ink(c,dy-width-2.,float3(.065,.044,.06)),dy-width,mix(col,pen,cd));
            c=mix(c,stroke,bc);
        }
        if(cd>0.){
            float x=j==1?801.:39.;
            float s=min(segment(p,float2(x,y-83),float2(x+1,y+83)),segment(p,float2(x+11,y-83),float2(x+12,y+83)));
            c=mix(c,ink(c,s-1.45,pen),cd);
        }
    }
    return c;
}
float3 stem(float3 c,float2 v,int i,float amt,float t) {
    if(amt<.001 || abs(v.x)>88 || abs(v.y)>199)return c;
    float3 pen=float3(.06,.24,.085);
    float2 q=v;
    q.x-=6*sin(v.y*.022+i)-6*sin(float(i));
    float d=segment(q,float2(1,0),float2(1,160))-2.;
    for(int k=0;k<2;k++){
        float s=k==0?1.:-1.;
        float2 a=rotate2(q-float2(s*20,76+43*k),-.61*s);
        d=min(d,ellipse(a,float2(10,38)));
    }
    float side=i%2?1.:-1.;
    d=min(d,ellipse(rotate2(v,.41),float2(25,16)));
    d=min(d,segment(v,float2(21*side,0),float2(21*side,-121*side))-2.6);
    float2 f=v*side-float2(21,-121);
    d=min(d,ellipse(rotate2(f-float2(12,27),.43),float2(7,32)));
    return mix(c,ink(c,d,pen),amt);
}
float3 loosePetals(float3 c,float2 v,float loss,float3 dye,float scale,int id) {
    if(loss<=0. || loss>=1. || abs(v.x)>191. || v.y< -87. || v.y>370.) return c;
    for(int j=0;j<9;j++){
        float a=float(j)*.698132+id*.2;
        float u=sat((loss-.059*((j*7)%9))/.52);
        float2 d=float2(cos(a),sin(a))*scale*39;
        d+=float2(sin(u*5.+a*4)*u*62+u*34, u*u*(217+79*cos(4*a)));
        float2 p=rotate2(v-d,-a-2.78*u);
        float radius=max(.01f,scale*(1.-u*u)*smoothstep(.0f,.26f,loss));
        c=ink(c,ellipse(p,float2(31,22)*radius),dye);
    }
    return c;
}
float3 heart(int j){
    if(j==11 || j==15 || j==6)return float3(.56,.86,.94);
    if(j==10 || j==14 || j==2)return float3(.99,.96,.99);
    if(j==13)return float3(1,.47,.47);
    return j%4==0?float3(1,.28,.17):j%4==1?float3(1,.99,.98):j%4==2?float3(1,.86,.15):float3(1.,1.,1.);
}
kernel void paint(device const Frame &f [[buffer(0)]],device uchar4 *output [[buffer(1)]],
                  device const uchar *atlas [[buffer(2)]],uint2 id [[thread_position_in_grid]],
                  uint2 res [[threads_per_grid]]) {
    float2 p=(float2(id)+.5)*float2(852,1846)/float2(res);
    float t=f.clock.x,ab=f.clock.y,bc=f.clock.z,cd=f.clock.w,liquid=f.bloom.w;
    float3 c=mix(float3(.025,.021,.047),float3(.986,.985,1),smoothstep(.18f,.85f,ab));
    c=mix(c,float3(.919,.962,1.),bc);
    if(cd>0){
        float grass=.075*(noise(p*float2(.004,.009))-.5)+.04*(noise(p*float2(.006,.14))-.5)+.05*(noise(p*float2(.13,.006))-.5);
        c=mix(c,float3(.125,.674,.14)+grass,cd);
    }
    c=scoreLines(c,p,t,bc,cd);
    if(cd>0) {
        for(int j=0;j<16;j++){
            device const Stroke& s=f.strokes[j];
            c=stem(c,p-s.note.xy,j,smoothstep(.25f,.94f,s.note.z),t);
        }
        c=stem(c,p-float2(425,900),18,cd,t);
        // Each printed character rises from its own baseline.
        float delay=p.y<898.?7.92:8.38;
        float lift=smoothstep(0.f,.53f,t-delay-.37*p.x/852.);
        int2 tex=int2(p-float2(0.,48.*(1.-lift)));
        if(tex.y>=0 && tex.y<1846) c=mix(c,float3(1.),lift*float(atlas[tex.y*852+tex.x])/255.);
    }
    for(int j=0;j<16;j++){
        device const Stroke& s=f.strokes[j];
        float loss=s.ink.w;
        if(loss>=.9999)continue;
        float2 v=p-s.note.xy;
        float scale=(j>=5&&j<11)?.82:1.;
        if(loss>0.)c=loosePetals(c,v,loss,s.ink.xyz,scale,j);
        if(any(p<s.bounds.xy)||any(p>s.bounds.zw))continue;
        float distance=1.e5,rad=1.,along=0.;
        float2 n=0.;
        float3 a=s.points[0].xyz;
        for(int l=1;l<57;l++){
            float3 b=s.points[l].xyz;
            float2 e=b.xy-a.xy;
            float k=sat(dot(p-a.xy,e)/max(.0001f,dot(e,e)));
            float2 q=p-(a.xy+k*e);
            float r=mix(a.z,b.z,k);
            float d=length(q)-r;
            if(d<distance){distance=d;n=q;rad=r;along=(float(l)+k)/56.;}
            a=b;
        }
        if(rad<.1f)continue;
        float turn=s.note.w;
        float gloss=smoothstep(.5f,.95f,ab)*(1.-turn);
        float outline=turn*(1.-s.note.z);
        float3 base=s.ink.rgb;
        float3 dye=base;
        float d=distance+loss*rad*2.87;
        if(d<10.){
            float2 normal=n/max(.1f,rad);
            float slant=dot(normal,float2(.66,.75));
            float shine=smoothstep(.17f,.93f,sin(along*13.+j+3*t));
            dye+=.55*shine*exp(-170.*(slant+.61)*(slant+.61))*(1.-turn);
            dye=mix(dye,studio(base,normal,p,t,j,rad),gloss);
            dye=mix(dye,base*(1.015-.18*smoothstep(.58f,1.f,slant)),outline);
            if(liquid>0.001) {
                float band=.65*sin(.019*p.y+.007*p.x+t*3.+j+.81*sin(.018*p.x+t*4.))+.22*cos(.018*p.x-.009*p.y+t*4);
                float3 swirl=mix(candy(j),candy(j+1),smoothstep(-.24f,-.216f,band));
                swirl=mix(swirl,candy(j+2),smoothstep(.31f,.34f,band));
                dye=mix(dye,swirl,liquid);
            }
            c=mix(c,ink(c,d-7.*slant,float3(.49,.14,.27)),gloss*.79);
            c=mix(c,ink(c,d-7.,float3(.025,.021,.047)),1.-smoothstep(.04f,.35f,ab));
            c=mix(c,ink(c,d-3.5,float3(.05,.027,.09)),outline);
            c=ink(c,d,dye);
        }
        if(s.note.z>.05) {
            float r=scale*34.*smoothstep(.04f,.96f,s.note.z)*(1.-smoothstep(.05f,.64f,loss));
            if(r>.1)c=ink(c,length(v)-r+1.3*sin(.32*v.x)*cos(.16*v.y),heart(j));
        }
    }
    // Punctuation travels with the same spring through all four layouts.
    float2 v=p-f.bloom.xy;
    float r=f.bloom.z;
    float loss=smoothstep(11.08f,12.63f,t);
    if(loss<1. && length(v)<400) {
        c=loosePetals(c,v,loss,float3(1),r/70,16);
        float angle=atan2(v.y,v.x)+t*1.3+liquid*2.;
        float edge=r*(.86+.14*cos(angle*10.))*(1.-smoothstep(.0f,.46f,loss));
        if(edge>0.){
            c=ink(c,length(v)-edge-2.3*(1.-cd),float3(.085,.035,.1));
            c=ink(c,length(v)-edge,float3(1.));
        }
        c=ink(c,length(v)-.446*r*(1.-smoothstep(.15f,.64f,loss)),float3(1,.84,.04));
    }
    float grain=(hash(p)-.5)*(.017+.055*cd);
    output[id.y*res.x+id.x]=uchar4(uchar3(255.*saturate(c+grain)+.5),uchar(255));
}
