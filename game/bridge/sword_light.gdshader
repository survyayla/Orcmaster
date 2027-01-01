shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform vec3 tint:source_color;
uniform float phase;
uniform float intensity;
uniform float sweep;
void fragment(){
	float u=UV.x;
	float t=phase*4.1;
	float d=UV.y*2.-1.;
	float ribbon=abs(d + .033*sin(u*19.-t*5.)+.021*sin(u*40.-t));
	float taper=max(.015,sin(u*3.14159));
	float light=exp(-5.7*ribbon);
	float edge=exp(-32.*ribbon);
	float lines=abs(d-.23*sin(u*9.+t));
	float filament=exp(-45.*lines);
	float falloff=smoothstep(.0,.18,u)*(1.-smoothstep(.86,1.,u));
	float head=1.-smoothstep(sweep-.12,sweep,u);
	float grain=.56+.44*sin(d*43.+u*17.-t*8.+sin(d*24.+u*31.));
	vec3 glow=tint*(2.55*light+grain*max(0.,1.-ribbon)*.51+filament);
	glow+=vec3(1.,.98,.85)*(edge*1.8+.28*filament);
	ALBEDO=glow;
	ALPHA=intensity*head*falloff*(.69+.31*taper);
}
