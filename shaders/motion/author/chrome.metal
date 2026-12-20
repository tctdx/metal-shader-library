if(age>-.09){
 float2 old=p;
 float enter=easeOut((age+.09)*5.4);
 float2 z=p-float2(512.,1331.+(1.-enter)*182.);
 float shine=exp(-abs(z.x+.48*z.y+500.-age*1090.)*.014);
 float slip=1.+.14*exp(-age*8.)*cos(age*21.);
 p=z/slip;
 float strip=sin(p.y*.028+p.x*.003+.46*sin(age*4.));
 float3 metal=mix(float3(.39,.50,.61),float3(1.,.98,.85),smoothstep(-.74,-.39,strip));
 metal+=.77*shine+.051*filmGrain;
 float mask=enter*aa(z.y-178.);
 label(mult,0,13,693.,coal,mask);
 label(mult,0,6,693.,float3(.39,.23,.1),mask);
 label(mult,0,0,693.,metal,mask);
 c+=float3(.52,.249,.129)*exp(-abs(z.y-6.)*.4)*shine;
 p=old;
}
