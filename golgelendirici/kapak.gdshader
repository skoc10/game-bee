shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
#include "res://golgelendirici/renk.gdshaderinc"
uniform vec3 boya : source_color = vec3(0.80, 0.21, 0.24);
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
void fragment(){
	vec2 q=(UV-0.5)*2.3; float r=length(q); float a=atan(q.y,q.x);
	vec3 kir=dog(boya), kr=vec3(0.93,0.84,0.66);
	float cicek=0.42+0.135*cos(a*6.0); vec3 c=mix(kr,kir,smoothstep(cicek-0.012,cicek+0.012,r)); c=mix(c,kir,1.0-smoothstep(0.150,0.166,r));
	c=mix(c,kr,smoothstep(0.735,0.75,r)*(1.0-smoothstep(0.80,0.815,r)));
	float n=texture(gurultu,UV*2.3).r*0.65+texture(gurultu,UV*8.0).r*0.35; float cz=texture(gurultu,vec2(UV.x*0.7+UV.y*0.7,UV.y*22.0-UV.x*22.0)*0.6).r;
	float as=max(smoothstep(0.63,0.69,n+0.13*smoothstep(0.72,1.05,r)), smoothstep(0.71,0.75,cz)*0.85);
	vec3 met=mix(vec3(0.72,0.72,0.74),vec3(0.42,0.20,0.09),smoothstep(0.62,0.74,n+0.05*cz));
	if(!FRONT_FACING){ as=1.0; met=vec3(0.70,0.69,0.66); }
	ALBEDO = cik(mix(c,met,as)); METALLIC=mix(0.05,0.95,as*(1.0-smoothstep(0.66,0.76,n))); ROUGHNESS=mix(0.24+0.18*n,0.38+0.3*n,as); SPECULAR=0.6;
	NORMAL=normalize(NORMAL+(texture(gurultu,UV*5.0).rgb-0.5)*0.10);
}
