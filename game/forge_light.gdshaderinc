// Fold the courtyard into a single quadrant to evaluate the nearest fire.
// This avoids shading both the stone and the floor with eight lights.
vec3 forge_light(vec3 p,vec3 normal,float time){
	vec2 a=abs(p.xz);
	vec2 f=a.x>a.y ? vec2(8.84,4.) : vec2(4.,8.84);
	vec3 delta=vec3(f.x*sign(p.x),2.13,f.y*sign(p.z))-p;
	float d2=max(dot(delta,delta),.01);
	float cosine=abs(dot(delta*inversesqrt(d2),normal));
	float flicker=.92+.068*sin(time*7.+f.y)+.041*sin(time*19.+f.x);
	float atten=1.-smoothstep(.4,24.,d2);
	return vec3(1.,.267,.064)*flicker*atten*(.26+.74*cosine)*2.2/(1.+.5*d2);
}
