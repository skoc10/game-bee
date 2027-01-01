shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_schlick_ggx;
#include "res://golgelendirici/renk.gdshaderinc"
// Taze çimen: boy ile topraktan uzar, rüzgârda salınır.
uniform float boy = 1.0;
uniform vec2 merkez = vec2(0.0);
uniform float yaricap = -1.0;       // 0 ya da büyükse yalnızca bu yarıçapın içindekiler uzar
uniform vec3 dip : source_color = vec3(0.10, 0.26, 0.10);
uniform vec3 uc : source_color = vec3(0.55, 0.80, 0.22);
varying float v; varying float cesit;
void vertex(){
	v = 1.0 - UV.y;
	vec3 w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	cesit = fract(sin(dot(w.xz, vec2(12.9, 78.2))) * 43758.5);
	float b = boy;
	if (yaricap >= 0.0) { float u = clamp((yaricap - distance(w.xz, merkez) - cesit*5.0)/6.0, 0.0, 1.0); b *= u*(1.0 + 0.6*sin(u*3.14159)); }
	VERTEX.y *= b; VERTEX.xz *= mix(0.4, 1.0, min(b, 1.0)) * step(0.001, b);
	VERTEX.x += v * v * (sin(TIME * 1.6 + w.x * 0.5 + w.z * 0.3) * 0.12 + sin(TIME * 3.3 + w.x * 1.7) * 0.035) * b;
	NORMAL = normalize(NORMAL + vec3(0.0, 1.6, 0.0));
}
void fragment(){
	vec3 r = mix(dog(dip), mix(dog(uc), dog(uc) * vec3(0.72, 1.05, 0.9), cesit), smoothstep(0.0, 1.0, v));
	ALBEDO = cik(r);
	ROUGHNESS = 0.6; SPECULAR = 0.3;
	BACKLIGHT = r * 0.55;
	NORMAL = normalize(NORMAL);
}
