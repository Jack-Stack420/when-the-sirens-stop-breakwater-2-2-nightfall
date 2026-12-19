shader_type spatial;
render_mode cull_disabled;
varying vec3 local;
void vertex(){local=VERTEX;}
float hash2(vec2 n){vec3 f=fract(n.xyx*.1031);f+=dot(f,f.yzx+33.33);return fract((f.x+f.y)*f.z);}
void fragment(){
 float y=local.y;
 float t=atan(local.z,local.x)*17.+sin(y*2.3)+sin(y*5.7)*.32;
 float ridge=sin(t+sin(t*1.4+y))*.5+.5;
 float chip=hash2(floor(vec2(t*3.,y*6.+t*.4)));
 float split=smoothstep(.66,1.,ridge+chip*.12);
 ALBEDO=mix(vec3(.095,.077,.057),vec3(.031,.025,.02),split)*(.68+.48*chip);
 ROUGHNESS=.85;
 NORMAL=normalize(NORMAL+vec3(.12*(ridge-.5),.075*(chip-.5),0.));
}
