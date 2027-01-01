shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://golgelendirici/renk.gdshaderinc"
// Damarlı ahşap; damarlar nesnenin X ekseni boyunca uzar.
uniform vec3 acik : source_color = vec3(0.62, 0.38, 0.19);
uniform vec3 koyu : source_color = vec3(0.27, 0.13, 0.06);
uniform float olcek = 1.0;
uniform float cila = 0.35;
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
varying vec3 p0;
void vertex(){ p0 = VERTEX*olcek; }
void fragment(){
	float e = texture(gurultu, vec2(p0.x*0.05, p0.y*0.35+p0.z*0.27)).r;
	float h = fract((length(p0.yz*vec2(1.0,0.8)+vec2(0.7,0.2))*2.2 + e*2.6));
	float damar = smoothstep(0.0,0.75,h)*(1.0-smoothstep(0.85,1.0,h));
	float ince = texture(gurultu, vec2(p0.x*0.16, (p0.y+p0.z*0.7)*4.2)).r;
	ALBEDO = cik(mix(dog(koyu), dog(acik), clamp(0.25+0.55*damar+0.75*(ince-0.35), 0.0, 1.0)));
	ROUGHNESS = mix(0.85, 0.42, cila)+0.15*(ince-0.5); SPECULAR = 0.4;
	NORMAL = normalize(NORMAL + vec3(0.0, ince-0.5, ince-0.5)*0.25);
}
