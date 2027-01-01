shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled, diffuse_lambert_wrap;
#include "res://golgelendirici/renk.gdshaderinc"
// Dökülen su: boyuna akan beyaz çizgiler. ilerle, suyun ucunun geldiği yerdir.
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
uniform float ilerle = 1.0;
uniform float boy = 4.0;
varying float yol;
void vertex(){ yol = UV.y; VERTEX += NORMAL * 0.05 * sin(UV.y * 5.0 - TIME * 14.0 + UV.x * 12.6); }
void fragment(){
	float a = texture(gurultu, vec2(UV.x * 1.5, UV.y * 0.16 - TIME * 0.85)).r;
	float b = texture(gurultu, vec2(UV.x * 4.0 + a * 0.3, UV.y * 0.09 - TIME * 1.15)).r;
	float cizgi = smoothstep(0.40, 0.68, a * 0.5 + b * 0.55);
	float kenar = 1.0 - abs(dot(normalize(NORMAL), VIEW));
	vec3 r = mix(vec3(0.46, 0.83, 0.90), vec3(1.0), cizgi);
	ALBEDO = cik(r);
	EMISSION = cik(r * 0.22);
	ROUGHNESS = 0.12;
	ALPHA = clamp(0.42 + cizgi * 0.5 + kenar * 0.25, 0.0, 0.96) * smoothstep(ilerle * boy, ilerle * boy - 0.35, yol);
}
