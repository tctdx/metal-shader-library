// Every impact adds a tile. The number of tiles comes from the transcript.
float arrive=smoothstep(reprise,reprise+.17,t);
float shift=272*smoothstep(reprise-.27,reprise+.11,t);
if(shift>0){
    uint row=min(src.get_height()-1,xy.y+uint(shift*size.y/1920.f));
    c=mix(src.read(uint2(xy.x,row)).rgb,ink,smoothstep(1480.f,1610.f,p.y));
}
float2 tileP=p-float2(540,1230);
float cell=446.f/cols;
float2 cellID=floor(tileP/cell+cols*.5f);
float ix=cellID.y*cols+cellID.x;
float inRange=all(cellID>=0)&&all(cellID<cols)&&ix<steps;
float build=smoothstep(0.f,.14f,t-reprise-.38*ix/steps);
float2 local=(fract(tileP/cell+cols*.5f)-.5f)*cell;
float tile=aa(box(local,float2(.45*cell*build),cell*.07))*inRange*build;
float3 coral=float3(1,.27,.10);
c=mix(c,ink,.74*arrive*smoothstep(750.f,1080.f,p.y));
c=mix(c,coral,tile*.91);
