shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, shadows_disabled, depth_draw_never;
#include "res://golgelendirici/renk.gdshaderinc"
void fragment(){
	float agiz = smoothstep(0.0, 0.92, UV.y);                 // uca doğru parlar
	float kenar = smoothstep(1.0, 0.94, UV.y);
	float t = COLOR.a;
	ALBEDO = cik(COLOR.rgb * (0.7 + 2.6 * pow(agiz, 6.0) * t));
	ALPHA = t * t * agiz * kenar * 0.62;
}
