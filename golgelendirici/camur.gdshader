shader_type spatial;
render_mode blend_mix, depth_draw_never, diffuse_burley;
#include "res://golgelendirici/renk.gdshaderinc"
// Kurumuş göl dibi: kenarları kıvrılmış çatlak çamur levhaları. islak arttıkça koyulaşır, çatlaklar kapanır.
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
uniform vec3 acik : source_color = vec3(0.80, 0.62, 0.47);
uniform vec3 koyu : source_color = vec3(0.30, 0.17, 0.15);
uniform float islak = 0.0;
varying vec3 w;
void vertex(){ w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
vec2 rast(vec2 p){ return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453); }
float kenar(vec2 p){      // en yakın iki hücre arasındaki sınıra uzaklık
	vec2 i = floor(p), f = fract(p), en = vec2(0.0); float d = 9.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++){ vec2 g = vec2(float(x), float(y)); vec2 r = g + rast(i + g) - f; float q = dot(r, r); if (q < d){ d = q; en = r; } }
	d = 9.0;
	for (int y = -2; y <= 2; y++) for (int x = -2; x <= 2; x++){ vec2 g = vec2(float(x), float(y)); vec2 r = g + rast(i + g) - f; if (dot(r - en, r - en) > 0.0001) d = min(d, dot(0.5 * (r + en), normalize(r - en))); }
	return d;
}
float yuk(vec2 p){ float d = kenar(p); return smoothstep(0.02, 0.10, d) * (1.0 + 0.55 * smoothstep(0.34, 0.10, d)); }
void fragment(){
	vec2 p = w.xz * 0.95 + (texture(gurultu, w.xz * 0.05).rg - 0.5) * 0.9;
	float e = 0.02, h = yuk(p); vec3 n = normalize(vec3(h - yuk(p + vec2(e, 0.0)), e * 2.6, h - yuk(p + vec2(0.0, e))));
	float d = kenar(p), iri = texture(gurultu, w.xz * 0.13).r;
	vec3 r = mix(dog(koyu), dog(acik) * (0.78 + 0.45 * iri), smoothstep(0.015, 0.075, d));
	ALBEDO = cik(mix(r, r * vec3(0.42, 0.36, 0.36), islak));
	ROUGHNESS = mix(0.95, 0.35, islak);
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(mix(n, vec3(0.0, 1.0, 0.0), 0.25 + 0.5 * islak)), 0.0)).xyz);
	ALPHA = smoothstep(1.0, 0.72, length(UV) + (iri - 0.5) * 0.35);
}
