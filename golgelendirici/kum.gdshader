shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec3 acik : source_color = vec3(0.90, 0.735, 0.60);
uniform vec3 koyu : source_color = vec3(0.70, 0.50, 0.39);
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 w; varying vec3 wn;
float dalga(vec2 p){
	vec2 q = p + (texture(gurultu, p*0.045).rg-0.5)*2.6;
	float a = sin(q.x*7.4 + q.y*2.1 + sin(q.y*1.7)*0.8);
	float b = sin(q.x*15.5 + q.y*5.0 + 1.3);
	float m = smoothstep(0.32, 0.62, texture(gurultu, p*0.021+0.37).r);
	return (pow(0.5+0.5*a, 1.7)*0.030 + (0.5+0.5*b)*0.006)*mix(0.30,1.0,m);
}
float hh(vec2 p){ return dalga(p) + (texture(gurultu,p*0.55).r-0.5)*0.018 + (texture(gurultu,p*2.3).r-0.5)*0.004; }
float rs(vec2 p){ p=fract(p*vec2(233.34,851.73)); p+=dot(p,p+23.45); return fract(p.x*p.y); }
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize(mat3(MODEL_MATRIX)*NORMAL); }
void fragment(){
	float uz = length(CAMERA_POSITION_WORLD-w); float e = 0.012+uz*0.0012; float az = clamp(1.0-uz/60.0,0.0,1.0);
	float c=hh(w.xz), dx=hh(w.xz+vec2(e,0.0))-c, dz=hh(w.xz+vec2(0.0,e))-c;
	vec3 n = normalize(wn + vec3(-dx/e, 0.0, -dz/e)*0.95*az);
	vec2 t = floor(w.xz*170.0); float tane = rs(t); float tane2 = rs(floor(w.xz*88.0)+9.0);
	float yk = clamp(1.0-uz/9.0,0.0,1.0);
	n = normalize(n + (vec3(rs(t+3.1), 0.5, rs(t+7.7))-0.5)*0.62*yk);
	NORMAL = normalize((VIEW_MATRIX*vec4(n,0.0)).xyz);
	float buyuk = texture(gurultu, w.xz*0.012).r;
	vec3 r = mix(koyu, acik, clamp(0.42+0.55*buyuk+7.5*(c-0.018), 0.0, 1.0));
	r *= mix(1.0, mix(0.72,1.22,tane), 0.75*yk); r = mix(r, vec3(0.32,0.20,0.20), step(0.968,tane2)*0.55*yk); r = mix(r, vec3(1.0,0.95,0.88), step(0.975,tane)*0.7*yk);
	ALBEDO = r; ROUGHNESS = mix(0.93, 0.28, step(0.984,tane)*yk); SPECULAR = 0.42;
	AO = clamp(0.62+13.0*(c-0.012),0.45,1.0); AO_LIGHT_AFFECT = 0.35;
}
