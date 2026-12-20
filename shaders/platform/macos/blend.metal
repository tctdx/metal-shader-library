#include <metal_stdlib>
using namespace metal;
// Coordinates start at the upper left. Both inputs are opaque, normalized RGB.
static inline float weight(int mode, float p, float x, float y,float aspect) {
    float dx=(x-.5f)*aspect,dy=y-.5f;
    float r2=(dx*dx+dy*dy)*4.f/(1.f+aspect*aspect);
    switch (mode) {
        case 1: return x >= 1-p;
        case 2: return x < p;
        case 3: return y >= 1-p;
        case 4: return y < p;
        case 5: return r2 <= p*p;
        case 6: return r2 >= (1-p)*(1-p);
        case 9: return (x+y)*.5f < p;
        case 10: return (2-x-y)*.5f < p;
        case 11: return x>=1-p*p*(3-2*p);
        case 12: return p*p*(3-2*p);
        default: return p;
    }
}
static inline float blendChannel(float a,float b,int mode,float t) {
    if(mode==7 || mode==8) {
        float mid=mode==8 ? 1.f : 0.f;
        return t<.5f ? a+(mid-a)*2*t : mid+(b-mid)*(2*t-1);
    }
    return a+(b-a)*t;
}

kernel void blendFrames(texture2d<float, access::read> a [[texture(0)]],
                      texture2d<float, access::read> b [[texture(1)]],
                      texture2d<float, access::write> dst [[texture(2)]],
                      constant int &mode [[buffer(0)]], constant float &p [[buffer(1)]],
                      uint2 xy [[thread_position_in_grid]]) {
    if (xy.x >= dst.get_width() || xy.y >= dst.get_height()) return;
    if (mode == 13) {
        // Seven shutters, staggered from the center. Add a blue glow
        // and a lime highlight only along the moving edge, keeping stationary detail crisp.
        float2 size=float2(dst.get_width(),dst.get_height());
        float2 uv=(float2(xy)+.5f)/size;
        float panel=floor(7.f*uv.x)-3.f;
        float phase=smoothstep(0.f,1.f,p);
        float edge=phase*1.45f-.09f-uv.y-.11f*uv.x-panel*panel*.018f;
        float glow=exp(-abs(edge)*42.f);
        uint2 q=uint2(clamp(float2(xy)+float2(0.f,glow*size.y*.05f),float2(0.f),size-1.f));
        float3 rgb=mix(a.read(xy).rgb,b.read(q).rgb,smoothstep(-.012f,.012f,edge));
        rgb+=float3(.28f,.42f,.9f)*glow + float3(.82f,1.f,.04f)*(1.f-smoothstep(.001f,.004f,abs(edge)));
        dst.write(float4(rgb,1.f),xy);
        return;
    }
    float t = weight(mode,p,(xy.x+.5f)/dst.get_width(),(xy.y+.5f)/dst.get_height(),float(dst.get_width())/dst.get_height());
    float4 l=a.read(xy), r=b.read(xy);
    dst.write(float4(blendChannel(l.r,r.r,mode,t),blendChannel(l.g,r.g,mode,t),
                     blendChannel(l.b,r.b,mode,t),1.f),xy);
}
