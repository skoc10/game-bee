shader_type particles;
render_mode disable_velocity;
// Efekt.sac() ile tek tek saçılan parçacıklar: çekim, sönüm, ömür boyunca renk ve boy.
// Hazır parçacık malzemesi saçarken verilen boyu sildiği için bunu kullanıyoruz.

uniform float cekim = -9.8;
uniform float sonum = 1.0;
uniform vec3 egri = vec3(1.0);            // doğarken, ortada ve sönerken boyu
uniform sampler2D renk : source_color, repeat_disable;

float rast(uint n) {
	n = (n ^ 61u) ^ (n >> 16u);
	n *= 9u;
	n = n ^ (n >> 4u);
	n *= 0x27d4eb2du;
	n = n ^ (n >> 15u);
	return float(n & 0xffffu) / 65535.0;
}

void start() {
	uint t = NUMBER * 7u + RANDOM_SEED;
	CUSTOM = vec4(rast(t) * TAU, 0.0, length(TRANSFORM[0].xyz), 1.0 - 0.45 * rast(t + 1u));
	USERDATA1 = vec4(VELOCITY, mix(0.7, 1.3, rast(t + 2u)));
}

void process() {
	CUSTOM.y += DELTA / LIFETIME;
	float u = CUSTOM.y / CUSTOM.w;
	if (u >= 1.0) {
		ACTIVE = false;
	}
	vec3 v = USERDATA1.xyz;
	v.y += cekim * DELTA;
	float hiz = length(v);
	if (hiz > 0.0) {
		v *= max(0.0, hiz - sonum * USERDATA1.w * DELTA) / hiz;
	}
	USERDATA1.xyz = v;
	VELOCITY = v;
	TRANSFORM[3].xyz += v * DELTA;
	float boy = u < 0.5 ? mix(egri.x, egri.y, smoothstep(0.0, 0.5, u)) : mix(egri.y, egri.z, smoothstep(0.5, 1.0, u));
	boy = max(0.001, boy * CUSTOM.z);
	TRANSFORM[0].xyz = vec3(boy, 0.0, 0.0);
	TRANSFORM[1].xyz = vec3(0.0, boy, 0.0);
	TRANSFORM[2].xyz = vec3(0.0, 0.0, boy);
	COLOR = texture(renk, vec2(clamp(u, 0.0, 1.0), 0.5));
}
