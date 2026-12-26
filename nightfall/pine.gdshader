shader_type spatial;
float h(vec2 p){
 vec3 m=fract(p.xyx*vec3(.1031,.1030,.0973));
 m+=dot(m,m.yzx+33.33);
 return fract((m.x+m.y)*m.z);
}
float n(vec2 x){
 vec2 q=floor(x),s=fract(x);
 s=s*s*(3.-2.*s);
 return mix(mix(h(q),h(q+vec2(1.,0.)),s.x),mix(h(q+vec2(0.,1.)),h(q+vec2(1.)),s.x),s.y);
}
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
 vec2 p=UV;
 float wave=n(p*vec2(1.8,4.3));
 p.y+=.037*wave+.004*sin(p.x*9.);
 float vein=n(p*vec2(2.,51.));
 float cut=n(p*vec2(4.,134.));
 float stain=n(UV*6.7);
 float pit=smoothstep(.73,.89,stain)*smoothstep(.53,.93,vein);
 vec3 a=abs(pos);
 float press=1.-smoothstep(.03,.55,a.y);
 float ao=1.;
 ao*=1.-.64*press*smoothstep(4.,5.32,a.x)*(1.-smoothstep(3.,3.86,a.z));
 ao*=1.-.63*press*smoothstep(4.7,5.,a.z)*(1.-smoothstep(5.,5.33,a.z))*smoothstep(1.53,2.,a.x);
 ao*=1.-.28*smoothstep(4.63,5.,a.y);
 ao*=1.-.22*(1.-smoothstep(.0,1.33,pos.y))*(1.-smoothstep(5.,5.4,a.z));
 ALBEDO=mix(COLOR.rgb,vec3(.19,.104,.055),pit)*(.55+.17*cut+.32*vein+.22*wave)*ao;
 ROUGHNESS=.73+.2*stain;
 NORMAL=normalize(NORMAL+vec3(.064*cut-.032,.13*(vein-.5),0.));
}
