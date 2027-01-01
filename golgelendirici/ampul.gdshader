shader_type spatial;
render_mode cull_back;
#include "res://golgelendirici/renk.gdshaderinc"
// İp ampulünün renkli camı. Rengi köşe renginden gelir (çoğaltılmış ağda her ampulünki ayrıdır).
uniform float guc = 2.1;
void fragment(){
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = cik(COLOR.rgb*0.35);
	vec3 r = COLOR.rgb*COLOR.rgb;      // renk doygun kalsın, yalnızca telin durduğu orta beyazlasın
	EMISSION = cik(r*guc*(0.45 + 0.55*pow(nv, 1.6)) + vec3(1.0, 0.86, 0.66)*smoothstep(0.90, 1.0, nv)*guc*0.30);
	ROUGHNESS = 0.12; SPECULAR = 0.6;
}
