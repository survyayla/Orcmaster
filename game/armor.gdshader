shader_type spatial;
render_mode cull_disabled;
varying vec3 rest;
void vertex(){
 rest=VERTEX;
}
void fragment(){
 if (!FRONT_FACING){NORMAL=-NORMAL;}
 float grain=fract(sin(dot(floor(rest*470.0),vec3(17.31,52.63,31.13)))*413.714);
 vec3 base=COLOR.rgb;
 if (!OUTPUT_IS_SRGB){base=pow(base,vec3(2.2));}
 ALBEDO=base*(0.96+0.08*grain);
 METALLIC=UV.x;
 ROUGHNESS=UV.y+0.08*grain;
 float rim=pow(1.0-max(0.0,dot(NORMAL,VIEW)),3.0);
 vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
 float strip=pow(max(0.0,1.0-abs(ray.y-0.42)),9.0);
 vec3 reflection=vec3(.25,.36,.51)*strip+vec3(.57,.32,.14)*pow(max(0.0,ray.x),9.0);
 EMISSION=reflection*UV.x*(base+vec3(.23))+UV2.x*vec3(1.6,0.38,0.035)+rim*vec3(0.075,0.118,0.18)*UV.x;
}
