shader_type spatial;
uniform sampler2D duff : source_color, repeat_enable, filter_linear_mipmap;
varying vec2 p;
varying float slope;
varying float height;
void vertex(){
 vec3 site=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 p=site.xz;
 slope=1.-NORMAL.y;
 height=site.y;
}
float hash(vec2 n){vec3 p3=fract(vec3(n.xyx)*.1031);p3+=dot(p3,p3.yzx+33.33);return fract((p3.x+p3.y)*p3.z);}
float noise(vec2 uv){
 vec2 i=floor(uv),f=fract(uv);f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);}
void fragment(){
 float g=mix(noise(p*13.),.5,smoothstep(.037,.119,length(fwidth(p))))*.26+noise(p*2.)*.35+noise(p*.28)*.6;
 float d=abs(p.x-43.-7.*sin(p.y*.085));
 // Silt and old wheel furrows taper into the litter. Exposed slopes
 // shed rainwater more quickly than the saturated bank and hollow.
 float variation=g-.64;
 float crossroad=min(abs(p.y-24.+.28*sin(p.x*.33)),abs(p.y+44.+.55*sin(p.x*.28)));
 float trail=min(crossroad,min(abs(p.x+.62*sin(p.y*.35)),abs(p.x+68.)));
 float clay=1.-smoothstep(.65,3.1,trail+1.86*variation);
 float rut=1.-smoothstep(.048,.19,abs(crossroad-1.06+sin(p.x*.37)*.085+variation*.24));
 float moss=smoothstep(-.1,.3,variation+.36*sin(.73*p.x+.29*p.y));
 vec3 soil=mix(vec3(.144,.119,.086),vec3(.115,.147,.08),moss);
 float rock=smoothstep(.043,.13,slope+.058*variation);
 soil=mix(soil,vec3(.206,.216,.208),rock);
 soil=mix(soil,vec3(.207,.163,.12),max(clay,1.-smoothstep(11.,13.,length(p-vec2(29,66)))));
 float shore=1.-smoothstep(5.4,8.3,d+variation);
 soil=mix(soil,vec3(.13,.11,.076),shore);
 vec3 litter=texture(duff,p*.162).rgb;
 float damp=smoothstep(.66,.88,g+.13*shore+.09*rut-.18*rock-.06*height);
 float grain=(hash(floor(p*91.))-.5)*(1.-smoothstep(.011,.044,length(fwidth(p))));
 ALBEDO=mix(soil,litter,.34-.21*clay)*(g+.37)*(1.+grain*.49)*(1.-.37*rut-.17*damp);
 EMISSION=ALBEDO*vec3(.013,.022,.032);
 NORMAL=normalize(NORMAL+.063*(litter-.25)+vec3(.028*grain,.022*variation,0.));
 ROUGHNESS=.96-.57*damp; SPECULAR=.11+.18*damp;
 if((d+g*.8<5.9 && abs(p.y-24.)>3.3 && abs(p.y+44.)>3.3) || p.y< -75. || abs(p.x)>91. || p.y>82.){
 float r=noise(p*vec2(1.5,14.)+TIME*.9)*noise(p*vec2(.4,3.)-TIME*.37);
 ALBEDO=vec3(.012,.027,.037);
 EMISSION=vec3(.045,.078,.093)*(r*r+.08)+vec3(.82,.34,.094)*pow(max(0.,1.-abs(p.x-47.+(r-.22)*2.3)*.65),3.)*max(0.,1.-abs(p.y-4.)*.105)*r;
 ROUGHNESS=.19;
 NORMAL=normalize(NORMAL+vec3(.03,r*.16,.02));
 }}
