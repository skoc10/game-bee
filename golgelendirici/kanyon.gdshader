shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://golgelendirici/renk.gdshaderinc"
// Kanyon: düzlüklerde kum, duvarlarda renk renk katmanlı taş. COLOR.r köşe loşluğudur.
uniform vec3 acik : source_color = vec3(0.90, 0.735, 0.60);
uniform vec3 koyu : source_color = vec3(0.70, 0.50, 0.39);
uniform vec3 kat_a : source_color = vec3(0.92, 0.68, 0.50);
uniform vec3 kat_b : source_color = vec3(0.80, 0.44, 0.33);
uniform vec3 kat_c : source_color = vec3(0.58, 0.30, 0.38);
uniform vec3 kat_d : source_color = vec3(0.98, 0.84, 0.66);
uniform vec3 los : source_color = vec3(0.24, 0.09, 0.26);
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D duvar : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D duvar_normal : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float boy = 0.055;
varying vec3 w; varying vec3 wn;
#include "res://golgelendirici/kum.gdshaderinc"
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize(mat3(MODEL_MATRIX)*NORMAL); }

void kapla(float b, vec3 a, out vec3 renk, out vec3 n){
	renk = vec3(0.0); n = vec3(0.0); vec3 p = w * b;
	if (a.x > 0.02){ renk += dog(texture(duvar, p.zy).rgb) * a.x; vec3 t = texture(duvar_normal, p.zy).xyz * 2.0 - 1.0; n += vec3(0.0, t.y, t.x) * a.x; }
	if (a.y > 0.02){ renk += dog(texture(duvar, p.xz).rgb) * a.y; vec3 t = texture(duvar_normal, p.xz).xyz * 2.0 - 1.0; n += vec3(t.x, 0.0, -t.y) * a.y; }
	if (a.z > 0.02){ renk += dog(texture(duvar, p.xy).rgb) * a.z; vec3 t = texture(duvar_normal, p.xy).xyz * 2.0 - 1.0; n += vec3(t.x, t.y, 0.0) * a.z; }
}

void fragment(){
	vec3 g = normalize(wn); float uz = length(CAMERA_POSITION_WORLD-w);
	float iri = texture(gurultu, w.xz * 0.018 + w.y * 0.011).r;
	float t = smoothstep(0.62, 0.86, g.y + (iri - 0.5) * 0.35);
	vec3 r = vec3(0.0), n = g; float purtuk = 0.92, ao = 1.0;
	if (t > 0.01) { kum_yuzu(w, g, uz, n, r, purtuk, ao); }
	if (t < 0.99) {
		vec3 a = pow(abs(g), vec3(6.0)); a /= a.x + a.y + a.z;
		vec3 d1, n1, d2, n2; kapla(boy, a, d1, n1); kapla(boy * 4.3, a, d2, n2);
		// yatay katmanlar: kalınlığı değişen dört renk
		float y = w.y + (texture(gurultu, w.xz * 0.0035).r - 0.5) * 12.0 + (iri - 0.5) * 1.1;
		float k1 = texture(gurultu, vec2(y * 0.0105, 0.31)).r, k2 = texture(gurultu, vec2(y * 0.043, 0.77)).r;
		vec3 kat = mix(dog(kat_b), dog(kat_a), smoothstep(0.38, 0.62, k1)); kat = mix(kat, dog(kat_c), smoothstep(0.56, 0.70, k2) * 0.75); kat = mix(kat, dog(kat_d), smoothstep(0.40, 0.30, k2) * 0.70);
		float isik = dot(d1, vec3(0.34)) * 1.5 + dot(d2, vec3(0.34)) * 0.9;
		vec3 rd = kat * (0.30 + 1.05 * isik);
		vec3 nd = normalize(g + n1 * 1.25 + n2 * 0.65 * clamp(1.0 - uz / 90.0, 0.0, 1.0));
		r = mix(rd, r, t); n = normalize(mix(nd, n, t)); purtuk = mix(0.86, purtuk, t); ao = mix(1.0, ao, t);
	}
	float koyuluk = smoothstep(0.18, 0.60, COLOR.r);
	r = mix(r * dog(los) * 2.6, r, mix(0.35, 1.0, koyuluk));
	ALBEDO = cik(r); ROUGHNESS = purtuk; SPECULAR = 0.35;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	AO = ao * mix(0.45, 1.0, koyuluk); AO_LIGHT_AFFECT = 0.3;
}
