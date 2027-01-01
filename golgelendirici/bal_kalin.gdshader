shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back, depth_draw_always;
#include "res://golgelendirici/renk.gdshaderinc"
// Karakol'un kalın bal duvarı: parlak yüzey, içinde petek gölgesi ve kabarcıklar; arkasındakiler bulanık geçer.
uniform vec3 acik : source_color = vec3(1.0, 0.66, 0.16);
uniform vec3 orta : source_color = vec3(0.95, 0.42, 0.05);
uniform vec3 derin : source_color = vec3(0.46, 0.13, 0.015);
uniform vec3 gunes = vec3(-0.62, 0.50, 0.46);
uniform float boy = 7.4;                 // duvarın yüksekliği
uniform float taban_y = 14.0;
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
uniform sampler2D ekran : hint_screen_texture, filter_linear_mipmap;
varying vec3 w; varying vec3 wn;
void vertex(){ w = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX)*NORMAL); }

float petek(vec2 p){
	vec2 s = vec2(1.0, 1.7320508); vec4 hc = floor(vec4(p, p-vec2(0.5,1.0))/s.xyxy)+0.5; vec4 h = vec4(p-hc.xy*s, p-(hc.zw+0.5)*s);
	vec2 q = abs(dot(h.xy,h.xy)<dot(h.zw,h.zw) ? h.xy : h.zw); return max(dot(q,s*0.5), q.x);
}
float kabarcik(vec2 p, out vec2 d){
	vec2 i = floor(p), f = fract(p); vec2 r = fract(sin(vec2(dot(i, vec2(127.1,311.7)), dot(i, vec2(269.5,183.3))))*43758.5453);
	d = f - 0.25 - 0.5*r; float b = 0.05 + 0.16*r.x*r.y; return step(0.55, fract(r.x*7.3+r.y*3.1))*smoothstep(b, b*0.75, length(d));
}
void fragment(){
	vec3 V = normalize((INV_VIEW_MATRIX*vec4(VIEW,0.0)).xyz);
	bool yatay = abs(wn.y) > 0.6; bool xe = abs(wn.x) > abs(wn.z);
	vec2 q = yatay ? w.xz : (xe ? w.zy : w.xy); vec2 kay = yatay ? V.xz : (xe ? V.zy : V.xy);
	float n = texture(gurultu, q*0.018).r, n2 = texture(gurultu, q*0.07 + n*0.3).r;
	vec3 e = vec3(texture(gurultu, q*0.05).r - 0.5, texture(gurultu, q*0.05 + 0.4).r - 0.5, 0.0);
	vec3 N = normalize(NORMAL + (TANGENT*e.x + BINORMAL*e.y)*0.28);
	float nv = clamp(dot(N, VIEW), 0.0, 1.0);
	float yuk = clamp((w.y - taban_y)/boy, 0.0, 1.0);
	float kalin = clamp(0.80 - 0.52*yuk + (n-0.5)*0.55, 0.0, 1.0);
	// içerideki petek: bakış açısıyla kayan soluk çizgiler
	float hc = petek((q - kay*0.55)*0.62); float cizgi = smoothstep(0.40, 0.49, hc)*0.5 + smoothstep(0.40, 0.49, petek((q - kay*1.3)*0.62 + 0.31))*0.25;
	vec2 bd; float kb = kabarcik((q - kay*0.30)*1.15, bd); float kb2 = kabarcik((q - kay*0.75)*2.1 + 3.7, bd);
	vec3 bal = mix(dog(acik), dog(orta), smoothstep(0.10, 0.55, kalin)); bal = mix(bal, dog(derin), smoothstep(0.55, 1.05, kalin + cizgi*0.32));
	vec3 arka = textureLod(ekran, SCREEN_UV + N.xy*0.03 + e.xy*0.02, 3.6).rgb;
	float geci = mix(0.52, 0.10, kalin)*(0.55 + 0.45*nv);
	float karsi = pow(clamp(dot(-V, normalize(gunes)), 0.0, 1.0), 2.0);      // güneş duvarın arkasındaysa içi yanar
	float sol = 0.5 + 0.5*dot(normalize(wn), normalize(gunes));
	vec3 ic = bal*(0.34 + 0.30*sol + 1.15*karsi*(1.0 - 0.6*kalin));
	ALBEDO = cik(bal*0.42);
	EMISSION = cik(ic*0.85*(1.0-geci) + arka*mix(vec3(1.0), dog(acik), 0.88)*geci*1.35 + dog(acik)*(kb*0.28 + kb2*0.16)*(0.5+0.5*nv) + dog(acik)*pow(1.0-nv, 3.0)*0.30);
	NORMAL = N; ROUGHNESS = 0.09 + 0.10*n2; SPECULAR = 0.65; CLEARCOAT = 1.0; CLEARCOAT_ROUGHNESS = 0.05;
	ALPHA = mix(0.10, 1.0, smoothstep(1.2, 3.6, length(VERTEX)));
}
