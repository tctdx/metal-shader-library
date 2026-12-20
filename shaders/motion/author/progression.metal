// A staircase of faceted light blocks ascending over the original picture.
float2 coord=z-float2(0.,unitBox.y*.112);
coord*=1920./unitBox.y;
float3 ice=mix(float3(.29,.83,1.),accent,.54);
float3 navy=float3(.01,.048,.12);
float fog=smoothstep(-410.,150.,coord.y);
c=mix(c,navy,.84*fog);
float2 grid=abs(fract(float2(coord.x/92.,(coord.y+.44*coord.x)/46.))-.5);
c+=ice*(.05*step(.486,max(grid.x,grid.y))+.21*step(.472,min(grid.x,grid.y)))*fog;
for(int j=8;j>=0;j--){
 float index=float(j);
 float f=easeOut((u-.051*index)*4.);
 float h=40.+index*46.;
 float2 pt=coord-float2((index-4.)*102.,194.-h*f+165.*leave);
 float2 rel=pt/float2(58.,26.);
 float roof=abs(rel.x)+abs(rel.y);
 float behind=aa(abs(pt.x)-58.)*aa(26.-pt.y-abs(pt.x)*.448);
 float3 light=ice*(.06+.24*float(pt.x<0.)+.47*exp(-abs(pt.y)*.019));
 light+=ice*.47*(aa(abs(pt.x)-1.)+aa(abs(abs(pt.x)-57.)-1.));
 light+=ice*.077*pow(.5+.5*cos(pt.x*.58),2.);
 c=mix(c,light,behind*f*exp(-max(0.,pt.y-33.)*.006));
 float lit=exp(-abs(u-.20-.059*index)*11.);
 c=mix(c,mix(ice,paper,.37+lit*.58),aa((roof-1.)*30.)*f);
 c+=ice*(.32+.41*lit)*exp(-abs(roof-1.)*7.)*f;
 c+=ice*.37*lit*exp(-length(pt)*.012);
}
anchor.y=.29*unitBox.y;
