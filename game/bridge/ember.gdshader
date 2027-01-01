shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never;
uniform sampler2D smoke : repeat_enable, filter_linear_mipmap;
varying float shift;

void vertex(){
	shift=dot(MODEL_MATRIX[3].xz,vec2(.86,.35));
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}

void fragment(){
	float t=TIME+shift;
	vec2 p=vec2(UV.x-.5,1.-UV.y);
	vec2 drift=vec2(sin(t*2.)*.041,.368*t);
	float curl=texture(smoke,UV*vec2(.45,.23)+drift*.72).r;
	p.x+=(curl-.5)*p.y*.38+.073*p.y*p.y*sin(t*2.87);
	float n=texture(smoke,p*vec2(.86,-.48)+drift+curl*.19).r;
	float filaments=texture(smoke,p*vec2(1.43,-.61)+drift*1.45).r;
	float heat=.873-length(vec2(p.x*2.24,(p.y-.09)*.992));
	heat+=(n-.5)*.75+(curl-.52)*.39+(filaments-.5)*.3;
	float plume=smoothstep(.08,.41,heat);
	float hot=smoothstep(.29,.72,heat);
	vec3 color=mix(vec3(1.,.094,.002),vec3(1.,.49,.032),plume);
	color=mix(color,vec3(1.,1.,.645),hot);
	float flame=smoothstep(.008,.18,heat)*smoothstep(.054,.16,p.y)*(1.-smoothstep(.8,1.,p.y));
	float bloom=pow(max(0.,1.-length((p-vec2(0.,.31))*1.83)),2.);
	ALBEDO=color*flame+vec3(1.,.21,.008)*bloom*.82;
	ALPHA=clamp(flame+bloom,0.,1.);
}
