shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://golgelendirici/renk.gdshaderinc"
// İç mekânların duvarı ve tabanı: üç yönden kaplanan iki doku, köşe loşluğu (COLOR.r) ve taban örtüsü.
uniform sampler2D duvar : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D duvar_normal : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D taban : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D taban_normal : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
uniform vec3 duvar_renk : source_color = vec3(1.0);
uniform vec3 taban_renk : source_color = vec3(1.0);
uniform vec3 los : source_color = vec3(0.10, 0.05, 0.13);   // köşelere vuran renk
uniform float boy = 0.16;                                    // dokunun metredeki tekrarı
uniform float taban_boy = 0.20;
uniform float puruz = 0.85;
uniform float isilti = 0.0;                                  // taşın içindeki parıltılı damarlar
uniform vec3 isilti_renk : source_color = vec3(1.0, 0.35, 0.06);
varying vec3 w; varying vec3 wn;
void vertex(){ w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }

void kat(sampler2D d, sampler2D nr, float b, vec3 a, out vec3 renk, out vec3 n){
	renk = vec3(0.0); n = vec3(0.0); vec3 p = w * b;
	if (a.x > 0.02){ renk += dog(texture(d, p.zy).rgb) * a.x; vec3 t = texture(nr, p.zy).xyz * 2.0 - 1.0; n += vec3(0.0, t.y, t.x) * a.x; }
	if (a.y > 0.02){ renk += dog(texture(d, p.xz).rgb) * a.y; vec3 t = texture(nr, p.xz).xyz * 2.0 - 1.0; n += vec3(t.x, 0.0, -t.y) * a.y; }
	if (a.z > 0.02){ renk += dog(texture(d, p.xy).rgb) * a.z; vec3 t = texture(nr, p.xy).xyz * 2.0 - 1.0; n += vec3(t.x, t.y, 0.0) * a.z; }
}

void fragment(){
	vec3 g = normalize(FRONT_FACING ? wn : -wn);
	vec3 a = pow(abs(g), vec3(6.0)); a /= a.x + a.y + a.z;
	float iri = texture(gurultu, w.xz * 0.021 + w.y * 0.013).r;
	float t = smoothstep(0.50, 0.82, g.y + (iri - 0.5) * 0.5);
	vec3 r1, n1, r2, n2;
	kat(duvar, duvar_normal, boy, a, r1, n1);
	r1 *= dog(duvar_renk);
	if (t > 0.01){ kat(taban, taban_normal, taban_boy, a, r2, n2); r2 *= dog(taban_renk); } else { r2 = r1; n2 = n1; }
	vec3 r = mix(r1, r2, t); vec3 n = normalize(g + mix(n1, n2, t) * 1.1);
	r *= 0.72 + 0.62 * iri;
	float koyu = smoothstep(0.12, 0.62, COLOR.r);
	r = mix(r * dog(los) * 2.2, r, koyu);
	float parlak = dot(r, vec3(0.33));
	ALBEDO = cik(r);
	ROUGHNESS = clamp(puruz - parlak * 0.35, 0.25, 1.0);
	SPECULAR = 0.45;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	AO = mix(0.35, 1.0, koyu); AO_LIGHT_AFFECT = 0.3;
	if (isilti > 0.0){
		// birkaç yerde duvarı kesen ince kor damarları
		float v = abs(texture(gurultu, w.xy * 0.034 + w.z * 0.031).r - 0.5) + 0.10 * abs(texture(gurultu, w.zy * 0.21 + 0.3).r - 0.5);
		float d = smoothstep(0.016, 0.002, v) * smoothstep(0.60, 0.72, texture(gurultu, w.xz * 0.009 + 0.7).r) * (1.0 - t);
		EMISSION = cik(dog(isilti_renk) * d * isilti * (0.75 + 0.25 * sin(TIME * 1.7 + w.x + w.z)));
	}
}
