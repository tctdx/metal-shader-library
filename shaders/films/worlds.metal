// @ocean
// Layered woodcut coast with parallax, carved paper and tidelines.
float horizon=.12+.08*cos(float(V));
float sky=saturate(.6+y*.51);
bg=mix(mix(D,B,.45),F,sky*.94);
float2 sun=q-float2(.62*cos(1.7*V),-.37+.08*cos(T));
float rs=.16+.096*rise;
float sunAlpha=(V==1||V==6)?0.:(V==0||V==3?1.-win(start+.4,start+3.45,T):1.);
bg=mix(bg,A,sunAlpha*disc(sun*540.,540.*rs));
bg=mix(bg,F,sunAlpha*.41*ringMask(sun*540.,540.*(rs+.04),1.25));
for(int n=0;n<4;n++){
    float f=float(n);
    float h=horizon-.21+f*.132-.36*abs(sin(x*(1.9+f*.25)+V*.57+f*2.7+.036*T*(1.+f)))+.095*(noise2(float2(x*19.,f))-.5);
    float3 col=mix(B,D,.22*f);
    bg=mix(bg,mix(col,F,.43-.12*f),smoothstep(h,h+.004,y));
    bg=mix(bg,F,.51*aa(540.*abs(y-h)-1.4));
}
for(int n=0;n<11;n++){
    float f=float(n);
    float h=horizon+.1*f+.05*sin(6*x+f*2+T)+.021*cos(1.7*x+f-3*T)+.032*sin(x*3.+V);
    bg=mix(bg,mix(D,B,.5+.36*sin(f*1.72)),smoothstep(h,h+.004,y));
    bg=mix(bg,F,.84*aa(540.*abs(y-h)-1.5));
    bg=mix(bg,F,.45*aa(540.*abs(y-h-.014)-.86));
}
bg+=.12*(field-.5)+.07*grain;
// @mechanics
// Layered drafting glass, measured paths and a backlit steel aperture.
float2 steelGrid=abs(fract(q*float2(9,9))-.5);
float graduation=1.-smoothstep(.007,.02,min(steelGrid.x,steelGrid.y));
bg+=B*(.13*graduation+.45*exp(-2*r*r))+.03*grain;
float bearing=atan2(y,x);
float radial=step(.79,cos(128.*bearing+T*.13))*ringMask(q*540.,(378.+25.*rise),13.);
bg+=F*.48*radial;
for(int n=0;n<4;n++){
    float phase=T*(.5+.14*n)+2.4*n;
    bg+=mix(A,F,.14*n)*ringMask(q*540.,(258.+29.*n)*rise,1.3+float(n%2)*2.)*step(.24,cos(phase+bearing*(2+n)));
}
bg+=A*.5*exp(-abs(x+.85-1.72*fract(T*.353))*45.)*exp(-abs(y)*5.);
front=F*.36*(stroke(abs(z)-center*.84,float2(-37,0),float2(0),1.)+stroke(abs(z)-center*.84,float2(0,-37),float2(0),1.));
// @fabric
// Woven specular folds, alternating warp and weft.
float fabric=x+.34*y+.19*sin(3.*y+T*.96)+.08*cos(4*x-1.2*T+V);
float fold=.5+.5*sin(fabric*9.+T*.81);
float sheen=pow(fold,4.)+pow(.5+.5*sin(fabric*11.7-T*.4),13.)*.23;
bg=mix(D,B,.25+fold*.61)+F*.29*sheen;
bg+=A*.22*pow(.5+.5*cos(fabric*9.+.18+T*.81),18.);
bg+=.028*sin(480.*fabric)*sin(431.*y)+.023*grain;
for(int n=0;n<9;n++){
    float path=.39*sin(x*2.2+T*.63+n*.067)+.085*cos(x*3.1-T)-y+.024*n;
    bg+=F*(.19+.45*float(n==0))*aa(540.*abs(path)-1.);
}
// @weather
// Atmosphere at three distances, ridges and light scattering.
float dusk=y+.28+.12*sin(T*.45);
float2 star=q-float2(.73*sin(V*3.85+.9),-.4+.08*cos(T*.57));
bg=mix(D,B,.32+.43*smoothstep(-1.,.51,dusk)+.14*field);
bg+=A*.55*exp(-length(star)*3.1)+F*.37*disc(star*540.,108.*rise);
for(int n=0;n<4;n++){
    float f=float(n);
    float h=.13+f*.16-.31*fbm(float2(x*1.36+V+1.35*f+T*.02*(f+1),f));
    h+=.12*cos(x*2.4+f*2.8);
    bg=mix(bg,mix(B,D,.37+.2*f),smoothstep(h,h+.008,y));
    bg+=F*.14*aa(540.*abs(y-h)-1.4);
}
bg+=F*.14*exp(-abs(y-.07)*6.)*field;
// @tunnels
float2 vanish=q-float2(.17*sin(T*.66),.12*cos(T*.36));
float radius=max(.018,length(vanish)), theta=atan2(vanish.y,vanish.x);
float depth=1./(radius+.14)+T*.8;
float road=.5+.5*cos(theta*24.+depth*1.7+V);
float tunnel=pow(road,18.)*pow(.5+.5*sin(depth*8.+V),2.);
bg+=B*(.19+.34*road)+.48*A*tunnel;
bg+=F*.79*exp(-12.*radius)+A*.21*exp(-3.4*radius);
bg+=F*.56*pow(.5+.5*sin(depth*7.),48.)*smoothstep(.23,.41,radius);
float2 dust=float2(theta*19.,(1./radius+T)*2.);
bg+=F*step(.92,hash(floor(dust)))*disc((fract(dust)-.5)*float2(34.,7.),1.8)*smoothstep(.28,.6,radius);
// @ink
// Offset printed plates. The screen density follows the wet pigment.
float2 dots=turn(q,.39+.12*V);
float wash=fbm(q*2.8+T*.08)+.085*sin(a*5.+T*1.31-r*8.);
float pulp=fbm(float2(x*8.,y*96.));
float screenDot=disc((fract(dots*36.)-.5)*16.,7.4*smoothstep(.22,.91,wash));
bg=mix(F,B,.13*wash+.12*pulp);
bg=mix(bg,D,.73*screenDot);
float stain=smoothstep(.048,.044+0.009,abs(wash-.48));
bg=mix(bg,A,.81*(1.-stain));
bg+=.087*grain;
opacity=.92;
// @liquid
// Two interfering wave trains refract the plate below the surface.
float phase=3.1*x+1.87*y+T*.94;
float2 current=float2(sin(phase)+sin(4.5*y-T),cos(x*3.+T)+.56*sin(y*5.+T));
float2 liquid=q+.15*current;
float caustic=sin(liquid.x*6.+T)+sin(liquid.y*5.2-T*.4)+.47*sin(7.*length(liquid)+3*T);
float glint=exp(-abs(caustic)*7.);
bg=mix(D,B,saturate(.58+.33*caustic));
bg+=A*.38*glint+F*.38*pow(glint,4.);
sceneUV+=.013*current*sin(u*3.14159);
// @fracture
float2 gem=turn(q,T*.065+float(V)*.36)*3.6;
float2 cell=floor(gem);
float nearest=9.,second=9.,facet=0.;
for(int i=-1;i<=1;i++)for(int j=-1;j<=1;j++){
    float2 g=cell+float2(i,j);
    float code=hash(g);
    float2 point=g+.5+.37*cos(tau*float2(code,hash(g-3.1))+.71*T);
    float dist=length(point-gem);
    if(dist<nearest){second=nearest;nearest=dist;facet=code;}
    else second=min(second,dist);
}
float seam=second-nearest;
float spec=pow(.5+.5*cos(10.*facet+4.*nearest+T*1.43),9.);
bg=mix(D,B,.14+.39*facet)+F*.19*spec;
bg+=A*.43*exp(-82.*seam)+F*.21*exp(-51.*seam)*spec;
sceneUV+=.013*(facet-.5);
// @light
float ribbon=y-.29*sin(2.4*x+T)-.21*cos(1.3*x-T*.48);
float glow=exp(-abs(ribbon)*3.2);
bg+=B*.42*glow+A*.31*pow(glow,2.);
for(int i=0;i<17;i++){
    float h=.32*sin(x*2.12+.071*i+T*.82)+.12*sin(2.2*x-T*.91+i*.19)+.035*i-.27;
    float m=abs(h-y);
    bg+=mix(A,F,float(i)/17.)*(.25*exp(-m*133.)+.012*exp(-m*10.));
}
front+=A*impact*.26*exp(-abs(y)*22.);
// @dissolve
float2 coord=q*float2(12.,12.);
float2 index=floor(coord);
float tileID=hash(index);
float2 sub=fract(coord)-.5;
float tile=aa(box(sub*45.,float2(20.),1.9));
float tick=floor(T*4.);
float pulse=.5+.5*sin(length(index)*.83-T*3.2+tileID*.9);
bg=mix(bg,mix(D,B,.32+.41*pulse),tile);
bg+=A*tile*step(.92,hash(index+tick))*.7;
bg+=F*.51*disc(sub*44.,1.4);
front+=F*.47*step(.93,tileID)*aa(abs(sub.x)*50.-.72)*aa(abs(sub.y)*50.-4.);
