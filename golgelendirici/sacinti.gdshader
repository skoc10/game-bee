shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, skip_vertex_transform;
#include "res://golgelendirici/renk.gdshaderinc"
// Tarayıcıdaki çizici parçacıkları tek tek saçamaz. Efekt.sac() orada bu gölgelendiriciyi kullanan bir MultiMesh'e yazar:
// dönüşüm matrisinin sütunları doğuş anındaki değerleri taşır, parçacığın o anki yeri her karede baştan hesaplanır.
// [0] hız · [1] boy, dönüş, sönüm payı · [2] doğuş anı, ömür payı · [3] yer
uniform float an = 0.0;
uniform float omur = 1.0;
uniform float cekim = -9.8;
uniform float sonum = 1.0;
uniform vec3 egri = vec3(1.0);
uniform vec3 carpan = vec3(1.0);
uniform bool uzun = false;                // hızına doğru uzanan ince parçacık
uniform float yumusak = 0.0;              // zemine girdiği yerde bu kadar metrede silinir
uniform sampler2D renk : source_color, repeat_disable;
uniform sampler2D doku : source_color, repeat_disable, filter_linear_mipmap;
uniform sampler2D derinlik : hint_depth_texture, repeat_disable, filter_nearest;
varying vec4 r;
void vertex() {
	vec3 v = MODEL_MATRIX[0].xyz, yer = MODEL_MATRIX[3].xyz;
	float yas = an - MODEL_MATRIX[2].x, u = yas / (omur * MODEL_MATRIX[2].y);
	if (u < 0.0 || u >= 1.0) {
		VERTEX = vec3(0.0, 0.0, 1e6);
		r = vec4(0.0);
	} else {
		float dt = yas / 12.0;
		for (int i = 0; i < 12; i++) {
			v.y += cekim * dt;
			float hiz = length(v);
			v *= max(0.0, hiz - sonum * MODEL_MATRIX[1].z * dt) / max(hiz, 1e-5);
			yer += v * dt;
		}
		float boy = u < 0.5 ? mix(egri.x, egri.y, smoothstep(0.0, 0.5, u)) : mix(egri.y, egri.z, smoothstep(0.5, 1.0, u));
		boy *= MODEL_MATRIX[1].x;
		vec2 p = VERTEX.xy * boy;
		vec3 g = (VIEW_MATRIX * vec4(yer, 1.0)).xyz;
		if (uzun) {
			vec3 y = normalize(mat3(VIEW_MATRIX) * v + vec3(0.0, 1e-4, 0.0));
			VERTEX = g + normalize(cross(y, normalize(-g))) * p.x + y * p.y;
		} else {
			float a = MODEL_MATRIX[1].y;
			VERTEX = g + vec3(p.x * cos(a) - p.y * sin(a), p.x * sin(a) + p.y * cos(a), 0.0);
		}
		r = texture(renk, vec2(u, 0.5));
	}
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	vec4 d = texture(doku, UV);
	ALBEDO = cik(dog(r.rgb) * dog(d.rgb) * carpan);
	ALPHA = r.a * d.a * smoothstep(0.6, 2.2, length(VERTEX));
	if (yumusak > 0.0) {
		vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, dz(texture(derinlik, SCREEN_UV).r), 1.0);
		ALPHA *= smoothstep(0.0, yumusak, VERTEX.z - q.z / q.w);
	}
}
