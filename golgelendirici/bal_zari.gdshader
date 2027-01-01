shader_type spatial;
render_mode cull_disabled, depth_draw_always, diffuse_burley, specular_schlick_ggx, shadows_disabled;
#include "res://golgelendirici/renk.gdshaderinc"
// Kapıya gerilmiş bal zarı. erime 0'dan 1'e giderken ortasından delinir, kenarlara çekilip akar.
uniform vec3 acik : source_color = vec3(1.0, 0.62, 0.13);
uniform vec3 derin : source_color = vec3(0.72, 0.26, 0.03);
uniform float erime = 0.0;
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
uniform sampler2D ekran : hint_screen_texture, filter_linear_mipmap;
varying vec2 u;

float kalinlik(vec2 p){
	float n = texture(gurultu, p * vec2(0.42, 0.20) + vec2(0.0, -0.05 * erime)).r;
	vec2 c = (p - vec2(0.5, 0.56)) * vec2(2.0, 1.75);
	return length(c) * 0.80 + (n - 0.5) * 1.25 - (erime * 2.5 - 0.62);
}

void vertex(){
	u = UV;
	float sark = sin(UV.x * PI) * sin(UV.y * PI);
	VERTEX.z += sark * 0.35 * sin(TIME * 0.9) + 0.10 * sin(UV.y * 9.0 + TIME * 0.7) * sark;
}

void fragment(){
	float k = erime <= 0.0 ? 1.0 : kalinlik(u);
	if (k < 0.0) discard;
	float kenar = 1.0 - smoothstep(0.0, 0.30, k);                // deliğin kalın, parlak dudağı
	float akma = texture(gurultu, vec2(u.x * 0.9, u.y * 0.16 - TIME * 0.018)).r;
	vec3 e = vec3(akma - 0.5, texture(gurultu, u * 0.7 + 0.3).r - 0.5, 0.0);
	vec3 N = normalize(NORMAL + (TANGENT * e.x + BINORMAL * e.y) * (0.9 + kenar));
	float nv = clamp(abs(dot(N, VIEW)), 0.0, 1.0);
	vec3 arka = textureLod(ekran, SCREEN_UV + e.xy * 0.05, 2.6).rgb;
	vec3 bal = mix(dog(acik), dog(derin), clamp(0.25 + akma * 0.7 + kenar * 0.3, 0.0, 1.0));
	float gec = clamp(0.50 - 0.30 * akma - kenar * 0.35, 0.05, 0.6);
	ALBEDO = cik(bal * 0.5);
	EMISSION = cik(arka * mix(vec3(1.0), dog(acik), 0.85) * gec * 1.4 + bal * (0.30 + 0.45 * pow(1.0 - nv, 2.0) + 0.35 * kenar));
	NORMAL = N;
	ROUGHNESS = 0.08; SPECULAR = 0.65; CLEARCOAT = 1.0; CLEARCOAT_ROUGHNESS = 0.05;
	ALPHA = mix(0.15, 1.0, smoothstep(0.9, 2.6, length(VERTEX)));
}
