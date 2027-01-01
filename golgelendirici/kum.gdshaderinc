// Kumun rüzgâr dalgaları, taneleri ve rengi. gurultu, acik ve koyu değişkenlerini kullanan gölgelendirici tanımlar.
float dalga(vec2 p){
	vec2 q = p + (texture(gurultu, p*0.045).rg-0.5)*2.6;
	float a = sin(q.x*7.4 + q.y*2.1 + sin(q.y*1.7)*0.8);
	float b = sin(q.x*15.5 + q.y*5.0 + 1.3);
	float m = smoothstep(0.32, 0.62, texture(gurultu, p*0.021+0.37).r);
	return (pow(0.5+0.5*a, 1.7)*0.030 + (0.5+0.5*b)*0.006)*mix(0.30,1.0,m);
}
float hh(vec2 p){ return dalga(p) + (texture(gurultu,p*0.55).r-0.5)*0.018 + (texture(gurultu,p*2.3).r-0.5)*0.004; }
float rs(vec2 p){ p=fract(p*vec2(233.34,851.73)); p+=dot(p,p+23.45); return fract(p.x*p.y); }

// yer dünyadaki yer, dik yüzeyin dünyadaki yönü, uz kameraya uzaklık
void kum_yuzu(vec3 yer, vec3 dik, float uz, out vec3 n, out vec3 r, out float purtuk, out float ao){
	float e = 0.012+uz*0.0012; float az = clamp(1.0-uz/60.0,0.0,1.0);
	float c=hh(yer.xz), dx=hh(yer.xz+vec2(e,0.0))-c, dz=hh(yer.xz+vec2(0.0,e))-c;
	n = normalize(dik + vec3(-dx/e, 0.0, -dz/e)*0.95*az);
	vec2 t = floor(yer.xz*170.0); float tane = rs(t); float tane2 = rs(floor(yer.xz*88.0)+9.0);
	float yk = clamp(1.0-uz/9.0,0.0,1.0);
	n = normalize(n + (vec3(rs(t+3.1), 0.5, rs(t+7.7))-0.5)*0.62*yk);
	float buyuk = texture(gurultu, yer.xz*0.012).r;
	r = mix(dog(koyu), dog(acik), clamp(0.42+0.55*buyuk+7.5*(c-0.018), 0.0, 1.0));
	r *= mix(1.0, mix(0.72,1.22,tane), 0.75*yk); r = mix(r, vec3(0.32,0.20,0.20), step(0.968,tane2)*0.55*yk); r = mix(r, vec3(1.0,0.95,0.88), step(0.975,tane)*0.7*yk);
	purtuk = mix(0.93, 0.28, step(0.984,tane)*yk);
	ao = clamp(0.62+13.0*(c-0.012),0.45,1.0);
}
