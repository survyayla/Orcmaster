shader_type spatial;
render_mode unshaded;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
void fragment(){
	float n=texture(grain,UV*2.6+TIME*vec2(.012,.003)).r;
	n+=texture(grain,UV*5.+vec2(n*.16,TIME*.014)).r*.44;
	ALBEDO=mix(vec3(.055,.046,.101),vec3(1.,.234,.028),smoothstep(.48,1.19,n));
}
