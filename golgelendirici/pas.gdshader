shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://golgelendirici/renk.gdshaderinc"
// Boyası dökülmüş, paslı metal.
uniform vec3 boya : source_color = vec3(0.35, 0.40, 0.46);
uniform float boya_metal = 1.0;
uniform float boya_puruz = 0.42;
uniform float pas = 0.45;
uniform float olcek = 0.6;
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
// Ağzı +Z'ye bakan bir kap: ağzının ortası ve derinliği. İçi, dibe doğru gökyüzünün ışığını daha az alır.
uniform vec4 kap = vec4(0.0);
varying vec3 p0; varying vec3 n0;
float g(vec3 p){ vec3 a = abs(n0); a /= a.x+a.y+a.z; return texture(gurultu,p.yz).r*a.x+texture(gurultu,p.xz).r*a.y+texture(gurultu,p.xy).r*a.z; }
void vertex(){ p0 = VERTEX*olcek; n0 = NORMAL; }
void fragment(){
	float n = g(p0), n2 = g(p0*3.7+0.2), n3 = g(p0*13.0);
	float m = smoothstep(0.62-pas*0.5, 0.70-pas*0.5, n*0.65+n2*0.35);
	vec3 pasli = mix(vec3(0.36,0.13,0.045), vec3(0.17,0.065,0.035), n2)*mix(0.7,1.35,n3);
	ALBEDO = cik(mix(dog(boya)*mix(0.80,1.10,n2), pasli, m)); METALLIC = mix(boya_metal, 0.15, m);
	ROUGHNESS = mix(boya_puruz+0.18*(n3-0.5), 0.92, m);
	NORMAL = normalize(NORMAL + (vec3(n3,n2,n)-0.45)*0.35*m);
	if (kap.w > 0.0) {
		vec3 ic = kap.xyz - p0/olcek;
		AO = 1.0 - max(dot(normalize(ic), normalize(n0)), 0.0)*mix(0.45, 0.94, clamp(ic.z/kap.w, 0.0, 1.0));
	}
}
