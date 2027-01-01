shader_type spatial;
render_mode cull_disabled;
varying vec3 refpos;
void vertex(){
	refpos=VERTEX;
}
void fragment(){
	if (!FRONT_FACING){NORMAL=-NORMAL;}
	vec3 base=COLOR.rgb;
	if (!OUTPUT_IS_SRGB){base=pow(base,vec3(2.2));}
	float facing=clamp(dot(NORMAL,VIEW),0.0,1.0);
	float rim=pow(1.0-facing,3.2);
	// Two broad softbox reflections with a narrow, warm horizon.
	vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
	float horizon=1.0-smoothstep(.015,.23,abs(ray.y-.12));
	float high=pow(max(0.0,dot(ray,normalize(vec3(-.7,.5,-.4)))),14.);
	float strip=pow(1.-abs(ray.y-.54)*.59,11.);
	vec3 reflection=vec3(.44,.56,.76)*(strip+.65*high)+vec3(.65,.31,.12)*horizon*(.4+.45*ray.x);
	vec3 warm=base*vec3(1.4,.91,.55);
	vec3 tint=mix(vec3(.58,.68,.82),warm,step(base.b,base.r));
	float brushed=.5+.5*sin(refpos.y*911.+sin(refpos.x*46.)*2.);
	float woven=UV2.y;
	ALBEDO=base*(.974+.026*brushed);
	METALLIC=UV.x;
	ROUGHNESS=UV.y+.065*brushed;
	EMISSION=UV.x*(reflection*tint+rim*vec3(.14,.2,.3))+
		UV2.x*base*vec3(1.5,1.28,1.5)+woven*(base*.18+vec3(.21,.045,.021)*rim);
}
