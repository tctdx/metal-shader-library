// Two opposing screen prints pulled apart on a torn fibre edge.
float seam=z.x*polarity+.34*z.y+160.*drift+(.5-enter)*410.+205.;
float tear=seam+53.*(fbm(float2(z.y*.022,41.))-.5)+10.*(hash(floor(z))-.5);
float side=step(0.,tear);
float split=(1.-enter)*180.+41.+32.*leave;
float2 d=polarity*float2((side-.5)*split,.08*z.y);
float3 plate=TAP(d);
float l=luma(plate);
float3 warm=mix(float3(.052,.007,.013),float3(1.,.31,.1),smoothstep(.12,.77,l));
float3 cool=mix(float3(.018,.021,.071),float3(.73,.92,1.),smoothstep(.08,.75,l));
float screenDot=sin(dot(z,float2(.67,.62)))*cos(dot(z,float2(-.64,.71)));
float3 print=mix(cool,warm,side)*(.91+.09*step(.12,screenDot));
c=mix(plate,print,.71+.28*side);
c=mix(c,night,.77*exp(-abs(tear-13.)*.043));
c=mix(c,float3(1.,.963,.824),aa(abs(tear)-5.-6.*hash(floor(z*.44))));
slant=.07;
