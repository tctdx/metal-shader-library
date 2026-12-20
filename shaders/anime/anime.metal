#include <metal_stdlib>
using namespace metal;

// Inputs match Anime::uniforms, followed by viewport and normalized shot time.
struct Direction {
    float4 accentShot;
    float4 weather;   // wind, particle density, bloom, lens multiplier
    float4 tracks;    // seed, stride in poses, last pose
    float4 frame;
};
struct Vertex { packed_float3 p; uint object; uchar4 paint; };
struct Varyings {
    float4 position [[position]];
    float3 world, local;
    float4 paint;
    float fish;
};
constant float TAU = 6.28318530718f;
float hash2(float2 p) {
    float3 q=fract(p.xyx*float3(.1031,.11369,.13787));
    q+=dot(q,q.yzx+19.19);
    return fract((q.x+q.y)*q.z);
}
float noise(float2 p) {
    float2 g=floor(p), f=fract(p);
    f=f*f*(3-2*f);
    return mix(mix(hash2(g),hash2(g+float2(1,0)),f.x),
               mix(hash2(g+float2(0,1)),hash2(g+1),f.x),f.y);
}
float cloud(float2 p) {
    float a=0, w=.52;
    for(int i=0;i<6;i++) {
        a+=noise(p)*w;
        p=float2(1.71*p.x+1.16*p.y,1.71*p.y-1.16*p.x)+13.2;
        w*=.49;
    }
    return a;
}
float3 pose(device const float4 *rows, uint bone, float t, float3 p, float2 stride) {
    float k=t*stride.y;
    uint a=min(uint(k),uint(stride.y)-1);
    uint start=3*(a*uint(stride.x)+bone), step=3*uint(stride.x);
    float4 v=float4(p,1);
    float3 result;
    for(uint i=0;i<3;i++)
        result[i]=dot(v,mix(rows[start+i],rows[start+i+step],k-a));
    return result;
}
float lens(constant Direction &u) {
    return min(1.5f,2.38f*u.frame.x/u.frame.y)*u.weather.w;
}

vertex Varyings animate(uint id [[vertex_id]],device const Vertex *geometry [[buffer(0)]],
    device const float4 *rows [[buffer(1)]], constant Direction &u [[buffer(2)]]) {
    Vertex v=geometry[id];
    Varyings out;
    float t=u.frame.z;
    float3 p=v.p;
    out.local=p;
    out.fish=float((v.paint.w & 4u)!=0);
    if(out.fish>0) {
        float bend=sin(t*TAU*7+p.x*2.7+v.object);
        p.z+=bend*(.058+.14*max(-p.x,0.f)*max(-p.x,0.f));
        p.y+=.16*sin(t*TAU*4+p.x)*abs(p.z);
    }
    out.world=pose(rows,v.object,t,p,u.tracks.yz);
    float3 q=pose(rows,0,t,out.world,u.tracks.yz);
    float z=-q.z;
    out.position=float4(q.xy*float2(u.frame.y/u.frame.x,1)*2*lens(u),z-.1,z);
    out.paint=float4(float3(v.paint.xyz)/255.f,float(v.paint.w & 3u));
    return out;
}

