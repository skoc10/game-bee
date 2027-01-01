shader_type spatial;
render_mode blend_add, unshaded, shadows_disabled;
#include "res://golgelendirici/renk.gdshaderinc"
void fragment(){
	float k = pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0), 2.0);
	float tara = smoothstep(0.92,1.0,sin(VERTEX.y*9.0-TIME*9.0));
	ALBEDO = cik(vec3(0.70,0.86,1.0)*(0.25+1.6*k+1.2*tara));
	ALPHA = 0.55;
}
