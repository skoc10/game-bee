shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;
#include "res://golgelendirici/renk.gdshaderinc"
uniform float saydam = 0.24;
uniform float solukluk = 1.0;             // tarayıcıda, hızlı kanadın arkasından gelen kopyaları silikleştirir
uniform vec3 damar_renk : source_color = vec3(0.20, 0.10, 0.05);
uniform vec2 olcek = vec2(11.0, 5.0);
vec2 r2(vec2 p){ p = vec2(dot(p,vec2(127.1,311.7)), dot(p,vec2(269.5,183.3))); return fract(sin(p)*43758.5453); }
void fragment(){
	vec2 q = UV*olcek*vec2(1.0, 1.0+0.4*UV.x); vec2 n = floor(q), f = fract(q); float d1 = 8.0; vec2 mr, mg;
	for(int j=-1;j<=1;j++) for(int i=-1;i<=1;i++){ vec2 g=vec2(float(i),float(j)); vec2 o=r2(n+g)*0.72; vec2 r=g+o-f; float d=dot(r,r); if(d<d1){d1=d; mr=r; mg=g;} }
	float ke=8.0;
	for(int j=-2;j<=2;j++) for(int i=-2;i<=2;i++){ vec2 g=mg+vec2(float(i),float(j)); vec2 o=r2(n+g)*0.72; vec2 r=g+o-f; if(dot(mr-r,mr-r)>0.00001) ke=min(ke,dot(0.5*(mr+r),normalize(r-mr))); }
	float w = fwidth(ke);
	float damar = 1.0-smoothstep(0.022, 0.022+max(w,0.012), ke);
	float on = 1.0-smoothstep(0.035, 0.075, UV.y); damar = max(damar, on);
	damar = max(damar, 1.0-smoothstep(0.0,0.03,abs(UV.y-0.34-0.05*sin(UV.x*3.0))*(0.6+UV.x)));
	float fr = pow(1.0-abs(dot(NORMAL,VIEW)), 2.0);
	vec3 yanar = 0.5+0.5*cos(6.2831*(fr*0.9+UV.x*0.45+vec3(0.0,0.33,0.67)));
	ALBEDO = cik(mix(mix(vec3(0.95,0.90,0.82), yanar, 0.38), dog(damar_renk), damar));
	ALPHA *= clamp(mix(saydam*(0.55+0.9*fr), 0.88, damar)*COLOR.a, 0.0, 1.0) * solukluk;
	ROUGHNESS = 0.14; SPECULAR = 0.8; BACKLIGHT = vec3(1.0,0.80,0.52)*(1.0-0.7*damar);
	EMISSION = cik(mix(vec3(0.9,0.72,0.5)*0.05, vec3(0.0), damar));
}
