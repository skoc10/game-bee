shader_type spatial;
render_mode unshaded, blend_mix, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled;
#include "res://golgelendirici/renk.gdshaderinc"
// Tarayıcıdaki çizicide Decal yoktur: bu kutu, içine düşen zemini derinlik dokusundan bulup üstünü boyar (cekirdek/damga.gd).
uniform sampler2D doku : repeat_disable, filter_linear_mipmap;
uniform vec4 renk : source_color = vec4(1.0);
uniform float guc = 1.0;                  // 1'den büyükse ışır
uniform bool cukur = false;               // ayak izi: rengi yoktur; güneşe göre bir kenarı koyulur, öteki ağarır
uniform sampler2D egim : repeat_disable, filter_linear_mipmap;
uniform vec3 gunes = vec3(0.4, 0.5, 0.4);
uniform sampler2D derinlik : hint_depth_texture, repeat_disable, filter_nearest;
varying flat vec4 sx;                     // dünyadan kutuya dönüşümün satırları
varying flat vec4 sy;
varying flat vec4 sz;
void vertex() {
	mat4 t = transpose(inverse(MODEL_MATRIX));
	sx = t[0]; sy = t[1]; sz = t[2];
}
void fragment() {
	vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, dz(texture(derinlik, SCREEN_UV).r), 1.0);
	vec4 yer = INV_VIEW_MATRIX * vec4(q.xyz / q.w, 1.0);
	vec3 n = normalize(cross(dFdx(yer.xyz), dFdy(yer.xyz)) + vec3(0.0, 1e-9, 0.0));
	vec3 p = vec3(dot(sx, yer), dot(sy, yer), dot(sz, yer));
	vec2 uv = p.xz + 0.5;
	float a = textureLod(doku, uv, 0.0).a * step(max(abs(p.x), max(abs(p.y), abs(p.z))), 0.5) * smoothstep(0.3, 0.6, abs(n.y));
	if (cukur) {
		vec2 e = (textureLod(egim, uv, 0.0).xy * 2.0 - 1.0) * vec2(1.0, -1.0);
		vec3 yone = normalize(vec3(dot(sx.xyz, gunes) / dot(sx.xyz, sx.xyz) * length(sx.xyz), 0.0, dot(sz.xyz, gunes) / dot(sz.xyz, sz.xyz) * length(sz.xyz)) + vec3(1e-5));
		float k = a * 0.22 - dot(e, yone.xz) * 0.42 * step(0.001, a);
		ALBEDO = vec3(step(k, 0.0));
		ALPHA = (k > 0.0 ? k : -0.45 * k) * (1.0 - smoothstep(16.0, 22.0, length(q.xyz / q.w)));
	} else {
		ALBEDO = cik(dog(renk.rgb) * guc);
		ALPHA = a * renk.a;
	}
}
