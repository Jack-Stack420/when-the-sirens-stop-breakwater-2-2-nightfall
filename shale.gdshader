shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float hash2(vec2 n){vec3 f=fract(n.xyx*.1031);f+=dot(f,f.yzx+33.33);return fract((f.x+f.y)*f.z);}
float stone(vec2 q){
 vec2 i=floor(q),f=fract(q);
 f=f*f*(3.-2.*f);
 return mix(mix(hash2(i),hash2(i+vec2(1,0)),f.x),mix(hash2(i+vec2(0,1)),hash2(i+1.),f.x),f.y);
}
void fragment(){
 vec2 q=vec2(p.x+p.z*.82,p.y+p.z*.24);
 float broad=stone(q*2.3);
 float mid=stone(q*11.3+broad);
 float g=stone(q*81.7+mid);
 float vein=1.-smoothstep(.02,.094,abs(mid*.35+broad*.71-.38));
 float moss=smoothstep(.54,.75,broad*.7+mid*.3);
 vec3 rock=mix(vec3(.13,.155,.17),vec3(.32,.34,.32),mid);
 ALBEDO=mix(rock,vec3(.128,.147,.068),moss)*(.71+.45*g+.38*vein);
 ROUGHNESS=.5+.34*g;
 NORMAL=normalize(NORMAL+vec3(g-.5,mid-.5,broad-.5)*.11);
}
