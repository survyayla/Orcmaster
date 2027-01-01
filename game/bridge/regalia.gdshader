shader_type spatial;
render_mode cull_disabled;
uniform sampler2D oxide : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap;
void fragment(){
	if(!FRONT_FACING) NORMAL=-NORMAL;
	float tarnish=texture(oxide,UV).g;
	float ruby=UV2.x;
	ALBEDO=COLOR.rgb*(.48+tarnish*.73);
	NORMAL_MAP=texture(relief,UV).rgb;
	NORMAL_MAP_DEPTH=.82;
	ROUGHNESS=.51-.255*tarnish;
	METALLIC=.69-ruby*.48;
	float edge=pow(1.-abs(dot(VIEW,NORMAL)),3.);
	EMISSION=COLOR.rgb*(.13+.32*edge)+ruby*vec3(.82,.043,.006)*(.77+.19*sin(TIME*4.));
}
