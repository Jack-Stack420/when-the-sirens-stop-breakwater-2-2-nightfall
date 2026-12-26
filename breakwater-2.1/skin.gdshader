shader_type spatial;
render_mode cull_disabled;
uniform vec4 base:source_color;
uniform float sheen;
varying vec3 q;
void vertex(){q=VERTEX;}
float hash(vec3 p){p=fract(p*.1031);p+=dot(p,p.zyx+33.33);return fract((p.x+p.y)*p.z);}
float noise(vec3 p){
 vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
 vec3 x=vec3(1,0,0),y=x.zxy,z=x.yzx;
 return mix(mix(mix(hash(i),hash(i+x),f.x),mix(hash(i+y),hash(i+x+y),f.x),f.y),mix(mix(hash(i+z),hash(i+z+x),f.x),mix(hash(i+y+z),hash(i+x+y+z),f.x),f.y),f.z);}
void fragment(){
 float v=noise(q*16.);
 float grain=noise(q*vec3(93.,20.,94.)+v*3.);
 float lines=pow(abs(sin(q.x*51.+q.z*42.+v*6.)),14.);
 float pores=hash(floor(q*290.));
 ALBEDO=base.rgb*(.27+.65*grain+.49*v+.23*pores-.28*lines);
 ROUGHNESS=clamp(1.-sheen+.21*(v-.5)+.12*(pores-.5),.17,.96);
 SPECULAR=.32;
 NORMAL=normalize(NORMAL+vec3(grain-.5,pores-.5,v-.5)*.15);
}
