shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back, depth_draw_always;
#include "res://golgelendirici/renk.gdshaderinc"
uniform vec3 renk : source_color = vec3(0.45, 0.92, 1.0);
uniform float dolgu = 0.30;
uniform sampler2D ekran : hint_screen_texture, filter_linear_mipmap;
void fragment(){
	float f = pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0), 2.2);
	vec3 arka = textureLod(ekran, SCREEN_UV - NORMAL.xy*0.045, 1.0).rgb;
	ALBEDO = cik(dog(renk)*dolgu*0.5); ROUGHNESS = 0.03; SPECULAR = 0.9; METALLIC = 0.0;
	EMISSION = cik(arka*mix(vec3(1.0),dog(renk),0.55)*(1.0-dolgu) + dog(renk)*f*1.1); ALPHA = 1.0;
}
