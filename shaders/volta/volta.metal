#include <metal_stdlib>
using namespace metal;
#define OUT texture2d<float,access::write> dst [[texture(0)]]
#define sim u[0]
#define IN1 texture2d<float> src [[texture(1)]]
#define IN2 texture2d<float> aux [[texture(2)]]
#define CTX constant float4 *u [[buffer(0)]], uint2 id [[thread_position_in_grid]]
constexpr sampler lin(coord::pixel,filter::linear,address::clamp_to_edge);
constexpr sampler norm(coord::normalized,filter::linear,address::clamp_to_edge);
constant float2 X=float2(1,0),Y=float2(0,1);
float2 perp(float2 v){return float2(-v.y,v.x);}
float2 rot(float a){return float2(cos(a),sin(a));}
float sq(float2 p){return dot(p,p);}
float bell(float x){return exp(-x*x);}
float smooth(float l,float h,float x){return smoothstep(l,h,x);}
float window(float l,float h,float t){return smooth(l,l+.14,t)*(1.-smooth(h-.26,h,t));}
float hash(float2 p){float3 s=fract(p.xyx*float3(.1031,.103,.0973));s+=dot(s,s.yzx+33.33);return fract((s.x+s.y)*s.z);}
struct Source {float2 pos,dir; float radius,power;};
Source jet(float t,float side,constant float4 *u){
    int i=side<0.?5:7;
    if(u[i+1].z>0.)return {u[i].xy,u[i].zw,u[i+1].x,u[i+1].y};
    float f=t+.021*side;
    float phase=smooth(1.63,2.88,f);
    float R=.704-.593*smooth(-.2,2.20,f)+.279*smooth(2.12,3.8,f)-.254*smooth(4.0,6.14,f)
            +.322*smooth(6.23,7.66,f)-.463*smooth(7.74,9.79,f);
    float angle=.15*sin(f*3.13)+.18+phase*(.42+.98*(f-2.))+1.1*smooth(4.,6.,f)+2.1*smooth(7.88,9.77,f);
    float2 axis=rot(angle);
    float2 P=axis*R*side+float2(.024*sin(6.4*f),.021*cos(5.2*f));
    float lean=.13+.22*sin(f*5.7)+phase*(1.17+.54*sin(t*2.7))-.96*smooth(8.13,9.41,t);
    float2 D=side*rot(angle+3.141593-lean);
    float power=window(-.13,2.4,f)+window(2.41,6.49,f)*(.71+.24*cos(f*6.2))+window(6.83,9.86,f);
    P*=float2(u[1].w*0.5625,u[2].w);
    return {P,D,.024+.008*sin(t*3.5+side)+.013*bell((t-2.01)*4.),power};
}
kernel void erase(OUT,CTX){dst.write(float4(0),id);}
// Semi-Lagrangian midpoint backtrace. V.xy in grid cells per fixed step.
// Explicit viscosity and curl stored for the confinement force.
kernel void advect(OUT,IN1,CTX){
    float2 p=float2(id)+.5;
    float2 v=src.read(id).xy;
    float2 mid=src.sample(lin,p-.5*v).xy;
    float2 L=src.sample(lin,p-X).xy,R=src.sample(lin,p+X).xy;
    float2 U=src.sample(lin,p-Y).xy,D=src.sample(lin,p+Y).xy;
    float2 lap=L+R+U+D-4.*v;
    v=.998*src.sample(lin,p-mid).xy+u[1].x*lap;
    float curl=.5*(R.y-L.y-D.x+U.x);
    dst.write(float4(v,curl,0),id);
}
kernel void inject(OUT,IN1,CTX){
    float2 p=float2(id)+.5;
    float2 q=(p-.5*sim.zy)/sim.y;
    float t=sim.x,dt=sim.y/120.;
    float3 vc=src.read(id).xyz;
    float2 grad=float2(abs(src.sample(lin,p+X).z)-abs(src.sample(lin,p-X).z),
                       abs(src.sample(lin,p+Y).z)-abs(src.sample(lin,p-Y).z));
    float2 v=vc.xy-u[1].y*perp(grad)*vc.z/(length(grad)+.0001);
    for(int j=0;j<2;j++){
        Source s=jet(t,float(2*j-1),u);
        float2 delta=q-s.pos;
        float envelope=exp(-sq(delta)/(s.radius*s.radius*1.65));
        float2 target=dt*(s.dir*1.22+.26*perp(delta)/s.radius*sin(t*11.));
        v=mix(v,target,.36*s.power*envelope);
    }
    float r=length(q);
    float spin=window(2.6,6.22,t)*.012-window(6.68,8.36,t)*.008+window(8.48,10.36,t)*.016;
    v+=dt*perp(q)*u[1].z*spin*exp(-r*r*5.);
    float surge=bell((t-2.05)*12.)+.72*bell((t-6.28)*9.)+1.24*bell((t-9.78)*10.);
    v+=dt*float2(q.y,q.x)*surge*.29*exp(-r*r*27.);
    float2 edge=min(p,sim.zy-p);
    v*=smoothstep(float2(.5),float2(5.),edge);
    dst.write(float4(clamp(v,float2(-11.),float2(11.)),vc.z,0.),id);
}
// Compatible backward divergence and forward gradient. Walls have zero normal flux.
kernel void diverge(OUT,IN1,CTX){
    float2 v=src.read(id).xy;
    float2 lo=float2(id)+.5;
    float d=v.x+v.y-(id.x>0?src.sample(lin,lo-X).x:0.)-(id.y>0?src.sample(lin,lo-Y).y:0.);
    dst.write(float4(d),id);
}
kernel void jacobi(OUT,IN1,IN2,CTX){
    float2 p=float2(id)+.5;
    float sum=src.sample(lin,p+X).x+src.sample(lin,p-X).x+src.sample(lin,p+Y).x+src.sample(lin,p-Y).x;
    dst.write(float4(.25*(sum-aux.read(id).x)),id);
}
kernel void project(OUT,IN1,IN2,CTX){
    float2 p=float2(id)+.5;
    float2 delta=float2(aux.sample(lin,p+X).x,aux.sample(lin,p+Y).x)-aux.read(id).x;
    float4 v=src.read(id);
    v.xy-=delta;
    dst.write(v,id);
}
// Four advected tracers: two pigments, fluorescent dye and fine laminations.
// Compensate interpolation loss with a neighborhood-limited correction.
kernel void ink(OUT,IN1,IN2,CTX){
    float2 p=float2(id)+.5,q=(p-sim.zy)/sim.y*.5;
    float t=sim.x;
    float2 v=aux.sample(lin,p*.5).xy;
    float2 back=p-2.*aux.sample(lin,(p-v)*.5).xy;
    float4 dye=src.sample(lin,back);
    float2 b=floor(back-.5)+.5;
    float4 l=src.sample(lin,b),m=src.sample(lin,b+X),n=src.sample(lin,b+Y),o=src.sample(lin,b+X+Y);
    float4 lo=min(min(l,m),min(n,o)),hi=max(max(l,m),max(n,o));
    float2 f=fract(back-.5);
    float4 correction=.44*(f.x*(1.-f.x)*(2.*dye-src.sample(lin,back-X)-src.sample(lin,back+X))
                          +f.y*(1.-f.y)*(2.*dye-src.sample(lin,back-Y)-src.sample(lin,back+Y)));
    dye=clamp(dye+correction,lo,hi)*float4(.9966,.9966,.981,.997);
    for(int j=0;j<2;j++){
        Source s=jet(t,float(2*j-1),u);
        float2 delta=(q-s.pos)/s.radius;
        float r=length(delta);
        float lane=dot(delta,perp(s.dir));
        float pattern=.5+.5*cos(lane*13.+t*7.+1.78*sin(t*9.+lane*4.));
        float rim=bell(10.*(abs(lane)-.72));
        float density=(.28+.58*pattern+.42*rim)*exp(-r*r*.74);
        float4 inkColor=float4(j==0?density:0.,j==1?density:0.,(.04+rim)*exp(-r*r),pattern);
        dye=mix(dye,inkColor,min(1.f,s.power*.77*exp(-sq(delta)*.57)));
    }
    dst.write(dye,id);
}

