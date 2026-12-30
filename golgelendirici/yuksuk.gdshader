shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
void fragment(){
	vec2 q=vec2(UV.x*46.0,UV.y*21.0); q.x+=0.5*mod(floor(q.y),2.0); vec2 f=fract(q)-0.5; float d=length(f);
	float m=smoothstep(0.10,0.16,UV.y)*(1.0-smoothstep(0.72,0.75,UV.y));
	float c=smoothstep(0.40,0.18,d)*m; NORMAL=normalize(NORMAL+(TANGENT*f.x+BINORMAL*f.y)*2.6*smoothstep(0.42,0.30,d)*m);
	float n=texture(gurultu,UV*vec2(5.0,2.0)).r;
	ALBEDO=mix(vec3(0.80,0.78,0.74),vec3(0.36,0.29,0.24),clamp(c*0.72+smoothstep(0.58,0.75,n)*0.5,0.0,1.0)); METALLIC=0.96; ROUGHNESS=0.24+0.26*n+0.2*c; AO=1.0-0.6*c; AO_LIGHT_AFFECT=0.6;
}
