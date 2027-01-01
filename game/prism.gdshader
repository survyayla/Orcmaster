shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
uniform bool crystal=false;
void fragment(){
	vec2 xy=(UV-.5)*vec2(3.7,6.47);
	float noise=texture(grain,UV+vec2(0.,.025*TIME)).r;
	float haze=texture(grain,UV*vec2(.8,.5)-vec2(.019*TIME,.011*TIME)).r;
	vec3 color=mix(vec3(.047,.127,.349),vec3(.204,.898,1.),smoothstep(.39,1.28,noise+haze));
	if(crystal){
		float edge=1.-abs(dot(NORMAL,VIEW));
		color+=vec3(.42,.8,.92)*(edge*edge+.42*pow(1.-UV.y,2.));
	}else{
		vec2 q=abs(fract(vec2(xy.x*2.+xy.y,xy.x*2.-xy.y))-.5);
		color*=.98-.57*smoothstep(.43,.49,max(q.x,q.y));
		float cap=abs(fract(xy.x/.91+.5)-.5);
		color*=1.-.92*smoothstep(1.,1.09,xy.y+cap*1.66+abs(round(xy.x/.91))*.9-1.27);
		color+=.25*vec3(.14,.54,.82)*haze;
	}
	ALBEDO=color;
}
