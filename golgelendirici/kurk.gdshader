shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx, ambient_light_disabled;
#include "res://golgelendirici/renk.gdshaderinc"
uniform float uzunluk = 0.13;
uniform float katman = 32.0;
uniform vec2 sik = vec2(150.0, 78.0);
uniform vec3 tarak = vec3(0.0, -0.35, -0.9);
uniform vec3 ortam : source_color = vec3(0.42, 0.33, 0.52);
uniform float kutup = 1.0;
ORNEK vec3 savrul = vec3(0.0);   // vuruşta ve hızlanınca tüyün yattığı yön
ORNEK float vurus = 0.0;          // vurulunca kısa süre ağarır
varying float h; varying vec4 vc;
float rs(vec2 p){ p = fract(p*vec2(123.34, 345.45)); p += dot(p, p+34.345); return fract(p.x*p.y); }
void vertex(){
	h = float(INSTANCE_ID)/(katman-1.0); vc = COLOR;
	vec3 yon = NORMAL + tarak*h*0.75 + vec3(sin(VERTEX.y*19.0+VERTEX.z*7.0), cos(VERTEX.x*17.0), sin(VERTEX.z*21.0+VERTEX.x*9.0))*0.16*h + savrul*h*h*1.3;
	VERTEX += normalize(yon)*uzunluk*vc.a*h;
}
void fragment(){
	float j = floor(UV.y*sik.y);
	float r = mix(1.0, max(0.08, sin(3.14159*(j+0.5)/sik.y)), kutup);
	float nu = floor(sik.x*r);
	vec2 q = vec2(UV.x*nu + 0.5*mod(j,2.0), UV.y*sik.y);
	vec2 c = floor(q); vec2 k = fract(q)-0.5;
	float a = rs(c+1.7), b = rs(c*1.31+7.1), d = rs(c*2.17+3.3);
	float boy = 0.42 + 0.58*a;
	float obek = 0.75+0.25*sin(UV.x*61.0+sin(UV.y*33.0)*2.0)*sin(UV.y*47.0);
	boy *= obek;
	float e = length(k - (vec2(b,d)-0.5)*0.36);
	float kal = mix(0.60, 0.07, clamp(h/boy, 0.0, 1.0));
	if (h > 0.001 && (h > boy || e > kal)) discard;
	float golge = mix(0.16, 1.0, pow(clamp(h*1.25,0.0,1.0), 0.8));
	vec3 renk = pow(vc.rgb, vec3(1.0))*mix(0.82, 1.18, b);
	ALBEDO = cik(renk*golge);
	ROUGHNESS = 0.62; SPECULAR = 0.35;
	BACKLIGHT = renk*vec3(1.0,0.82,0.55)*0.85*h;
	float kenar = pow(1.0-clamp(dot(NORMAL, VIEW),0.0,1.0), 2.2);
	EMISSION = cik(renk*dog(ortam)*(0.34+0.55*kenar)*golge + vec3(1.0,0.86,0.62)*vurus*vurus*1.4);
	AO = golge;
}
