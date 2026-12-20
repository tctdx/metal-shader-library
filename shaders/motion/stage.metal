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
    const float3 lime=float3(.832,1,.20),paper=float3(.99,.99,.97),ink=float3(.022,.035,.075);
    // MOTION_BODY
    dst.write(float4(saturate(c),1.f),xy);
}
