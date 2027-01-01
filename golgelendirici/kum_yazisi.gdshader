shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
#include "res://golgelendirici/renk.gdshaderinc"
// Parmakla kuma yazılmış yazı: ortası çukur ve koyu, kenarında itilmiş kum. yazi, siyah üstüne beyaz yazıdır.
uniform sampler2D yazi : filter_linear, repeat_disable;
uniform vec2 adim = vec2(0.0012, 0.0048);
uniform float solma = 0.0;               // 1 olunca yazı polene dönüşüp kaybolur
uniform vec3 parilti : source_color = vec3(1.0, 0.72, 0.2);

float yk(vec2 p) {                      // yumuşatılmış yazı
	float t = 0.0;
	for (int i = -1; i <= 1; i++) for (int j = -1; j <= 1; j++) t += texture(yazi, p + vec2(float(i), float(j)) * adim * 1.4).r;
	return t / 9.0;
}

void fragment() {
	float o = yk(UV);
	float gx = yk(UV + vec2(adim.x * 2.0, 0.0)) - yk(UV - vec2(adim.x * 2.0, 0.0));
	float gy = yk(UV + vec2(0.0, adim.y * 2.0)) - yk(UV - vec2(0.0, adim.y * 2.0));
	float genis = 0.0;
	for (int i = 0; i < 8; i++) { float a = float(i) * 0.7854; genis = max(genis, texture(yazi, UV + vec2(cos(a), sin(a)) * adim * 5.0).r); }
	float kenar = clamp(genis - o, 0.0, 1.0);
	NORMAL = normalize(NORMAL + TANGENT * gx * 1.7 + BINORMAL * -gy * 1.7);
	ALBEDO = cik(mix(vec3(0.95, 0.74, 0.50), vec3(0.20, 0.085, 0.045), smoothstep(0.1, 0.75, o)));
	ROUGHNESS = 0.95;
	EMISSION = cik(dog(parilti) * o * solma * (1.0 - solma) * 9.0);
	ALPHA = clamp(smoothstep(0.08, 0.5, o) * 0.92 + kenar * 0.30, 0.0, 1.0) * (1.0 - smoothstep(0.35, 1.0, solma));
}
