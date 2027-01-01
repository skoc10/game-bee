shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, shadows_disabled, depth_draw_never;
#include "res://golgelendirici/renk.gdshaderinc"
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
uniform float faz = 0.0;
uniform vec3 dis : source_color = vec3(1.0, 0.26, 0.03);
uniform vec3 ic : source_color = vec3(1.0, 0.82, 0.36);
void vertex(){
	// dik duran levha: yalnızca kendi ekseninde kameraya döner
	vec3 sag = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z)+1e-5);
	float o = length(MODEL_MATRIX[1].xyz);
	vec3 yukari = normalize(mix(MODEL_MATRIX[1].xyz/o, vec3(0.0,1.0,0.0), 0.7));
	VERTEX = (inverse(MODEL_MATRIX)*vec4(MODEL_MATRIX[3].xyz + sag*VERTEX.x*o + yukari*VERTEX.y*o, 1.0)).xyz;
}
void fragment(){
	float t = TIME+faz; vec2 p = vec2(UV.x-0.5, 1.0-UV.y);
	float n = texture(gurultu, vec2(p.x*0.55+faz*0.13, p.y*0.45-t*0.62)).r-0.5;
	float n2 = texture(gurultu, vec2(p.x*1.4-faz*0.2, p.y*0.9-t*1.25)).r-0.5;
	p.x += (n*0.42+n2*0.16)*p.y;
	float en = 0.30*sqrt(clamp(p.y*5.0,0.0,1.0))*pow(clamp(1.0-p.y*(1.04+n2*0.5),0.0,1.0),0.72);
	float a = smoothstep(en, en*0.35, abs(p.x));
	float c = smoothstep(en*0.62, 0.0, abs(p.x))*smoothstep(0.72,0.05,p.y);
	ALBEDO = cik(mix(dog(dis), dog(ic), c)*(1.5+3.2*c));
	ALPHA = a*smoothstep(0.0,0.06,p.y);
}
