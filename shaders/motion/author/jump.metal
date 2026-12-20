if(since>-.12 && until>0.){
 float press=smoothstep(-.12,.11,since)*smoothstep(0.,.16,until);
 float vel=easeOut((since+.1)*3.3);
 float2 old=p;
 float3 printed=mix(mix(signal,pulp,smoothstep(.35,.91,shade)),coal,saturate(.31*raster+.96*(1.-smoothstep(.13,.48,shade))));
 float mis=aa(abs(luma(TAP(float2(10.,-3.)))-.43)-.028)*.52;
 c=mix(c,printed+mis*signal,press);
 p=turn(p-float2(540,1310),.14-.03*vel)+float2(540,1310);
 float torn=1090.+noise2(p*.019)*14.+noise2(p*.172)*6.;
 c=mix(c,coal,press*aa(torn-p.y));
 c=mix(c,cream,aa(abs(torn-p.y)-5)*press);
 float yy=1240.+174.*(1.-vel);
 label(delay,513,yy+11,627,signal,press);
 label(delay,505,yy,627,pulp,press);
 label(later,584,1526,462,signal,press*vel);
 p=old;
}
