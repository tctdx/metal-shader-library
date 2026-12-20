if(age>-.05){
 float2 old=p;
 float punch=easeOut((age+.05)*11.);
 float2 z=turn(p-float2(505,1309),.12)/(1.+.72*(1.-punch));
 float r=length(z*float2(.46,1.));
 float noise=hash(floor(z*.48));
 float2 b=z*float2(.46,1.);
 float a=atan2(b.y,b.x);
 float edge=r-172.-6.*sin(a*52.);
 float3 red=float3(.902,.169,.128);
 float3 gold=float3(1.,.818,.46);
 float fleck=smoothstep(.01,.14,noise);
 c=mix(c,red-.20*noise,aa(edge)*punch);
 c=mix(c,gold,aa(abs(r-158.)-2.)*fleck*punch);
 c=mix(c,gold,aa(abs(r-147.)-4.)*step(.27,fract(a*17.))*fleck*punch);
 p=z;
 label(mult,0,0,503.,cream,punch*fleck);
 p=old;
}
