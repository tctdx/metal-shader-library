#include <metal_stdlib>
using namespace metal;
float aa(float);float hash(float2);
constant float tau=6.28318530718f;
float2 turn(float2 z,float a){return float2x2(cos(a),sin(a),-sin(a),cos(a))*z;}
float luma(float3 v){return dot(v,float3(.2126,.7152,.0722));}
float disc(float2 z,float r){return aa(length(z)-r);}
float ringMask(float2 z,float r,float w){return aa(abs(length(z)-r)-w);}
float stroke(float2 z,float2 a,float2 b,float w){
    float2 d=b-a; return aa(length(z-a-d*saturate(dot(z-a,d)/max(.001f,dot(d,d))))-w);
}
float noise2(float2 z){
    float2 id=floor(z),f=fract(z);f=f*f*(3-2*f);
    return mix(mix(hash(id),hash(id+float2(1,0)),f.x),mix(hash(id+float2(0,1)),hash(id+1),f.x),f.y);
}
float fbm(float2 z){
    float a=0,amp=.53;
    for(int k=0;k<4;k++){a+=amp*noise2(z);z=turn(z,.68f)*2.02+11.7;amp*=.5;}
    return a;
}
float easeOut(float v){return 1-pow(1-saturate(v),3.f);}
float spring(float v){return 1-exp(-8*v)*cos(14*v);}
float sweep(float v){return smoothstep(.05f,.82f,v);}
float3 screen(float3 a,float3 b){return 1-(1-a)*(1-b);}
float3 getRGB(texture2d<float,access::read> src,float2 v){
    float2 dim=float2(src.get_width(),src.get_height());
    float2 z=clamp(v*dim-.5f,0.f,dim-1.f);
    uint2 lo=uint2(z),hi=min(lo+1,uint2(dim)-1);
    float2 f=fract(z);
    return mix(mix(src.read(lo),src.read(uint2(hi.x,lo.y)),f.x),
               mix(src.read(uint2(lo.x,hi.y)),src.read(hi),f.x),f.y).rgb;
}
#define TAP(D) getRGB(src,uv+(D)/float2(1080,1920))
#define TYPE(P,W) glyph(atlas,rects[glyphID],P,float2(0),W)
#include <metal_stdlib>
using namespace metal;
float aa(float d){return 1.f-smoothstep(-1.f,1.f,d);}
float box(float2 p,float2 b,float r){float2 q=abs(p)-b+r;return length(max(q,0.f))+min(0.f,max(q.x,q.y))-r;}
float win(float a,float b,float t){float d=min(.12f,(b-a)*.35f);return smoothstep(a,a+d,t)*(1-smoothstep(b-d,b,t));}
float hash(float2 p){float3 q=fract(float3(p.xyx)*.1031f);q+=dot(q,q.yzx+33.33f);return fract((q.x+q.y)*q.z);}
float tri(float2 p,float2 a,float2 b,float2 c){
    float2 ab=b-a,bc=c-b,ca=a-c;
    return aa(max(max(dot(p-a,normalize(float2(ab.y,-ab.x))),dot(p-b,normalize(float2(bc.y,-bc.x)))),dot(p-c,normalize(float2(ca.y,-ca.x)))));
}
float glyph(texture2d<float> atlas,float4 r,float2 p,float2 center,float w) {
    if(w<=0)return 0;
    float2 uv=(p-center)/float2(w,w*r.w/r.z)+.5f;
    if(any(uv<0)||any(uv>1))return 0;
    constexpr sampler samp(coord::pixel,filter::linear,address::clamp_to_edge);
    return atlas.sample(samp,r.xy+uv*r.zw).r;
}
#define label(ID,X,Y,W,COLOR,ALPHA) {float opacity=(ALPHA); if(opacity>0)c=mix(c,COLOR,saturate(opacity)*glyph(atlas,rects[ID],p,float2(X,Y),W));}
kernel void motionLayer(texture2d<float,access::read> src [[texture(0)]],
    texture2d<float,access::write> dst [[texture(1)]],texture2d<float> atlas [[texture(2)]],
    constant float4 *rects [[buffer(0)]],constant float &t [[buffer(1)]],
    uint2 xy [[thread_position_in_grid]]) {
    if (xy.x >= dst.get_width() || xy.y >= dst.get_height()) return;
    float2 size=float2(dst.get_width(),dst.get_height());
    float2 uv=(float2(xy)+.5f)/size,p=uv*float2(1080,1920);
    float3 c=src.read(xy).rgb;
    // Map luminance through a soft toe and shoulder, then add 24 Hz grain.
    float v = luma(c * float3(1.13, 1, .72));
    c = mix(float3(.018, .021, .027), float3(1, .98, .939),
            smoothstep(.012f, .99f, v));
    c += (hash(floor(p * .57) + floor(t * 24)) - .5) * .045;
    dst.write(float4(saturate(c), 1.f), xy);
}