fragment float4 cel(Varyings v [[stage_in]],constant Direction &u [[buffer(0)]]) {
    float3 n=normalize(cross(dfdx(v.world),dfdy(v.world)));
    if(n.y>0)n=-n;
    float light=dot(n,normalize(float3(-.72,-.44,.58)));
    float3 rgb=v.paint.rgb;
    if(v.paint.w==1)rgb=u.accentShot.rgb;
    if(v.fish>0 && v.local.y<-.01 && length(rgb)>.30 && v.paint.w!=2) {
        float2 p=v.local.xz;
        float patch=cloud(p*3.1+v.paint.g*8);
        float scales=smoothstep(.35f,.48f,length(fract(p*float2(12,17)+
            float2(.5*floor(p.y*17),0))-.5));
        float3 marking=rgb.b>rgb.r*1.6 ? float3(.97,.89,.73) : u.accentShot.rgb;
        rgb=mix(rgb,marking,smoothstep(.475f,.49f,patch));
        rgb*=1-.09*scales;
        rgb+=.12*pow(saturate(-n.y),12.f);
    }
    float3 shade=mix(float3(.55,.48,.65),float3(.91,.83,.84),smoothstep(-.04f,.02f,light));
    shade+=float3(.16,.18,.12)*smoothstep(.59f,.61f,light);
    rgb*=shade;
    if(v.paint.w==2)rgb=v.paint.rgb*(.92+.08*sin(u.frame.z*47+v.world.z*2));
    if(u.accentShot.w==2)rgb=mix(rgb,float3(.21,.22,.46),.25*smoothstep(0.f,6.f,v.world.y));
    return float4(rgb,1);
}

float circleMask(float2 p, float r, float px) {return 1-smoothstep(r-px,r+px,length(p));}
float3 gradient(float x,float3 a,float3 b,float3 c) {
    return mix(mix(a,b,smoothstep(0.f,.54f,x)),c,smoothstep(.44f,1.f,x));
}

// Paint sky in angular coordinates, with three values per bank of cloud.
float3 sky(float2 p,float t,int shot,float glow,float px,float2 sun) {
    bool night=shot==2, dusk=shot==1, high=shot==4;
    float h=.13-p.y;
    float3 horizon=night?float3(.64,.39,.61):dusk?float3(1,.79,.43):
        high?float3(.99,.88,.69):float3(1,.85,.77);
    float3 middle=night?float3(.17,.21,.47):dusk?float3(.95,.39,.39):
        high?float3(.26,.72,.84):float3(.99,.53,.61);
    float3 zenith=night?float3(.027,.047,.18):dusk?float3(.26,.17,.45):
        high?float3(.037,.21,.52):float3(.21,.27,.54);
    float3 c=gradient(h*1.65,horizon,middle,zenith);
    float2 d=p-sun;
    float r=night?.083:dusk?.104:high?.054:.121;
    float lum=exp(-length(d)*5.8);
    float3 gold=night?float3(.45,.69,1):float3(1,.65,.32);
    c+=gold*lum*.62*glow;
    if(night || high) {
        float2 grid=p*119;
        float a=hash2(floor(grid));
        float pt=circleMask(fract(grid)-.5,.075,.051)*step(.961f,a);
        c+=pt*(.6+.4*sin(12*t+a*88))*float3(.91,.86,1);
    }
    float disk=circleMask(d,r,px);
    if(night)disk*=1-circleMask(d-float2(.032,-.026),r*.92,px);
    c=mix(c,night?float3(.99,1,1):float3(1,.993,.81),disk);
    float2 uv=p*float2(3.2,6.6)-float2(.39*t,shot*3.1);
    float f=cloud(uv+float2(2.1,8.7))+.13*noise(uv*1.6);
    float base=.61+.2*lum;
    float3 edge=night?float3(.62,.54,.8):high?float3(1,.97,.85):float3(1,.702,.53);
    float3 cover=night?float3(.13,.16,.34):high?float3(.65,.82,.96):mix(zenith,middle,.52);
    float3 bank=mix(edge,cover,smoothstep(base+.017,base+.04,f));
    bank=mix(bank,cover*.81,smoothstep(base+.087,base+.101,f));
    c=mix(c,bank,smoothstep(base,base+.009,f)*(night?.44:.79));
    float wisp=cloud(p*float2(2.9,48)+float2(.72*t,23.3));
    c=mix(c,edge,smoothstep(.61f,.69f,wisp)*.44);
    if(high) {
        // Sunlit cloud deck, advancing faster than the horizon.
        float m=cloud(p*float2(3.2,5.1)+float2(1.31*t,53.7))+p.y*1.46;
        c=mix(c,mix(float3(1,.98,.89),float3(.52,.77,.94),smoothstep(.95f,1.19f,m)),
              smoothstep(.818f,.839f,m));
    } else {
        for(int i=0;i<3;i++){
            float x=p.x*(3.1+i)+i*17.+shot*13.7+t*.048;
            float m=cloud(float2(x,13+i));
            float ridge=.071+.045*i-(m-.39)*.31;
            if(shot==0 && i==0){
                float cone=.13-.206*exp(-abs(p.x+.34)*3.95)+.029*(m-.53);
                ridge=min(ridge,cone);
            }
            float3 rock=mix(middle,zenith,.45+.25*i)*(.84-.14*i);
            if(shot==0 && i==0 && p.y<-.012+.025*noise(p*90))rock=float3(.99,.78,.79);
            rock+=horizon*(.25-.06*i)*smoothstep(0.f,.06f,p.y-ridge);
            c=mix(c,rock,smoothstep(ridge-px,ridge+px,p.y));
        }
    }
    return c;
}

