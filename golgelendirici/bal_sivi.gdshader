shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://golgelendirici/renk.gdshaderinc"
// Güneşte de bal gibi duran koyu bal: Bal Arısı'nın gövdesi ve yerdeki birikintiler.
uniform vec3 acik : source_color = vec3(1.0, 0.56, 0.07);
uniform vec3 derin : source_color = vec3(0.40, 0.085, 0.004);
uniform float isik = 0.55;            // içinden gelen ışık
uniform float parlak = 1.0;           // yüzeydeki yansıma
uniform float olcek = 1.0;
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
varying vec3 p0;
void vertex(){ p0 = VERTEX * olcek; }
void fragment(){
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float n = texture(gurultu, p0.xy*0.55 + p0.z*0.31).r, n2 = texture(gurultu, p0.zy*1.7 + p0.x*0.9).r;
	float kalin = clamp(smoothstep(0.10, 0.95, nv)*(0.50 + 0.75*n), 0.0, 1.0);
	vec3 r = mix(dog(acik), dog(derin), kalin);
	r = mix(r, dog(acik), smoothstep(0.72, 0.78, n2)*0.30);       // içindeki hava kabarcıkları
	NORMAL = normalize(NORMAL + (vec3(n2, n, n2*n) - 0.4)*0.16);
	ALBEDO = cik(r*0.34);
	EMISSION = cik(r*isik*(0.40 + 0.75*pow(1.0 - nv, 2.0)));
	ROUGHNESS = mix(0.34, 0.13, parlak); SPECULAR = 0.12 + 0.36*parlak;
	CLEARCOAT = 0.45*parlak; CLEARCOAT_ROUGHNESS = 0.05;
}
