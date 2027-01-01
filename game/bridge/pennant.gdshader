shader_type spatial;
render_mode cull_disabled;

uniform sampler2D damask : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D threads : hint_normal, repeat_enable, filter_linear_mipmap;
varying float fold;

void vertex(){
	float x=UV.x*2.-1.;
	float t=UV.y;
	float wind=TIME*2.7+MODEL_MATRIX[3].z*.8;
	fold=sin(x*10.+sin(wind-t*4.)*.55)+.36*sin(x*16.-t*5.);
	VERTEX.y+=t*t*(.621*abs(x)+.049*sin(wind+t+x*1.7));
	VERTEX.x+=t*t*.135*sin(wind*.93-t*2.);
	VERTEX.z+=.071*fold+(.15+.093*sin(t*5.-wind+x*1.31))*t;
}

float stitch(float d,float w){
	float aa=max(.001,fwidth(d)*.52);
	return 1.-smoothstep(w-aa,w+aa,abs(d));
}
void fragment(){
	NORMAL=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
	float x=abs(UV.x-.5);
	float y=UV.y;
	vec2 st=UV*vec2(1.4,3.1);
	vec3 weave=texture(damask,st).rgb;
	float gold=stitch(x-.448,.012)+stitch(x-.409,.004)+stitch(y-.95,.009);
	gold+=stitch(abs(y-.897)+.046*abs(fract(x*13.)-.5)-.018,.003);
	float tip=y-.418+.14*x;
	gold+=stitch(x+abs(tip)*1.36-.19,.018)+stitch(x+abs(tip)*1.36-.118,.009);
	for(int i=0;i<3;i++){
		float f=float(i);
		gold+=stitch(tip+x*.306+.091-f*.072,.023-f*.004)*step(.15,x)*step(x,.39-f*.03);
	}
	gold+=stitch(x,.014)*step(.12,y)*step(y,.768);
	gold=clamp(gold,0.,1.);
	vec3 brocade=weave*vec3(1.24,.64,.97)*(.91+.14*fold);
	vec3 bullion=vec3(.98,.58,.208)*(.8+weave.r*.45);
	ALBEDO=mix(brocade,bullion,gold);
	ROUGHNESS=mix(.77,.39,gold);
	METALLIC=.52*gold;
	NORMAL_MAP=texture(threads,st).rgb;
	NORMAL_MAP_DEPTH=.65;
	EMISSION=ALBEDO*(.19+.15*gold);
}
