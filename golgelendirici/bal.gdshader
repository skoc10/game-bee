shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://golgelendirici/renk.gdshaderinc"
// Katı görünen ama içinden ışık geçiren bal: ince yerleri açık ve parlak, kalın yerleri koyu kehribar.
uniform vec3 acik : source_color = vec3(1.0, 0.62, 0.10);
uniform vec3 derin : source_color = vec3(0.62, 0.17, 0.01);
uniform float isik = 0.55;
uniform float kabarcik = 0.5;
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
varying vec3 p0;
void vertex(){ p0 = VERTEX; }
void fragment(){
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float n = texture(gurultu, p0.xy*0.55+p0.z*0.31).r, n2 = texture(gurultu, p0.zy*1.7+p0.x*0.9).r;
	vec3 r = mix(dog(acik), dog(derin), smoothstep(0.25, 1.0, nv)*(0.45+0.75*n));
	float kb = smoothstep(0.70, 0.76, n2)*kabarcik;
	r = mix(r, dog(acik)*1.15, kb);
	NORMAL = normalize(NORMAL + (vec3(n2, n, n2*n)-0.4)*0.22);
	ALBEDO = cik(r); ROUGHNESS = 0.09; SPECULAR = 0.62; CLEARCOAT = 0.8; CLEARCOAT_ROUGHNESS = 0.05;
	EMISSION = cik(r*isik*(0.35+0.9*pow(1.0-nv, 1.6))); BACKLIGHT = dog(acik);
}