float3 pond(float2 p,float t,float glow) {
    float3 c=mix(float3(.019,.084,.162),float3(.073,.52,.56),
                 saturate(.12+.92*cloud(p*4+9)+.25*p.x-.32*p.y));
    float2 q=p*13;
    float wave=sin(q.x+2.7*sin(q.y*.6+t*3))+cos(q.y*1.3+1.6*sin(q.x+t*4));
    float light=pow(saturate(1-abs(wave)*.63),10.f);
    c+=float3(.23,.89,.83)*light*.28*glow;
    c+=float3(.22,.67,.67)*pow(noise(p*19+t*.2),6.f)*.25;
    return c;
}

float3 motes(float2 p,float t,int shot,float wind,float density,float glow,float seed,float px) {
    float3 light=0;
    for(int i=0;i<4;i++) {
        float s=5.1+i*3.6;
        float2 q=p*s+float2(-wind*t*(1.3+i),t*(shot==0?-2.8:1.55)*(1+i*.36));
        q.x+=.26*sin(q.y*1.42+t*6);
        float2 g=floor(q);
        float id=hash2(g+i*7+seed);
        if(id>.23*density)continue;
        float2 d=(fract(q)-.21-.58*float2(hash2(g+6),hash2(g+29)))/s;
        float intensity=.46+.48*sin(t*14+id*251);
        if(shot==0) {
            float a=t*13+id*77;
            float2 e=float2(dot(d,float2(cos(a),sin(a))),dot(d,float2(-sin(a),cos(a))));
            e.y*=1.24+2.4*abs(sin(t*11+id*18));
            light+=float3(1,.36,.48)*circleMask(e,.068/s,px);
        }else if(shot==3){
            float r=.051/s;
            light+=float3(.51,.91,1)*(.46*circleMask(float2(abs(length(d)-r),0),px*.55,px*.62)+
                .75*circleMask(d+r*.48,r*.36,px));
        }else{
            float3 color=shot==2?float3(1,.66,.2):float3(1,.89,.66);
            float r=length(d)*s;
            light+=color*intensity*(circleMask(d,.019/s,px)+.88*glow*exp(-r*22));
        }
    }
    return light;
}

