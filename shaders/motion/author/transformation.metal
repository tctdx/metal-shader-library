// Liquid lens with chromatic dispersion and a polished Fresnel rim.
// The centre remains clear. Only the moving perimeter refracts the shot.
float2 lens=z+float2(35.*sin(4.6*u)*polarity,unitBox.y*.087);
float radius=length(lens);
float theta=atan2(lens.y,lens.x);
float wave=41.*sin(3.*theta+5.*u)+17.*sin(7.*theta-8.*u)+6.*cos(11.*theta-3.*u);
float edge=radius-(342.+92.*enter+103.*drift+305.*leave)+wave;
float shell=exp(-abs(edge)*.012);
float2 n=lens/max(radius,1.);
float ripple=sin(.043*edge+u*5.)+.18*sin(.149*edge-u*12.);
float2 disp=n*shell*(56.*ripple-26.)+float2(-n.y,n.x)*shell*wave;
float3 refraction=float3(TAP(disp+n*5.*shell).r,TAP(disp).g,TAP(disp-n*5.*shell).b);
float3 pearl=mix(float3(.57,.766,.925),float3(1.,.823,.577),.5+.5*cos(theta*3.+.029*edge+u*5.));
float caustic=pow(abs(cos(edge*.062+1.6*ripple)),22.);
float shine=pow(abs(sin(theta*2.+u*3.+ripple*.29)),5.);
c=mix(c,refraction,saturate(shell*2.7));
c=mix(c,night,smoothstep(0.,250.,edge)*.45);
c=mix(c,pearl,.18*shell);
c+=pearl*(caustic*.41+.14)*shell*(.23+shine);
c+=pearl*(.35+shine)*(.94*exp(-abs(edge)*.27)+.6*exp(-abs(edge+28.)*.56));
c+=pearl*shine*.15*exp(-abs(edge)*.007);
