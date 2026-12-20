// A glazed enamel watch, machined bezel, recessed wheels, drums and escapement.
// Work in the inclined dial plane. Each bridge and hand has a different depth.
if(t>start && t<stop){
 float3 before=c;
 float2 old=p;
 float flight=easeOut(elapsed*.95), wind=smoothstep(drive-.24,hit,t);
 float motion=1.-flight+wind*.21;
 float scale=.876+1.16*(1.-flight)+.045*sin(elapsed*1.6)+.44*stageOut;
 float2 pan=float2(155.*(1.-flight)-40.*wind,155.*(1.-flight)+32.*wind);
 float2 scene=p-float2(540,818);
 float tiltx=.49*motion-.12;
 float2 q=turn(scene,-.14*(1.-flight)+.06*wind);
 q/=float2(1.,cos(tiltx))*(scale+q.y*sin(tiltx)/2100.);
 q+=pan;
 float a=atan2(q.x,-q.y),r=length(q);
 float3 brass=float3(1.,.666,.341), steel=float3(.638,.796,.898), blue=float3(.047,.137,.183);
 float3 pearl=float3(.99,.922,.754);
 float3 orange=float3(1.,.284,.073);
 float3 dark=float3(.012,.026,.041);
 float brush=hash(float2(floor(r*1.7),floor(a*14.)));
 float glint=pow(abs(cos(a-.94+.53*wind)),16.)+.63*pow(abs(cos(a+.01-.22*flight)),42.);
 float3 sheen=brass*(.45+.25*cos(a*3.+t)+.19*brush+glint)+.346*glint;
 float3 edge=steel*(.23+.065*brush+.43*abs(sin(a+.4))+.39*glint);
 c=dark+.023*noise2(p*.003);
 float rim=493.;
 if(r<rim+71.){
   c=edge*(.24+.38*pow(abs(cos(128.*a)),4.));
   if(r<rim+54.)c=sheen*(.44+.5*cos((r-rim)*.13)+.03*brush);
   if(r<rim+44.)c=edge*(.64+.32*sin(r*.29));
   if(r<rim+21.)c=dark;
   if(r<rim+17.)c=sheen;
   if(r<rim+12.)c=dark;
   if(r<rim+6.)c=edge;
 }
 float second=minutes+(hrs*60.-minutes)*sweepT;
 if(r<rim){
   float sun=.4+.53*pow(abs(sin(a+wind*.73)),5.)+.093*hash(float2(floor(a*815.),.5));
   c=dark+blue*(sun+.06*sin(r*.93));
   c*=.98-.68*exp(-abs(r-rim)*.07);
   float minor=abs(fract(a/tau*300.+.5)-.5)*9.85;
   float major=abs(fract(a/tau*60.+.5)-.5)*48.9;
   float baton=abs(fract(a/tau*12.+.5)-.5)*228.;
   c=mix(c,steel*.64,aa(minor-.75)*aa(abs(r-475.)-5.));
   c=mix(c,pearl,aa(major-1.6)*aa(abs(r-462.)-10.));
   c=mix(c,sheen,aa(box(float2(baton,r-445.),float2(7.5,26),2.)));
   c=mix(c,pearl,aa(box(float2(baton,r-448.),float2(3.2,17),1.)));
   c=mix(c,brass*.63,ringMask(q,483.,1.)+ringMask(q,420.,.9));
   float n=round(a*12./tau);
   float2 point=float2(sin(n*tau/12.),-cos(n*tau/12.))*379.;
   p=q;
   int numeral=(int(n)+12)%12;
   numeral=numeral==0?12:numeral;
   if(numeral>=10){label(digits+1,point.x-14.,point.y,20.,pearl,1.);}
   int g=digits+numeral%10;
   label(g,point.x+(numeral>=10?13.:0.),point.y,52.*rects[g].z/rects[g].w,pearl,1.);
   if(r<329.){
    c=mix(c,dark,.72)+blue*.08*cos(r*1.5);
    float2 par=q-float2(0.,25.);
    // Interlocking gears visible behind the counter windows.
    if(r<291.){
     for(int i=0;i<5;i++){
      float2 gc=i==0?float2(-169,88):i==1?float2(115,132):i==2?float2(182,-86):i==3?float2(-123,-155):float2(-22,163);
      float rr=i==0?121.:i==1?112.:i==2?102.:i==3?114.:80.;
      float2 z=par-gc+float2(4.,15.*tiltx);
      float rad=length(z),teeth=round(rr*.245);
      float angle=atan2(z.y,z.x)+(i%2==0?1.:-1.)*(second*.081+elapsed*.37)*100./rr;
      float tooth=smoothstep(-.53,.39,cos(angle*teeth));
      float dist=rad-rr-9.*tooth;
      float spoke=abs(sin(angle*3.))*rad*.34;
      float hole=min(min(rr-17.-rad,rad-27.),spoke-4.);
      float sdf=max(dist,hole);
      float3 body=i%2==0?brass:steel;
      float light=.25+pow(abs(cos(angle-.92)),7.)*.6;
      c*=1.-.56*aa(sdf-10.);
      c=mix(c,body*(light+.13*brush),aa(sdf));
      c=mix(c,body*1.4,aa(abs(sdf)-1.4));
      c=mix(c,dark,aa(rad-17.));
      c=mix(c,body*1.14,aa(rad-9.));
      c=mix(c,orange,aa(rad-5.));
     }
    }
    c*=.66;
    c=mix(c,sheen,ringMask(q,292.,3.));
    c=mix(c,steel*.72,ringMask(q,326.,1.));
    c=mix(c,blue,ringMask(q,315.,1.));
   }
   label(timing,0,-253,254,cream,.86);
   float angle=second*tau/60.;
   float2 hand=turn(q,-angle);
   c=mix(c,dark,.7*aa(box(hand-float2(6,-150),float2(8,276),7)));
   c=mix(c,orange,aa(box(hand-float2(0,-150),float2(3,288),2)));
   c=mix(c,orange,aa(box(hand-float2(0,125),float2(11,37),6)));
   // Three mechanical rollers with a short carry on the higher digits.
   float2 window=q-float2(0,-30);
   float wd=box(window,float2(236.,110.),19.);
   c*=1.-.66*aa(wd-15.);
   c=mix(c,sheen,aa(wd-8.));
   c=mix(c,coal*.29,aa(wd));
   if(wd<0.){
    for(int k=0;k<3;k++){
     float divisor=k==0?100.:k==1?10.:1.;
     float pos=second/divisor;
     float f=smoothstep(1.-1./divisor,1.,fract(pos));
     float2 slot=window-float2(float(k-1)*151.,0);
     if(abs(slot.x)<71. && abs(slot.y)<101.){
      float y=slot.y/102.;
      float v=.99-.63*y*y;
      c=pearl*v+.015*filmGrain;
      p=float2(slot.x,slot.y*(1.+.11*y*y));
      int top=digits+(int(pos)%10),bottom=digits+((int(pos)+1)%10);
      label(top,0,-211.*f,152.*rects[top].z/rects[top].w,dark,1.);
      label(bottom,0,211.*(1.-f),152.*rects[bottom].z/rects[bottom].w,dark,1.);
      c*=1.-.33*aa(abs(slot.y)-1.15);
     }
    }
   }
   p=q;
   c=mix(c,dark,aa(box(q-float2(0,137),float2(78,36),18)));
   label(smallUnit,0,135,97.,pearl,.97);
   c+=float3(.31,.44,.49)*pow(saturate(1.-abs(q.x+.52*q.y+920.-1850.*flight)/240.),3.)*.52;
   c+=float3(.29,.38,.43)*pow(saturate(r/492.),8.)*pow(abs(sin(a+.6)),5.);
 }
 p=old;
 float d=exp(-abs(r-525.)*.020);
 c+=.16*glint*brass*d;
 c*=1.-.65*smoothstep(450.,960.,length(scene));
 float dock=win(start+.57,drive+.03,t);
 label(manual,540,229,300.,brass,dock);
 label(automatic,540,229,446.,brass,win(drive,hit,t));
 float finalBeat=smoothstep(hit-.09,hit+.17,t);
 c=mix(c,dark,.95*finalBeat*smoothstep(1240.,1510.,p.y));
 label(amount,452,1481+54*(1.-finalBeat),162.,cream,finalBeat);
 label(bigUnit,644,1524+54*(1.-finalBeat),113.,brass,finalBeat);
 c=mix(before,c,stage);
}
