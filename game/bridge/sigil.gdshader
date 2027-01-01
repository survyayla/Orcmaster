shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform float progress;
uniform vec4 tint:source_color;
uniform float aperture=3.14;
void fragment(){
	vec2 p=UV*2.-1.;
	float r=length(p);
	float a=atan(p.x,p.y);
	float arc=1.-smoothstep(aperture*.78,aperture,abs(a));
	float d=r-mix(.44,.97,1.-pow(1.-progress,2.));
	float edge=1.-smoothstep(.003,.034,abs(d));
	float tail=exp(-max(0.,-d)*11.)*(1.-smoothstep(.0,.03,d));
	float sparks=pow(abs(sin(a*19.+progress*2.)),16.)*(1.-smoothstep(.01,.13,abs(d+.11)));
	ALBEDO=mix(tint.rgb,vec3(1.),edge*.85);
	ALPHA=arc*(edge+.74*tail+.45*sparks)*(1.-smoothstep(.36,1.,progress));
}
