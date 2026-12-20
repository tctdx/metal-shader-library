// Optical size is constrained by actual atlas bounds, including wide glyphs.
float hold=min(runtime*.48,edition==0?1.38f:1.88f);
if(t<hold){
 float u=t/hold;
 float outT=smoothstep(.77,1.,u);
 float pop=1.+.13*exp(-6.*u)*sin(20.*u+.9);
 float w=min(.79*dim.x,rects[cover].z*min(171.f,dim.y*.14)/rects[cover].w);
 float h=w*rects[cover].w/rects[cover].z;
 float2 old=p;
 p=turn(z-float2(0.,dim.y*titleY+(1.-easeOut(7.*u))*49.-outT*74.),mood==0?.058:0.)/pop;
 float visible=1.-outT;
 if(mood==0){
   float wipe=easeOut(.51+u*4.);
   float edge=box(p+float2((1.-wipe)*w*.5,0.),float2((w*.5+25.)*wipe,h*.5+14.),3.);
   c=mix(c,dye,visible*aa(edge));
   label(cover,0,0,w,black,visible*aa(edge));
 }else{
   float a=exp(-abs(p.y)*.008);
   c=mix(c,black,.69*visible*a);
   float3 color=mood==1?frost:ivory;
   label(cover,3,7,w,black,.86*visible);
   label(cover,0,0,w,color,visible);
   float line=abs(p.y-h*.5-24.);
   c=mix(c,mood==1?frost:warm,aa(line-2.)*aa(abs(p.x)-w*.43*easeOut(u*3.))*visible);
 }
 p=old;
}
