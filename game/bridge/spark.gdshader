shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never;
uniform vec3 tint:source_color;
void vertex(){
	float s=length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*s,INV_VIEW_MATRIX[1]*s,INV_VIEW_MATRIX[2]*s,MODEL_MATRIX[3]);
}
void fragment(){
	vec2 p=(UV-.5)*2.;
	float d=length(p);
	float energy=1.-smoothstep(.02,1.,d);
	float core=1.-smoothstep(.035,.24,d);
	ALBEDO=mix(tint,vec3(1.),.85*core);
	ALPHA=(.44*energy*energy+.92*core)*smoothstep(.75,2.8,-VERTEX.z);
}
