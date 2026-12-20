{
    // One design unit is 1/1080 of the short side. The frame expands around its centre.
    float2 keep=p, canvas=1080.f*size/min(size.x,size.y);
    p=uv*canvas;
    float2 center=.5*canvas,z=p-center;
    float W=canvas.x,H=canvas.y;
    bool portrait=H>W;
    const int V=$VAR, layout=$LAYOUT, change=$WIPE, camera=$CAM;
    const float3 D=$INK,F=$LIGHT,B=$TINT,A=$ACCENT;
    const float start=$SHOT,hit=$HIT,reveal=$REVEAL;
    float T=t*$RATE, u=saturate((T-start)*.25f), pan=2*u-1;
    float rise=smoothstep(.03,1.31,T), impact=exp(-abs(T-hit)*5.8);
    float cut=smoothstep(reveal-.77,reveal+.48,T);
    float settle=easeOut((T-reveal+.04)/.92);
    float2 sceneUV=uv;
    float zoom=1, roll=0;
    float2 shift=0;
    if(camera==1){zoom=1.62-.58*easeOut(u)+.04*impact;shift=float2(.015*sin(4*u),.023*pan);}
    if(camera==2){zoom=1+.22*u*u+.058*impact;roll=.05*pan;}
    if(camera==3){zoom=1.23;shift=float2(-.085*pan,.025*cos(4.1*u));roll=-.058*pan;}
    if(camera==4){zoom=1.1+.36*pan*pan;shift=float2(.023*sin(u*tau),-.025*pan);}
    if(camera==5){zoom=1.29;shift=float2(.02*cos(T),.1*pan);roll=.061*pan;}
    if(camera==6){zoom=1.39-.2*sin(u*3.14);roll=.36*pan+.075*sin(T*2.7);}
    sceneUV=turn(z,roll)/(zoom*canvas)+.5+shift;
    float2 focus=turn(z,-roll*.7)/zoom+shift*canvas;
    float2 q=focus*(1.+.38*(1.-rise))*.001851852;
    float x=q.x,y=q.y,r=length(q),a=atan2(q.y,q.x);
    float grain=hash(floor(p*.87)+floor(T*18))-.5;
    float field=fbm(q*2.4+float2(.08*T,-.12*T));
    float3 bg=mix(D,B,.23*field+.14*exp(-r*r));
    float3 front=0;
    float opacity=1.;
    $WORLD
    $DETAIL

    // The plate carries its original alpha. Subpixel movement comes from bilinear sampling.
    float gate=smoothstep(0.,.09,u)*(1.-smoothstep(.85,1.,u));
    if(gate>0.){
        float2 loc=clamp(sceneUV*size-.5,0.f,size-1.f);
        uint2 lo=uint2(loc),hi=min(lo+1,uint2(size)-1);
        float2 f=fract(loc);
        float4 plate=mix(mix(src.read(lo),src.read(uint2(hi.x,lo.y)),f.x),
                         mix(src.read(uint2(lo.x,hi.y)),src.read(hi),f.x),f.y);
        float weight=gate*opacity;
        float3 pigment=plate.rgb*(.81+.19*F)+.045*B*plate.a;
        bg=bg*(1.-weight*plate.a)+pigment*weight;
    }
    bg+=front;
    bg+=.065*impact*A*exp(-.65*r*r);
    bg*=1.-.24*smoothstep(.7,1.95,length(uv*2.-1.)*1.14);
    float w=min(W,2010.f), h=min(H,2000.f);
    float mark=glyph(atlas,rects[2],p,center+float2(.19*w*pan,0),min(w*.76,900.f)*(.54+.5*rise));
    if(layout==0||layout==5||layout==8)bg=mix(bg,F,.14*mark*win(0.,start+.25,T));

    // Ten different transition geometries. The sound accent lands at the midpoint.
    float2 v=uv*2.-1.;
    float d=0;
    if(change==0) d=length(v)*.65-.45;
    if(change==1) d=(v.x+.36*v.y)*.37+.03*sin(14*v.y+T);
    if(change==2) d=.26*sin(4*a+5*r-T*3.)+.18*length(v)-.1;
    if(change==3) d=v.y*.45+.17*(field-.5)+.065*sin(x*6.-T*3.);
    if(change==4) d=.28*cos(a*3+T)+.22*abs(v.x);
    if(change==5) d=.57*(fbm(q*4.+T*.18)-.5)+.22*v.y;
    if(change==6) d=.32*(v.x-v.y)+.16*(hash(floor(v*9.))-.5);
    if(change==7) d=.39*v.x-.18*v.y+.036*sin(floor(p.y/25.)*.43+T*3.);
    if(change==8) d=abs(v.y)*.82-.36+.1*fract(v.x*8.);
    if(change==9) d=.36*v.x+.29*(hash(float2(floor(p.y/29.),0.))-.5);
    float edge=d-1.86*(cut-.5);
    float cover=1.-smoothstep(-.003,.003,edge);

    float typeWidth=min(.8*w, (.265*h)*rects[0].z/rects[0].w);
    float underWidth=min(.56*w, (.039*h)*rects[1].z/rects[1].w);
    float3 card, fg, rule;
    float2 at=center;
    float subY=0.;

    float sizeTitle=typeWidth*(1.09-.09*settle);
    float alpha=settle;
    float2 displaced=p;
    // Keep an echo of the moving set on the title card.
    bool pale=layout==0||layout==1||layout==4||layout==7||layout==8;
    fg=pale?D:F;
    rule=pale?mix(D,A,.63):mix(F,A,.8);
    card=pale?mix(F,saturate(bg),.09+.13*field):mix(D,saturate(bg),.18+.32*field);
    if(layout==0){
        at.y+=70.*(1.-settle);subY=.211*h;
        alpha=aa(z.x+typeWidth*(.52-1.15*settle));
        for(int j=-3;j<=3;j++){
            float2 b=turn(z+float2(23*j,h*.251),-.37);
            card=mix(card,rule,aa(box(b,float2(6,5.+settle*(39.+21.*cos(T*4+j))),5)));
        }
    }else if(layout==1){
        at.x=.105*W+typeWidth*.5;at.y=.604*H;subY=.29*h;
        sizeTitle=typeWidth; displaced.x+=118.*(1.-settle);
        float sun=disc(z-float2(w*.221,-h*.221),h*.131*settle);
        card=mix(card,A,sun);
        card=mix(card,D,.7*stroke(p,float2(W*.105,H*.368),float2(W*.105+W*.79*settle,H*.368),1.2));
    }else if(layout==2){
        float cell=floor(p.x/(w/14.));
        displaced.y+=cos(cell*3.14)*340*(1.-settle);subY=.217*h;
        card=mix(card,rule,step(.91,fract(p.x*24./W))*step(.46,abs(uv.y-.5)));
    }else if(layout==3){
        at.y=.37*H;subY=.087*h;
        displaced.x+=27*sin(z.y*.035+T*7.)*(1.-settle);
        card=mix(card,A,.68*aa(abs(z.y-.225*h)-2.5)*step(abs(z.x),.34*w*settle));
        card+=.035*sin(p.y*.82);
    }else if(layout==4){
        subY=.199*h;
        card=mix(card,rule,.46*ringMask(z,h*(.321+.016*sin(T)),1));
        card=mix(card,D,.45*ringMask(z,h*.355,7.)*step(.91,cos(atan2(z.y,z.x)*100)));
        sizeTitle=typeWidth*(.7+.3*settle);
    }else if(layout==5){
        displaced=turn(z,-.086)+center;subY=.235*h;
        float2 trail=displaced-center;
        card=mix(card,A,.55*glyph(atlas,rects[0],trail+float2(18,13),float2(0),sizeTitle));
        card=mix(card,fg,.12*glyph(atlas,rects[0],trail-float2(32,23),float2(0),sizeTitle));
    }else if(layout==6){
        at.y=H*.49; subY=-.245*h;
        displaced.y+=270.*(1.-settle);
        card+=.075*step(.92,cos(z.x*.133));
        card=mix(card,rule,aa(abs(abs(z.y)-h*.31)-3.)*step(abs(z.x),w*.405*settle));
    }else if(layout==7){
        at.y=H*.323;subY=.046*h;
        card=mix(card,saturate(bg),smoothstep(.64,.644,uv.y));
        card=mix(card,A,aa(abs(uv.y-.64)*H-5.));
        displaced.y-=150.*(1.-settle);
    }else if(layout==8){
        subY=.207*h;
        float2 b=abs(z)-float2(w*.421,h*.324);
        card=mix(card,rule,stroke(b,float2(-62,0),float2(0),1.8)+stroke(b,float2(0,-62),float2(0),1.8));
        displaced=turn(z,.18*(1.-settle))+center;
    }else{
        at.y=H*.56;subY=.252*h;
        float2 bend=z+float2(0,.224*h);
        float signet=sin(bend.x*.036+T*3.);
        card=mix(card,rule,aa(abs(bend.y-32.*signet)-2.)*step(abs(z.x),w*.126));
        displaced.y+=44*sin(z.x*.012+T*3.)*(1.-settle);
    }
    card=mix(card,fg,alpha*glyph(atlas,rects[0],displaced,at,sizeTitle));
    float2 below=center+float2(0,subY);
    if(layout==1)below.x=.105*W+underWidth*.5;
    card=mix(card,fg,smoothstep(reveal+.17,reveal+.67,T)*glyph(atlas,rects[1],p,below,underWidth));
    c=mix(bg,card,cover);
    float band=(1.-smoothstep(.025,.028,abs(edge-.049)))*win(reveal-.71,reveal+.48,T);
    c=mix(c,A,band);
    c=mix(c,F,aa(abs(edge-.087)*800.-2.)*win(reveal-.71,reveal+.48,T));
    c+=grain*.048;
    c=mix(D*.27,c,smoothstep(0.,.23,T)*(1.-smoothstep(7.68,8.,T)));
    p=keep;
}
