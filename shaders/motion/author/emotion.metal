// Warm halation, gate weave, floating defocused highlights.
float2 jitter=float2(sin(floor(t*18.)*7.),cos(floor(t*18.)*3.))*1.5;
float3 original=TAP(jitter);
float gray=luma(original);
float3 brown=mix(float3(.093,.043,.063),float3(1.,.87,.63),smoothstep(.0,1.,gray));
c=mix(original,brown,.41);
float haze=0.;
for(int i=0;i<8;i++){
 float2 ray=turn(float2(24.,0.),float(i)*.7854);
 haze+=max(0.,luma(TAP(ray))-.59);
}
c+=float3(.17,.047,.016)*haze;
float edgeLight=exp(-abs(z.x*polarity-unitBox.x*(.47+.114*cos(4.5*u))+.19*z.y)*.0034);
c+=float3(.93,.212,.049)*edgeLight;
for(int i=0;i<4;i++){
 float n=float(i);
 float spacing=172.+53.*n;
 float2 seed=(z+float2(sin(drift*2.+n)*85.,drift*(83.+n*31.)))/spacing;
 float2 cell=floor(seed);
 float r=hash(cell+n*12.);
 float2 q=(fract(seed)-.5)*spacing;
 float radius=3.+pow(r,6.)*spacing*.36;
 float bokeh=(1.-smoothstep(radius*.7,radius+4.,length(q)))*(.32+.68*pow(sin(u*2.+r*5.),2.));
 c+=float3(1.,.59,.249)*bokeh*(.08+.33*smoothstep(220.,640.,length(z)));
}
c*=1.-.33*dot(uv-.5,uv-.5);
slant=.048*polarity;
