// Sweep one division per task. The dial returns at the actual spoken multiplier.
float phase=win(begin,finish,t),pay=smoothstep(reprise,reprise+.19,t);
float shift=306*smoothstep(reprise-.40,reprise+.10,t);
if(shift>0){
    uint row=min(src.get_height()-1,xy.y+uint(shift*size.y/1920.f));
    c=mix(src.read(uint2(xy.x,row)).rgb,ink,smoothstep(1480.f,1610.f,p.y));
}
c=mix(c,ink,(.53+.40*pay)*smoothstep(800.f,1360.f,p.y));
float spin=smoothstep(click,result,t);
float count=round(1+(steps-1)*spin);
float press=win(click-.07,click+.12,t);
float show=smoothstep(begin,begin+.32,t);
float2 hub=t<reprise?float2(540,938):float2(540,1310);
float rad=mix(424.f,374.f,pay)*(.71+.29*show-.06*press);
float2 q=(p-hub)*424.f/rad;
float r=length(q);
float angle=fract(atan2(q.x,-q.y)/6.2831853f+1.f);
float progress=mix((1+(steps-1)*spin)/steps,smoothstep(reprise,reprise+.55,t),pay);
float reveal=mix(smoothstep(begin,begin+.43,t),smoothstep(reprise,reprise+.38,t),pay);
float mask=max(phase,pay);
float3 wash=mix(ink,float3(.029,.05,.22),spin);
c=mix(c,wash,phase*.63);
float2 grid=abs(fract(p/55)-.5);
c+=phase*.09*aa(length(grid)*55-1.42f);
c=mix(c,ink,(phase*.69+pay*.54)*aa(r-445));
c+=exp(-abs(r-433.f)*.012f)*float3(.02,.07,.17)*mask;
float ticks=abs(fract(angle*steps*5.f)-.5f)*14.f;
float bars=abs(fract(angle*steps)-.5f)*67.f;
float seg=floor(angle*steps);
float live=saturate(steps*progress-seg);
float lead=exp(-abs(steps*progress-seg-.5f)*1.6f);
float fade=saturate((reveal-angle)*13+1)*mask;
float h=39+lead*26+live*9;
float arc=aa(box(float2(bars,r-408+h*.5f),float2(11,h*.5f),5));
float marks=aa(ticks-1.24f)*aa(abs(r-428)-6);
float ring=aa(abs(r-449)-.7f)+aa(abs(r-340)-.6f);
float3 active=mix(lime,paper,lead*.55f);
c+=fade*(ring*.24+marks*.56)*paper;
c=mix(c,mix(float3(.23,.27,.39),active,live),arc*fade);
c+=fade*lead*.46*exp(-abs(r-385.f)*.031f)*lime;
float theta=progress*6.2831853f;
float2 pin=float2(sin(theta),-cos(theta))*449.f;
c=mix(c,lime,aa(length(q-pin)-8)*fade);
if(button>0){
    float d=box(q/(1-.07f*press),float2(311,87),88);
    c+=lime*button*.15*exp(-abs(d)*.024f);
    c=mix(c,mix(lime,paper,press),aa(d)*button);
    float2 pointer=p-mix(float2(999,1340),float2(710,973),smoothstep(click-.53,click-.05,t));
    float pulse=smoothstep(click,click+.4,t);
    c=mix(c,paper,aa(abs(length(pointer)-200*pulse)-3)*(1-pulse)*button);
    float2 z=pointer/(1-.12*press);
    float arrow=tri(z,float2(0),float2(81,62),float2(27,65));
    arrow=max(arrow,tri(z,float2(0),float2(51,55),float2(14,101)));
    float2 stem=z-float2(51,81);
    arrow=max(arrow,aa(box(float2(dot(stem,float2(.88,-.48)),dot(stem,float2(.48,.88))),float2(9,36),3)));
    c=mix(c,paper,arrow*button);
}
