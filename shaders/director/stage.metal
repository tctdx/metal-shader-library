// Work in short-side points. Movement accelerates into a hold before the landing.
float2 dim=1080.*size/min(size.x,size.y);
float2 z=(uv-.5)*dim;
float3 raw=c;
float age=t-dropAt;
float slam=step(0.,age)*exp(-6.*max(0.f,age));
float build=smoothstep(-min(3.f,dropAt),-.28,age)*(1.-step(0.,age));
float still=smoothstep(-.4,-.23,age)*(1.-step(0.,age));
float intro=exp(-6.*t);
float punch=hit*(1.-still)*(.7+.3*build);
float3 warm=float3(1.,.34,.105);
float3 frost=float3(.71,.95,1.);
float3 ivory=float3(1.,.964,.86);
float3 black=float3(.025,.022,.035);
float3 dye=edition==0?float3(.88,1.,.055):(edition==1?warm:frost);
float2 center=float2(.5,.46);
float zoom=1.+(.05+.035*edition)*intro+.11*slam+.035*punch;
if(mood==0)zoom+=.025*sin(4.*t)+.026;
if(mood==1)zoom+=build*.145;
if(mood==2)zoom+=.205*step(0.,age)*(1.-smoothstep(.38,1.25,age));
if(protect)zoom=min(1.035f,zoom);
float2 scene=turn((uv-center)*dim,.028*hand*punch*(1.-float(protect)))/dim/zoom+center;
float2 displace=float2(.014*hand,.002)*(punch+.5*slam);
float3 live=getRGB(src,scene);
if(punch+slam>.04){
  live.r=getRGB(src,scene+displace).r;
  live.b=getRGB(src,scene-displace).b;
}
c=live;
float gray=luma(live);
float grain=(hash(floor(uv*size)+floor(t*24.))-.5);
if(mood==0){
 // A moving three-strip print. The centre follows the performer, the outer
 // panels pull in opposite directions and collapse into the master on the hit.
 float distanceToDrop=abs(age+.9);
 float split=(1.-smoothstep(.41,.89,distanceToDrop))*(1.-still);
 if(edition==1)split=max(split,win(.22,min(1.52f,runtime),t));
 if(edition==2)split=max(split,.86*win(.28*runtime,.43*runtime,t));
 float side=sign(z.x);
 float edge=abs(z.x)-dim.x*(.52-.31*split);
 if(edge>-10.){
   float2 printUV=scene;
   printUV.x=.5+(z.x-side*dim.x*(.54-.18*split))/dim.x*1.6;
   printUV.y+=side*.055*sin(t*4.);
   float3 copyInk=getRGB(src,printUV);
   float lum=luma(copyInk);
   float dots=sin((z.x+z.y)*.54)*sin((z.y-z.x)*.54);
   float3 plate=mix(black,side<0.?dye:ivory,smoothstep(.15,.77,lum+.077*dots));
   c=mix(c,plate,smoothstep(-2.,1.,edge));
   c=mix(c,black,aa(abs(edge)-4.));
 }
 c=mix(c,mix(black,dye,smoothstep(.085,.9,gray)),.34*punch);
 c+=.11*slam;
}else if(mood==1){
 // Tilted scanner with a narrow in-focus band. Two shutters part at the reveal.
 float2 axis=turn(z,.085);
 float scanY=(fract((t+.2)*.53)*1.5-.75)*dim.y;
 float scan=abs(axis.y-scanY);
 float3 blue=mix(float3(.003,.018,.06),float3(.54,.91,1.),smoothstep(.06,.92,gray));
 float zone=1.-smoothstep(80.,128.,scan);
 c=mix(c,blue,(.26+.54*build)*(1.-zone)*(1.-smoothstep(-.05,.08,age)));
 c+=frost*(.35*exp(-scan*.038)+.43*aa(scan-1.6))*(1.-smoothstep(-.1,.04,age));
 float aperture=dim.y*(.63-.48*build-.105*still);
 if(age>=0.) aperture=dim.y*(.045+.61*easeOut(age*2.35));
 float edge=abs(axis.y)-aperture;
 float3 under=mix(black,blue,.18)+.022*grain;
 c=mix(c,under,aa(-edge));
 c+=frost*.61*exp(-abs(edge)*.09);
 float tick=abs(fract((axis.x+12.)/24.)-.5)*24.;
 c+=frost*.64*aa(tick-1.)*aa(abs(edge-12.)-5.)*build;
 c+=warm*.32*slam;
}else{
 // Comedy beat: pull the colour out, hold, then punch in.
 c=mix(c,mix(black,ivory,gray),build*.91);
 float outLine=abs(box(z,dim*(.499-.055*still),10.));
 c=mix(c,ivory,aa(outLine-4.)*still);
 // Ink rays grow outwards from the subject, leaving the central face clear.
 float2 ray=z/float2(1.,1.4);
 float angle=atan2(ray.y,ray.x);
 float sector=floor(angle*16.);
 float jitter=hash(float2(sector,34.));
 float width=.08+.2*jitter;
 float falloff=smoothstep(258.,593.,length(ray)-87.*jitter);
 float brush=aa((abs(fract(angle*16.)-.5)-width)*22.)*falloff;
 float burst=step(0.,age)*(1.-smoothstep(.19,.62,age));
 float3 inkRay=mix(ivory,warm,step(.75,jitter));
 c=mix(c,inkRay,brush*burst*.93);
 c+=warm*.12*slam;
}
float vignette=smoothstep(.25,.78,length(uv-.5));
c=c*(1.-vignette*.23)+grain*.031;
if(protect)c=mix(c,raw,smoothstep(.58,.68,uv.y));
