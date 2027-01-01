shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://golgelendirici/renk.gdshaderinc"
// Madeni para: yüzünde petek kabartması, kenarında tırtık. UV yüzde 0..1, kenarda y > 1.5'tir.
uniform vec3 renk : source_color = vec3(1.0, 0.60, 0.19);
uniform float metal = 0.95;
uniform float isilti = 0.10;      // karanlıkta da seçilsin
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
varying vec3 p0;
float petek(vec2 p){
	p /= 0.30; vec2 s = vec2(1.0, 1.7320508); vec4 hc = floor(vec4(p, p-vec2(0.5,1.0))/s.xyxy)+0.5; vec4 h = vec4(p-hc.xy*s, p-(hc.zw+0.5)*s);
	vec2 q = abs(dot(h.xy,h.xy)<dot(h.zw,h.zw) ? h.xy : h.zw); return max(dot(q,s*0.5), q.x);
}
float yuk(vec2 p){ float r = length(p); float k = smoothstep(0.30,0.36,petek(p))*(1.0-smoothstep(0.42,0.48,petek(p))); return k*(1.0-smoothstep(0.60,0.66,r)) + smoothstep(0.70,0.74,r)*(1.0-smoothstep(0.78,0.82,r))*0.8; }
void vertex(){ p0 = VERTEX; }
void fragment(){
	float n = texture(gurultu, p0.xy*0.9+p0.z*0.7).r, n2 = texture(gurultu, p0.yz*4.0+p0.x).r;
	float c = 1.0;
	if (UV.y > 1.5) { float t = sin(UV.x*6.2831*56.0); NORMAL = normalize(NORMAL + TANGENT*t*0.45); c = 0.75+0.25*t; }
	else {
		vec2 p = UV*2.0-1.0; float e = 0.012; float h = yuk(p); float uz = clamp(1.0-fwidth(p.x)*14.0, 0.0, 1.0);
		NORMAL = normalize(NORMAL - (TANGENT*(yuk(p+vec2(e,0.0))-h) + BINORMAL*(yuk(p+vec2(0.0,e))-h))*2.4*uz); c = mix(0.62, 1.05, h);
	}
	ALBEDO = cik(mix(dog(renk), vec3(0.36,0.17,0.06), smoothstep(0.50,0.72,n)*0.55)*mix(0.85,1.1,n2)*c); METALLIC = metal; ROUGHNESS = 0.20+0.30*n2*n+0.15*(1.0-c);
	EMISSION = cik(dog(renk) * isilti * c);
}
