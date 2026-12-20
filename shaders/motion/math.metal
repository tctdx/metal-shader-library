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
