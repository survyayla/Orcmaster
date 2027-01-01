shader_type spatial;

uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D slabs : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D finish : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec2 posts[8];
varying vec2 p;

void vertex(){
	p=VERTEX.xz;
}

float stripe(float d, float w){
	float aa=max(.001, fwidth(d)*.64);
	return 1.-smoothstep(w-aa,w+aa,abs(d));
}

// Cast brass compass with a different number of rays on each span.
float engraving(float x, float r, float a){
	float crest=abs(fract(p.y*.73)-.5);
	float inlay=stripe(x-1.25,.014)+stripe(x-1.32,.008)+stripe(x-3.96,.025);
	inlay+=stripe(abs(x-4.38)+crest-.35,.021)+stripe(x-4.82,.014);
	inlay+=stripe(abs(x-1.29)+crest-.096,.015);
	float petals=4.+floor((32.-p.y)/16.);
	float wave=abs(fract(a*petals/TAU+.5)-.5);
	float spokes=abs(fract(a*8./PI+.5)-.5);
	float emblem=stripe(r-2.12,.011)+stripe(r-2.22,.025)+stripe(r-2.58,.014);
	emblem+=stripe(abs(r-2.39)+spokes*.42-.141,.012);
	emblem+=stripe(spokes,.038)*stripe(r-2.39,.072);
	emblem+=stripe(abs(r-1.29)+wave*1.58-.76,.016);
	emblem+=stripe(abs(r-1.18)+wave*1.25-.47,.011);
	emblem+=stripe(r-.53,.02)+stripe(r-.44,.009)+stripe(r-.18,.021);
	return clamp(mix(inlay,emblem,1.-smoothstep(2.6,2.66,r)),0.,1.);
}

void fragment(){
	vec2 st=vec2(p.x,-p.y)/5.8;
	vec3 stone=texture(slabs,st).rgb;
	vec2 arm=texture(finish,st).rg;
	vec3 bump=texture(relief,st).rgb;
	float w=texture(grain,p*.107).r;
	float pits=texture(grain,p*.56).r;
	float x=abs(p.x);
	vec2 local=vec2(p.x,mod(p.y,16.)-8.);
	float r=length(local);
	float a=atan(local.y,local.x+.0001);
	float metal=engraving(x,r,a)*smoothstep(.24,.55,pits+.14*arm.r);
	float border=stripe(r-2.4,.209)+stripe(x-4.4,.45);
	float tone=dot(stone,vec3(.32,.54,.14));
	float wet=smoothstep(.42,.77,w+pits*.19);
	float shade=.55+.45*smoothstep(.25,1.6,5.2-x);
	// Contact shadows follow the actual pillars, even where the camera fades them.
	int i=2*int(clamp(floor((32.-p.y)/16.),0.,3.));
	float d=min(distance(p,posts[i]),distance(p,posts[i+1]));
	shade*=.34+.66*smoothstep(.72,1.36,d);
	vec3 base=vec3(.39,.48,.62)*max(.042,tone*1.52-.18);
	base*=(.59+.73*w-.15*wet)*(.5+.5*arm.r);
	base*=.77+.23*smoothstep(2.08,2.16,r)-.32*border;
	vec3 brass=mix(vec3(.29,.138,.067),vec3(.92,.63,.25),pits);
	ALBEDO=mix(base,brass,metal)*shade;
	NORMAL_MAP=bump;
	NORMAL_MAP_DEPTH=mix(1.55,.47,metal);
	ROUGHNESS=mix(clamp(arm.g*.77+.15-wet*.24,.29,.93),.39,metal);
	METALLIC=.07+.64*metal;
	SPECULAR=.33;
	vec2 fire=vec2(x-5.56,mod(p.y,8.)-4.);
	float light=1.-smoothstep(.15,4.5,length(fire));
	float glint=wet*smoothstep(.34,.69,bump.g+.14*pits);
	float warmth=.18*smoothstep(3.82,5.28,x)+light*light*(.49+.044*sin(TIME*7.+p.x));
	EMISSION=(vec3(1.,.245,.047)*warmth*(.19+.49*pits+.81*glint)+metal*brass*.21)*shade;
}
