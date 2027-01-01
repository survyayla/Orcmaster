shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D skin : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D detail : hint_normal;
varying vec3 mask;
void vertex() {
	mask = COLOR.rgb;
}
void fragment() {
	vec3 base = texture(skin,UV).rgb;
	float beard = mask.g;
	vec3 complexion = base*vec3(1.,.92,.88);
	complexion *= mix(vec3(1.),vec3(.37,.32,.35),beard);
	ALBEDO = mix(vec3(.084,.067,.088),complexion,mask.r);
	NORMAL_MAP = texture(detail,UV).rgb;
	NORMAL_MAP_DEPTH = .55;
	ROUGHNESS = .73;
	float rim = pow(1.-max(0.,dot(NORMAL,VIEW)),3.);
	EMISSION = ALBEDO*(.092+.10*rim)*mask.r;
}
