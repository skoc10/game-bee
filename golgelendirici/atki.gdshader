// Atkının serbest ucu. Düz şeridi, kahraman/atki.gd'nin hesapladığı zincir boyunca büker.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
#include "res://golgelendirici/renk.gdshaderinc"
#include "res://golgelendirici/kumas.gdshaderinc"
const int NOKTA = 9;
uniform vec3 nokta[9];
uniform float boy = 0.86;
uniform float faz = 0.0;
void vertex(){
	p0 = VERTEX;
	float t = clamp(-VERTEX.z/boy, 0.0, 1.0); float x = t*float(NOKTA-1); int k = min(int(x), NOKTA-2); float u = x-float(k);
	vec3 a = nokta[max(k-1,0)], b = nokta[k], c = nokta[k+1], d = nokta[min(k+2,NOKTA-1)];
	vec3 yer = 0.5*(2.0*b + (c-a)*u + (2.0*a-5.0*b+4.0*c-d)*u*u + (3.0*b-a-3.0*c+d)*u*u*u);
	vec3 T = normalize((c-a) + 2.0*(2.0*a-5.0*b+4.0*c-d)*u + 3.0*(3.0*b-a-3.0*c+d)*u*u + vec3(0.0,0.0,-1e-4));
	// şeridin eni omuzlara koşut başlar, uca doğru burulur
	vec3 W = normalize(vec3(1.0,0.0,0.0) - T*T.x); vec3 N = cross(W, T);
	float don = t*(0.9*sin(TIME*1.1+faz) + 0.7*sin(TIME*2.3+faz*2.0-t*3.0));
	vec3 en = W*cos(don) + N*sin(don); vec3 kalin = cross(en, T);
	float kiv = 0.013*sin(VERTEX.x*70.0+t*9.0+faz)*(0.3+0.7*t) + 0.012*sin(t*22.0-TIME*7.0+faz)*t;
	VERTEX = yer + en*VERTEX.x + kalin*(VERTEX.y+kiv);
	NORMAL = normalize(en*NORMAL.x + kalin*NORMAL.y - T*NORMAL.z); TANGENT = en; BINORMAL = T;
}
