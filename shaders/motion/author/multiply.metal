// Snap the live picture into a contact print with one cell per repetition.
if(age>-.22){
 float u=easeOut((age+.22)/.56);
 float cols=ceil(sqrt(units)), rows=ceil(units/cols);
 float2 grid=float2(cols,rows);
 float2 wh=float2(1080.,1920.)/grid;
 float2 scene=(uv-.5)*mix(float2(1.),grid,u)+.5*mix(float2(1.),grid,u);
 float2 cell=floor(scene),f=fract(scene);
 float index=cell.y*cols+cell.x;
 float z=hash(cell);
 float2 pos=(f-.5)*float2(1.,.83)+float2(.5,.46);
 pos.x=mix(pos.x,1.-pos.x,step(.62,z));
 float l=luma(getRGB(src,pos));
 float d=disc((fract(turn(p,.5)/4.2)-.5)*4.2,2.4*(1.-l));
 float3 stock=z<.5?signal:cream;
 float3 plate=mix(coal,stock,smoothstep(.16,.71,l)-.24*d);
 if(index>=units)plate=coal;
 float seam=min((.5-abs(f.x-.5))*wh.x,(.5-abs(f.y-.5))*wh.y);
 plate=mix(coal,plate,aa(1.7-seam));
 c=mix(c,plate,smoothstep(-.22,-.10,age));
 float2 old=p;
 float arrive=easeOut((age+.035)*5.3);
 p=turn(p-float2(540,950),.094-.012*sin(t*4.))+float2(540,950);
 float edge=abs(p.y-950.)-260.-15.*noise2(p*.026)-10*noise2(p*.18);
 float sheet=aa(edge)*aa(p.x-1280.*arrive+105.);
 c=mix(c,coal,sheet);
 float width=802.+120.*(1.-arrive);
 label(mult,531,960,width,signal,sheet);
 label(mult,521,947,width,pulp,sheet);
 p=old;
 c=mix(c,coal,max(smoothstep(1070.,1390.,p.y)*.80,aa(abs(p.y-1376.)-59.))*arrive);
}
