shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://golgelendirici/renk.gdshaderinc"
// Kömür: siyah, kırık yüzlü; çatlaklarında kor yanar. isi 0 sönük, 1 kızgın.
uniform vec3 kor : source_color = vec3(1.0, 0.24, 0.03);
uniform float olcek = 0.9;
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
ORNEK float isi = 0.35;
varying vec3 p0; varying vec3 n0;
float g(vec3 p){ vec3 a = abs(n0); a /= a.x+a.y+a.z; return texture(gurultu,p.yz).r*a.x+texture(gurultu,p.xz).r*a.y+texture(gurultu,p.xy).r*a.z; }
void vertex(){ p0 = VERTEX*olcek; n0 = NORMAL; }
void fragment(){
	float n = g(p0*0.5), n2 = g(p0*1.7+0.3), n3 = g(p0*6.0);
	float cat = abs(n+0.35*(n2-0.5)-0.47);
	// soğudukça kor yalnızca birkaç çatlakta kalır
	float esik = 0.30*min(isi, 1.0);
	float sicak = smoothstep(0.055, 0.0, cat)*smoothstep(0.60-esik, 0.78-esik, n2);
	float dal = 0.75+0.25*sin(TIME*2.1+n*17.0);
	ALBEDO = cik(mix(vec3(0.028,0.026,0.032), vec3(0.09,0.085,0.10), n3)*(1.0-0.6*sicak));
	METALLIC = 0.25; ROUGHNESS = mix(0.28, 0.75, n3); SPECULAR = 0.6;
	EMISSION = cik((dog(kor)*sicak*3.6 + vec3(1.0,0.62,0.22)*pow(sicak,3.0)*2.4 + dog(kor)*0.10*smoothstep(0.35,0.75,n2))*isi*dal*1.5);
}
