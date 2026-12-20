// @indigo_surge
// Vermilion gate, sun and ribbons of mist.
float2 gateP=q-float2(-.61,-.32);
float bar=aa(abs(gateP.y-.064*pow(abs(gateP.x)*2.1,2.))*540.-8.)*step(abs(gateP.x),.43);
bar=max(bar,aa(abs(abs(gateP.x)-.24)*540.-9.)*step(.01,gateP.y)*step(gateP.y,.55));
bg=mix(bg,D,bar);
bg=mix(bg,A,aa(abs(gateP.y-.15)*540.-7.)*step(abs(gateP.x),.36));
// @night_swell
bg=mix(bg,D,.73*(1.-smoothstep(-.2,.36,y)));
bg+=F*step(.96,hash(floor(q*22.)))*disc((fract(q*22.)-.5)*24.,1.4);
bg=mix(bg,F,disc((q+float2(.35,.38))*540.,125.*rise));
bg=mix(bg,D,disc((q+float2(.29+.056*sin(T),.43))*540.,112.*rise));
// @twin_breakers
for(int j=0;j<13;j++){
 float waves=abs(length(q-float2(sign(x)*(.91-.42*rise),-.14))-.06*j-.18);
 bg+=F*.32*aa(waves*540.-1.4);
}
front+=A*impact*exp(-abs(x)*29.);
// @vermilion
bg=mix(bg,A,.39*step(y,.1));
float2 cloud=turn(q,-.21);
for(int j=0;j<7;j++){
 float k=float(j);
 bg=mix(bg,F,.58*aa(box((cloud-float2(.83*sin(k*9.+T*.26),-.71+.084*k))*540.,float2(91+23*k,9.),9.)));
}
// @waterfall
for(int j=0;j<17;j++){
 float k=float(j);
 float fall=.037*k-.31+.03*sin(y*6.+k*.8+T);
 bg=mix(bg,mix(F,A,.4),.62*aa(abs(x-fall)*540.-6.)*smoothstep(.15,.43,fract(.51*y-.57*T+k*.37)));
}
bg+=.18*F*exp(-abs(y-.29)*7.)*field;
// @pacific_roll
float sail=tri(q*540.,float2(-253,-52),float2(-102,-233),float2(-102,-52));
bg=mix(bg,F,sail);
bg=mix(bg,D,stroke(q*540.,float2(-283,-32),float2(-41,-32),9.));
front+=.13*F*step(.92,cos(y*421.+9*x-3*T))*step(.2,y);
// @storm_ink
float flash=pow(.5+.5*cos(T*7.),14.);
float bolt=abs(x-.25*y-.42*noise2(float2(y*7.,1.3))-.11*noise2(float2(y*31.,.4)));
bg=mix(bg,D,.61);front+=F*(flash*.21+exp(-bolt*83.)*(.25+flash));
// @whitecaps
float2 flock=turn(q,.21);
for(int j=0;j<8;j++){
 float2 bird=flock-float2(1.7*fract(T*.11+.18*j)-.8,-.4+.22*cos(float(j)));
 bg=mix(bg,D,aa(540.*abs(bird.y+.25*abs(bird.x)+.008*sin(T*6.+j))-2.3)*step(abs(bird.x),.061));
}
// @ripple_tide
for(int j=0;j<16;j++){
 float t0=fract(T*.36+j*.0625);
 front+=F*.38*ringMask(float2(x,y*2.4)*540.,t0*970.,1.7)*(1.-t0);
}
bg=mix(bg,A,disc((q-float2(0,-.7+.71*easeOut(fract(T*.7))))*540.,18.));
// @foam_curl
float2 froth=q*float2(23.,17.);
float bubbles=ringMask((fract(froth)-.5)*23.,9.*hash(floor(froth)),1.6);
front+=F*.74*bubbles*smoothstep(.35,.9,sin(x*5.+y*4.-T*3.))*field;
// @steel_shutters
for(int j=0;j<11;j++){
 float2 p0=abs(q)-float2(1.24-.035*j,.68-.09*j);
 bg=mix(bg,F,.84*aa(box(p0*540.,float2(84.,2.),1.)));
}
front+=A*.37*step(.91,sin(21.*(x+y)))*aa(abs(abs(y)-.8)*540.-10.);
// @chrome_fins
float chroma=abs(fract(x*9.+.48*y+T*.6)-.5);
bg=mix(bg,mix(B,F,pow(chroma*2.,7.)),.82*smoothstep(.15,.87,abs(x)));
front+=F*.38*exp(-abs(x-1.6*pan+.4*y)*24.);
// @iris_lock
float iris=cos(9.*a-3.*T+4.*r);
bg=mix(bg,D,.62*step(.4,iris)*step(.26,r));
bg+=A*exp(-abs(r-.24-.05*iris)*75.);
front+=A*impact*.29*exp(-r*4.);
// @copper_weave
float wire=abs(fract((x+y)*8.+T*.37)-.5);
float crosswire=abs(fract((x-y)*8.-T*.31)-.5);
bg=mix(bg,A,.81*aa(73.*wire-2.));
bg=mix(bg,F,.68*aa(73.*crosswire-2.)*step(.5,fract((x+y)*4.)));
// @domino_fall
float2 row=turn(q,.28)*5.;
float2 piece=turn(fract(row)-.5,1.52*smoothstep(-1.,1.,T*4.-floor(row.x)-9.));
bg=mix(bg,A,aa(box(piece*105.,float2(18.,39.),5.)));
bg=mix(bg,D,disc((abs(piece)-float2(.0,.17))*105.,5.3));
// @turbine_cut
float turbine=pow(.5+.5*cos(24.*a+T*9.+r*7.),8.);
bg+=A*turbine*smoothstep(.44,.9,r)*.6;
front+=F*ringMask(q*540.,114.+18.*cos(T*2.),3.)*.55;
// @canyon_split
float canyon=abs(x-.7*(field-.52))-.14-.08*sin(T);
bg=mix(bg,A,exp(-abs(canyon)*6.));
bg=mix(bg,F,aa(abs(canyon)*540.-2.5));
front+=A*impact*exp(-abs(canyon)*12.);
// @rising_city
float skyline=hash(float2(floor(x*11.),7.))*.83;
bg=mix(bg,D,.89*step(.35-skyline,y));
float2 windows=q*float2(33.,21.);
bg+=A*.83*step(.35-skyline,y)*step(.62,hash(floor(windows)))*aa(box((fract(windows)-.5)*20.,float2(4.,6.),0.));
// @facet_rain
float2 tileP=fract(turn(q,.75)*6.)-.5;
bg=mix(bg,F,.27*step(abs(tileP.x),abs(tileP.y))*step(.4,r));
front+=A*.4*exp(-abs(y+1.-2.*fract(T*.35))*15.);
// @pixel_surge
float2 pixel=floor(q*18.);
float block=step(.73,hash(pixel+floor(T*4.)))*step(.34,r);
bg=mix(bg,A,.87*block*step(.19,fract(y*18.)));
front+=F*.34*step(.98,hash(pixel-T*.02))*step(.91,fract(x*18.));
// @festival_silk
bg*=.45;
for(int j=0;j<3;j++){
 float2 lamp=q-float2(float(j-1)*.86+.06*sin(T*2.+j),-.32+.2*cos(3.*j)-.26*rise);
 float edgeL=length(lamp*float2(1.,.75));
 bg+=A*.9*exp(-4.3*edgeL);
 bg=mix(bg,A+F*.38*exp(-edgeL*6.),aa(540.*edgeL-113.)*(.86+.14*cos(lamp.y*141.)));
 bg=mix(bg,D,aa(box(float2(lamp.x,abs(lamp.y)-.276)*540.,float2(57,9),3.))+aa(abs(lamp.x)*540.-1.)*step(lamp.y,-.28));
}
// @satin_drape
float veil=.5+.5*cos(fabric*78.+sin(y*4.-T)*7.);
bg=mix(bg,F,.52*veil*pow(.5+.5*sin(76.*x+5.*sin(y*3.+T*.43)),2.));
front+=F*.24*exp(-14.*abs(y+.19*x-.45*sin(T)));
// @flag_rush
float pennant=y+.24*sin(x*3.-T*3.1)+.09*sin(8.*x-T*4.);
bg=mix(bg,A*(.55+.45*sheen),smoothstep(.15,.16,abs(pennant)));
bg=mix(bg,F*.84,step(.38,abs(pennant))*step(abs(pennant),.41));
bg=mix(bg,D,disc(float2(x,pennant)*540.,120.*rise));
// @origami_pleats
float2 crease=turn(q,-.4+.22*rise);
float paper=fract((crease.x+.7*abs(crease.y))*(2.5+.72*sin(T)));
bg=mix(F,B,.14+.72*paper)*(.75+.25*step(0.,crease.y))+.045*grain;
bg=mix(bg,A,step(.49,paper)*step(paper,.5)+aa(abs(crease.y)*540.-1.));
// @gold_streamers
bg*=.34;
for(int j=0;j<11;j++){
 float2 curlP=turn(q,.71);
 float gleam=cos(4.*curlP.y-3.*T+j*1.73);
 float strandDist=abs(curlP.x+.27*(j-5)+.12*sin(5.*curlP.y-T*1.8+j));
 bg+=mix(A,F,gleam*.5+.5)*(.91*aa(strandDist*540.-3.-14.*abs(gleam))+.32*exp(-38.*strandDist));
}
// @silk_knot
for(int j=0;j<3;j++){
 float2 lobe=turn(q,T*.34+tau*j/3.)-float2(0,.35);
 float strand=length(lobe*float2(1.7,1.))-.49;
 bg=mix(bg,mix(A,F,.32+.3*sin(33.*strand)),aa(540.*abs(strand)-42.));
 bg+=F*.29*exp(-168.*abs(strand+.035));
}
// @celluloid
float2 filmP=turn(q,-.23+.065*sin(T));
float filmY=fract(filmP.y*.89+T*.86);
bg=mix(D,bg,step(abs(filmP.x),.9)*step(.052,filmY));
bg=mix(bg,F,aa(box(float2(abs(filmP.x)-.82,fract(filmY*8.)*.14-.07)*540.,float2(25,18),6)));
bg=mix(bg,A,.7*step(abs(filmP.x),.73)*step(filmY,.026));
front+=F*.26*aa(abs(filmP.x-.48+.014*sin(T*12.))*540.-.8)+grain*.1;
// @flow_field
float streamline=y+.26*cos(3.*x-T)+.23*sin(5.*y+x+T);
float filament=fract(22.*streamline);
bg=D+.24*bg+mix(A,F,field)*aa(18.*abs(filament-.5)-.81)*(.48+.48*cos(x*3.+floor(22.*streamline)*.7-T*4.));
// @cable_sweep
bg=D+.15*bg;
for(int j=-4;j<=4;j++){
 float track=y-.15*j-.25*sin(2.*x+j*.58+T*1.8);
 float pulseX=x-3.8*fract(T*.58+j*.23)+1.9;
 bg+=A*.52*exp(-abs(track)*55.)+F*.87*exp(-length(float2(track,pulseX*.19))*42.);
}
// @venetian_fan
float2 fan=q-float2(0,.81);
float fanA=atan2(fan.x,-fan.y);
float rib=fract(11.*fanA);
float scallop=1.35+.042*sin(35.*fanA);
bg=mix(D,mix(bg,A,.24+.37*rib),step(abs(fanA),1.29*rise)*step(length(fan),scallop));
bg+=F*.72*step(abs(fanA),1.29*rise)*max(aa(540.*abs(length(fan)-scallop)-3.),step(.96,rib)*step(length(fan),scallop));
// @monsoon
float2 rain=turn(q,-.27)*float2(35.,4.);
rain.y-=T*3.1+hash(float2(floor(rain.x),0.))*6.;
front+=F*.27*aa(box((fract(rain)-.5)*float2(15.,131.),float2(.7,37),.5))*step(.35,hash(floor(rain)));
bg+=F*.5*pow(.5+.5*cos(T*4.),57.)*(1.-smoothstep(-.4,.33,y));
// @first_snow
for(int j=0;j<3;j++){
 float2 flake=(q+float2(.07*cos(T+y*2.+j),-T*(.12+.06*j)))*(13.-4.*j);
 float2 fleck=fract(flake)-.25-.42*hash(floor(flake));
 front+=F*.8*disc(fleck*52.,1.4+j*1.65)*step(.56,hash(floor(flake)-.8));
}
bg=mix(bg,F,.69*smoothstep(.57,.59,y+.13*cos(x*3.)));
// @maple_gust
float2 leafP=(q+float2(-T*.66,-T*.18+.26*cos(4.*x-T)))*3.;
float leafID=hash(floor(leafP));
float2 leaf=turn(fract(leafP)-.5,T*2.+tau*leafID);
float teeth=.13+.072*sin(7.*atan2(leaf.y,leaf.x));
bg=mix(bg,mix(A,F,.36*leafID),aa(156.*(length(leaf)-teeth))*step(.36,leafID));
// @gala_confetti
float watch=atan2(x,-y)+.127*(hit-T);
bg=D+bg*.13;
bg+=F*.78*ringMask(q*540.,360.,23.)*step(.91,cos(a*60.));
bg+=A*(ringMask(q*540.,407.,2.)+step(.9996,cos(watch))*step(r,.64));
front+=F*impact*exp(-abs(r-.76)*9.);
// @sakura_drift
float2 branch=turn(q,.47);
float stem=branch.y+.39+.11*sin(branch.x*4.);
bg=mix(bg,D,aa(540.*abs(stem)-7.)*step(branch.x,.74));
for(int j=0;j<8;j++){
 float sx=.71-.29*j;
 float2 bud=branch-float2(sx,-.39-.11*sin(sx*4.));
 float petal=.091+.034*sin(atan2(bud.y,bud.x)*5.+.3*T+j);
 bg=mix(bg,A,aa(540.*(length(bud)-petal*rise)));
 bg+=F*.93*disc(bud*540.,9.);
}
// @forge_embers
float2 coal=turn(q,.2)*float2(26.,5.)+float2(0,T*2.);
bg=D+bg*.12+A*(.45+.7*field)*exp(-abs(y-1.)*2.7);
front+=mix(A,F,.48)*step(.84,hash(floor(coal)))*exp(-length((fract(coal)-.5)*float2(12.,3.)));
// @perseids
bg+=F*step(.9,hash(floor(q*38.)))*disc((fract(q*38.)-.5)*17.,1.);
for(int j=0;j<6;j++){
 float2 meteor=turn(q,.63)-float2(4.*fract(.61*T+.35*j)-2.,.32*(j-3));
 bg+=F*exp(-127.*abs(meteor.y)-abs(meteor.x)*3.)*step(meteor.x,0.)+A*exp(-31.*length(meteor));
}
// @hanabi
bg*=.28;
for(int j=0;j<3;j++){
 float age=fract(.44*T+.34*j);
 float2 shell=q-float2((j-1)*.86,-.4+.23*cos(4.*j)+.64*age*age);
 float ray=atan2(shell.y,shell.x);
 float burst=.77*easeOut(age)*(.88+.12*sin(7.*ray));
 bg+=mix(A,F,.38*j)*(1.-age)*exp(-15.*abs(length(shell)-burst))*(.21+1.6*pow(.5+.5*cos(47.*ray),8.));
}
// @fireflies
float reed=x*24.+.58*sin(T*2.+y*4.);
bg=mix(bg,D,aa(18.*abs(fract(reed)-.5)-2.)*step(.26+.68*hash(float2(floor(reed),1.)),y));
float2 marsh=q*4.+float2(.32*sin(1.7*T+4.*y),.28*cos(6.*x+T));
float life=hash(floor(marsh));
float ember=length(fract(marsh)-.5);
front+=A*step(.61,life)*(.56+.44*sin(3.*T+life*31.))*(2.1*exp(-17.*ember)+.42*exp(-6.*ember));
// @desert_wind
for(int j=0;j<6;j++){
 float ridge=y+.24-.17*j-.16*sin(2.4*x+j+T*(.1+.05*j));
 bg=mix(bg,mix(B,D,.13*j)+A*.57*exp(-ridge*ridge*70.),smoothstep(0.,.008,ridge));
 bg+=F*.12*exp(-abs(ridge)*8.)*sin(182.*ridge-4.*T);
}
front+=grain*.084;
// @light_speed
float sector=floor(theta*71.);
float streak=hash(float2(sector,1.));
float trail=fract(.4*depth+streak*31.);
bg+=mix(A,F,streak)*pow(trail,6.)*step(.18,streak)*smoothstep(.15,.43,radius)*step(.81,fract(theta*71.));
// @subway_rings
float trackP=max(abs(vanish.x),abs(vanish.y)*1.59);
float subway=fract(1./(.15+trackP)+T*.8);
bg=mix(D,.4*bg+A*subway,.42+.45*subway);
bg+=F*.85*step(.94,subway)*smoothstep(.22,.38,trackP)*step(.88,abs(sin(theta*4.)));
bg+=F*.54*exp(-abs(abs(vanish.x)*.71-vanish.y)*93.);
// @violet_corridor
float2 hall=turn(vanish,.19*sin(T));
float passage=max(abs(hall.x)*1.28,abs(hall.y));
float door=fract(.78/(passage+.08)+T*.64);
bg=D+.16*bg+B*.47*door+A*exp(-48.*abs(door-.24));
bg+=F*.61*exp(-71.*abs(abs(hall.x)*1.28-abs(hall.y)));
// @helix_drive
bg*=.26;
for(int j=0;j<20;j++){
 float dx=fract(float(j)/20.-T*.13)*3.6-1.8;
 float dy=.58*sin(5.*dx+T*3.);
 bg+=A*.5*stroke(q*540.,float2(dx,-dy)*540.,float2(dx,dy)*540.,2.);
 bg+=F*disc((q-float2(dx,dy))*540.,17.)+A*disc((q-float2(dx,-dy))*540.,22.);
}
// @wire_valley
float terrain=abs(y+.12)-.19*cos(x*2.)+.085*sin(x*6.-T);
float2 gridP=float2(x,1.)/max(.05,terrain)+float2(0,T*2.);
float2 gridF=abs(fract(gridP*2.)-.5);
bg=mix(D,B,.23*field)+.11*bg+A*exp(-78.*abs(terrain));
bg+=F*(1.-smoothstep(.013,.052,min(gridF.x,gridF.y)))*smoothstep(.14,.72,terrain);
// @orbital_debris
bg*=.18;
float2 sat=turn(vanish,.36);
float orbitRad=length(sat*float2(.7,1.91));
bg+=B*.93*exp(-abs(orbitRad-.75)*31.)+F*.37*ringMask(sat*float2(.7,1.91)*540.,405.,3.);
bg=mix(bg,D+A*.77*pow(saturate(radius/.43),11.),disc(vanish*540.,232.));
bg+=F*disc((sat-float2(1.071*cos(T*2.),.393*sin(T*2.)))*540.,21.);
// @spiral_gate
float spiral=fract((theta+3.*log(radius)-T*2.)*5./tau);
bg=mix(bg,B*.48,step(.49,spiral));
bg+=mix(A,F,spiral)*exp(-43.*abs(spiral-.48));
// @laser_lanes
bg=D+bg*.11+B*.52*exp(-12.*abs(y+.12));
float lane=fract(x/max(.08,y+.12)*1.46);
bg+=A*.94*exp(-47.*abs(lane-.5))*smoothstep(-.1,.2,y);
bg+=F*.67*step(.87,fract(1./max(.08,y+.12)+T*2.))*step(.45,lane)*step(lane,.55)*step(0.,y);
// @hex_portal
float hex=radius*cos(fmod(theta+tau*2.+T*.23,tau/6.)-tau/12.);
float portal=fract(.86/(hex+.07)+T*.71);
bg=mix(D,bg,.31)+B*pow(portal,3.)+F*.63*step(.984,portal);
bg+=A*exp(-73.*abs(hex-.63*rise));
// @afterburn
float heat=fbm(float2(theta*9.,radius*9.-T*4.));
float fire=abs(radius-.41-.15*heat-.23*impact);
bg=D+.2*bg+A*(1.3*exp(-fire*6.)+.51*heat)+F*exp(-fire*47.);
sceneUV+=vanish*(heat-.5)*.084;
// @impact_lines
float blast=hash(float2(floor(a*71.),0.));
float speedLine=.21+blast*.64-.23*impact;
bg=mix(bg,D,smoothstep(speedLine,speedLine+.2,r)*step(.4,fract(a*71.)));
front+=F*impact*ringMask(q*540.,420.*saturate((T-hit)*2.1),5.);
// @brush_cascade
bg=F+grain*.07;
for(int j=0;j<6;j++){
 float brushP=x+.32*y-.41*(j-3)+.085*sin(y*5.+j);
 float inkEdge=.136+.048*noise2(float2(y*43.,float(j)));
 float endP=2.6*easeOut((T-.18*j)/1.45)-1.4+.22*noise2(float2(brushP*89.,1.));
 bg=mix(bg,(j==3?A:D),smoothstep(.0,.017,inkEdge-abs(brushP))*step(y,endP));
}
// @sumi_spatter
float2 splash=q*7.;
float2 mote=fract(splash)-.5;
float dye=hash(floor(splash));
bg=F+.11*grain;
bg=mix(bg,D,step(.44,dye)*disc(mote*69.,21.*pow(dye,4.)*rise));
bg=mix(bg,A,smoothstep(.15,.16,.68*rise-r+.42*(wash-.5)));
// @manga_slashes
float2 slash=turn(q,-.58);
float strip=fract(slash.x*1.71+.1*T);
bg=mix(bg,D,step(.67,strip)*step(slash.y,1.3*rise+strip-1.1));
bg=mix(bg,A,step(.05,strip)*step(strip,.09));
front+=F*impact*exp(-abs(slash.y)*31.);
// @ragged_paper
float tear=y-.42*(pulp-.5)-.37*(field-.5)+.2*x;
bg=mix(D+grain*.15,bg,smoothstep(-.072,-.07,tear));
bg=mix(bg,F,step(-.07,tear)*step(tear,.04));
bg=mix(bg,A,step(.04,tear)*step(tear,.069)*step(x,3.8*rise-1.9));
// @dot_screen
bg=F;
for(int j=0;j<3;j++){
 float2 screenP=turn(q,.26+.52*j)*17.;
 float dotsize=.49+.46*cos(2.4*x+1.86*y+T+j*1.8);
 float printMask=disc((fract(screenP)-.5)*32.,17.*dotsize);
 bg*=1.-printMask*(1.-(j==0?A:(j==1?B:D)))*.85;
}
// @calligraphic_swirl
float sweep=fract((a-T*.28)/tau+.5);
float swash=abs(r-.57+.18*sweep-.038*cos(3.*a)-.056*(pulp-.5));
bg=F+.08*grain;
bg=mix(bg,D,aa(540.*(swash-.16*sqrt(sweep)))*step(sweep,rise));
bg=mix(bg,A,aa(box((q-float2(.71,.57))*540.,float2(48,57),3.)));
// @dry_brush
float soot=fbm(float2((x+y)*3.,117.*y));
float charcoal=sin(5.*y+.91*sin(5.*x+T))+1.68*soot;
bg=mix(F,D,smoothstep(.61,.86,charcoal))+.16*grain;
bg=mix(bg,A,.64*step(1.47,charcoal)*step(charcoal,1.6));
// @lightning_fork
bg=D+bg*.11;
for(int j=-1;j<=1;j++){
 float bolt=x-.18*sin(9.*y)-.49*(noise2(float2(22.*y,floor(T*5.)))-.5)-float(j)*max(.0,y+.34)*.73;
 bg+=(A*.54*exp(-16.*abs(bolt))+F*exp(-120.*abs(bolt)))*(.4+1.45*impact);
}
// @cross_hatch
float2 hatch=turn(q,.67)+.082*float2(wash,pulp);
float shade=smoothstep(.2,.8,wash);
float cutA=step(1.-shade,fract(83.*hatch.x)),cutB=step(1.24-shade,fract(61.*hatch.y));
bg=mix(F,D,max(cutA,cutB))+.084*grain;
bg=mix(bg,A,.83*ringMask(q*540.,298.*rise,8.));
// @paint_drip
float drips=0.;
for(int j=-7;j<=7;j++){
 float2 drop=q-float2(j*.26,-.97+(1.13+.73*sin(j*4.))*easeOut(T*.51)+.12*sin(T+j));
 drips=max(drips,disc(float2(drop.x,max(drop.y,0.))*540.,52.+14.*cos(5.*j)));
}
bg=mix(F+grain*.073,mix(A,B,field),drips);
// @lava_lamp
float blobs=0.;
for(int j=0;j<7;j++){
 float2 blob=q-float2(1.19*cos(2.4*j+T*.48),1.53*sin(4.1*j-T*.58));
 blobs+=.14/(dot(blob,blob)+.034);
}
bg=mix(D+B*.28*field,A*.88+B*.21,smoothstep(1.2,1.24,blobs))+F*.3*exp(-abs(blobs-1.31)*7.);
// @cobalt_splash
float rim=r-.61*rise-.13*sin(8.*a+T)-.09*cos(13.*a-T*2.);
bg=mix(B,F,smoothstep(.03,.05,rim))+.12*bg;
bg=mix(bg,A,step(.05,rim)*step(rim,.088));
front+=F*pow(glint,4.)*.25;
// @mercury_flood
float metalWave=liquid.y-.42*sin(liquid.x*2.+T)-.16*sin(7.*x-T*.6);
float reflection=.5+.5*cos(metalWave*8.+sin(13.*metalWave));
bg=mix(D,F,pow(reflection,2.))+A*.34*exp(-abs(metalWave)*19.);
sceneUV.y+=.038*sin(metalWave*6.);
// @bubble_column
bg*=.48;
for(int j=0;j<15;j++){
 float2 bubble=q-float2(.77*sin(j*8.6+.62*T),2.6*fract(j*.344-T*(.17+.007*j))-1.3);
 float sz=63.+37.*sin(float(j)*1.63);
 bg+=A*.5*ringMask(bubble*540.,sz,2.)+F*.73*disc(bubble*540.+sz*.45,sz*.121);
}
// @rain_puddles
bg*=.45;
for(int j=0;j<9;j++){
 float life=fract(T*.61+.37*j);
 float2 pool=q-float2(1.2*sin(4.*j),.84*cos(2.6*j));
 float dist=length(pool*float2(1.,2.2));
 bg+=mix(A,F,.7)*(1.-life)*(ringMask(float2(dist,0)*540.,371.*life,2.)+.46*exp(-41.*abs(dist-life*.56)));
}
// @contour_flow
float contour=field+.1*caustic;
float isopleth=fract(21.*contour);
bg=mix(D,B,saturate(floor(7.*contour)/6.))+F*.62*exp(-42.*abs(isopleth-.5));
bg=mix(bg,A,step(.39,contour)*step(contour,.406));
// @oil_slick
float interference=caustic*3.1+field*13.;
float3 oil=.5+.5*cos(float3(0.,2.09,4.19)+interference);
bg=mix(D,oil,.32+.44*field)+.32*F*glint;
// @whirlpool
float vortex=a*8.+24.*sqrt(r)-5.*T+1.6*caustic;
bg=mix(D,B,.5+.46*sin(vortex))+A*.68*pow(.5+.5*cos(vortex),12.);
bg*=smoothstep(.0,.37,r);
sceneUV=turn(sceneUV-.5,.29*exp(-r)*sin(u*3.14))+.5;
// @tidal_bore
float crest=y-.19*sin(3.*x+T)+.09*caustic+.36*sin(T*1.6);
bg=mix(mix(F,A,.35*field),bg,smoothstep(-.04,.04,crest));
bg+=F*.63*exp(-abs(crest)*14.)+F*.35*step(.62,field)*step(abs(crest),.24);
// @shard_blast
float shock=r-1.32*saturate((T-hit+.21)*1.37);
bg*=.46+.47*step(.0,shock);
front+=F*exp(-21.*abs(shock))*win(hit-.21,hit+.49,T);
sceneUV+=q*.061*impact*facet;
// @obsidian_ridge
float ridge=y+.24-.25*cos(3.*x)-.19*abs(fract(x*4.)-.5)-.28*facet;
bg=mix(D+F*.17*exp(-abs(y)*4.),bg*.52,smoothstep(.0,.013,ridge));
bg+=A*.83*exp(-abs(ridge)*21.)+F*.12*spec;
// @diamond_hail
float2 cutP=turn(q,-.22)*3.+float2(.0,-1.3*T);
float2 diamond=abs(fract(cutP)-.5);
float bevel=diamond.x*1.3+diamond.y;
bg+=F*.57*exp(-abs(bevel-.37)*59.)+A*.46*step(bevel,.37)*step(diamond.x,diamond.y);
// @tessellate
float2 tri=turn(q,.21*T)*4.;
tri.x+=tri.y*.5;
float tileShade=hash(floor(tri));
float bevel=step(fract(tri.x)+fract(tri.y),1.);
bg=mix(D,B,.38*bevel+.45*tileShade)+mix(A,F,tileShade)*.56*step(.77,cos(T*2.+tileShade*tau+bevel));
// @prism_split
float spectrum=y-.18*min(x,0.);
float3 glassRGB=.5+.5*cos(float3(1.,3.,5.)+spectrum*9./max(.3,x));
bg*=.31;
bg+=(x<0.?F:glassRGB)*exp(-abs(spectrum)*7./max(.12,x));
bg+=F*.61*aa(540.*abs(max(y-.31,abs(x)*.87-.5*y-.26))-2.);
// @cracked_ice
float ice=seam+.03*(field-.5);
bg=mix(B,F,.26+.36*facet+.21*spec);
bg=mix(bg,D,.79*exp(-abs(ice)*71.)*smoothstep(.01,.13,1.38*rise-r));
bg+=F*.41*exp(-abs(ice-.031)*87.);
// @glass_squall
float2 splinter=turn(q,-.79)*float2(24,2.1)+float2(0,-T*2.);
float sliver=hash(floor(splinter));
bg+=F*.38*step(.66,sliver)*aa(abs(fract(splinter.x)-.5)*22.-6.*fract(splinter.y));
sceneUV.x+=.051*(sliver-.5);
// @gold_fault
float path=x+.26*sin(y*3.+T*.29)+.24*(noise2(float2(y*13.,0.))-.5);
float molten=smoothstep(.0,.17,-1.1+2.55*saturate((T-.2)/(hit-.14))-y);
float fix=min(abs(path),seam+.02*abs(path));
bg=D*(.44+facet)+B*.19*spec+.03*grain;
float gold=molten*(exp(-fix*92.)+.31*exp(-fix*15.));
bg+=A*gold+F*.46*molten*exp(-abs(path)*164.);
front+=A*gold*(.17+.6*impact);
// @crystal_caves
float vault=abs(y)-1.+.64*facet+.17*sin(8.*x);
bg=mix(D+B*.46*exp(-abs(x)*2.),bg,smoothstep(-.02,.02,vault));
bg+=A*.48*exp(-abs(vault)*11.);
front+=F*.59*spec*exp(-abs(x-.64*sin(T))*32.);
// @flint
bg*=.21;
float2 sparkP=q-float2(.14,-.07);
float ray=atan2(sparkP.y,sparkP.x);
float sparkID=hash(float2(floor(ray*38.),0.));
float burst=fract((T-hit)*1.13);
bg+=A*exp(-length(sparkP)*6.)+.71*F*impact;
front+=A*step(.71,sparkID)*step(.81,fract(ray*38.))*exp(-17.*abs(length(sparkP)-burst*sparkID*1.8))*(1.-burst);
// @aurora
float curtain=x+.33*y+.18*sin(4.*x+T);
float hem=y+.21+.31*cos(3.*curtain+.5*T)+.09*sin(curtain*7.);
float strength=.38+.62*noise2(float2(curtain*61.,T));
bg=D+.12*bg+mix(A,B,smoothstep(-.86,.02,hem))*strength*exp(-abs(hem)*2.1)*step(hem,.08);
bg+=F*.34*exp(-29.*abs(hem))+F*.77*step(.91,hash(floor(q*22.)))*disc((fract(q*22.)-.5)*24.,1.4);
// @solar_flare
float solar=r-.48*rise-.013*sin(23.*a+T*3.);
float corona=noise2(float2(a*48.,r*3.-T));
bg=D+.12*bg+A*exp(-abs(solar)*(11.-9.*corona))+F*.85*exp(-abs(solar)*91.);
bg=mix(bg,D,step(solar,-.006));
front+=A*impact*exp(-74.*abs(y+.37));
// @prism_rays
float2 refractP=turn(q,-.57+T*.08);
float refractY=refractP.y/(.1+abs(refractP.x));
bg*=.2;
for(int j=-3;j<=3;j++){
 float3 spectral=.55+.45*cos(float3(0.,2.1,4.2)+j*.73);
 bg+=spectral*exp(-abs(refractY-.17*j)*47.)+.06*F*exp(-abs(refractY-.17*j)*3.);
}
// @chromatic_fan
float dialR=length(z),dialA=atan2(z.y,z.x);
float3 ice=float3(.80,.88,.99);
bg=D+B*(.64*exp(-dialR*.0021)+.22*field);
float orbitR=386.*rise+42.*sin(3.*dialA-3.1*T)*rise+25.*sin(4.5*T+dialA*4.);
for(int j=0;j<20;j++){
 float f=float(j)/19.;
 float bearing=dialA+(f-.5)*1.3;
 float rad=orbitR*(.42+.76*f)+49.*sin(6.*dialA+2.*T)*rise*f+48.*sin(bearing*3.-T*3.);
 bg+=mix(ice,A,f)*aa(abs(dialR-rad)-.91)*(.55+.45*cos(bearing*3.1+2.*T))*(1.-.86*win(1.7,4.6,T));
}
bg+=.58*ice*ringMask(z,448.*rise,1.3)*smoothstep(.86,.99,cos(dialA*120.+2.45*T));
bg+=A*(disc(z,15.*rise)+ringMask(z,440.*rise,2.4)*step(fract((dialA+.131*T)/tau),.081));
float2 registerP=abs(z)-center*.84;
front+=.62*ice*(stroke(registerP,float2(-13,0),float2(13,0),1.)+stroke(registerP,float2(0,-13),float2(0,13),1.));
front+=A*exp(-abs(z.y+52.*sin(T))*.019-abs(z.x-170.)*.002-abs(T-4.91)*7.);
// @bokeh_fall
bg*=.22;
for(int j=0;j<16;j++){
 float2 blur=q-float2(1.68*sin(7.*j+T*.18),2.72*fract(.347*j-T*.086)-1.36);
 float b=length(blur)-.074-.118*(1.+cos(2.31*j));
 bg+=mix(A,B,.5+.5*cos(float(j)))*(.37*(1.-smoothstep(-.04,.04,b))+.31*exp(-abs(b)*23.));
}
// @horizon_scan
float arc=y-.23+.22*x*x;
bg=D+.09*bg+B*.73*exp(-abs(arc)*6.)+A*.84*exp(-abs(arc)*71.);
bg=mix(bg,D,step(.02,arc));
front+=F*exp(-6.*abs(x-1.6*sin(T*.64))-55.*abs(arc));
// @fiber_optic
bg*=.31;
for(int j=0;j<18;j++){
 float fibre=y-.041*(j-9)-.36*sin(1.67*x+j*.18+T);
 float moving=x-4.*fract(.49*T+j*.081)+2.;
 bg+=B*.78*exp(-263.*abs(fibre))+F*exp(-length(float2(fibre,moving*.13))*61.);
}
// @polar_lights
bg*=.27;
for(int j=1;j<=10;j++){
 float line=length(float2(abs(x)-.85,y*(1.+.11*j)))-.122*j;
 bg+=mix(A,F,.052*j)*exp(-148.*abs(line))*(.54+.46*sin(8.*a+3.*T+j));
}
bg=mix(bg,D,disc(q*540.,152.));
// @light_leak
float burn=x+.81+.34*sin(T*1.6)+.27*y+.23*field;
bg=mix(D,.42*bg,.8)+A*exp(-2.*abs(burn))+.82*F*exp(-17.*abs(burn));
front+=A*.5*exp(-abs(y+.78)*9.)+grain*.1;
// @caustic_ribbons
float2 water=q;
bg=D+.14*bg;
for(int j=0;j<5;j++){
 water+=.14*cos(water.yx*6.+T+float(j));
 float fold=sin(water.x*6.+T)+cos(water.y*6.-T);
 bg+=mix(A,B,.21*j)*.4*exp(-abs(fold)*9.);
}
front+=F*.16*exp(-abs(sin(x*5.+y*2.+T))*4.);
// @checker_flip
float board=step(1.,fmod(abs(index.x+index.y),2.));
float flip=cos(T*2.9-.41*index.x-.23*index.y);
float tileFace=aa(box(sub*45.,float2(21.*abs(flip),21.),.8));
bg=mix(D,mix(A,F,abs(board-step(0.,flip))),tileFace*.88);
// @hex_swarm
float2 honey=q*5.2;
float2 unit=float2(1.,1.73205);
float2 h1=honey-unit*floor(honey/unit+.5);
float2 h2=honey-unit*(floor(honey/unit)+.5);
float2 hex=abs(length(h1)<length(h2)?h1:h2);
float wall=max(hex.x,dot(hex,float2(.5,.866)));
float comb=.5+.5*cos(length(honey-hex)-T*2.);
bg=D+B*.49*comb+A*exp(-abs(wall-.44)*83.)+F*.38*step(wall,.31)*pow(comb,5.);
// Cluster the reflective cells around a moving hive.
sceneUV.x+=.018*step(.5,fract(sceneUV.y*7.));
opacity=.94*smoothstep(.04,.18,1.27*rise-r+.16*cos(a*6.));
front+=A*impact*exp(-abs(wall-.44)*83.)*.41;
// @neon_blinds
float slat=fract(y*8.+.22*T);
float slope=.5+.5*sin(T*2.4+y);
bg=mix(D,B,slat*.62)+A*exp(-56.*abs(slat-slope))+.16*bg;
bg*=.68+.32*cos(x*2.+T);
front+=F*.32*exp(-abs(x+.96*sin(T))*15.);
// Stretch the shutters across the entire window.
sceneUV.x=.5+.091*(sceneUV.x-.5);
opacity=.28+.64*smoothstep(.14,.2,slat);
front+=A*.41*exp(-42.*abs(slat-slope));
// @binary_curtain
float columnID=hash(float2(index.x,0.));
float rollY=coord.y-T*(3.+columnID*13.);
float2 digit=float2(sub.x,fract(rollY)-.5);
float code=hash(float2(index.x,floor(rollY)));
float bit=code<.5?ringMask(digit*float2(58.,38.),11.,2.):aa(box(digit*44.,float2(2.,14.),1.));
float phosphor=fract(rollY*.041+columnID);
bg=D+mix(A,F,pow(phosphor,17.))*bit*phosphor;
sceneUV.y+=.21*(columnID-.5)*sin(u*3.14);
opacity=.12+.65*phosphor;
front+=A*.48*bit*pow(phosphor,4.);
// @radial_mosaic
float paneR=r*7.1;
float paneA=(a+T*.14)*(floor(paneR)+1.)*6./tau;
float lead=min(abs(fract(paneR)-.5),abs(fract(paneA)-.5));
float dye=hash(floor(float2(paneR,paneA)));
bg=mix(D,mix(B,A,dye)*(.81+.19*cos(2.*T+dye*7.)),smoothstep(.0,.065,lead));
bg+=F*.32*exp(-abs(r-.73)*33.);
// Fold the polished glass into twelve mirrored petals.
float rose=abs(fract(a*6./tau+.5)-.5)*tau/6.+.38*T;
sceneUV=.5+float2(cos(rose),sin(rose))*r*.35;
opacity=.92*smoothstep(.0,.09,lead)*(1.-smoothstep(.76,.82,r));
front+=F*.59*ringMask(q*540.,431.,2.);
// @falling_tiles
float dropID=hash(float2(index.x,0.));
float fall=fract(.37*T+dropID);
float2 falling=turn(float2(sub.x,fract(coord.y-18.*fall*fall)-.5),fall*1.57);
float chip=aa(box(falling*45.,float2(16.),1.));
bg=mix(D,mix(B,F,dropID),chip*smoothstep(0.,.16,fall)*(1.-smoothstep(.84,1.,fall)));
sceneUV.x+=.036*sin(5.*y+T);
opacity=.94*(1.-smoothstep(.66,.99,fall));
// @spiral_pixels
float2 path=float2(16.*a/tau,log(max(r,.01))*5.-2.*T);
path.x+=floor(path.y)*.43;
float2 spiral=fract(path)-.5;
float tileInk=.5+.5*cos(floor(path.x)*1.57+floor(path.y)*.52+T);
bg=D+mix(B,A,tileInk)*aa(box(spiral*48.,float2(21.),4.))*smoothstep(.06,.32,r);
sceneUV=.5+turn(q,.91*log(max(.05,r))+.24*T)*.26;
opacity=.85*smoothstep(.1,.45,r);
// @accordion_blocks
float panel=fract(x*4.+.39*sin(T*2.)+.07*y);
float pleat=abs(2.*panel-1.);
bg=mix(B,D,.93*pleat)+F*.29*step(.5,panel);
bg=mix(bg,A,step(.91,pleat)*step(.3,fract(y*7.+T)));
sceneUV.y+=.082*pleat*sin(u*3.14);
sceneUV.y=.5+(sceneUV.y-.5)*.23;
opacity=.28+.64*pleat;
// @barcode_wipe
float scanX=x+.27*T+.11*sin(T*2.);
float tickWidth=hash(float2(floor(scanX*69.),0.));
float barcode=step(.51,tickWidth)*step(abs(y),.61+.13*tickWidth);
bg=mix(F,D,barcode);
bg=mix(bg,A,aa(540.*abs(x-1.42*sin(T*1.9))-5.));
// @glitch_bands
float sync=hash(float2(floor(y*17.),floor(T*8.)));
float fault=step(.68,sync);
float offset=fault*(sync-.81);
float3 channels=.5+.5*cos(19.*float3(x+offset,x,x-offset)+3.*T);
bg=mix(bg,channels,.66*fault)+grain*.15;
bg*=.84+.16*sin(p.y*1.31);
sceneUV.x+=offset;
opacity=.64+.32*fault;
front+=.23*fault*channels;
