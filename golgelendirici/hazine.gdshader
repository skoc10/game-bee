shader_type spatial;
#include "res://golgelendirici/renk.gdshaderinc"
// Para yığınının içi: üst üste binmiş sikkeler gibi görünen üç boyutlu hücre deseni.
uniform vec3 renk : source_color = vec3(1.0, 0.60, 0.19);
uniform float sik = 1.35;         // metredeki sikke
varying vec3 w; varying vec3 wn;
vec3 rast(vec3 p){ p = fract(p*vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.xxy + p.yxx)*p.zyx); }
void vertex(){ w = (MODEL_MATRIX*vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX)*NORMAL); }
void fragment(){
	vec3 p = w*sik, i = floor(p), k = i, d0 = vec3(0.0); float en = 9.0;
	for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) for (int z = -1; z <= 1; z++){
		vec3 h = i + vec3(float(x), float(y), float(z)); vec3 o = h + rast(h) - p; float d = dot(o, o);
		if (d < en){ en = d; k = h; d0 = o; }
	}
	float r = sqrt(en); vec3 t = rast(k + 7.0);
	float halka = smoothstep(0.38, 0.42, r)*(1.0 - smoothstep(0.50, 0.55, r)), bosluk = smoothstep(0.56, 0.74, r);
	float uz = clamp(1.3 - fwidth(p.x)*3.0, 0.0, 1.0);
	vec3 n = normalize(normalize(wn) + (t*2.0 - 1.0)*0.55*uz - normalize(d0 + 0.0001)*(halka - bosluk)*0.5*uz);
	NORMAL = normalize((VIEW_MATRIX*vec4(n, 0.0)).xyz);
	ALBEDO = cik(dog(renk)*mix(0.62, 1.12, t.x)*(1.0 - 0.82*bosluk*uz)*(0.86 + 0.24*halka));
	METALLIC = 0.55; ROUGHNESS = 0.26 + 0.22*t.y; EMISSION = cik(dog(renk)*0.10*(1.0 - bosluk));
}
