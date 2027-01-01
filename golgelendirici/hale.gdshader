shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled, fog_disabled;
#include "res://golgelendirici/renk.gdshaderinc"
// Tarayıcıda hacimli sis yoktur: lambaların pusta bıraktığı ışığı bu tam ekran levha ekler (cekirdek/pus.gd).
// Göz ışını boyunca, her lambanın çevresinde eşit açılı birkaç örnek alınır; saçılma ve sönme masaüstündeki formüldür.
uniform int adet = 0;
uniform vec4 yerler[12];                  // dünyadaki yeri, menzili
uniform vec4 renkler[12];                 // pusun rengiyle çarpılmış doğrusal ışık, sönüm üssü
uniform vec4 yonler[12];                  // konik ışığın yönü ve açısının kosinüsü; yuvarlak ışıkta kosinüs -2
uniform float yogun = 0.01;
uniform float yonluluk = 0.35;
uniform float son = 60.0;
uniform sampler2D derinlik : hint_depth_texture, repeat_disable, filter_nearest;
void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 0.0, 1.0);
}
void fragment() {
	vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, dz(texture(derinlik, SCREEN_UV).r), 1.0);
	vec3 p = q.xyz / q.w;
	float egim = -normalize(p).z;             // masaüstündeki gibi: pusun kalınlığı ışın boyunca değil, derinlikle ölçülür
	float uzak = min(length(p), son / egim);
	vec3 bas = CAMERA_POSITION_WORLD;
	vec3 v = normalize(mat3(INV_VIEW_MATRIX) * p);
	float serp = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	float g = yonluluk, g2 = g * g;
	vec3 toplam = vec3(0.0);
	for (int i = 0; i < adet; i++) {
		vec3 l = yerler[i].xyz - bas;
		float r = yerler[i].w, orta = dot(l, v), h2 = max(dot(l, l) - orta * orta, 0.0004 + 0.0006 * orta * orta);
		if (h2 >= r * r) { continue; }
		float yari = sqrt(r * r - h2), t0 = max(orta - yari, 0.0), t1 = min(orta + yari, uzak);
		if (t1 <= t0) { continue; }
		float h = sqrt(h2), a0 = atan((t0 - orta) / h), a1 = atan((t1 - orta) / h), isik = 0.0;
		for (int k = 0; k < 6; k++) {
			float s = h * tan(mix(a0, a1, (float(k) + 0.3 + 0.4 * serp) / 6.0));
			float d2 = h2 + s * s, d = sqrt(d2), n = d2 / (r * r);
			float sonum = max(1.0 - n * n, 0.0);
			sonum *= sonum * pow(d, -renkler[i].w);
			if (yonler[i].w > -1.5) {
				float c = dot(v * (orta + s) - l, yonler[i].xyz) / d;
				sonum *= max((c - yonler[i].w) / (1.0 - yonler[i].w), 0.0);
			}
			// ışının yönü ile lambaya bakış arasındaki açının kosinüsü: -s / d
			isik += sonum * d2 * exp(-yogun * egim * (orta + s)) * (1.0 - g2) / pow(1.0 + g2 + 2.0 * g * s / d, 1.5);
		}
		toplam += renkler[i].rgb * (isik * (a1 - a0) / (6.0 * h));
	}
	ALBEDO = cik(toplam * (0.0795775 * yogun * egim));
}
