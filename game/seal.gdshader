shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform int shape=0;
uniform float progress=0.;
void fragment(){
	vec2 p=UV*2.-1.;
	float f=progress;
	vec3 color=vec3(1.,.13,.058);
	float alpha=0.;
	if(shape==2){
		float x=abs(fract(UV.x*24.)-.5);
		float band=abs(UV.y-.14-.033*sin(UV.x*37.7+TIME*2.));
		alpha=(.42+.14*sin(TIME*2.+p.x*8.)+.27*step(.46,x))*(1.-UV.y)*(1.-UV.y);
		alpha+=.43*(1.-smoothstep(.01,.039,band));
		color=vec3(1.,.245,.079);
	}else if(shape==3){
		float pulse=fract(TIME*1.25);
		float t=UV.y-abs(p.x)*.125;
		float stripe=abs(fract(t*3.5+pulse)-.5);
		alpha=(1.-smoothstep(.09,.19,stripe))*smoothstep(.1,.3,t)*(1.-smoothstep(.64,.89,t));
		color=vec3(1.,.77,.29);
	}else{
		float dist=shape==1?max(abs(p.x),abs(p.y)):length(p);
		float charge=shape==1?UV.y:dist;
		float rim=1.-smoothstep(.014,.035,abs(dist-.945));
		float line=1.-smoothstep(.01,.054,abs(charge-f));
		float glow=1.-smoothstep(.036,.32,abs(dist-.94));
		color+=vec3(0.,.47,.15)*(rim+line*f);
		alpha=(.11+.21*glow+.55*rim+.17*step(charge,f)+.39*line)*(1.-smoothstep(.966,1.,dist));
		if(f>1.) alpha*=1.-smoothstep(1.,2.,f);
	}
	ALBEDO=color;
	ALPHA=alpha;
}
