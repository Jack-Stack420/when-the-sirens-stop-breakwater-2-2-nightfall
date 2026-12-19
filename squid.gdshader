shader_type spatial;
render_mode cull_disabled;
uniform bool arm=false;
uniform bool feeler=false;
uniform vec3 root;
uniform vec3 bend;
uniform vec3 elbow;
uniform vec3 tip;
uniform float wave;
uniform float sign_x;
uniform float flush;
varying vec3 localpt;
// Sweep smooth Catmull-like flex into a hooked tip. The anchors move independently.
vec3 cubic(float t) {
 float k=1.-t;
 vec3 s=root*k*k*k+3.*bend*k*k*t+3.*elbow*k*t*t+tip*t*t*t;
 float rise=feeler ? 0.085 : 0.041;
 s.x+=sign_x*t*(.26*sin(8.*t+wave)+.1*sin(14.*t-wave));
 s.y+=rise*t*t*sin(13.*t-wave);
 s.z+=t*sin(11.*t-wave)*.07;
 float curve=clamp((t-.8)*5.,0.,1.);
 s.y+=curve*curve*.21;
 s.z-=curve*curve*.19;
 s.y=max(.038,s.y);
 return s;
}
void vertex(){
 if(arm){
  float t=UV.x;
  vec3 axis=normalize(cubic(t+.003)-cubic(t-.003));
  vec3 side=normalize(cross(axis,vec3(.001,1.,.001)));
  vec3 under=normalize(cross(axis,side));
  float twist=UV.y*6.28318+sign_x*(1.18+sin(wave+t*5.)*.5+t*t*1.4);
  vec3 normal=side*sin(twist)+under*cos(twist);
  float r=.178*pow(max(0.,1.-t),.98)+.008;
  if(feeler){r=r*.74+.087*smoothstep(.59,.83,t)*(1.-smoothstep(.89,1.,t));}
  r*=1.+.037*cos(t*119.+wave);
  vec3 center=cubic(t);
  center.y=max(r*.82,center.y);
  VERTEX=center+r*normal;
  NORMAL=normal;
 }
 localpt=VERTEX;
}
float hash(vec3 p){p=fract(p*.1031);p+=dot(p,p.zyx+33.33);return fract((p.x+p.y)*p.z);}
float noise(vec3 p){
 vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
 vec3 x=vec3(1,0,0),y=x.zxy,z=x.yzx;
 return mix(mix(mix(hash(i),hash(i+x),f.x),mix(hash(i+y),hash(i+x+y),f.x),f.y),mix(mix(hash(i+z),hash(i+z+x),f.x),mix(hash(i+y+z),hash(i+x+y+z),f.x),f.y),f.z);}
void fragment(){
 vec3 p=localpt;
 float a=noise(p*vec3(8.,3.,8.));
 float b=noise(p*vec3(24.,19.,24.)+2.*a);
 float c=noise(p*61.);
 float rib=pow(.5+.5*sin(50.*p.y+8.*a+.51*b),6.);
 vec3 bruise=mix(vec3(.135,.058,.107),vec3(.44,.19,.19),smoothstep(.08,.98,a*.59+b*.41));
 float pore=smoothstep(.71,.85,c)*(.5+b*.5);
 float lit=smoothstep(.70,.84,b)*(1.-rib)*.8;
 vec3 flesh=mix(bruise,vec3(.61,.48,.42),rib*.25+c*.18+lit*.32);
 flesh*=1.-pore*.65;
 vec3 light=vec3(.56,.14,.055)*lit*(.15+flush*.77);
 if(arm){
  float y=min(UV.y,1.-UV.y);
  float cup=length(vec2(fract(UV.x*19.)-.5,(y-.066)*7.6));
  float rim=smoothstep(.18,.26,cup)*(1.-smoothstep(.29,.43,cup));
  float band=(1.-smoothstep(.08,.173,y));
  flesh=mix(flesh,vec3(.51,.268,.202)*(.25+c*.6+rim),band);
  light+=vec3(.052,.026,.009)*rim;
 } else {
  float flare=pow(max(0.,sin(16.*p.y+.93*abs(p.x)+.3*b)),14.);
  light+=vec3(.23,.05,.01)*flare*(.11+.75*flush)*smoothstep(.3,1.,p.y);
 }
 ROUGHNESS=.22+.15*b;
 SPECULAR=.56;
 NORMAL=normalize(NORMAL+vec3(a-.5,b-.5,c-.5)*.19);
 ALBEDO=flesh;
 EMISSION=light;
}
