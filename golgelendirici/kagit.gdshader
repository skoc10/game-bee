shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
#include "res://golgelendirici/renk.gdshaderinc"
// Boyalı ince kâğıt: lifli, hafif buruşuk, arkasından ışık geçer.
uniform vec3 renk : source_color = vec3(0.9, 0.3, 0.2);
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
varying vec3 p0;
void vertex(){ p0 = VERTEX; }
void fragment(){
	float n = texture(gurultu, p0.xy*0.22 + p0.z*0.17).r, lif = texture(gurultu, vec2(p0.x*3.1 + p0.y, p0.z*0.9)).r;
	NORMAL = normalize(NORMAL + TANGENT*(n - 0.5)*0.35 + BINORMAL*(lif - 0.5)*0.18);
	ALBEDO = cik(dog(renk)*mix(0.80, 1.12, n)*mix(0.92, 1.05, lif)); ROUGHNESS = 0.82; SPECULAR = 0.25;
	BACKLIGHT = dog(renk)*0.55; EMISSION = cik(dog(renk)*0.05);
}
