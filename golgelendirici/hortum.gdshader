shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled, diffuse_lambert, specular_disabled;
#include "res://golgelendirici/renk.gdshaderinc"
// Kum hortumu: aşağıda ince, yukarıda geniş, kendi çevresinde savrulan kum perdesi.
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
uniform vec3 acik : source_color = vec3(1.0, 0.82, 0.60);
uniform vec3 koyu : source_color = vec3(0.66, 0.42, 0.34);
uniform float opak = 1.0;
uniform float faz = 0.0;
void vertex(){
	float v = 1.0 - UV.y;
	VERTEX.xz += vec2(sin(TIME * 3.3 + faz + v * 5.0), cos(TIME * 2.6 + faz + v * 4.2)) * 0.30 * v;
}
void fragment(){
	float v = 1.0 - UV.y;
	float don = UV.x * 2.0 - TIME * 1.5 + v * 1.8;
	float n = texture(gurultu, vec2(don, v * 0.7 + faz)).r;
	float ince = texture(gurultu, vec2(don * 3.0 + n * 0.4, v * 2.2 - TIME * 0.35)).r;
	float a = smoothstep(0.36, 0.72, n * 0.55 + ince * 0.5);
	float yuz = abs(dot(normalize(NORMAL), VIEW));
	vec3 r = mix(dog(koyu), dog(acik), clamp(ince * 1.3 - 0.1, 0.0, 1.0));
	ALBEDO = cik(r);
	EMISSION = cik(r * 0.16);
	ALPHA = clamp(a * 0.92, 0.0, 1.0) * smoothstep(1.0, 0.72, v) * smoothstep(0.0, 0.05, v) * smoothstep(0.05, 0.5, yuz) * opak;
}
