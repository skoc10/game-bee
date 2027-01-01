shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://golgelendirici/renk.gdshaderinc"
// Kovanın içindeki balmumu: ağızları açık, dipleri koyu. Arkadan sızan ışık gözlerin dibini kehribar gibi yakar.
// COLOR.r köşenin derinliği (ağız 1, dip 0); MultiMesh'te INSTANCE_CUSTOM.r gözün parlaklığıdır.
// Yukarı bakan yüzler (taban, yol, basamak) daha koyu bal rengidir: tepeden gelen ışıkta karolar seçilsin.
uniform vec3 mum : source_color = vec3(0.95, 0.75, 0.42);
uniform vec3 koyu : source_color = vec3(0.36, 0.17, 0.09);
uniform vec3 isik_rengi : source_color = vec3(1.0, 0.45, 0.07);
uniform float isik = 1.0;
uniform vec3 basilan : source_color = vec3(0.80, 0.56, 0.36);
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
varying vec3 w;
varying float parlak;
varying float ust;
void vertex(){
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; parlak = INSTANCE_CUSTOM.r;
	ust = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y;
}
void fragment(){
	float n = texture(gurultu, w.xy * 0.043 + w.z * 0.031).r, n2 = texture(gurultu, w.zy * 0.21 + w.x * 0.17).r;
	float d = COLOR.r, nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 r = mix(dog(koyu), dog(mum), smoothstep(0.08, 0.92, d)) * (0.74 + 0.50 * n);
	r = mix(r, r * vec3(0.66, 0.44, 0.30), smoothstep(0.58, 0.80, n2) * 0.55);
	r *= mix(vec3(1.0), dog(basilan), smoothstep(0.55, 0.9, ust));
	NORMAL = normalize(NORMAL + (vec3(n2, n, 1.0 - n2) - 0.5) * 0.16);
	ALBEDO = cik(r); ROUGHNESS = 0.58 - 0.26 * n2; SPECULAR = 0.42;
	EMISSION = cik(dog(isik_rengi) * isik * (parlak * pow(1.0 - d, 1.4) * 1.6 + 0.035 * pow(1.0 - nv, 2.0)));
	BACKLIGHT = dog(mum) * 0.35;
	AO = mix(0.4, 1.0, d); AO_LIGHT_AFFECT = 0.35;
}
