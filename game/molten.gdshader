shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
uniform vec2 flow=vec2(.024,.009);
uniform vec2 repeat=vec2(10.,10.);
uniform float heat=1.;
void fragment(){
	vec2 p=UV*repeat;
	float n=texture(grain,p*.44+flow*TIME).r;
	float m=texture(grain,p*1.46-flow*TIME*.5+vec2(n*.13)).r;
	float k=smoothstep(.20,.84,n*.72+m*.28);
	vec3 deep=vec3(.16,.015,.024);
	vec3 orange=vec3(.99,.256,.035);
	vec3 yellow=vec3(1.,.895,.38);
	vec3 c=mix(deep,orange,smoothstep(.08,.64,k));
	c=mix(c,yellow,smoothstep(.68,1.,k));
	ALBEDO=c*heat;
}
