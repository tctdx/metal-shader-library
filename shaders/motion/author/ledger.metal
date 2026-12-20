// A stack of engraved notes. The original picture becomes the intaglio portrait.
// Walk from the top of the fan. Stop once an opaque sheet covers the pixel.
if(t>start&&t<stop){
 float3 before=c;float2 old=p;
 float3 green=float3(.024,.217,.151),sage=float3(.756,.879,.695),rose=float3(.80,.133,.105);
 float3 white=float3(.999,.967,.843);
 float2 paperPos=p-float2(540,944);
 float fibre=.044*hash(floor(p*1.1))+.023*noise2(p*.39);
 c=green*(.46+.56*exp(-length(paperPos)*.00115))+fibre*.46;
 float2 field=turn(paperPos,.4);
 c+=.048*aa(abs(sin(field.x*.18+sin(field.y*.011)))-.15);
 float roundTrip=smoothstep(start+.4,drive+.26,t);
 float spread=sweepT;
 float fan=pow(spread,.75);
 float copies=units;
 float reveal=1.+(copies-1.)*spread;
 float rot=.08*sin(elapsed*2.7)-.14+.15*fan;
 float zoom=1.44-.43*roundTrip-.33*spread+.045*settle;
 float2 basis=turn(paperPos+float2(0,118.*fan+48.+780.*(1.-stageIn)-1590.*stageOut),-rot)/zoom;
 // Scale is fixed in bill coordinates. Curl varies with the sheet in flight.
 float castShadow=1.;
 for(int i=int(ceil(reveal))-1;i>=0;i--){
  float fi=float(i);

  float opening=i==0?1.:easeOut((reveal-fi)*1.25);
  float portion=fi/(copies-1.);
  float swing=(portion-.5)*1.44*fan;
  float2 z=turn(basis-float2(0,600),-swing)+float2(0,600.);
  z+=float2(0.,(1.-opening)*152.-(portion-.5)*430.*fan);
  z.y+=.000094*z.x*z.x*(1.-opening)+14.*sin(.007*z.x+portion+elapsed*2.)*(1.-opening);
  z.x/=.98+.00014*z.y;
  float dist=box(z,float2(417,219),6);
  float shadow=box(z-float2(14,32),float2(418,220),6);
  if(dist>0.){castShadow*=1.-.31*exp(-max(0.,shadow)*.024);continue;}
  float2 v=abs(z);
  float3 face=mix(white,sage,.48+.27*sin(z.x*.014+z.y*.006));
  float warp=sin(z.x*.025)*cos(z.y*.031);
  float waves=sin(z.x*.74+5.*sin(z.y*.03)+3.*warp)*sin(z.y*.63+3.*sin(z.x*.04));
  face=mix(face,green,.24*smoothstep(-.28,.97,waves));
  float margin=box(z,float2(395,198),3);
  float inside=box(z,float2(381,184),2);
  face=mix(face,green,aa(abs(margin)-2.4)+aa(abs(inside)-1.4));
  face=mix(face,green,.68*aa(abs(margin+7.)-4.)*step(0.,sin((z.x+z.y)*.45)));
  // Offset guilloche rosettes.
  float2 g=(v-float2(314,120))*float2(1.,1.16);
  float angle=atan2(g.y,g.x);
  float radius=length(g);
  float lobes=sin(angle*22.);
  float lace=aa(abs(sin(radius*.69+3.*lobes))-.18)*aa(radius-63.);
  face=mix(face,green,.65*lace);
  face=mix(face,green,aa(abs(radius-56.-4.*lobes)-1.4));
  face=mix(face,white,aa(radius-38.));
  face=mix(face,green,aa(abs(radius-36.)-1.6));
  float2 oval=(z-float2(91,5))*float2(1.22,1.);
  float medallion=length(oval);
  float phi=atan2(oval.y,oval.x);
  float ruffle=sin(phi*56.);
  face=mix(face,green,aa(medallion-152.-4.*ruffle));
  face=mix(face,white,aa(abs(medallion-144.-4.*ruffle)-1.25)+aa(abs(medallion-136.)-1.));
  if(medallion<130.){
   float2 port=oval*float2(.00213,.00112)+float2(.5,.46);
   float lum=luma(getRGB(src,port));
   float engrave=smoothstep(.35,.76,lum+.21*sin(1.7*oval.y+.0018*oval.x*oval.x));
   face=mix(green,white,engrave*.74+.26*lum);
  }
  float2 smallZ=z-float2(-140,6);
  float smallR=length(smallZ);
  face=mix(face,green,.68*aa(abs(smallR-114.-7.*cos(atan2(smallZ.y,smallZ.x)*36.))-2.));
  face=mix(face,white,.76*aa(smallR-106.));
  c=face; p=z;
  label(initial,-140,-10,105.,green,1.);
  label(minuteWord,-140,77,104.,green,1.);
  label(bank,0,-159,322.,green,1.);
  label(issued,-135,157,126.,rose,1.);

  // Face values in the four corners, always upright.
  p=z-sign(z)*float2(314,120);
  if(abs(p.x)<35. && abs(p.y)<34.){label(initial,0.,0.,31.,green,1.);}
  c+=.033*sin(z.x*.029+elapsed)+.128*exp(-abs(z.x-1020.+elapsed*615.)*.013);
  c-=fibre;
  break;
 }
 c*=max(.54,castShadow);
 p=old;
 float intro=1.-smoothstep(drive-.24,drive,t);
 label(manual,540,260,323.,mint,intro*stageIn);
 label(automatic,540,260,446.,cream,1.-intro);
 float sumIn=smoothstep(hit-.06,hit+.19,t);
 label(total,540,1462+68.*(1.-sumIn),635.,cream,sumIn);
 c=mix(before,c,stage);
}
