shader_type spatial;
render_mode blend_mix, unshaded, shadows_disabled;
#include "res://golgelendirici/renk.gdshaderinc"
uniform float pay = 1.0;
void fragment(){
	float k = pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0), 1.6);
	ALBEDO = cik(vec3(1.0,0.82,0.60));
	ALPHA = (0.10+0.55*k)*pay;
}
