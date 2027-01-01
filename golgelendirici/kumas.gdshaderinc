// Dokuma kumaş yüzeyi: kumas.gdshader ve atki.gdshader ortak kullanır.
uniform vec3 renk : source_color = vec3(0.1,0.4,0.45);
uniform vec2 dokuma = vec2(160.0, 90.0);
uniform float guc = 0.35;
uniform float tuy = 0.6;
uniform float cizgi = 0.0;
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
varying vec3 p0;
void fragment(){
	vec2 q = UV*dokuma; vec2 f = fract(q)-0.5; float par = mod(floor(q.x)+floor(q.y),2.0);
	float g = par>0.5 ? cos(f.x*3.1416) : cos(f.y*3.1416);
	vec2 eg = par>0.5 ? vec2(sin(f.x*3.1416),0.0) : vec2(0.0,sin(f.y*3.1416));
	float uz = clamp(1.0-fwidth(q.x)*1.2,0.0,1.0);
	NORMAL = normalize(NORMAL + (TANGENT*eg.x + BINORMAL*eg.y)*guc*uz);
	float n = texture(gurultu, p0.xy*2.1+p0.z*1.3).r; float n2 = texture(gurultu, p0.zy*0.7+p0.x).r;
	vec3 r = dog(renk)*mix(0.72,1.18,n2)*mix(1.0,mix(0.62,1.12,g),0.8*uz);
	r = mix(r, dog(renk)*1.6+0.05, cizgi*step(0.72,fract(UV.y*9.0)));
	r = mix(r, vec3(0.55,0.42,0.34), smoothstep(0.50,0.95,n)*0.10);
	float k = pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),2.6);
	ALBEDO = cik(r); ROUGHNESS = 0.92; SPECULAR = 0.2; EMISSION = cik((dog(renk)*0.6+0.08)*k*0.16*tuy); BACKLIGHT = dog(renk)*0.35*tuy;
}
