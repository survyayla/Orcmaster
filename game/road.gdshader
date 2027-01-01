shader_type spatial;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
uniform bool kiln=false;
uniform bool gallery=false;
uniform bool ice=false;
varying vec2 p;
void vertex(){ p=VERTEX.xz; }
float rule(float f,float width) {
	return 1.-smoothstep(width,width+clamp(fwidth(f),.002,.042),abs(f));
}
void fragment(){
	float broad=texture(grain,p*.127).r;
	float grit=texture(grain,p*.82).r;
	vec2 q=vec2(p.x*1.15,p.y*.85);
	float radial=length(p);
	if(kiln) q=vec2(radial*.95,atan(p.y,p.x)*round(max(1.,floor(radial*.95))*1.7)*.159155*4.);
	q.x+=kiln?0.:.5*floor(q.y);
	vec2 seam=abs(fract(q)-.5);
	float crack=smoothstep(.48,.50,max(seam.x,seam.y));
	float inset=0.;
	float brass=0.;
	float heat=0.;
	if(kiln){
		float a=atan(p.y,p.x);
		float tooth=abs(fract(a*3.8197186+.5)-.5);
		brass=rule(radial-6.8,.037)+rule(radial-6.42,.033)+rule(radial-2.63,.025)+rule(radial-2.54,.014);
		brass+=rule(abs(radial-5.83)+tooth*1.3-.46,.027);
		heat=rule(radial-6.62,.055)+rule(radial-2.37,.024);
		float fissure=abs(texture(grain,p*.091).r-.51);
		heat+=smoothstep(6.8,9.,radial)*rule(fissure,.005)*.72;
	}else if(gallery){
		vec2 c=vec2(p.x,mod(p.y,14.)-7.);
		float ring=length(c);
		float a=atan(c.y,c.x);
		float blade=abs(fract(a*1.909859+.5)-.5);
		float x=abs(c.x);
		float border=ice?5.99:4.73;
		brass=rule(x-border,.028)+rule(x-border-.315,.023)+rule(x-border+.15,.018);
		brass+=rule(ring-4.08,.031)+rule(ring-3.83,.016)+rule(ring-1.52,.025);
		brass+=rule(abs(ring-3.33)+blade*.9-.338,.018);
		heat=rule(ring-3.93,.036)+rule(x-border-.16,.053);
		heat+=rule(ring-1.06-cos(a*6.)*.31,.025);
		inset=smoothstep(border+.33,border+1.,x);
		if(!ice) heat+=inset*rule(abs(texture(grain,p*.16).r-.45),.019);
	}else{
		float x=abs(p.x);
		float z=abs(fract(p.y*.25+.5)-.5);
		float y=abs(fract(p.y+.5)-.5);
		brass=rule(x-2.09,.021)+rule(x-2.21,.041)+rule(x-4.32,.05);
		brass+=rule(abs(x-2.49)+y*.62-.2,.012);
		brass+=rule(abs(x-.01)+z*1.32-.39,.018);
		inset=smoothstep(2.74,2.78,x)*(1.-smoothstep(3.43,3.47,x));
		heat=inset*step(.30,fract(p.y*3.2))*.64;
	}
	vec3 slate=(kiln?vec3(.105,.091,.125):vec3(.12,.158,.206))*(.34+.8*broad+.28*grit-.38*crack-.33*inset);
	if(ice) slate+=vec3(.017,.079,.117)*(.42+grit*.46+.39*sin(p.y*1.43+p.x));
	ALBEDO=mix(slate,vec3(.48,.318,.164)*(.65+.69*grit),min(1.,brass));
	ROUGHNESS=.63+.31*broad;
	METALLIC=.14+.32*min(1.,brass);
	EMISSION=(ice?vec3(.073,.88,1.):vec3(.98,.22,.036))*heat*(.45+grit+.085*sin(TIME+p.y*2.))+vec3(.081,.036,.007)*brass;
}
