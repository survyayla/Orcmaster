shader_type spatial;
render_mode cull_disabled;
uniform sampler2D patina: source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D damask: source_color,repeat_enable,filter_linear_mipmap_anisotropic;
varying vec3 refpos;
void vertex(){
	refpos=VERTEX;
}
void fragment(){
	if(!FRONT_FACING) NORMAL=-NORMAL;
	vec3 base=COLOR.rgb;
	if (!OUTPUT_IS_SRGB) base=pow(base,vec3(2.2));
	vec3 reflection=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
	float f=clamp(dot(NORMAL,VIEW),0.,1.);
	float rim=pow(1.-f,3.);
	float plate=smoothstep(.1,.6,UV.x);
	float gold=step(base.b,base.r);
	vec2 pos=refpos.xy+vec2(.59,.17)*refpos.z;
	float grain=texture(patina,pos*1.45).g;
	float thread=texture(damask,pos*2.15).r;
	float weave=UV2.y;
	float light=.84+grain*.41;
	float facing=reflection.y;
	float strip=exp(-abs(facing-.48)*8.);
	float horizon=exp(-abs(facing-.06)*15.);
	float sun=pow(max(0.,dot(reflection,normalize(vec3(.58,.45,-.63)))),18.);
	vec3 blue=vec3(.33,.6,.94)*(.85*strip+.35*sun);
	vec3 warm=vec3(1.,.48,.12)*(horizon*.79+.4*sun);
	vec3 tint=mix(vec3(.73,.84,1.),vec3(1.1,.68,.29),gold);
	vec3 edge=mix(vec3(.27,.68,.95),vec3(1.,.53,.17),smoothstep(-.6,.7,NORMAL.x));
	ALBEDO=base*mix(light,.62+.68*thread,weave);
	METALLIC=UV.x;
	ROUGHNESS=UV.y+.13*grain;
	EMISSION=plate*tint*(blue+warm)*light*.76+rim*edge*(.26+.53*plate)+
		UV2.x*base*vec3(1.55,1.28,1.55)+weave*(base*.24+vec3(.19,.032,.004)*rim);
}
