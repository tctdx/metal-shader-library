// Offset print. Separate the red and black plates during the shutter pull.
float shade=luma(c);
float3 pulp=float3(1.,.945,.799);
float tooth=hash(floor(p*.35));
float2 dots=turn(p,.53)/6.7;
float raster=disc((fract(dots)-.5)*6.7,3.8*sqrt(saturate(1.-shade)));
float3 duotone=mix(coal,pulp,smoothstep(.14,.73,shade));
c=mix(c,duotone,.25);
c=mix(c,coal,raster*.11);
float perim=min(p.x,1080.-p.x);
c=mix(c,signal,aa(perim-9.-tooth*3.));
