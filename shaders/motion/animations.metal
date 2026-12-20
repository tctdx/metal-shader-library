// @title_rise type Baseline mask with spring ascent and a hairline
float f=spring(min(1.f,u*1.52));
float a=TYPE(q-float2(0,191*(1-f)),760)*aa(q.y-92);
fx=mix(c*.58,paper,a);
fx=mix(fx,accent,stroke(q,float2(-381,96),float2(-381+762*easeOut(u*2),96),3));
// @liquid_foil type Molten gold reflection across polished lettering
float z=q.x*.006+q.y*.025-u*9+noise2(q*.007+u)*2;
float3 gold=mix(accent*.50,paper,smoothstep(-.2f,.72f,sin(z)));
float a=TYPE(q,804);
fx=mix(c*.33,ink,TYPE(q-float2(5,9),804));
fx=mix(fx,gold+a*.1,a);
// @staccato type Cascading strips of movable type
float band=floor((q.x+441)/126);
float f=spring(saturate(2.2*u-.14*band));
float2 z=q-float2(0,430*(1-f));
fx=mix(c*.45,mix(accent,paper,smoothstep(.72f,1.f,f)),TYPE(z,839));
// @press_ink type Ink blooms from the center of the letters
float v=fbm(q*.02+t*.22)+u*2.7-abs(q.x)*.003-.52;
float a=TYPE(q,860);
fx=mix(c,paper*.93,aa(box(q,float2(480,170),2)));
fx=mix(fx,accent,a*smoothstep(-.24f,.1f,v));
fx=mix(fx,ink,a*smoothstep(.02f,.23f,v));
// @echo_stack type Repeated lines splay out behind a locked headline
fx*=.38;
for(int k=-3;k<=3;k++){
 float2 z=q-float2(0,k*142*spring(u));
 float a=TYPE(z,790);
 fx=mix(fx,k==0?paper:accent,a*(1-abs(float(k))*.27));
}
// @crt_decode type Noisy scan readout resolving into solid type
float row=hash(float2(floor(q.y/8),floor(u*26)));
float2 z=q+float2(450*(row-.5)*(1-sweep(u)),0);
float a=TYPE(z,814)*smoothstep(0.f,.12f,u-row*.58);
fx=mix(c*.32,accent,a*(.8+.2*sin(q.y*.92)));
fx+=float3(.24,.61,.52)*exp(-abs(q.y+290-u*589)*.034);
// @lens_title type A travelling glass loupe enlarges the headline
float2 d=q-float2(u*1310-655,0);
float a=disc(d,181);
float2 z=q-.35*d*a;
fx=mix(c*.56,ink,.88*a);
fx=mix(fx,mix(paper,accent,a),TYPE(z,752));
fx=mix(fx,paper,ringMask(d,181,3));
// @silhouette type Video exposed inside a growing title matte
float w=700+150*easeOut(u)+pow(u,9.f)*2000;
float a=TYPE(q,w);
fx=mix(ink,screen(c,accent*.16),a);
fx+=.08*accent*ringMask(q,525*easeOut(u),2);
// @orbit_type type Lettering wrapped around a rotating circular band
float radius=length(q);
float angle=fract(atan2(q.x,-q.y)/tau-u*.25+.125);
float2 z=float2((fract(angle*4)-.5)*597,367-radius);
fx=mix(c,ink,aa(abs(radius-367)-65));
fx=mix(fx,paper,TYPE(z,488));
fx=mix(fx,accent,disc(float2(abs(z.x)-295,z.y),9)+ringMask(q,438,2));
// @extruded type Deep offset extrusion with a moving key light
float2 z=turn(q,-.13+.2*(1-sweep(u)));
fx*=.4;
for(int k=14;k>=0;k--){
 float a=TYPE(z-float2(-2,4)*k*spring(u),781);
 fx=mix(fx,k==0?paper:accent*(1-.05*k),a);
}
// @iris_blades wipes Eight interlocking iris blades
float a=atan2(q.y,q.x)+u*1.8;
float blade=fract(8*a/tau);
float d=length(q)*cos((blade-.5)*tau/8)-1250*abs(2*u-1);
fx=mix(c,ink+accent*(.08+.22*blade),aa(-d));
fx+=accent*aa(abs(d)-4);
// @ribbon_cut wipes Curved silk ribbons flying past the frame
for(int k=0;k<6;k++){
 float h=q.y+1450-u*3240+k*170+148*sin(.003*q.x+u*5+k*.46);
 fx=mix(fx,mix(ink,accent,k/5.f),aa(abs(h)-121));
 fx+=paper*.39*aa(abs(h-120)-1.4);
}
// @ink_flood wipes Liquid silhouette advancing over paper
float d=length(q)-1540*sin(u*3.14159)+460*fbm(q*.006+u);
fx=mix(fx,accent,aa(d-31));
fx=mix(fx,ink,aa(d));
fx+=.10*fbm(q*.017)*aa(d);
// @slat_flip wipes Segmented mechanical shutters with specular crests
float idx=floor((q.x+540)/90);
float h=saturate(u*1.6-.055*idx)*3.14159;
float offset=fract((q.x+540)/90)-.5;
float w=abs(sin(h));
fx=mix(c,accent*(.35+.65*w)+.16*offset,aa((abs(offset)-w*.506)*90));
fx+=paper*.5*aa(abs(offset*90-w*45)-1)*w;
// @split_portal wipes Opposing velvet curtains opening down the middle
float d=abs(q.x)+q.y*.18-811*pow(sin(u*3.14159),3.f);
fx=mix(c,ink+accent*.1*(1+sin(q.x*.023)),aa(d));
fx+=accent*exp(-abs(d)*.055);
// @mosaic_drop wipes Randomized tiles cascade on a diagonal
float2 id=floor(q/118);
float phase=saturate(u*2.2-.5*hash(id)-.02*(id.x+id.y+16));
float2 z=turn((fract(q/118)-.5)*118,phase*1.5708);
fx=mix(c,mix(ink,accent,hash(id+8)),aa(box(z,float2(71*sin(phase*3.14159)),7)));
// @sonic_rings wipes Concentric graphic pulses with alternating polarity
for(int k=0;k<6;k++){
 float r=(u*1.75-k*.105)*1220;
 fx=mix(fx,k%2?ink:accent,ringMask(q,r,k%2?68:34));
}
// @page_turn wipes Diagonal paper fold with a rolling shadow
float d=q.x+.54*q.y+1400-u*2800;
fx=c*(1-.65*exp(-abs(d)*.009));
fx=mix(fx,paper*(.72+.28*cos(d*.013)),aa(abs(d)-240));
fx=mix(fx,accent,aa(abs(d-206)-33));
// @speed_lines wipes Racing diagonal light bars with variable trails
float2 z=turn(q,.63);
float k=floor(z.y/34);
float a=hash(float2(k,5));
float v=z.x+2200-4540*u+a*1090;
fx=mix(c,a>.7?paper:accent,aa(box(float2(v,fract(z.y/34)*34-17),float2(770*a,13),12)));
// @elevator wipes Twin panels with staggered horizontal slices
float k=floor((q.y+960)/120);
float a=smoothstep(.03f,.42f,u-.014*k)-smoothstep(.44f,.83f,u-.014*k);
float d=(fmod(k,2.f)<1?q.x:-q.x)+545-1090*a;
fx=mix(c,mix(ink,accent,.065*k),aa(d));
fx+=paper*aa(abs(d)-2)*.74;
// @sparks particles Rising copper embers with streaked cores
for(int j=0;j<4;j++){
 float2 z=(q+float2(52*sin(t+j),u*(901+j*187)))/(102+j*54.f);
 float2 id=floor(z);
 float2 d=fract(z)-float2(hash(id),.5);
 float glow=pow(hash(id+9),4.f);
 fx+=glow*accent*(.84*exp(-length(d*float2(52,12)))+.22*exp(-length(d)*9));
}
// @snowfall particles Parallax snow with drifting out of focus flakes
for(int k=0;k<5;k++){
 float scale=75+62*k;
 float2 z=(q+float2(72*sin(u*4+k),-u*(324+157*k)))/scale;
 float2 id=floor(z);
 float2 d=fract(z)-.2-.6*float2(hash(id),hash(id+38));
 float r=length(d)*scale;
 fx=mix(fx,paper,.82*hash(id+2)*(1-smoothstep(float(k),float(4+k*k),r)));
}
// @confetti particles Tumbling paper strips with alternating faces
for(int k=0;k<3;k++){
 float2 z=(q+float2(65*sin(u*6+k),-u*(1500+k*335)))/(157+38*k);
 float2 id=floor(z);
 float seed=hash(id+k);
 float2 d=turn(fract(z)-.18-.64*float2(seed,hash(id+8)),seed*23+u*7)*190;
 float a=aa(box(d,float2(4+9*abs(cos(19*u+seed*3)),19),2));
 fx=mix(fx,.55+.45*cos(float3(0,2,4)+seed*7),a);
}
// @stardust particles Spiralling galaxy with radiant filaments
float r=length(q);
float2 z=turn(q,.004*r+u*2);
float g=exp(-abs(z.y)*.007);
fx=screen(c,accent*g*(.22+.26*noise2(z*.009)));
float2 id=floor(z/32);
fx+=paper*hash(id)*disc((fract(z/32)-.5)*32,4*g);
// @light_rain particles Slanted rain trails in three depth planes
for(int k=0;k<3;k++){
 float2 z=turn(q,-.32)*float2(.021,.003)+float2(33*k,-u*(5+2*k));
 float2 id=floor(z);
 float2 d=fract(z)-float2(.1+.8*hash(id),.5);
 fx+=paper*.44*pow(hash(id+61),2.f)*exp(-abs(d.x)*29-abs(d.y)*9);
}
// @defocus_lights particles Floating translucent bokeh with soft rims
for(int k=0;k<3;k++){
 float2 z=(q+float2(177*k+52*sin(u*6+k),u*(131+k*63)))/(280.f+134*k);
 float2 id=floor(z);
 float r=length(fract(z)-.5);
 float radius=.09+.26*hash(id+4);
 float d=(r-radius)*42;
 float a=.19*(1-smoothstep(-2.f,2.f,d))+.28*exp(-abs(d));
 fx=screen(fx,a*mix(accent,paper,hash(id))*.92);
}
// @starburst particles Comet tails expanding from one point
float a=atan2(q.y,q.x),r=length(q);
float k=floor(a*18);
float f=fract(a*18);
float h=hash(float2(k,15));
float d=r-(100+1230*u)*(.4+h);
fx+=accent*exp(-abs(f-.5)*r*.009-abs(d)*.009)*smoothstep(40.f,181.f,r);
// @magnetic_field particles Band of orbiting points in perspective
for(int j=0;j<42;j++){
 float a=tau*(j/42.f+u);
 float2 d=q-float2(425*cos(a),166*sin(a)+91*sin(a*3+u*8));
 float r=8+6*sin(a);
 fx+=accent*(disc(d,r)+.54*exp(-length(d)/24));
}
// @fireflies particles Warm pulsing sparks with independent flight paths
float2 z=q/182;
float2 id=floor(z);
float seed=hash(id)*tau;
float2 d=(fract(z)-.5)*182-44*float2(cos(seed+u*5),sin(2*seed+u*7));
float v=pow(.5+.5*sin(u*11+seed),2.f);
fx+=v*(accent*.7*exp(-length(d)/19)+paper*disc(d,3));
// @meteor_shower particles Staggered meteors on long tapered arcs
float2 z=turn(q,-.81);
float2 id=float2(floor(z.x/125),11);
float seed=hash(id);
float2 d=float2(fract(z.x/125)*125-62,fract(z.y/2130-u*1.7+seed)*2130-1350);
float v=exp(-abs(d.x)*.31+min(0.f,d.y)*.004-max(d.y,0.f)*.28);
fx+=accent*v+paper*exp(-length(d)*.071);
// @chronograph data Dial with progressive markers and a second hand
float r=length(q),a=fract(atan2(q.x,-q.y)/tau+1);
float marks=aa(abs(fract(a*60)-.5)*35-3)*aa(abs(r-353)-23);
float v=sweep(u);
fx=mix(c,ink,.68*disc(q,400));
fx=mix(fx,a<v?accent:paper*.35,marks);
fx+=accent*ringMask(q,392,3);
fx=mix(fx,paper,stroke(q,float2(0),turn(float2(0,-316),v*tau),4));
fx=mix(fx,accent,disc(q,13));
// @waveform data Staggered vertical signal bars
float k=floor(q.x/26);
float amplitude=43+213*noise2(float2(k*.2,u*5))+69*sin(2*u+k*.25);
float2 z=float2(fract(q.x/26)*26-13,q.y);
float h=max(15.f,amplitude*(1-abs(k)/21));
fx=mix(c,ink,aa(box(q,float2(502,342),35))*.74);
fx=mix(fx,q.x<930*(u-.5)?accent:paper*.58,aa(box(z,float2(7,h),7))*aa(abs(q.x)-470));
// @plot_trace data Drawn trend line with area fill and tracked bead
float x=(q.x+390)/780,v=sweep(u);
float y=145-300*x+58*sin(15*x)+18*cos(22*x);
float w=aa(box(q,float2(413,278),25));
fx=mix(c,ink,w*.86);
fx+=.09*w*aa(min(abs(fract(q.y/52)-.5),abs(fract(q.x/52)-.5))*52-1);
fx=mix(fx,accent,w*step(x,v)*(.23*step(y,q.y)+.77*aa(abs(q.y-y)-4)));
fx+=paper*disc(q-float2(v*780-390,145-300*v+58*sin(15*v)+18*cos(22*v)),11);
// @columns data Growth chart with rebounding tops
float k=floor((q.x+417)/139);
float z=fract((q.x+417)/139)*139-69;
float h=(130+66*k+68*sin(k*3.46))*spring(saturate(u*1.95-k*.139));
float a=aa(box(float2(z,q.y-278+h*.5),float2(53,h*.5),11))*aa(abs(q.x)-412);
fx=mix(c*.58,mix(accent,paper,.12*k),a);
fx+=paper*stroke(q,float2(-423,289),float2(423,289),2);
// @radar data Polar sweep with pulsing echoes
float r=length(q);
float a=fract(atan2(q.y,q.x)/tau-u+1);
fx=mix(c,ink,.73*disc(q,416));
fx+=accent*disc(q,410)*(.2*aa(abs(fract(r/100)-.5)*100-1)+.64*pow(a,9.f));
for(int k=0;k<6;k++){
 float2 z=q-turn(float2(92+51*k,0),k*2.7);
 float phase=fract(u*2+k*.35);
 fx+=accent*(disc(z,7)+(1-phase)*ringMask(z,phase*46,2));
}
// @equal_orbits data Three nested progress tracks with round caps
fx=mix(c,ink,.79*disc(q,424));
for(int k=0;k<3;k++){
 float r=350-k*90,v=sweep(u)*(.94-k*.21);
 float a=fract(atan2(q.x,-q.y)/tau+1);
 float w=ringMask(q,r,36);
 fx=mix(fx,paper*.22,w);
 float cap=max(disc(q-float2(0,-r),36),disc(q-turn(float2(0,-r),tau*v),36));
 fx=mix(fx,mix(accent,paper,.38*k),max(cap,w*step(a,v)));
}
// @dot_matrix data Diagonal cascade of status lights
float2 id=floor(q/61);
float f=saturate(u*2-.06*(id.x+id.y+12));
float a=disc((fract(q/61)-.5)*61,11+10*spring(f))*aa(box(q,float2(411,289),32));
fx=mix(c*.5,mix(paper*.49,accent,sweep(f)),a);
// @network data Moving constellations with connective lines
fx*=.42;
for(int j=0;j<12;j++){
 float2 a=turn(float2(420*(.72+.21*sin(j*8+u*5)),0),j*tau/12+u);
 float2 b=turn(float2(275+93*sin(j*3-u*7),0),j*tau/12+u+2.21);
 float v=easeOut(u*2-j*.063);
 fx+=accent*stroke(q,a,mix(a,b,v),1.6)*.77;
 fx+=paper*(disc(q-a,7)+disc(q-b,9)*v);
}
// @focus_lock data Tracking brackets acquiring the center
float s=1-sweep(u),r=184+s*167;
float2 d=q+float2(186*sin(6*u),-133*cos(9*u))*s;
float2 v=abs(d)-r;
float a=max(stroke(v,float2(0),float2(-87,0),5),stroke(v,float2(0),float2(0,-87),5));
fx=mix(c,mix(accent,paper,s),a);
fx+=accent*ringMask(d,43+76*s,2);
fx+=accent*aa(min(abs(d.x),abs(d.y))-1.8)*disc(d,19);
// @locator data Map pin with expanding broadcast rings
float2 z=q-float2(0,231);
float f=spring(saturate(u*1.83));
float2 v=z-float2(0,-279+645*(f-1));
float pin=max(disc(v,151),tri(v,float2(-130,75),float2(130,75),float2(0,279)));
for(int j=0;j<3;j++){
 float a=fract(u+j*.3333);
 fx+=accent*ringMask(z*float2(1,3),414*a,7)*(1-a);
}
fx=mix(fx,accent,pin);
fx=mix(fx,ink,disc(v,59));
// @lower_third graphics Wipe on name plate with vertical keyline
float f=easeOut(u*2),offset=880*(1-f);
float2 z=q+float2(offset,0);
fx=mix(c,ink,aa(box(z,float2(457,114),7))*.91*aa(-q.x-460));
fx=mix(fx,accent,aa(box(q+float2(455,0),float2(7,116*f),3)));
fx=mix(fx,paper,TYPE(z,673)*aa(-q.x-440));
// @rubber_stamp graphics Rotated ink stamp with a sharp impact
float f=spring(saturate(2.1*u));
float2 z=turn(q,.18)/(1.46-.46*f);
float a=max(aa(abs(box(z,float2(411,147),24))-7),TYPE(z,682));
fx=mix(c,accent,a*smoothstep(.04f,.22f,u)*smoothstep(.06f,.34f,hash(floor(p*.45))));
// @caption_pill graphics Expanding capsule and sliding highlight
float f=spring(saturate(u*1.8));
float d=box(q,float2(125+318*f,127),126);
fx=mix(c,accent,aa(d));
fx+=paper*.39*exp(-abs(q.x+.34*q.y+810-u*1760)*.014)*aa(d);
fx=mix(fx,ink,TYPE(q,648)*smoothstep(.2f,.4f,u));
// @editorial_rule graphics Fine split rules with center typography
float w=399*easeOut(u*2);
float2 z=q-float2(0,48*(1-sweep(u)));
fx*=.56;
fx+=accent*aa(abs(abs(q.y)-139)-2)*aa(abs(q.x)-w);
fx=mix(fx,paper,TYPE(z,697)*aa(abs(q.x)-w));
// @marker graphics Hand drawn double highlighter sweep
float x=q.x+453-920*easeOut(u*1.6);
float2 z=float2(q.x,q.y+.057*q.x+8*noise2(float2(q.x*.019,0)));
fx=mix(c,accent,aa(box(z,float2(455,89),2))*aa(x+.25*z.y)*(.74+.22*hash(floor(z.yy))));
fx=mix(fx,ink,TYPE(q,714)*smoothstep(.22f,.48f,u));
fx+=accent*aa(abs(z.y-124)-5)*aa(abs(q.x)-401)*aa(q.x+404-823*easeOut(2*u-.78));
// @callout graphics Traced leader connecting a point to a note
float2 v=float2(-359,208),elbow=float2(-202,-83),end=float2(383,-83);
float a=easeOut(u*2.6),b=easeOut(2.4*u-.58);
fx+=accent*ringMask(q-v,18+61*fract(u*2),3)*(1-fract(u*2));
fx+=paper*disc(q-v,12);
fx+=paper*max(stroke(q,v,mix(v,elbow,a),2),stroke(q,elbow,mix(elbow,end,b),2));
fx=mix(fx,accent,TYPE(q-float2(86,-176),528)*b);
// @marquee graphics Looping elevated ribbon with repeated words
float2 z=turn(q,.15);
float2 d=float2(fract(z.x/840+u)*840-420,z.y);
fx=mix(c,accent,aa(abs(z.y)-130));
fx=mix(fx,ink,max(TYPE(d,626),disc(d-float2(376,0),18)));
// @film_leader graphics Countdown leader with radial sector and gate markings
float phase=fract(atan2(q.x,-q.y)/tau+1);
fx=mix(c,accent,.28+.37*step(phase,u));
fx=mix(fx,ink,aa(min(abs(q.x),abs(q.y))-2));
fx+=paper*max(ringMask(q,411,3),ringMask(q,378,3));
fx=mix(fx,ink,TYPE(q,670));
// @speech_card graphics Spring loaded chat balloon with typing dots
float a=spring(saturate(u*2));
float2 z=q/max(.12f,a);
float tail=tri(z,float2(-349,72),float2(-233,135),float2(-366,208));
fx=mix(c,paper,max(aa(box(z,float2(438,132),88)),tail));
float b=smoothstep(.36f,.5f,u);
for(int k=0;k<3;k++)fx=mix(fx,ink,disc(z-float2(92*(k-1),22*sin(k+u*32)),24)*(1-b));
fx=mix(fx,ink,TYPE(z,692)*b);
// @neon_sign graphics Tube edges flicker on to reveal a soft illuminated fill
float a=TYPE(q,802),halo=0;
for(int j=0;j<16;j++)halo+=TYPE(q+turn(float2(16,0),tau*j/16),802)/16;
float flicker=u>.34?1.f:step(.26,hash(float2(floor(t*23),18)));
fx=c*.24+accent*(halo*.78+abs(halo-a)*1.13)*flicker;
fx=mix(fx,paper,a*.83*flicker);
