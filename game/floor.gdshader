shader_type spatial;
varying vec2 p;
void vertex(){p=VERTEX.xz;}
float line(float dist,float size,float aa){
 return 1.0-smoothstep(size,size+aa,abs(dist));
}
void fragment(){
 float r=length(p);
 float a=atan(p.y,p.x);
 float aa=clamp(fwidth(r),.001,.085);
 float phi=fract(a*7.639437+0.5)-0.5;
 float band=line(r-3.16,.012,aa)+line(r-3.48,.026,aa)+line(r-3.56,.009,aa);
 band+=line(r-1.83,.008,aa)+line(r-1.9,.013,aa)+line(r-5.63,.023,aa);
 band+=line(abs(r-3.32)+abs(phi)*.39-.109,.009,aa);
 float star=abs(fract(a*1.27324+.5)-.5);
 band+=line(abs(r-1.91)+star*2.5-.89,.009,aa)*step(1.91,r);
 vec2 tile=floor((p+.5)*.72);
 vec2 edge=abs(fract((p+.5)*.72)-.5);
 float v=fract(sin(dot(tile,vec2(38.29,87.32)))*4839.2);
 float crack=line(max(edge.x,edge.y)-.5,.002,aa*.55);
 vec3 stone=vec3(.081,.09,.128)*(.85+.2*v-.5*crack);
 float metal=clamp(band,0.,1.);
 ALBEDO=mix(stone,vec3(.49,.33,.18),metal);
 ROUGHNESS=.88;
 METALLIC=.07+.38*metal;
 EMISSION=vec3(.091,.044,.01)*metal;
}
