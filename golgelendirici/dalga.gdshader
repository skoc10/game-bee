shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, shadows_disabled, depth_draw_never;
#include "res://golgelendirici/renk.gdshaderinc"
uniform float yas = 0.0;
uniform vec3 renk : source_color = vec3(0.55, 0.95, 1.0);
void fragment(){
	vec2 p = vec2(UV.x*2.0-1.0, UV.y);
	float r = length(vec2(p.x, (1.0-p.y)*0.9 - 0.55));
	float yay = smoothstep(0.98, 0.90, length(vec2(p.x, p.y*1.0 - 0.02))) * smoothstep(0.52, 0.86, length(vec2(p.x*0.96, p.y)));
	yay *= smoothstep(1.0, 0.55, abs(p.x));
	ALBEDO = cik(dog(renk)*2.4);
	ALPHA = yay*(1.0-yas)*(1.0-yas)*0.9;
}
