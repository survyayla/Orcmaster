shader_type spatial;
render_mode cull_disabled;
uniform sampler2D damask : source_color, repeat_enable, filter_linear_mipmap_anisotropic, hint_default_white;
uniform sampler2D threads : hint_normal, repeat_enable, filter_linear_mipmap;
uniform bool embroidered = false;
uniform int livery=-1;
uniform vec3 pin;
uniform vec3 across;
uniform vec3 back;
uniform vec3 belt;
uniform vec3 trail;
uniform vec3 flight;

vec3 drape(float x,float t) {
	float run=flight.x;
	float roll=flight.y;
	float clock=flight.z;
	float wave=sin(t*6.-clock*3.+x*1.2);
	vec3 shoulder=pin+across*.144*x-back*(x*x*.043);
	vec3 waist=belt+mix(back,vec3(0.,0.,-1.),.56)*.37;
	vec3 hem=belt+trail+vec3(.1*wave,.53*run-.45+.04*wave,-.09);
	vec3 a=mix(shoulder,waist,t);
	vec3 b=mix(waist,hem,t);
	vec3 pos=mix(a,b,t);
	vec3 width=mix(across,vec3(1.,0.,0.),smoothstep(.1,.98,t));
	pos+=width*x*t*(.36+.035*wave);
	float fold=sin(x*14.+.44*wave+t*1.3)+.33*sin(x*24.+wave);
	pos+=mix(back,vec3(0.,0.,-1.),t)*((.012+.032*t)*fold+.062*(1.-x*x));
	pos.y+=t*t*(.11*x*x+.031*abs(x)+.027*fold);
	// Keep the yoke outside the curved breastplate when the chest twists.
	vec3 up=cross(across,back);
	float slope=smoothstep(0.,.075,t);
	float curve=.041+.072*slope-.055*x*x+.35*t*t;
	vec3 yoke=pin+across*x*(.133+.18*t)-up*t*.95+back*(curve+fold*.009);
	pos=mix(yoke,pos,smoothstep(.18,.408,t));
	vec3 tucked=pin+across*x*(.132+.053*t)+back*(.046+.066*slope-.046*x*x)-up*(.31*t);
	return mix(pos,tucked,roll);
}
void vertex(){
	float x=UV.x*2.-1.;
	float t=UV.y;
	vec3 p=drape(x,t);
	VERTEX=p;
	NORMAL=normalize(cross(drape(x+.01,t)-p,drape(x,t+.01)-p));
}
float seam(float d,float w){
	float aa=max(.0009,fwidth(d)*.6);
	return 1.-smoothstep(w,w+aa,abs(d));
}
void fragment(){
	if(!FRONT_FACING){ NORMAL=-NORMAL; }
	float x=abs(UV.x-.5)*2.;
	float t=UV.y;
	float edge=min((1.-x)*.4,1.-t);
	float trim=seam(edge-.026,.005)+seam(edge-.048,.0016);
	float key=abs(fract(UV.x*21.)-.5);
	trim+=seam(key*.03+abs(t-.932)-.013,.0014);
	vec2 p=vec2(x*.36,(t-.426)*1.06);
	float mark=abs(p.y)*.6+p.x;
	trim+=seam(mark-.086,.006)+seam(mark-.054,.0025);
	float vane=abs(p.y+.63*p.x+.007);
	trim+=seam(vane-.019,.007)*step(.093,p.x)*step(p.x,.2);
	trim+=seam(vane-.055,.004)*step(.10,p.x)*step(p.x,.157);
	float gold=clamp(trim,0.,1.);
	float pulse=.96+.035*cos(UV.x*42.+t*3.);
	vec3 wine=mix(vec3(.22,.013,.044),vec3(.55,.042,.089),smoothstep(.05,.97,t))*pulse;
	NORMAL_MAP=vec3(.5,.5,1.);
	if(embroidered){
		vec2 st=UV*vec2(.96,1.27);
		vec3 thread=texture(damask,st).rgb;
		wine=mix(wine,thread*vec3(1.32,.48,.88),.57);
		wine*=.76+smoothstep(.13,.77,t)*.42;
		NORMAL_MAP=texture(threads,st).rgb;
		NORMAL_MAP_DEPTH=.76;
	}
	if(livery==1) wine=vec3(.015,.32,.68)*wine.r*1.9;
	if(livery==2) wine=vec3(.58,.087,.8)*wine.r*1.55;
	if(livery==0) wine*=vec3(1.35,.8,.45);
	ALBEDO=mix(wine,livery==1?vec3(.6,.87,1.):vec3(.89,.59,.24),gold);
	METALLIC=.42*gold;
	ROUGHNESS=.81-.4*gold;
	EMISSION=ALBEDO*(.12+.12*gold);
}
