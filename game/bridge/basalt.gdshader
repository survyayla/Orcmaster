shader_type spatial;
render_mode cull_disabled;
uniform float fade;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D masonry : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D stone_bump : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D oxide : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D iron_bump : hint_normal, repeat_enable, filter_linear_mipmap;

varying vec3 pos;
varying vec3 norm;
void vertex(){
	pos=VERTEX;
	norm=NORMAL;
}
void fragment(){
	float dither=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.00583))));
	if(fade>.01 && dither<fade) discard;
	vec3 world=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz;
	float depth=length(VERTEX);
	if(depth<1.4 && world.y>.38 && (abs(world.x)>3.65 || world.y>4.)){
		if(dither>smoothstep(.7,1.4,depth)) discard;
	}
	if(!FRONT_FACING) NORMAL=-NORMAL;
	// Project the blocks onto their dominant plane. Keep carved faces planar
	// and transform the sampled relief back into the view-space lighting basis.
	vec3 n=normalize(norm);
	vec3 t=abs(n.y)>.72 ? vec3(1.,0.,0.) :
		(abs(n.x)>abs(n.z) ? vec3(0.,0.,-sign(n.x)) : vec3(sign(n.z),0.,0.));
	vec3 b=normalize(cross(n,t));
	vec2 st=vec2(dot(pos,t),abs(n.y)>.72 ? -pos.z*sign(n.y) : pos.y);
	t=cross(b,n);
	float metal=UV2.y;
	float weather=texture(grain,st*.21).r;
	vec2 uv=st*vec2(.35,-.35);
	vec2 uv_iron=uv*2.5;
	vec3 block=texture(masonry,uv).rgb;
	vec3 rust=texture(oxide,uv_iron).rgb;
	vec2 rock=texture(stone_bump,uv).xy;
	vec2 iron=texture(iron_bump,uv_iron).xy;
	vec2 bump=mix(rock,iron,metal)*2.-1.;
	vec3 perturbed=mat3(VIEW_MATRIX)*(t*bump.x+b*bump.y);
	NORMAL=normalize(NORMAL+perturbed*mix(.58,1.3,metal));
	float wall=dot(block,vec3(.52,.89,.45));
	float scale=mix(max(.21,1.06*wall-.081),.21+rust.g*1.21,metal);
	ALBEDO=COLOR.rgb*scale*(.64+weather*.75);
	ROUGHNESS=mix(.81,.67-.36*rust.g,metal);
	METALLIC=metal*.62;
	EMISSION=UV2.x*vec3(1.06,.38,.064)*(.68+weather*.6)+metal*COLOR.rgb*scale*.31;
	vec2 furnace=vec2(abs(world.x)-5.76,mod(world.z,8.)-4.);
	float warm=1.-smoothstep(0.,4.4,length(vec3(furnace,world.y-2.)));
	EMISSION+=vec3(1.,.24,.039)*warm*warm*(.25+.016*sin(TIME*7.))*scale;
}
