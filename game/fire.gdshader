shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never;
uniform sampler2D smoke:repeat_enable,filter_linear_mipmap;
varying float shift;
void vertex(){
	shift=dot(MODEL_MATRIX[3].xz,vec2(.86,.35));
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
	vec2 p=vec2(UV.x-.5,1.-UV.y);
	float time=TIME+shift;
	float n=texture(smoke,UV*vec2(.68,.44)+vec2(.067*time,.52*time)).r;
	float w=texture(smoke,UV*vec2(.35,.22)+vec2(.35,.231*time)).r;
	float x=p.x+.32*(w-.5)*p.y;
	float f=.83-abs(x)*2.6-p.y*.91+(n-.5)*.75+(w-.5)*.45;
	float tongue=smoothstep(.01,.23,f);
	float core=smoothstep(.24,.61,f);
	float glow=pow(max(0.,1.-length((p-vec2(0.,.25))*vec2(1.79,1.46))),2.);
	ALBEDO=vec3(1.,.16,.012)*tongue+core*vec3(.62,.86,.37)+vec3(1.,.4,.05)*glow;
	ALPHA=smoothstep(0.,.111,p.y)*(1.-smoothstep(.79,1.,p.y))*min(1.,glow+tongue);
}
