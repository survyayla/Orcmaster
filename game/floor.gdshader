shader_type spatial;
#include "res://forge_light.gdshaderinc"
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
varying vec2 p;
void vertex(){p=VERTEX.xz;}
float line(float dist,float size,float aa){
	return 1.0-smoothstep(size,size+aa,abs(dist));
}
void fragment(){
	float r=length(p);
	float a=atan(p.y,p.x);
	float aa=clamp(fwidth(r),.001,.075);
	float weather=texture(grain,p*.134).r;
	float detail=texture(grain,p*.87).r;
	float phi=fract(a*7.639437+0.5)-0.5;
	float star=abs(fract(a*1.27324+.5)-.5);
	float spoke=abs(fract(a*2.54648+.5)-.5);
	float band=line(r-3.16,.012,aa)+line(r-3.48,.022,aa)+line(r-3.56,.009,aa);
	band+=line(r-1.83,.008,aa)+line(r-1.9,.013,aa)+line(r-5.63,.023,aa);
	band+=line(abs(r-3.32)+abs(phi)*.39-.109,.009,aa);
	band+=line(abs(r-1.91)+star*2.5-.89,.012,aa)*step(1.91,r);
	band+=line(abs(r-2.38)+spoke*1.55-.31,.009,aa);
	band+=line(abs(r-1.08)+star*1.22-.53,.013,aa);
	band+=line(r-.44,.011,aa)+line(r-1.66,.013,aa);
	band+=line(r-5.31,.026,aa)+line(r-5.23,.013,aa);
	band+=line(abs(r-5.48)+abs(phi)*.84-.142,.014,aa);
	band+=line(r-7.91,.035,aa);
	float inset=smoothstep(3.12,3.16,r)*(1.-smoothstep(3.48,3.53,r));
	inset+=smoothstep(5.26,5.33,r)*(1.-smoothstep(5.62,5.68,r));
	vec2 slab=vec2(p.x*.91,p.y*1.19)+.35;
	slab.x+=floor(slab.y)*.5;
	vec2 edge=abs(fract(slab)-.5);
	float crack=line(max(edge.x,edge.y)-.5,.003,aa*.79);
	float bevel=line(max(edge.x,edge.y)-.488,.005,aa*.45);
	float v=fract(sin(dot(floor(slab),vec2(38.29,87.32)))*4839.2);
	vec3 stone=vec3(.118,.138,.19)*(.35+weather*.63+detail*.28+.17*v-.43*crack+.1*bevel-.32*inset);
	float metal=clamp(band,0.,1.);
	ALBEDO=mix(stone,vec3(.61,.376,.155)*(.45+.97*weather),metal);
	ROUGHNESS=.74+.23*weather-.14*metal;
	METALLIC=.18+.42*metal;
	EMISSION=vec3(.116,.053,.016)*metal*(.45+weather);
	EMISSION += forge_light(vec3(p.x,0.,p.y),vec3(0.,1.,0.),TIME)*(ALBEDO+.11);
}
