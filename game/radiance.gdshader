shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, fog_disabled;
uniform vec3 tint:source_color;
uniform bool beam=false;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
varying float seed;
void vertex(){
	seed=MODEL_MATRIX[3].z;
	if(!beam){
		MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
	}
}
void fragment(){
	vec2 p=UV*2.-1.;
	float glow=pow(max(0.,1.-length(p)),2.7);
	if(beam){
		float grainy=texture(grain,vec2(p.x*1.8+TIME*.03,.03*p.y+seed+TIME*.016)).r;
		glow=.53*grainy*grainy*(1.-smoothstep(.15,1.,abs(p.x)))*smoothstep(0.,.37,UV.y)*(1.-smoothstep(.48,1.,UV.y));
	}
	ALBEDO=tint;
	ALPHA=glow*(.77+.08*sin(4.4*TIME+seed))*smoothstep(1.7,4.1,-VERTEX.z);
}
