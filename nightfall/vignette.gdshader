shader_type canvas_item;
uniform float danger;
void fragment(){
 float d=length((UV-.5)*vec2(1.1,1.));
 float n=fract(sin(dot(floor(FRAGCOORD.xy)+floor(TIME*12.),vec2(12.9898,78.233)))*43758.5453);
 COLOR=vec4(.29*danger,.006,.012,smoothstep(.21,.84,d)*(.78+.17*danger)+.065*n);
}
