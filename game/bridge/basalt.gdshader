shader_type spatial;
render_mode cull_disabled,vertex_lighting;
uniform float fade;
uniform sampler2D grain:repeat_enable, filter_linear_mipmap;
varying vec3 pos;
varying vec3 norm;
void vertex(){pos=VERTEX;norm=abs(NORMAL);}
void fragment(){
	if(fade>0.01 && fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.00583))))<fade){discard;}
	if(!FRONT_FACING){NORMAL=-NORMAL;}
	vec2 st=norm.y>.64?pos.xz:vec2(norm.x>norm.z?pos.z:pos.x,pos.y);
	float weather=texture(grain,st*.198).r;
	float detail=texture(grain,st*.82).r;
	vec2 cell=st*vec2(1.3,2.8);
	cell.x+=mod(floor(cell.y),2.)*.5;
	vec2 edge=abs(fract(cell)-.5);
	float joint=smoothstep(.478,.5,max(edge.x,edge.y))*(1.-UV2.y)*(1.-step(COLOR.b,COLOR.r));
	float v=.73+weather*.37+detail*.21-joint*.24;
	ALBEDO=COLOR.rgb*v;
	ROUGHNESS=.91-UV2.y*.45;
	METALLIC=UV2.y*.58;
	EMISSION=UV2.x*vec3(1.02,.34,.049)*(.74+weather*.6)+UV2.y*vec3(.068,.04,.018);
	vec3 world=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz;
	vec2 furnace=vec2(abs(world.x)-5.76,mod(world.z+4.,8.)-4.);
	furnace.y=abs(furnace.y)-4.;
	float warm=1.-smoothstep(0.,4.4,length(vec3(furnace,world.y-2.)));
	EMISSION+=vec3(1.,.24,.039)*warm*warm*(.27+.016*sin(TIME*7.));
	// Fade close masonry in front of the hero, including gate supports.
	float depth=length(VERTEX);
	if(depth<1.4 && world.y>.38 && (abs(world.x)>3.65 || world.y>4.)){
		if(fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.00583))))>smoothstep(.7,1.4,depth)) discard;
	}
}
