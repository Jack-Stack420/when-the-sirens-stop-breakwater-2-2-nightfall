shader_type spatial;
varying vec2 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
float hash(vec2 n){vec3 p3=fract(vec3(n.xyx)*.1031);p3+=dot(p3,p3.yzx+33.33);return fract((p3.x+p3.y)*p3.z);}
float noise(vec2 uv){
 vec2 i=floor(uv),f=fract(uv);f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);}
void fragment(){
 float g=noise(p*13.)*.26+noise(p*2.)*.35+noise(p*.28)*.6;
 float d=abs(p.y+48.-10.*sin(p.x*.036));
 vec3 soil=mix(vec3(.049,.052,.033),vec3(.087,.067,.049),smoothstep(-3.,-1.,-abs(p.x+.55*sin(p.y*.35))+g));
 if(abs(p.x-150.)<5.)soil=vec3(.044,.049,.054);
 ALBEDO=soil*(g+.16)*(.56+hash(floor(p*85.))*.65);
 ROUGHNESS=.9; SPECULAR=.12;
 if(d+g*1.8<10. && abs(p.x-150.)>5.){
 float r=noise(p*vec2(1.5,14.)+TIME*.9)*noise(p*vec2(.4,3.)-TIME*.37);
 ALBEDO=vec3(.012,.027,.037);
 EMISSION=vec3(.13,.21,.28)*(r*r+.055);
 ROUGHNESS=.19;
 NORMAL=normalize(NORMAL+vec3(.03,r*.16,.02));
 }}
