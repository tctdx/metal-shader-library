{
 float2 old=p;
 float pop=1.+.065*exp(-6.*u)*sin(21.*u);
 float wide=min(846.f,min(rects[card].z*1.52,rects[card].z*156./rects[card].w));
 float2 pos=turn(z-anchor,slant);
 float2 localPos=pos-float2(0.,(1.-enter)*85.-leave*25.);
 p=localPos/pop;
 float gleam=exp(-abs(pos.x+.22*pos.y+650.-1400.*u)*.011);
 float mask=aa(pos.y-97.)*smoothstep(.03,.20,u);
 float3 ivory=mix(float3(1.,.98,.904),accent,.16)+gleam*.38;
 c=mix(c,night,.37*exp(-abs(localPos.y)*.0075)*mask);
 label(card,3,7,wide,night,mask*.8);
 label(card,0,0,wide,ivory,mask);
 p=old;
}
