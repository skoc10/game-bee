shader_type canvas_item;
// Açılan pencerenin arkasındaki oyun görüntüsünü bulandırıp karartır.

uniform sampler2D ekran : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float miktar : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec3 r = vec3(0.0);
	for (int i = 0; i < 8; i++) {
		float a = float(i) * 0.785398;
		r += textureLod(ekran, SCREEN_UV + vec2(cos(a), sin(a)) * SCREEN_PIXEL_SIZE * 7.0 * miktar, 2.0 * miktar).rgb * 0.125;
	}
	float kenar = distance(SCREEN_UV, vec2(0.5));
	r = mix(r, vec3(0.055, 0.02, 0.09), 0.55 * miktar) * (1.0 - 0.5 * kenar * miktar);
	COLOR = vec4(r, 1.0);
}
