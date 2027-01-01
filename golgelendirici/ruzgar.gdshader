shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
#include "res://golgelendirici/renk.gdshaderinc"
// İnce rüzgâr çizgisi: iki ucu solar, yakına gelince kaybolur.
void fragment() {
	float uc = smoothstep(0.0, 0.35, UV.y) * smoothstep(1.0, 0.55, UV.y);
	float yan = smoothstep(0.0, 0.5, UV.x) * smoothstep(1.0, 0.5, UV.x);
	float uzak = length(VERTEX);
	ALBEDO = vec3(1.0, 0.93, 0.82);
	ALPHA = uc * yan * 0.34 * smoothstep(1.5, 6.0, uzak) * smoothstep(60.0, 26.0, uzak);
}
