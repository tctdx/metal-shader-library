// Aether shares Volta's coordinates and fixed 120 Hz clock. Particle state
// is (position, velocity) in tank units. Age is derived from the tick and id.
uint aeMix(uint n){
    n^=n>>16; n*=0x7feb352du; n^=n>>15; n*=0x846ca68bu; return n^(n>>16);
}
float aeRand(uint n){return float(aeMix(n)>>8)*0.000000059604645;}
uint aePeriod(uint seed,float life){return max(2u,uint(120.*life*(.61+.56*aeRand(seed+29u))));}
kernel void aeStep(device float4 *state [[buffer(1)]],constant float4 *u [[buffer(0)]],
                   texture2d<float> flow [[texture(0)]],uint i [[thread_position_in_grid]]){
    uint tick=uint(u[14].x),seed=aeMix(i^aeMix(uint(u[9].y)));
    uint period=aePeriod(seed,u[9].w);
    uint clock=tick+uint(aeRand(seed+15u)*period);
    float t=sim.x,polarity=(i&1u)?1.:-1.;
    float2 center=u[13].xy;
    float shortSide=u[2].w;
    float4 body=tick==0u?float4(0.):state[i];
    float2 p=body.xy,v=body.zw;
    if(tick==0u || clock%period==0u || any(abs(p)>float2(1.09,.68))){
        uint k=seed+aeMix(clock/period);
        float a=aeRand(k+1u), b=aeRand(k+2u), d=aeRand(k+3u);
        float2 ray=rot(a*6.2831853);
        float spread=sqrt(b);
        int emitter=int(u[9].z);
        if(emitter==1){
            Source s=jet(t,polarity,u);
            p=s.pos+ray*spread*s.radius*(.65+1.67*d);
            v=s.dir*s.power*(.46+.47*b)+.17*ray;
        }else if(emitter==2){
            float x=(a-.5)*u[1].w;
            float wave=.16*sin(4.7*x+1.36*t)+.06*cos(8.*x-1.6*t);
            p=float2(x,(wave+polarity*(.045+.15*b*b)+.012*(d-.5))*shortSide);
            v=float2(.15*polarity,.08*sin(4.*x+t));
        }else{
            // Interleaved bands on an inclined, breathing ring.
            float lane=floor(d*11.)/10.;
            float phase=t*1.39+lane*.43+polarity*1.32;
            float radial=.295+.067*polarity+.049*sin(3.*a*6.2831853+phase)+.046*(lane-.5)+.002*(b-.5);
            float2 plane=float2(ray.x,ray.y*(.52+.33*cos(t*.85))+.28*sin(2.*a*6.2831853+phase));
            float2 basis=rot(.37*sin(.74*t)-.31+polarity*.58);
            p=center+shortSide*radial*(basis*plane.x+perp(basis)*plane.y);
            v=perp(ray)*(.23+.35*lane)*u[13].z+.033*(b-.5)*ray;
            if((i&31u)==0u)p=ray*spread*.91;
        }
    }
    float2 delta=p-center;
    float radius=length(delta);
    float2 radial=delta/(radius+.012);
    float phase=aeRand(seed+7u);
    float band=u[9].z==0.?polarity:0.;
    float2 field=perp(delta)*u[13].z*(.36+.056*phase+.118*band)/(.084+radius);
    field-=radial*u[13].w*(radius-.093)*.95;
    field+=radial*band*.068;
    float2 w=sin(p.yx*float2(7.6,6.1)+float2(t*1.37,-t*1.72)+band*1.3+2.7*sin(p*9.+t*.73));
    field+=float2(1,-1)*w*u[12].w*(.19+.051*phase);
    float follow=u[10].x;
    if(follow>0.){
        // Volta stores cells per step. Convert to tank units per second.
        float2 cell=p*sim.y+.5*sim.zy;
        float2 stream=flow.sample(lin,cell).xy;
        float2 wind=flow.sample(lin,cell+.5*stream).xy*(120./sim.y);
        field=mix(field,wind,follow);
    }
    v=mix(v,field,.033+follow*(.36+.56*phase));
    v+=radial*(.022+.028*phase)*u[11].w*(1.-.6*follow);
    p+=v*(1./120.);
    state[i]=float4(p,v);
}

