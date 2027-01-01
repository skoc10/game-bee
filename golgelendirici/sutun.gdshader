shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
#include "res://golgelendirici/renk.gdshaderinc"
// Yükselen hava sütunu: döne döne çıkan ince çizgiler; dibi, tepesi ve kenarları solar.
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
uniform vec3 renk : source_color = vec3(1.0, 0.90, 0.74);
uniform float hiz = 0.42;
uniform float guc = 1.0;
void fragment(){
	float v = 1.0 - UV.y;
	float don = UV.x * 2.0 + v * 1.3;
	float n = texture(gurultu, vec2(don, v * 0.5 - TIME * hiz * 0.6)).r;
	float ince = texture(gurultu, vec2(don * 5.0 + n * 0.5, v * 0.35 - TIME * hiz)).r;
	float s = smoothstep(0.52, 0.78, ince) * smoothstep(0.30, 0.62, n);
	float yuz = abs(dot(normalize(NORMAL), VIEW));
	ALBEDO = dog(renk);
	ALPHA = s * 0.34 * smoothstep(0.0, 0.10, v) * smoothstep(1.0, 0.70, v) * smoothstep(0.0, 0.45, yuz) * guc * smoothstep(1.0, 4.0, length(VERTEX));
}
