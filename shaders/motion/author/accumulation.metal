// A travelling contact print. The stagger is measured from the centre frame.
float width=unitBox.y<1300.?640.:412.;
float height=width*unitBox.y/unitBox.x;
float2 pitch=float2(width+21.,height+36.);
float2 film=turn(z,polarity*(.1+.05*drift));
film*=.39+.72*enter-.45*leave;
film.x+=drift*width*.49;
float column=floor(film.x/pitch.x+.5);
film.y+=sin(column*1.6)*height*(.45*drift+.24);
float2 tileID=floor(film/pitch+.5);
float2 v=film-tileID*pitch;
float2 bounds=float2(width,height)*.5;
float index=abs(tileID.x)+abs(tileID.y);
float phase=easeOut((u-.062*index)*5.);
float2 lens=v/float2(width,height);
float2 sampleUV=lens*(.84+.13*phase)+.5;
float3 pic=getRGB(src,sampleUV);
float3 emulsion=mix(float3(1.,.23,.084),accent,.63);
float3 shadow=night+float3(.039,.015,.04);
float l=luma(pic);
if(index>0.){
 float tint=hash(tileID+cutIndex+5.);
 float3 bleach=mix(shadow,emulsion,smoothstep(.13,.74,l));
 if(tint<.36)bleach=mix(shadow,float3(.965,.92,.78),smoothstep(.09,.77,l));
 if(tint>.74)bleach=mix(shadow,emulsion,smoothstep(.08,.75,1.-l));
 pic=mix(pic,bleach,.93);
 pic*=.91+.09*smoothstep(-.4,.43,sin(1.43*v.x+v.y)*sin(v.y*1.27));
}
float rounded=box(v,bounds*float2(.75+.25*phase,phase),7.);
c=mix(float3(.036,.024,.027),pic,aa(rounded));
float perf=box(float2(fmod(abs(v.x)+8.,24.)-12.,abs(v.y)-bounds.y-9.),float2(6.,4.),1.8);
c=mix(c,float3(.87,.75,.54),aa(perf)*.7);
c+=emulsion*.32*exp(-abs(film.x+unitBox.x*(.5-u))*.014);
slant=.078*polarity;
anchor.y=.18*unitBox.y;
