shader_type spatial;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
varying vec2 p;
void vertex(){p=VERTEX.xz;}
float stripe(float d, float w){return 1.-smoothstep(w,w+max(fwidth(d),.002),abs(d));}
void fragment(){
	float x=abs(p.x);
	float w=texture(grain,p*.18).r;
	vec2 slab = p*vec2(.85,1.17);
	slab.x+=floor(slab.y)*.5;
	vec2 q=abs(fract(slab)-.5);
	float edge=max(q.x,q.y);
	float seam=stripe(edge-.5,.005);
	float v=fract(sin(dot(floor(slab),vec2(17.7,65.31)))*1452.3);
	float inlay=stripe(x-1.25,.014)+stripe(x-1.32,.012)+stripe(x-3.96,.023);
	float crest=abs(fract(p.y*.73)-.5);
	inlay+=stripe(abs(x-4.38)+crest-.35,.021)+stripe(x-4.82,.012);
	inlay+=stripe(abs(x-1.29)+crest-.096,.015);
	// A different number of brass petals marks each of the four spans.
	vec2 local=vec2(p.x,mod(p.y,16.)-8.);
	float r=length(local);
	float a=atan(local.y,local.x+.0001);
	float petals=4.+floor((32.-p.y)/16.);
	float wave=abs(fract(a*petals/6.283185+.5)-.5);
	float spokes=abs(fract(a*7.639437+.5)-.5);
	float emblem=stripe(r-2.12,.011)+stripe(r-2.22,.018)+stripe(r-2.58,.012);
	emblem+=stripe(abs(r-2.39)+spokes*.31-.124,.008);
	emblem+=stripe(abs(r-1.29)+wave*1.58-.76,.012);
	emblem+=stripe(abs(r-1.18)+wave*1.25-.47,.011);
	emblem+=stripe(r-.53,.02)+stripe(r-.44,.009);
	inlay=mix(inlay,emblem,1.-smoothstep(2.6,2.66,r));
	float metal=clamp(inlay,0.,1.);
	vec3 base=vec3(.125,.152,.209)*(.48+w*.7+.26*v-.47*seam+.13*stripe(edge-.477,.006));
	base*=.71+.15*smoothstep(1.94,2.12,r)+.1*smoothstep(2.49,2.6,r);
	ALBEDO=mix(base,vec3(.58,.34,.13)*(.43+w),metal);
	ROUGHNESS=.87-.31*metal;
	METALLIC=.12+.62*metal;
	EMISSION=vec3(1.,.24,.044)*(smoothstep(3.6,5.45,x)*(.22+.17*w)+metal*.109);
	float light=1.-smoothstep(.2,4.,length(vec2(x-5.,mod(p.y,8.)-4.)));
	EMISSION+=vec3(1.,.225,.024)*light*light*(.33+.038*sin(TIME*7.+p.x))*(.38+w);
}
