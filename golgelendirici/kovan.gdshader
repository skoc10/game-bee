shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
#include "res://golgelendirici/renk.gdshaderinc"
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
void fragment(){
	float b=COLOR.r, ic=COLOR.g, n=COLOR.b; vec2 u=vec2(UV.x*60.0,UV.y*19.0);
	float lif=texture(gurultu,vec2(UV.x*2.0,UV.y*46.0)).r; float lif2=texture(gurultu,vec2(UV.x*9.0,UV.y*13.0)).r;
	vec3 c=mix(vec3(0.34,0.155,0.055),vec3(0.86,0.50,0.17),clamp(b*0.62+0.52*lif-0.10+0.3*(n-0.5),0.0,1.0)); c=mix(c,vec3(0.95,0.76,0.48),smoothstep(0.56,0.72,lif2)*0.35*b);
	c=mix(c,vec3(0.10,0.035,0.02),smoothstep(0.15,0.8,ic)*0.8);
	ALBEDO = cik(pow(c,vec3(1.18,1.28,1.45))*0.92); ROUGHNESS=0.86; SPECULAR=0.25; NORMAL=normalize(NORMAL+(vec3(lif,lif2,lif)-0.5)*0.55);
	EMISSION = cik(vec3(1.0,0.42,0.07)*(pow(smoothstep(0.42,1.0,ic),1.5)*0.62+smoothstep(0.02,0.4,ic)*(1.0-smoothstep(0.4,0.75,ic))*0.16)); AO=clamp(0.35+0.75*b,0.0,1.0); AO_LIGHT_AFFECT=0.4;
}