kernel void develop(texture2d<float> plate [[texture(0)]],
                    texture2d<float,access::write> dst [[texture(1)]],
                    constant Direction &u [[buffer(0)]],uint2 xy [[thread_position_in_grid]]) {
    constexpr sampler samp(coord::normalized,filter::linear,address::clamp_to_edge);
    float2 size=u.frame.xy, uv=(float2(xy)+.5)/size;
    float t=u.frame.z, wind=u.weather.x, glow=u.weather.z;
    int shot=int(u.accentShot.w);
    float2 scale=size/size.y;
    float zoom=lens(u)/1.5;
    float2 p=(uv-.5)*scale/zoom;
    float px=1/(size.y*zoom);
    float2 sun=shot==1?float2(.29-.16*t,-.162+.076*t):
               shot==2?float2(.212,-.255+.049*t):
               shot==4?float2(-.29,-.21):float2(-.04+.095*t,-.026);
    float2 sampleUV=uv;
    float3 c;
    float wave=noise(p*float2(17,156)+float2(-2*t*wind,3*t));
    bool sea=shot==0 || shot==1;
    float horizon=shot==0?.147:.119;
    if(shot==3) {
        c=pond(p,t,glow);
        sampleUV+=float2(.0016*sin(25*p.y+t*11),.0011*cos(48*p.x+t*7))/scale;
        c*=1-.37*plate.sample(samp,sampleUV-float2(.01,.023)/scale).a;
    }else if(sea && p.y>horizon){
        float depth=p.y-horizon;
        float ripple=(wave-.5)*(.012+.13*depth);
        float2 mirror=float2(p.x+ripple,horizon-depth+ripple);
        float3 water=shot==1?float3(.19,.109,.29):float3(.092,.18,.38);
        c=mix(sky(mirror,t*wind,shot,glow,px,sun),water,.21+.68*smoothstep(0.f,.4f,depth));
        float glint=exp(-abs(p.x-sun.x+ripple*4)*10)*smoothstep(.48f,.78f,wave);
        c+=float3(1,.69,.36)*glint*1.9*glow;
        c+=float3(.37,.45,.65)*smoothstep(.72f,.81f,wave)*.23;
        if(shot==0) {
            float foot=3.12/(12.9-2.25*t);
            if(p.y>foot){
                sampleUV=.5+float2(p.x+ripple,2*foot-p.y+ripple)*zoom/scale;
            }
        }
    }else c=sky(p,t*wind,shot,glow,px,sun);
    float4 layer=plate.sample(samp,sampleUV);
    float3 bloom=0;
    float border=0;
    for(int i=0;i<12;i++){
        float a=TAU*i/12;
        float2 dir=float2(cos(a),sin(a))/scale;
        if(i%3==0)border=max(border,plate.sample(samp,sampleUV+dir*.00135).a);
        float3 col=plate.sample(samp,sampleUV+dir*(.005+.004*(i%4))).rgb;
        bloom+=col*smoothstep(.69f,.94f,col.r)*smoothstep(.39f,.66f,col.g);
    }
    c=mix(c,float3(.065,.049,.142),.73*border);
    float3 painted=layer.rgb;
    if(shot==0 && p.y>3.12/(12.9-2.25*t)){
        painted*=float3(.6,.58,.81);
        layer.a*=.68;
        painted*=.68;
    }
    c=painted+c*(1-layer.a);
    c+=bloom*glow*(shot==2?.073:.019);
    if(shot==3) {
        float ring=0;
        for(int k=0;k<4;k++){
            float age=fract(t*1.35+k*.29);
            float2 pos=float2(.29*cos(k*4.),.226*sin(k*2.));
            float r=length(p-pos)-.235*age;
            ring+=(1-age)*smoothstep(0.f,.09f,age)*exp(-abs(r)*370)*(.52+.48*cos(r*550));
        }
        c+=float3(.65,.93,1)*ring*.88;
    }
    float2 flare=p-sun;
    if(shot!=3){
        c+=glow*float3(1,.47,.23)*(.13*exp(-length(flare)*5)+
             .086*exp(-abs(flare.y)*280-abs(flare.x)*3));
    }
    float3 flecks=motes(p,t,shot,wind,u.weather.y,glow,u.tracks.x,px);
    if(shot==0)c=mix(c,float3(1,.64,.74),saturate(flecks.r));
    else c+=flecks;
    c*=1-.35*dot(uv-.5,uv-.5);
    c+=.026*(hash2(float2(xy)+floor(t*144))-.5);
    dst.write(float4(saturate(c),1),xy);
}
