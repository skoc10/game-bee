shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, shadows_disabled, depth_draw_never;
#include "res://golgelendirici/renk.gdshaderinc"
uniform float cevre = 80.0;
uniform float acilis = 1.0;
uniform vec3 kahraman = vec3(0.0);
uniform float parlaklik = 1.0;         // kapalı ve karanlık yerlerde düşük
varying vec3 w;
void vertex(){ w = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
float altigen(vec2 p){
	vec2 s = vec2(1.0, 1.7320508);
	vec4 hc = floor(vec4(p, p-vec2(0.5,1.0))/s.xyxy)+0.5;
	vec4 h = vec4(p-hc.xy*s, p-(hc.zw+0.5)*s);
	vec2 q = dot(h.xy,h.xy) < dot(h.zw,h.zw) ? h.xy : h.zw;
	q = abs(q);
	return max(dot(q, s*0.5), q.x);
}
void fragment(){
	vec2 p = vec2(UV.x*cevre, UV.y*9.0*2.0)*0.85;
	float e = altigen(p);
	float cizgi = smoothstep(0.42, 0.49, e);
	float yakin = smoothstep(6.5, 0.8, distance(w, kahraman+vec3(0.0,0.8,0.0)));
	float dip = smoothstep(1.0, 0.72, UV.y)*0.0 + smoothstep(0.55, 1.0, UV.y)*0.10;
	float a = (yakin*(0.10+0.75*cizgi) + dip*cizgi)*acilis;
	ALBEDO = vec3(1.0, 0.62, 0.14)*1.5*parlaklik;
	a *= smoothstep(1.5, 5.0, length(VERTEX));      // kameranın dibindeyken görünmez
	ALPHA = a*(0.85+0.15*sin(TIME*3.0+w.x+w.z));
}
