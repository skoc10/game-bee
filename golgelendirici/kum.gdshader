shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://golgelendirici/renk.gdshaderinc"
uniform vec3 acik : source_color = vec3(0.90, 0.735, 0.60);
uniform vec3 koyu : source_color = vec3(0.70, 0.50, 0.39);
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap_anisotropic;
// Barıştan sonra yeşeren bahçe: yesil_r yayılan yeşilliğin yarıçapı (0 iken çöl), ortu nerelerin çimen olduğu.
uniform vec2 yesil_yer = vec2(0.0);
uniform float yesil_r = 0.0;
uniform vec4 ortu_alan = vec4(0.0, 0.0, 1.0, 1.0);
uniform sampler2D ortu : repeat_disable, filter_linear_mipmap, hint_default_black;
uniform vec3 cim_acik : source_color = vec3(0.46, 0.62, 0.17);
uniform vec3 cim_koyu : source_color = vec3(0.13, 0.30, 0.10);
varying vec3 w; varying vec3 wn;
#include "res://golgelendirici/kum.gdshaderinc"
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize(mat3(MODEL_MATRIX)*NORMAL); }
void fragment(){
	vec3 n, r; float purtuk, ao;
	kum_yuzu(w, wn, length(CAMERA_POSITION_WORLD-w), n, r, purtuk, ao);
	if (yesil_r > 0.0) {
		float iri = texture(gurultu, w.xz*0.05).r, ince = texture(gurultu, w.xz*0.9).r;
		float fark = yesil_r - distance(w.xz, yesil_yer) + (iri-0.5)*9.0;
		float c = smoothstep(0.30, 0.62, texture(ortu, (w.xz-ortu_alan.xy)/ortu_alan.zw).r + (ince-0.5)*0.35) * smoothstep(0.0, 5.0, fark);
		r = mix(r, mix(dog(cim_koyu), dog(cim_acik), clamp(iri*0.9 + ince*0.7 - 0.30, 0.0, 1.0)), c*0.94);
		n = normalize(mix(n, wn, c*0.6)); purtuk = mix(purtuk, 0.95, c); ao = mix(ao, 0.9, c);
		EMISSION = cik(vec3(0.55, 1.0, 0.25)*exp(-pow((fark-1.0)/1.7, 2.0))*0.55*step(fark, 40.0));
	}
	NORMAL = normalize((VIEW_MATRIX*vec4(n,0.0)).xyz);
	ALBEDO = cik(r); ROUGHNESS = purtuk; SPECULAR = 0.42;
	AO = ao; AO_LIGHT_AFFECT = 0.35;
}
