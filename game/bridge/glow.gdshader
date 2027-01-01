shader_type spatial;
render_mode blend_add,unshaded,cull_disabled,depth_draw_never;
varying float seed;
uniform vec3 tint:source_color=vec3(1.,.33,.055);
uniform float energy=.6;
void vertex(){
	seed=dot(MODEL_MATRIX[3].xz,vec2(3.61,.92));
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
	vec2 p=UV*2.-1.;
	float r=length(p);
	float v=max(0.,1.-r);
	float ray=v*v*pow(max(0.,1.-abs(p.y)),16.);
	ALBEDO=tint;
	ALPHA=(.92+.08*sin(TIME*5.+seed))*energy*(v*v*v+.20*ray);
}