// Two energy channels accumulated in fixed point: concurrent splats commute.
kernel void aeClear(device atomic_uint *bins [[buffer(2)]],uint i [[thread_position_in_grid]]){
    atomic_store_explicit(bins+i,0u,memory_order_relaxed);
}
void aeAdd(device atomic_uint *bins,uint slot,float value){
    uint n=uint(value+.5);
    if(n>0)atomic_fetch_add_explicit(bins+slot,n,memory_order_relaxed);
}
kernel void aeScatter(device const float4 *state [[buffer(1)]],device atomic_uint *bins [[buffer(2)]],
                    constant float4 *u [[buffer(0)]],uint i [[thread_position_in_grid]]){
    uint seed=aeMix(i^aeMix(uint(u[9].y)));
    uint period=aePeriod(seed,u[9].w);
    float age=float((uint(u[14].x)+uint(aeRand(seed+15u)*period))%period)/float(period);
    float4 s=state[i];
    float2 size=u[14].zw;
    float2 scale=1./float2(u[1].w,u[2].w);
    if(u[10].w>=0. && u[6].z+u[8].z==0.)scale*=voltaZoom(sim.x);
    float2 pos=s.xy*scale, velocity=s.zw*scale;
    if(u[14].y>0.){pos=float2(-pos.y,pos.x);velocity=float2(-velocity.y,velocity.x);}
    pos=(pos+.5)*size-.5;
    float energy=aeRand(seed+43u);
    float light=(.22+1.08*energy*energy+14.*pow(energy,80.))*
                (.25+.75*smooth(.0,.08,age))*(1.-smooth(.78,1.,age));
    float2 travel=velocity*size*u[10].z*.015;
    int steps=clamp(int(ceil(length(travel))),1,9);
    float gain=light*192./float(steps);
    for(int k=0;k<steps;k++){
        float f=(float(k)+.5)/float(steps);
        float2 point=pos+travel*(.5-f);
        if(any(point<0.) || any(point>=size-1.))continue;
        float2 sub=fract(point);
        uint stride=uint(size.x)*2u;
        uint bin=uint(point.y)*stride+2u*uint(point.x)+(i&1u);
        float a=gain*(1.55-1.10*f);
        aeAdd(bins,bin,a*(1.-sub.x)*(1.-sub.y));
        aeAdd(bins,bin+2u,a*sub.x*(1.-sub.y));
        aeAdd(bins,bin+stride,a*(1.-sub.x)*sub.y);
        aeAdd(bins,bin+stride+2u,a*sub.x*sub.y);
    }
}
kernel void aeLight(OUT,device const uint2 *bins [[buffer(2)]],CTX){
    float2 size=u[14].zw;
    float2 density=float2(bins[id.x+id.y*uint(size.x)])/192.;
    float gain=(u[9].z==1.?.054:.104)*pow(size.x*size.y/u[9].x,.82)*u[10].y;
    density*=gain*(1.+.44*u[11].w);
    float3 cold=pow(u[11].rgb,float3(2.2)),hot=pow(u[12].rgb,float3(2.2));
    float3 rgb=density.x*cold+density.y*hot;
    rgb+=.088*pow(max(rgb.x,max(rgb.y,rgb.z)),1.28);
    dst.write(float4(min(rgb,float3(24.)),1.),id);
}
kernel void aeBlur(OUT,IN1,CTX){
    float2 uv=(float2(id)+.5)/float2(dst.get_width(),dst.get_height());
    float2 dir=(sim.w==0.?X:Y)*min(u[14].z,u[14].w)*.00165/u[14].zw;
    float3 sum=0.;
    float weight=0.;
    for(int j=-9;j<=9;j++){
        float f=float(j),k=exp(-f*f*.068);
        sum+=src.sample(norm,uv+dir*f).rgb*k;
        weight+=k;
    }
    dst.write(float4(sum/weight,1.),id);
}
kernel void aeFinish(OUT,IN1,IN2,texture2d<float> film [[texture(3)]],CTX){
    float2 uv=(float2(id)+.5)/u[14].zw;
    float3 star=src.read(id).rgb;
    float3 haze=aux.sample(norm,uv).rgb;
    float fade=smooth(0.,.39,sim.x)*(1.-smooth(11.1,12.,sim.x));
    float3 base=float3(.012,.017,.041)*fade;
    if(u[10].w>0.)base+=film.read(id).rgb*u[10].w;
    float3 c=star+.56*haze;
    c=pow(1.-exp(-c),float3(.58));
    c*=fade*(1.-.65*smooth(.4,.74,length(uv-.5)));
    c=1.-(1.-saturate(base))*(1.-saturate(c));
    dst.write(float4(c,1.),id);
}
