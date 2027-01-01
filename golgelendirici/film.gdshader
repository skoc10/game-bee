shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
#include "res://golgelendirici/renk.gdshaderinc"
// Film şeridi: iki kenarı delikli, ortasında donuk kareler. UV.y şerit boyunca akar.
uniform float kare = 14.0;
void fragment(){
	vec2 u = vec2(UV.x, UV.y*kare); float k = fract(u.y); float del = fract(u.y*4.0);
	float kenar = step(u.x,0.18)+step(0.82,u.x);
	float x = u.x<0.5 ? u.x/0.18 : (1.0-u.x)/0.18;
	if(kenar>0.5 && abs(x-0.5)<0.26 && abs(del-0.5)<0.24) discard;
	float cer = step(0.05,k)*step(k,0.95)*(1.0-kenar);
	ALBEDO = cik(mix(vec3(0.05,0.035,0.045), vec3(0.42,0.20,0.09)*(0.6+0.5*fract(sin(floor(u.y)*12.9)*43.7)), cer));
	ROUGHNESS = 0.22; SPECULAR = 0.6; EMISSION = cik(vec3(0.35,0.15,0.05)*cer*0.12);
}
