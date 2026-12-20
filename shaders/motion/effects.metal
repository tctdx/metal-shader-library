// @silver_print stock Panchromatic silver with a gentle toe and dense blacks
float v=luma(c*float3(1.13,1,.72));
fx=mix(float3(.018,.021,.027),float3(1,.98,.939),smoothstep(.012f,.99f,v));
fx+=(hash(floor(p*.57)+floor(t*24))-.5)*.045;
// @bleach_bypass stock Silver retention and desaturated high contrast
float v=luma(c);
float3 v1=mix(c,float3(v),.34);
fx=mix(v1*v*2,1-(1-v1)*(1-v)*2,smoothstep(.33f,.56f,v));
// @technicolor stock Dye transfer with vivid reds and cyan separation
float3 a=float3(c.r*1.14-c.g*.11,c.g*1.05-c.b*.05,c.b*.80+c.g*.19);
fx=mix(a,float3(smoothstep(.03f,.95f,a.r),smoothstep(.03f,.98f,a.g),smoothstep(.04f,1.f,a.b)),.53);
// @midnight stock Cool day for night with luminous highlights
float v=luma(c);
fx=pow(max(.0f,c),float3(1.5,1.31,1.12))*float3(.29,.48,.72)+float3(.009,.032,.076);
fx+=smoothstep(.74f,1.f,v)*float3(.20,.20,.14);
// @cross_process stock Green lifted shadows and amber shoulders
float v=luma(c);
fx=float3(smoothstep(.1f,.88f,c.r),.09+.91*c.g,.15+.60*c.b)+float3(-.06,.08,.04)*(1-v);
// @carbon_gold stock Duotone graphite to burnished gold to cream
float v=luma(c);
fx=mix(float3(.041,.045,.054),accent,smoothstep(.06f,.89f,v));
fx=mix(fx,paper,smoothstep(.74f,1.f,v));
// @cherry_isolation stock Selective warm red retained against a steel monochrome
float v=luma(c);
float keep=smoothstep(.03f,.21f,c.r-max(c.g,c.b));
fx=mix(float3(.84,.95,1.03)*v,c+float3(.07,-.04,-.04),keep);
// @pastel_negative stock Soft coastal daylight with compressed highlights
float v=luma(c);
fx=mix(c,float3(v),.22)*float3(.92,.9,.82)+float3(.105,.115,.14);
fx+=mix(float3(-.08,.018,.062),float3(.055,.014,-.04),v);
// @infrared stock False color near infrared emulation
fx=mix(float3(c.g,c.b,c.r),float3(luma(c)),.31)*float3(1.18,.88,1.08);
fx.r+=.21*smoothstep(.22f,.75f,c.g);fx.b+=.06;
// @teal_ember stock Split tone with a neutral skin window
float v=luma(c),skin=smoothstep(.05f,.24f,c.r-c.b);
float3 tint=mix(float3(-.11,.07,.105),float3(.12,.018,-.115),smoothstep(.1f,.9f,v));
fx=c+tint*(1-.5*skin)+.16*(c-.5);
// @halation optics Red emulsion bleed around hot edges
float a=0;
for(int k=0;k<18;k++){
 float2 d=turn(float2(4+1.6*k,0),k*2.39996);
 a+=smoothstep(.58f,.96f,luma(TAP(d)));
}
fx=screen(c,float3(1,.21,.035)*a/13.f*(1-luma(c)));
// @pearl_diffusion optics Soft mist diffusion around highlights
float3 a=0;
for(int k=0;k<18;k++){float3 v=TAP(turn(float2(sqrt(1.f+k)*12,0),k*2.4));a+=v*v;}
fx=screen(mix(c,sqrt(a/18.f),.24),a/42.f);
// @anamorphic optics Horizontal blue highlight streaks
float3 z=0;
for(int k=-18;k<=18;k++){
 float3 v=TAP(float2(k*16,0));
 z+=smoothstep(.52f,.91f,luma(v))*exp(-abs(float(k))*.104)*v;
}
fx=screen(c,z*float3(.031,.085,.19));
// @prism optics Radial spectral separation with protected center
float2 d=q*dot(q,q)*.000000049;
fx=float3(TAP(d).r,c.g,TAP(-d).b);
// @split_diopter optics Slanted split focus with a softened seam
float3 a=0;float m=smoothstep(-30.f,44.f,q.x-q.y*.29-82);
for(int k=0;k<23;k++)a+=TAP(turn(float2(7*sqrt(1.f+k),0),k*2.4));
fx=mix(c,a/23.f,m*.94);
// @tilt_shift optics Narrow horizontal plane of focus
float blur=smoothstep(65.f,630.f,abs(q.y+q.x*.14));
float3 a=0;
for(int k=0;k<24;k++)a+=TAP(turn(float2(blur*sqrt(k+1.f)*9,0),k*2.4));
fx=mix(c,a/24.f,blur);
// @edge_swirl optics Tangential vintage lens softness
float3 a=0;float w=smoothstep(175.f,880.f,length(q));
for(int k=-7;k<=7;k++)a+=TAP(turn(q,w*k*.009)-q);
fx=a/15.f*(1-.29*w);
// @hex_bokeh optics Hexagonal specular defocus
float3 a=0;float z=0;
for(int k=0;k<24;k++){
 float2 d=turn(float2(17+float(k%4)*8,(float(k%3)-1)*12),tau*floor(k/4.f)/6.f);
 float3 v=TAP(d);float w=.2+pow(luma(v),4.f)*7;
 a+=v*w;z+=w;
}
fx=mix(c,a/z,smoothstep(130.f,580.f,length(q)));
// @petzval optics Center sharpness and cat eye bokeh falloff
float amount=smoothstep(80.f,675.f,length(q));
float3 a=0;float w=0;
for(int k=0;k<16;k++){
 float2 d=turn(float2(cos(k*tau/16)*11,sin(k*tau/16)*37),atan2(q.y,q.x));
 float3 v=TAP(d*amount);float z=.12+luma(v)*luma(v);a+=z*v;w+=z;
}
fx=mix(c,a/w,amount)*mix(1.f,.68f,amount);
// @lens_breath optics Rack focus breathing into a crisp center
float blur=1-smoothstep(.1f,.62f,u)+.58*smoothstep(.74f,1.f,u);
float3 a=0;
for(int k=0;k<24;k++)a+=TAP(-q*.061*blur+turn(float2(blur*sqrt(k+1.f)*8,0),k*2.4));
fx=a/24.f;
// @solar_veil light Golden exposure veiling from a moving point source
float2 d=q-float2(mix(-630.f,625.f,u),-640);
float g=exp(-length(d)/319.f);
fx=screen(c,accent*g*1.4+g*g*.65);
// @venetian light Hard sunlight through moving slats
float z=q.y+q.x*.48+u*305;
float v=smoothstep(-.36f,.25f,sin(z*.036));
fx=c*(.48+.55*v)+v*float3(.11,.066,.013);
// @caustics light Refracted underwater caustic networks
float2 z=q*.009;
for(int j=0;j<4;j++)z+=.55*sin(z.yx*1.6+float(j)+t);
float a=pow(saturate(1-abs(sin(z.x+z.y))),6.f);
fx=screen(c*float3(.73,.97,1.04),float3(.25,.55,.63)*a);
// @projector light Volumetric dusty projector beam
float2 d=q-float2(-760,-688);
float a=atan2(d.y,d.x);
float g=fbm(float2(a*17,t*.27))*(1-smoothstep(.07f,.45f,abs(a-.78+.11*sin(t))));
fx=screen(c,.86*g*accent);
// @aurora light Layered iridescent curtains
float a=0;
for(int j=0;j<6;j++){
 float v=fbm(float2(q.x*.003+j*.1,t*.34));
 a+=exp(-abs(q.y+750-590*v+j*30)*.005)*.23*v;
}
fx=screen(c,mix(float3(.52,.12,.87),float3(.08,.98,.7),uv.x)*a);
// @neon_pass light Alternating cobalt and magenta travelling practicals
float v=sin(q.x*.004+u*tau);
fx=screen(c*.81,float3(.82,.01,.34)*pow(max(0.f,v),3.f)*.63+float3(.03,.25,1)*pow(max(0.f,-v),3.f)*.66);
// @ghosts light Coated lens reflections on the optical axis
float2 sun=float2(760*u-690,-730+u*128);
for(int k=0;k<8;k++){
 float2 z=q-sun*(1.07-k*.29);
 float r=23+124*hash(float2(k,64));
 float a=.12*disc(z,r)+.24*ringMask(z,r,2);
 fx=screen(fx,a*(.55+.45*cos(float3(0,2,4)+k)));
}
fx+=accent*.65*exp(-length(q-sun)*.009);
// @sodium_pool light Elliptical sodium vapor pool over cool shadows
float2 z=turn(q,.37)*float2(1.4,.74);
float v=1-smoothstep(190.f,720.f,length(z));
fx=mix(c*float3(.36,.49,.66),c*float3(1.13,.97,.76)+accent*.12,v);
// @film_burn light Organic moving orange emulsion burn
float a=fbm(q*.003+float2(t*.3,0))-.57+u*1.6-uv.x;
fx=screen(c,float3(1,.19,.02)*exp(-abs(a)*8)+paper*exp(-abs(a)*33));
// @eclipse light Moving penumbra with a silver rim
float r=length(q-float2(850-1700*u,-165));
fx=mix(c*.21,c,smoothstep(390.f,550.f,r))+accent*.36*exp(-abs(r-494)*.033);
// @push_zoom camera Accelerated dolly with radial shutter trails
float3 v=0; float a=easeOut(u);
for(int j=0;j<12;j++)v+=TAP(-q*(.21*a+j*.009*sin(u*3.14159)));
fx=v/12.f;
// @barrel camera Wide angle convex lens
float r=dot(q,q)*.000001;
fx=TAP(-q*(.20/(.52+r)));
// @crash_pan camera Horizontal whip and motion smear
float3 a=0;float w=pow(sin(u*3.14159),7.f);
for(int k=0;k<18;k++)a+=TAP(float2((k*12-85)*w,0)-q*.21*w);
fx=a/18.f;
// @handheld camera Damped operator sway and roll
float2 d=20*float2(noise2(float2(t*6,3)),noise2(float2(t*7,8)))-10;
fx=TAP(turn(q*.944,.036*sin(5*t)+.012*sin(t*16))-q+d);
// @shockwave camera Expanding pressure wave refraction
float r=length(q),z=r-u*1180;
float w=exp(-abs(z)*.013);
fx=TAP(q/max(1.f,r)*sin(z*.038)*51*w)+w*.09;
// @shattered camera Fractured glass facets
float2 z=q/206.f,cell=floor(z),best=0;
float d=9,second=9;
for(int j=-1;j<2;j++)for(int k=-1;k<2;k++){
 float2 id=cell+float2(j,k);
 float r=length(z-id-float2(hash(id),hash(id+17)));
 if(r<d){second=d;d=r;best=id;}else second=min(second,r);
}
fx=TAP((float2(hash(best),hash(best+4))-.5)*122)+.47*aa((second-d)*130-1);
// @mirage camera Vertical thermal shimmer
float a=fbm(float2(q.x*.012,q.y*.003-t*1.5));
fx=TAP(float2((a-.5)*57,(noise2(q*.008-t)-.5)*12)*smoothstep(-912.f,780.f,q.y));
// @kaleidoscope camera Six mirrored optical wedges
float a=abs(fract(atan2(q.y,q.x)*6/tau+u*.3)-.5)*tau/6;
fx=TAP(length(q)*float2(sin(a),cos(a))*.80-q);
// @scan_drag camera Rolling shutter elastic displacement
float phase=q.y*.006-u*9;
fx=TAP(float2(sin(phase)*46,cos(phase)*22)-q*.1);
// @vortex camera Spiral lens twist
float angle=.92*pow(sin(u*3.14159),2.f)*exp(-length(q)*.002);
fx=TAP(turn(q,angle)*.83-q);
// @gate_weave texture Warm 16 mm gate, dust and intermittent scratches
float frame=floor(t*18);
float2 z=p+float2(hash(float2(frame,2))*14,frame*78);
fx=TAP(float2(6,8)*(hash(float2(frame,2))-.5)-q*.02)*float3(1.04,.97,.86);
fx+=(hash(floor(z/2))-.5)*.132;
fx+=step(.987,hash(float2(floor(z.x/2),floor(frame/7))))*.16;
fx+=step(.996,hash(floor(z/7)))*.44;
fx*=aa(box(q,float2(515,908),52));
// @newsprint texture Rotated halftone screen on cream stock
float2 cell=fract(turn(q,.38)/13)-.5;
float r=sqrt(1-luma(c))*.63;
fx=mix(float3(.98,.94,.84),ink,aa((length(cell)-r)*13));
// @crt texture Phosphor triads with a travelling scan line
float3 rgb=.8+.24*cos(float3(0,2.1,4.2)+p.x*1.047);
fx=c*rgb*(.87+.16*sin(p.y*1.2));
fx+=.18*exp(-abs(uv.y-u)*24)*float3(.3,1,.6);
// @tape_dropout texture Analog tracking tears and chroma drift
float band=exp(-abs(uv.y-fract(1.23*u))/.06);
float g=hash(float2(floor(p.y*.14),floor(t*22)));
float2 d=float2((g-.5)*98*band+3*sin(p.y*.19),0);
fx=float3(TAP(d+float2(6,0)).r,TAP(d).g,TAP(d-6).b)+(g-.5)*band;
// @engraving texture Crosshatched etching with tonal density
float v=luma(c);
float lines=0;
for(int k=0;k<4;k++){
 float a=sin(turn(q,.41+k*1.15).x*.68+noise2(p*.032));
 lines+=smoothstep(.31f,.8f,a)*(1-smoothstep(.17f+k*.2,.36f+k*.2,v));
}
fx=mix(float3(.97,.92,.82),ink,saturate(lines));
// @edge_light texture Chromatic contour tracing
float3 gx=TAP(float2(3,0))-TAP(float2(-3,0)),gy=TAP(float2(0,3))-TAP(float2(0,-3));
float d=length(gx)+length(gy);
fx=c*.29+accent*smoothstep(.11f,.58f,d)+paper*smoothstep(.7f,1.45f,d);
// @frost texture Granular ground glass growing from the edges
float amount=smoothstep(165.f,695.f,length(q)+130*fbm(p*.01));
float2 z=floor(p*.6);
float3 a=0;
for(int k=0;k<6;k++)a+=TAP((float2(hash(z+k),hash(z-k+99))-.5)*98);
fx=mix(c,a/7.f+.22,amount);
// @watercolor texture Posterized pigment pools with cold press paper
float3 a=0;
for(int k=0;k<12;k++)a+=TAP(turn(float2(12,0),k*tau/12));
float3 z=a/12.f;
fx=.12+.83*floor(z*7+.5)/7-.38*abs(c-z)+.07*(hash(p)-.5);
// @mosaic texture Luminous tessellated glass
float2 z=turn(q,.14);
float2 cell=(fract(z/43)-.5)*43;
float3 a=TAP(-turn(cell,-.14));
fx=a*(1+cell.y*.009)*aa(box(cell,float2(20),5))+.04;
// @solarize texture Photochemical tone reversal
float3 v=mix(c,1-c,smoothstep(.36f,.68f,c));
fx=pow(v*1.9,float3(.91,.82,.69));
// @wasted impact Frozen monochrome impact frame with distressed crimson type
float shock=exp(-29.f*u);
float2 z=p-float2(540,884);
float2 delta=z*(-.067f-.058f*shock);
float3 base=TAP(delta);
float v=luma(base);
float bloom=0;
for(int j=0;j<12;j++){
    float2 s=turn(float2(8+2*j,0),j*2.39996);
    bloom+=smoothstep(.52f,.94f,luma(TAP(delta+s)))/12.f;
}
float edge=smoothstep(.35f,1.22f,length(z/float2(695,1100)));
float gray=smoothstep(.065f,.91f,v)+.29*bloom;
float grain=hash(floor(p*.68))-.5;
fx=mix(float3(.018,.021,.024),float3(.95,.97,.94),gray)*(1-.83*edge)+grain*.089;
float shade=1-smoothstep(141.f,162.f,abs(q.y));
fx*=1-.69*shade;
float2 typePos=q*float2(1,1.09);
float w=829.f*(1+.18*shock);
float shadow=TYPE(typePos-float2(6,10),w);
float mask=TYPE(typePos,w);
float worn=.91+.085*noise2(p*.19)+.13*grain-.27*step(.957,hash(floor(p*.46)));
fx=mix(fx,float3(.006),shadow);
fx=mix(fx,accent*worn*(1-.001*q.y),mask);
fx=mix(fx,paper,.63*shock);
