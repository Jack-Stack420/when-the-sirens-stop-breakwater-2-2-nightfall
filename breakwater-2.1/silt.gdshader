shader_type spatial;
uniform sampler2D duff : source_color, repeat_enable, filter_linear_mipmap;
varying vec2 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
float hash(vec2 n){vec3 p3=fract(vec3(n.xyx)*.1031);p3+=dot(p3,p3.yzx+33.33);return fract((p3.x+p3.y)*p3.z);}
float noise(vec2 uv){
 vec2 i=floor(uv),f=fract(uv);f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);}
void fragment(){
 float g=noise(p*13.)*.26+noise(p*2.)*.35+noise(p*.28)*.6;
 float d=abs(p.x-43.-7.*sin(p.y*.085));
 vec3 soil=mix(vec3(.125,.137,.10),vec3(.197,.149,.106),smoothstep(-3.,-1.,-abs(p.x+.55*sin(p.y*.35))+g));
 if(abs(p.y-24.)<2.9 || abs(p.y+44.)<2.9 || abs(p.x+68.)<2.4 || length(p-vec2(29,66))<12.)soil=vec3(.208,.172,.15);
 vec3 litter=texture(duff,p*.162).rgb;
 float rut=1.-smoothstep(.05,.2,abs(abs(p.y-24.)-1.06+sin(p.x*.37)*.085));
 float damp=smoothstep(.68,.86,g);
 ALBEDO=mix(soil,litter,.39)*(g+.32)*(.68+hash(floor(p*91.))*.61)*(1.-.3*rut);
 EMISSION=ALBEDO*vec3(.029,.065,.096);
 NORMAL=normalize(NORMAL+.048*(litter-.25));
 ROUGHNESS=.92-.53*damp; SPECULAR=.12+.17*damp;
 if((d+g*.8<5.9 && abs(p.y-24.)>3.3 && abs(p.y+44.)>3.3) || p.y< -75. || abs(p.x)>91. || p.y>82.){
 float r=noise(p*vec2(1.5,14.)+TIME*.9)*noise(p*vec2(.4,3.)-TIME*.37);
 ALBEDO=vec3(.012,.027,.037);
 EMISSION=vec3(.13,.21,.28)*(r*r+.1)+vec3(.82,.34,.094)*pow(max(0.,1.-abs(p.x-47.+(r-.22)*2.3)*.65),3.)*max(0.,1.-abs(p.y-4.)*.105)*r;
 ROUGHNESS=.19;
 NORMAL=normalize(NORMAL+vec3(.03,r*.16,.02));
 }}
