shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, depth_test_disabled, fog_disabled;
#include "res://golgelendirici/renk.gdshaderinc"
uniform float pay = 1.0;
uniform float iz = 1.0;
uniform float gorunur = 1.0;
varying float yakin;
void vertex(){
	// kameranın dibinden geçen arının çubuğu ekranı kaplamasın: yaklaşınca büyümez, çok yakında silinir
	float uz = length((VIEW_MATRIX*MODEL_MATRIX[3]).xyz);
	yakin = smoothstep(0.9, 1.8, uz);
	VERTEX *= clamp(uz/3.6, 0.25, 1.0);
	MODELVIEW_MATRIX = VIEW_MATRIX*mat4(vec4(normalize(INV_VIEW_MATRIX[0].xyz),0.0), vec4(normalize(INV_VIEW_MATRIX[1].xyz),0.0), vec4(normalize(INV_VIEW_MATRIX[2].xyz),0.0), MODEL_MATRIX[3]);
}
void fragment(){
	vec2 p = vec2((UV.x-0.5)*1.0, (UV.y-0.5)*0.13);
	vec2 d = abs(p)-vec2(0.5-0.065, 0.0); float u = length(max(d,0.0));
	float dis = smoothstep(0.065,0.060,u); float ic = smoothstep(0.045,0.040,u);
	float x = (UV.x-0.02)/0.96;
	vec3 r = mix(vec3(0.05,0.02,0.09), x<pay ? vec3(1.0,0.55,0.10) : (x<iz ? vec3(1.0,0.90,0.75) : vec3(0.12,0.05,0.17)), ic);
	ALBEDO = cik(r); ALPHA = dis*gorunur*yakin*0.94;
}
