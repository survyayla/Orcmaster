shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying float offset;

void vertex(){
	offset=MODEL_MATRIX[3].z*.11+MODEL_MATRIX[3].x*.46;
}
void fragment(){
	vec2 st=UV*vec2(.76,.81)+vec2(offset,-TIME*.24);
	float flow=texture(grain,st*vec2(1.18,.29)).r;
	float slag=texture(grain,st+vec2(.16*flow,-TIME*.06)).r;
	float core=1.-smoothstep(.21,.51,abs(UV.x-.5)+.26*(flow-.5));
	float heat=clamp(flow*.65+slag*.55-.47+core*.47,0.,1.);
	vec3 lava=mix(vec3(.28,.046,.022),vec3(1.,.254,.01),smoothstep(.03,.51,heat));
	ALBEDO=mix(lava,vec3(1.,.945,.412),smoothstep(.46,.91,heat));
}
