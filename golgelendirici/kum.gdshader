shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec3 acik : source_color = vec3(0.90, 0.735, 0.60);
uniform vec3 koyu : source_color = vec3(0.70, 0.50, 0.39);
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 w; varying vec3 wn;
#include "res://golgelendirici/kum.gdshaderinc"
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize(mat3(MODEL_MATRIX)*NORMAL); }
void fragment(){
	vec3 n, r; float purtuk, ao;
	kum_yuzu(w, wn, length(CAMERA_POSITION_WORLD-w), n, r, purtuk, ao);
	NORMAL = normalize((VIEW_MATRIX*vec4(n,0.0)).xyz);
	ALBEDO = r; ROUGHNESS = purtuk; SPECULAR = 0.42;
	AO = ao; AO_LIGHT_AFFECT = 0.35;
}
