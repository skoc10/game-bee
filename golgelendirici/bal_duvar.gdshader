shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled, depth_draw_always;
#include "res://golgelendirici/renk.gdshaderinc"
// Yarı saydam bal duvar: arkasındaki gölgeler bulanık görünür, kameranın dibindeyken silinir.
uniform vec3 acik : source_color = vec3(1.0, 0.60, 0.12);
uniform vec3 derin : source_color = vec3(0.55, 0.17, 0.02);
uniform float yogunluk = 0.62;
uniform float isik = 0.30;
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
uniform sampler2D ekran : hint_screen_texture, filter_linear_mipmap;
varying vec3 w; varying vec3 wn;
void vertex(){ w = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX)*NORMAL); }
void fragment(){
	vec2 q = abs(wn.y)>0.6 ? w.xz : (abs(wn.x)>abs(wn.z) ? w.zy : w.xy);
	float n = texture(gurultu, q*0.055).r, n2 = texture(gurultu, q*0.21+n).r;
	vec3 e = vec3(n2-0.45, n-0.45, 0.0);
	NORMAL = normalize(NORMAL + (TANGENT*e.x + BINORMAL*e.y)*0.7);
	float nv = clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0);
	vec3 arka = textureLod(ekran, SCREEN_UV + e.xy*0.035, 3.0).rgb;
	vec3 bal = mix(dog(acik), dog(derin), 0.30+0.65*n);
	float y = clamp(yogunluk + 0.30*(n-0.5) + 0.25*(1.0-nv), 0.0, 0.96);
	ALBEDO = cik(bal*y*0.75);
	EMISSION = cik(arka*mix(vec3(1.0), dog(acik), 0.92)*(1.0-y)*1.25 + bal*isik*(0.4+0.8*pow(1.0-nv, 2.0)));
	ROUGHNESS = 0.10; SPECULAR = 0.55;
	float yakin = smoothstep(1.4, 4.2, length(VERTEX));
	ALPHA = mix(0.10, 1.0, yakin);
}
