shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never;
uniform float pressure = 1.;
void fragment() {
	float r = length(UV*2.-1.);
	ALBEDO = vec3(.018,.011,.035);
	ALPHA = pressure*(.36*(1.-smoothstep(.05,.53,r))+.29*(1.-smoothstep(.0,.99,r)));
}
