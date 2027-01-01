shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://golgelendirici/renk.gdshaderinc"
// Petek duvar: içi bal dolu ya da mumla kapalı altıgen gözler. Göz yönünü dünya koordinatından bulur.
uniform float boy = 1.0;
uniform vec3 mum : source_color = vec3(0.86, 0.52, 0.18);
uniform vec3 bal : source_color = vec3(1.0, 0.42, 0.04);
uniform float isik = 0.7;
uniform float dolu = 0.45;
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
varying vec3 w; varying vec3 wn;
float rs(vec2 p){ p=fract(p*vec2(233.34,851.73)); p+=dot(p,p+23.45); return fract(p.x*p.y); }
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize(mat3(MODEL_MATRIX)*NORMAL); }
void fragment(){
	vec3 a = abs(wn); vec2 p; vec3 tx, ty;
	if(a.y>a.x && a.y>a.z){ p=w.xz; tx=vec3(1,0,0); ty=vec3(0,0,1); } else if(a.x>a.z){ p=w.zy; tx=vec3(0,0,1); ty=vec3(0,1,0); } else { p=w.xy; tx=vec3(1,0,0); ty=vec3(0,1,0); }
	p /= boy; vec2 s=vec2(1.0,1.7320508);
	vec4 hc=floor(vec4(p,p-vec2(0.5,1.0))/s.xyxy)+0.5; vec4 h=vec4(p-hc.xy*s, p-(hc.zw+0.5)*s);
	bool ilk = dot(h.xy,h.xy)<dot(h.zw,h.zw); vec2 q = ilk?h.xy:h.zw; vec2 no = ilk?hc.xy:hc.zw+37.0;
	vec2 aq=abs(q); float d=max(dot(aq,s*0.5),aq.x); vec2 yon = dot(aq,s*0.5)>aq.x ? sign(q)*s*0.5 : vec2(sign(q.x),0.0);
	float r=rs(no); float uz=clamp(1.0-length(VERTEX)/70.0,0.0,1.0);
	float dudak=smoothstep(0.36,0.42,d); float egim=smoothstep(0.30,0.37,d)*(1.0-smoothstep(0.37,0.44,d));
	bool kapali=r>dolu; float n=texture(gurultu,p*0.31).r, n2=texture(gurultu,p*1.9).r;
	vec3 e=(tx*yon.x+ty*yon.y)*egim*(kapali?0.55:-1.5)*uz + (tx*(n2-0.45)+ty*(n-0.45))*0.35;
	NORMAL=normalize((VIEW_MATRIX*vec4(normalize(wn+e),0.0)).xyz);
	vec3 icr = kapali ? dog(mum)*mix(0.75,1.12,n2) : dog(bal)*mix(0.5,1.0,n);
	ALBEDO = cik(mix(icr, dog(mum)*0.72*mix(0.8,1.15,n2), dudak)); ROUGHNESS=mix(kapali?0.55:0.10, 0.5, dudak); SPECULAR=0.5;
	EMISSION = cik((kapali?dog(mum)*0.05:dog(bal)*(0.35+0.45*rs(no+5.0)))*isik*(1.0-dudak)*mix(1.2,0.7,d*2.0));
	AO=mix(kapali?0.9:0.6,1.0,dudak);
}