// Optical pass. Estimate relief from adjacent pigment levels.
float heightField(float4 d){return d.x+d.y+.24*d.z+.09*d.w;}
kernel void develop(OUT,IN1,IN2,CTX){
    float2 p=float2(id)+.5;
    float t=sim.x;
    float4 d=src.read(id);
    float density=d.x+d.y;
    float h=heightField(d);
    float scale=sim.y/480.;
    float2 g=float2(heightField(src.sample(lin,p+X*scale))-heightField(src.sample(lin,p-X*scale)),
                    heightField(src.sample(lin,p+Y*scale))-heightField(src.sample(lin,p-Y*scale)));
    float3 N=normalize(float3(4.*g,1.));
    float spec=pow(saturate(dot(N,normalize(float3(-.6,-.48,.61)))),13.);
    float edge=length(g);
    float luminous=pow(saturate(1.-N.z),2.);
    float activity=abs(aux.sample(lin,p*.5).z);
    float3 cold=mix(float3(.041,.003,.68),float3(.006,.97,1.65),smooth(.028,.32,d.x+.14*d.w));
    float3 hot=mix(float3(.92,.001,.23),float3(1.5,.4,.018),smooth(.07,.38,d.y+.18*d.w));
    if(u[3].w>0.){
        cold=u[3].rgb*(.44+1.36*smooth(.028,.32,d.x+.14*d.w));
        hot=u[4].rgb*(.44+1.36*smooth(.07,.38,d.y+.18*d.w));
    }
    float3 pigment=(cold*d.x+hot*d.y)/(.001+density);
    float lines=pow(.5+.5*cos(d.w*32.+11.*h+t*1.72),9.);
    float3 c=pigment*(.078+1.25*density*density+.14*lines+.51*edge+1.9*d.z);
    c+=mix(pigment,float3(1.),.38)*(luminous*1.8+spec*.85+.8*d.z);
    c+=float3(.34,.21,1.)*min(.51,activity)*d.w;
    // Ionized lamellae follow the tracer field through every eddy.
    float3 arc=mix(float3(.043,.47,1.52),float3(1.68,.37,.017),d.y/(density+.001));
    if(u[3].w>0.)arc=mix(u[3].rgb,u[4].rgb,d.y/(density+.001))*1.56;
    float filament=pow(.5+.5*cos(64.*h+9.*d.w-3.1*t),18.);
    float contour=bell((h-.185-.024*sin(t*4.))*155.)+.5*bell((h-.34)*131.);
    float shear=smooth(.008,.24,edge);
    c*=1.02;
    c+=arc*(.26*filament*sqrt(saturate(h*3.))+.39*shear+1.38*contour);
    c+=pigment*edge*4.1+spec*1.6;
    float interface=exp(-abs(d.x-d.y)*81.)*smooth(.02,.21,density);
    c+=float3(.67,.47,1.2)*interface*2.;
    c*=smooth(.001,.106,density);
    c+=mix(arc,float3(1.),.12)*bell((density-.057)*308.)*.31;
    dst.write(float4(c,1),id);
}
kernel void halo(OUT,IN1,CTX){
    float2 uv=(float2(id)+.5)/sim.zy;
    float2 dir=(sim.w==0?X:Y)/sim.zy*sim.y*.003;
    float3 col=0.;float sum=0.;
    for(int j=-12;j<=12;j++){
        float f=float(j);
        float k=exp(-f*f*.024);
        col+=k*src.sample(norm,uv+dir*f).rgb;
        sum+=k;
    }
    dst.write(float4(col/sum,1),id);
}
float n1(float a){
    float i=floor(a),u=fract(a);
    return mix(hash(float2(i,16.)),hash(float2(i+1.,16.)),u*u*(3.-2.*u))-.5;
}
float plasma(float2 xy,float seed,float t){
    float d=xy.y, u=xy.x+.5;
    float k=13.+floor(19.*t)+seed;
    float n=.25*n1(5.*u+k*3.)+.11*n1(18.*u-11.*k)+.057*n1(u*61.+k)
           +.028*n1(u*135.+31.*k)+.013*n1(u*333.-k);
    float h=abs(d-n*4.*u*(1.-u));
    return step(0.,u)*step(u,1.)*(2.*exp(-h*460.)+.48*exp(-h*120.)+.11*exp(-h*24.));
}
float voltaZoom(float t){
    float pulse=bell((t-2.05)*7.)+.6*bell((t-6.28)*6.)+1.5*bell((t-9.78)*7.);
    return 1.01+.026*smooth(0.,2.08,t)+.028*smooth(4.,6.,t)+.07*pulse+.19*smooth(8.,11.9,t);
}
kernel void printFilm(OUT,IN1,IN2,texture2d<float> dye [[texture(3)]],CTX){
    float2 dims=float2(dst.get_width(),dst.get_height());
    float2 uv=(float2(id)+.5)/dims;
    if(dims.y>dims.x)uv=float2(uv.y,1.-uv.x);
    float2 q=(uv-.5)*float2(u[1].w,u[2].w);
    float t=sim.x;
    float pulse=bell((t-2.05)*7.)+.6*bell((t-6.28)*6.)+1.5*bell((t-9.78)*7.);
    float zoom=voltaZoom(t);
    if(u[6].z+u[8].z>0.)zoom=1.;
    float2 st=.5+q*float2(.5625,1.)/zoom;
    float3 c=src.sample(norm,st).rgb;
    float3 glow=aux.sample(norm,st).rgb;
    c+=u[2].x*glow*(.44+.69*pulse);
    float2 P=q/zoom;
    Source L=jet(t,-1.,u),R=jet(t,1.,u);
    float2 sep=R.pos-L.pos;
    float2 mid=P-(L.pos+R.pos)*.5;
    float2 wire=float2(dot(mid,sep),dot(mid,perp(sep)))/max(.001,sq(sep));
    float discharge=bell((t-1.22)*3.6)+bell((t-2.12)*6.)+.45*bell((t-4.25)*6.)+.61*bell((t-5.86)*4.)+bell((t-6.24)*10.)+1.2*bell((t-9.17)*4.);
    float amps=plasma(wire,1.,t)+.56*plasma(wire,7.,t)+.32*plasma(wire,4.,t);
    c+=float3(.52,.38,1.45)*amps*discharge*u[2].y*saturate(min(L.power,R.power)*3.);
    // A compact ion spray travels away from each impulse. Trace each
    // annular sector separately to keep the particle count off the CPU.
    for(int j=0;j<3;j++){
        float age=t-(j==0?2.04:(j==1?6.22:9.75));
        if(age>0. && age<1.6){
            float radius=length(P);
            float theta=atan2(P.y,P.x)+age*.31;
            for(int k=0;k<4;k++){
                float sector=theta*54.+k*.25;
                float2 key=float2(floor(sector),float(k+5*j));
                float amount=hash(key+12.);
                float speed=.28+1.85*hash(key+3.);
                float travel=speed*(1.-exp(-age*1.6))*.68;
                float dx=abs(fract(sector)-.12-.76*hash(key+5.))*radius/54.;
                float dr=radius-travel;
                float streak=exp(-dx*1760.-abs(dr)*(dr>0.?720.:66.+age*157.));
                float3 color=mix(float3(.16,.62,1.3),float3(1.7,.6,.18),hash(key));
                c+=u[2].z*color*streak*step(.61,amount)*exp(-age*1.8)*smooth(.03,.085,radius)*2.1;
            }
        }
    }
    // Suspended dust in the unlit parts of the tank.
    float2 drift=(P+.014*float2(sin(t*.83+P.y*5.),cos(t+P.x*6.)))*32.;
    float dust=hash(floor(drift));
    float speck=length(fract(drift)-.5);
    c+=u[2].z*float3(.24,.57,1.1)*step(.89,dust)*(.63+.36*sin(t*3.+dust*200.))*exp(-speck*48.);

    for(int j=0;j<2;j++){
        Source s=j==0?L:R;
        float2 delta=P-s.pos;
        float3 col=j==0?float3(.21,.72,1.3):float3(1.4,.51,.11);
        if(u[3].w>0.)col=u[3+j].rgb*1.35;
        c+=col*s.power*(.92*exp(-length(delta)*38.)+.35*exp(-abs(delta.y)*673.-abs(delta.x)*8.));
    }
    c+=float3(.001,.002,.006)*exp(-dot(q,q)*4.);
    c+=float3(.59,.83,1.)*pulse*exp(-length(q)*8.);
    // The last pressure kick lights up an expanding shock front.
    float wave=length(q)-max(0.,t-9.75)*1.17;
    c+=float3(.41,.69,1.1)*window(9.68,10.43,t)*(.56*exp(-abs(wave)*153.)+.29*exp(-abs(wave)*21.));
    c*=1.-.78*smooth(.37,1.,length(q));
    c=1.-exp(-c*1.26);
    float maxC=max(max(c.x,c.y),c.z);
    c=pow(saturate(c),float3(.60));
    c*=.81+.19*smooth(.0,.47,maxC);
    c+=.045*pow(maxC,4.);
    c+=.019*(hash(float2(id)+floor(t*60.))-.5);
    c*=smooth(0.,.27,t)*(1.-smooth(11.25,12.,t));
    dst.write(float4(c,1.),id);
}
