shader_type sky;
uniform sampler2D clouds: filter_linear_mipmap, repeat_enable;
void sky(){
	vec3 ray=normalize(EYEDIR);
	vec3 moon=normalize(vec3(-.41,.224,-1.));
	float d=distance(ray,moon);
	float cl=texture(clouds,SKY_COORDS*vec2(7.,4.)).r;
	float wisps=texture(clouds,SKY_COORDS*vec2(18.,9.)).r;
	vec3 blue=mix(vec3(.49,.466,.6),vec3(.059,.095,.218),smoothstep(-.1,.43,ray.y));
	blue+=vec3(.49,.6,.7)*exp(-d*5.3);
	blue=mix(blue,vec3(.94,.927,.829)*(.86+.23*wisps),1.-smoothstep(.078,.08,d));
	COLOR=blue*(.85+.27*cl)-vec3(.086,.08,.057)*smoothstep(.35,.78,cl+wisps*.22);
}
