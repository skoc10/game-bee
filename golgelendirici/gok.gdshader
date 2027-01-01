shader_type sky;
#include "res://golgelendirici/renk.gdshaderinc"
uniform vec3 gunes = vec3(-0.5,0.3,-0.8);
// Yerden yansıyan ışık: yalnızca çevre ışığına ve yansımalara girer, gökyüzünün görüntüsünde yoktur.
uniform vec3 yer = vec3(1.04,0.49,0.24);
float rs(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float gr(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(rs(i),rs(i+vec2(1,0)),f.x),mix(rs(i+vec2(0,1)),rs(i+vec2(1,1)),f.x),f.y); }
float fb(vec2 p){ float a=0.5,s=0.0; for(int i=0;i<6;i++){ s+=a*gr(p); p=mat2(vec2(1.6,1.2),vec2(-1.2,1.6))*p; a*=0.5; } return s; }
void sky(){
	vec3 d=normalize(EYEDIR); float y=max(d.y,0.0);
	vec3 mor=vec3(0.050,0.014,0.150), orta=vec3(0.215,0.060,0.390), yes=vec3(0.050,0.360,0.235), ufuk=vec3(0.52,0.70,0.36);
	vec3 r=mix(ufuk,yes,smoothstep(0.0,0.11,y)); r=mix(r,orta,smoothstep(0.12,0.33,y)); r=mix(r,mor,smoothstep(0.30,0.75,y));
	vec2 p=d.xz/(d.y+0.16);
	float b1=fb(p*0.85+vec2(3.0,1.0)); float b2=fb(p*1.7+b1*1.8);
	float serit=smoothstep(0.42,0.74,fb(vec2(p.x*0.55+p.y*0.9, p.y*0.30-p.x*0.12)*1.5+b1*0.7));
	r=mix(r, vec3(0.08,0.66,0.38), serit*0.72*smoothstep(0.07,0.30,y)*(1.0-smoothstep(0.65,1.0,y)));
	float bul=smoothstep(0.50,0.84,b2); 
	float gy=max(dot(d,normalize(gunes)),0.0);
	vec3 bulr=mix(vec3(0.30,0.10,0.44), vec3(1.0,0.60,0.46), pow(gy,3.0)*0.85+0.10);
	r=mix(r,bulr,bul*0.46*smoothstep(0.015,0.17,y));
	r+=vec3(1.0,0.66,0.36)*(pow(gy,7.0)*0.55+pow(gy,60.0)*1.3)+vec3(1.0,0.90,0.72)*smoothstep(0.9991,0.9996,gy)*10.0;
	float yl=step(0.9972,rs(floor(p*150.0)))*smoothstep(0.42,0.8,y)*(1.0-bul); r+=vec3(0.9,0.85,1.0)*yl*0.8;
	if (AT_CUBEMAP_PASS) r=mix(r, yer, smoothstep(0.03,-0.05,d.y));
	COLOR=cik(r);
}
