shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "res://golgelendirici/renk.gdshaderinc"
// Mağara ağzı: kenardan ortaya doğru kararan boşluk; dipte kor kızıllığı kıpırdar.

uniform vec3 kor : source_color = vec3(1.0, 0.33, 0.06);
uniform float guc = 1.0;
uniform vec2 kor_yeri = vec2(0.0, -0.34);

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	if (length(p) > 0.94) { discard; }
	// bakış açısına göre kayan iç içe halkalar derinlik verir
	vec3 bak = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	vec2 kay = (inverse(mat3(MODEL_MATRIX)) * bak).xy;
	float ic = length(p + kay * 0.55);
	float r = length(p);
	float titre = 0.8 + 0.2 * sin(TIME * 2.3) * sin(TIME * 5.1);
	vec3 duvar = mix(vec3(0.10, 0.045, 0.035), vec3(0.0), smoothstep(1.05, 0.45, ic));
	float sicak = exp(-pow((length((p + kay * 0.8 - kor_yeri) * vec2(1.0, 1.7))) * 2.2, 2.0));
	ALBEDO = cik(duvar * smoothstep(1.3, 0.5, r) + dog(kor) * sicak * guc * titre * 1.3);
}
