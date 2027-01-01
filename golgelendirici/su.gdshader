shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled, shadows_disabled;
#include "res://golgelendirici/renk.gdshaderinc"
// Vaha suyu: dibi kırılarak görünür, derinleştikçe koyulaşır, kıyısında köpük, döküldüğü yerde halkalar.
uniform sampler2D derinlik : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D ekran : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
uniform vec3 sig : source_color = vec3(0.50, 0.93, 0.86);
uniform vec3 derin : source_color = vec3(0.02, 0.33, 0.40);
uniform vec2 dokulme = vec2(0.0);
uniform float akis = 1.0;
varying vec3 w;
void vertex(){ w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

float yuzey(vec2 p){
	float d = distance(p, dokulme);
	return texture(gurultu, p * 0.050 + TIME * vec2(0.011, 0.016)).r * 0.55 + texture(gurultu, p * 0.115 - TIME * vec2(0.021, 0.009)).r * 0.30
		+ sin(d * 5.2 - TIME * 8.0) * exp(-d * 0.55) * 0.16 * akis;
}
float kalinlik(mat4 geri, vec2 uv, float z){
	vec4 q = geri * vec4(uv * 2.0 - 1.0, dz(texture(derinlik, uv).r), 1.0);
	return z - q.z / q.w;
}
void fragment(){
	float e = 0.12, h = yuzey(w.xz);
	vec3 n = normalize(vec3(h - yuzey(w.xz + vec2(e, 0.0)), e * 0.55, h - yuzey(w.xz + vec2(0.0, e))));
	float dogru = kalinlik(INV_PROJECTION_MATRIX, SCREEN_UV, VERTEX.z);
	vec2 uv = SCREEN_UV + n.xz * 0.045 * clamp(dogru, 0.0, 1.0);
	float k = kalinlik(INV_PROJECTION_MATRIX, uv, VERTEX.z);
	if (k < 0.0){ uv = SCREEN_UV; k = dogru; }
	vec3 arka = textureLod(ekran, uv, 0.0).rgb;
	float koyu = 1.0 - exp(-k * 0.85);
	float kopuk = smoothstep(0.34, 0.05, k + (texture(gurultu, w.xz * 0.22 + TIME * 0.02).r - 0.5) * 0.45);
	kopuk = max(kopuk, smoothstep(1.7, 0.5, distance(w.xz, dokulme) + (texture(gurultu, w.xz * 0.30 - TIME * 0.12).r - 0.5) * 2.4) * akis);
	ALBEDO = cik(mix(dog(derin) * 0.35, vec3(0.93, 0.99, 1.0), kopuk * 0.85));
	EMISSION = cik(mix(arka * mix(vec3(1.0), dog(sig), min(1.0, k * 1.6)), dog(derin) * 0.75, koyu * 0.72) * (1.0 - kopuk * 0.75));
	ROUGHNESS = mix(0.05, 0.6, kopuk);
	SPECULAR = 0.6;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALPHA = smoothstep(0.0, 0.05, k);
}
