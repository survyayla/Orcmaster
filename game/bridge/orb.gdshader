shader_type spatial;
render_mode unshaded;
void fragment(){
	float v=abs(dot(NORMAL,VIEW));
	float plasma=sin(UV.x*28.+TIME*5.+sin(UV.y*22.+TIME*8.));
	ALBEDO=mix(vec3(1.,.085,.005),vec3(1.,.99,.68),smoothstep(.3,.9,v+plasma*.12));
}
