shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
varying float dist;
void vertex(){
 dist=distance(CAMERA_POSITION_WORLD,NODE_POSITION_WORLD);
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);}
void fragment(){
 float x=UV.x*18.+TIME*.38+NODE_POSITION_WORLD.x;
 float v=UV.y+.043*sin(x)+.034*sin(x*2.1+TIME*.13);
 ALBEDO=vec3(.31,.43,.48);
 ALPHA=.093*smoothstep(4.,15.,dist)*smoothstep(0.,.33,UV.x)*smoothstep(0.,.33,1.-UV.x)*exp(-pow(abs(v-.54)*5.,2.))*(.66+.29*sin(x*.58+TIME*.41));}
