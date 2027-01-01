#!/usr/bin/env python3
"""Godot'nun Compatibility (WebGL 2) çizicisini oyunun asıl görüntüsüne yaklaştırır.

Çizicinin gölgelendiricileri motorun içinde düz metin olarak durur. Bu betik o metinleri bulur, aşağıdaki
değişiklikleri yapar ve boylarını aşmadan yerine yazar; motor yeniden derlenmez.

    yama.py <godot.wasm ya da Godot programı> <çıktı>

Aranan satırlardan biri bulunamazsa (Godot sürümü değişmişse) hata verir, sessizce yamasız dosya çıkarmaz.
"""
import re
import sys

# Motor 3B görüntüyü sRGB eğrisiyle kodlayıp kanal başına 10 bite sığdırıyordu: ışıklar, saydam cisimler ve yarı saydam
# parçacıklar sRGB değerleriyle karışıyordu. arac/web/tampon.js görüntüye kayan noktalı doku verdiği için, aşağıdaki
# GENIS bölümleri rengi masaüstündeki gibi doğrusal saklar. Kayan noktalı dokuya çizemeyen tarayıcıda tampon.js
# "#define GENIS" satırını siler; oyun o zaman ışımasız ve kodlu renklerle yine çalışır.
#
# Her yama: gölgelendiriciyi tanıtan satır ve (eski, yeni) çiftleri. Eski metin gölgelendiricide tam bir kez geçmelidir.
TANIM = ("vec3 linear_to_srgb(vec3 color) {\n", "#define GENIS\nvec3 linear_to_srgb(vec3 color) {\n")

SAHNE = ("frag_color.rgb += additive_light_color;", [
    TANIM,
    # Gölgelendiricilerin okuduğu ekran dokusu, masaüstündeki gibi pozlama uygulanmamış renktir. Motor okunan değeri
    # luminance_multiplier'a böler; o ad oyunun kodu boyunca pozlamayı da içerir.
    ("#GLOBALS\n", "#if defined(GENIS) && !defined(APPLY_TONEMAPPING)\n#define luminance_multiplier luminance_multiplier * exposure\n#endif\n#GLOBALS\n"),
    ("	frag_color.rgb *= scene_data_block.data.luminance_multiplier;\n", "#undef luminance_multiplier\n	frag_color.rgb *= scene_data_block.data.luminance_multiplier;\n"),
    ("""	reflection.rgb = srgb_to_linear(textureLod(reflection_map, ref_normal, roughness * MAX_ROUGHNESS_LOD).rgb);
""", """	reflection.rgb = textureLod(reflection_map, ref_normal, roughness * MAX_ROUGHNESS_LOD).rgb;
#ifndef GENIS
	reflection.rgb = srgb_to_linear(reflection.rgb);
#endif
"""),
    ("""		ambient_out.rgb = srgb_to_linear(textureLod(reflection_map, amb_normal, MAX_ROUGHNESS_LOD).rgb);
""", """		ambient_out.rgb = textureLod(reflection_map, amb_normal, MAX_ROUGHNESS_LOD).rgb;
#ifndef GENIS
		ambient_out.rgb = srgb_to_linear(ambient_out.rgb);
#endif
"""),
    # Güneş ışığı ile ortam ışığı sRGB değerleriyle toplanıyordu: güneşli yüzeyler olması gerekenden çok parlıyordu.
    # İkisi doğrusal uzayda toplanır. Gölgeli lambaların ek geçişlerinde alttaki ışık yeniden hesaplanıp farkı eklenir.
    # 1'den parlak renkler (ateş, kor, kıvılcım) sRGB eğrisinde patlayıp tonunu yitiriyordu: fazlası parlaklık olarak
    # taşınır. golgelendirici/renk.gdshaderinc'teki cik() bunun tersidir.
    ("""	albedo = srgb_to_linear(albedo);
	emission = srgb_to_linear(emission);
	// TODO Backlight and transmittance when used
""", """	albedo = dogrusal(albedo);
	emission = dogrusal(emission);
"""),
    # Mesafe sisi, masaüstündeki hacimli sisin formülüyle hesaplanır (Henyey-Greenstein: güneşe bakınca parlar).
    # Değerleri cekirdek/pus.gd verir: light_color pusun rengi, aerial_perspective yönlülük, depth_end en uzak nokta;
    # depth_begin, depth_curve ve height birlikte her yönden gelen çevre ışığı, height_density göğün payıdır. Göğün rengi
    # (golgelendirici/gok.gdshader) yükseklik açısına göre: aşağıda yer, ufukta yeşil, tepede mor.
    ("""vec4 fog_process(vec3 vertex) {
	vec3 fog_color = scene_data_block.data.fog_light_color;
""", """vec3 dogrusal(vec3 c) {
	float m = max(1.0, max(c.r, max(c.g, c.b)));
	return srgb_to_linear(c / m) * m;
}
vec3 sacilma(float c) {
	float g = scene_data_block.data.fog_aerial_perspective;
	return scene_data_block.data.fog_light_color * 0.0795775 * (1.0 - g * g) / pow(1.0 + g * g - 2.0 * g * c, 1.5);
}
vec4 fog_process(vec3 vertex) {
	float y = (scene_data_block.data.inv_view_matrix * vec4(normalize(vertex), 0.0)).y;
	vec3 fog_color = mix(vec3(0.28, 0.42, 0.33), vec3(0.05, 0.02, 0.15), smoothstep(0.35, 1.0, y));
	fog_color = mix(vec3(1.03, 0.49, 0.24), fog_color, smoothstep(-0.12, 0.1, y)) * scene_data_block.data.fog_height_density * scene_data_block.data.fog_light_color;
	fog_color += vec3(scene_data_block.data.fog_depth_begin, scene_data_block.data.fog_depth_curve, scene_data_block.data.fog_height);
"""),
    ("""	for (uint i = uint(0); i < scene_data_block.data.directional_light_count; i++) {
		vec3 light_color = directional_lights[i].color * directional_lights[i].energy;
		float light_amount = pow(max(dot(view, directional_lights[i].direction), 0.0), 8.0);
""", """	for (uint i = uint(0); i < scene_data_block.data.directional_light_count; i++) {
		vec3 light_color = directional_lights[i].color * directional_lights[i].energy;
		vec3 light_amount = sacilma(dot(view, directional_lights[i].direction));
"""),
    ("""i < uint(MAX_DIRECTIONAL_LIGHT_DATA_STRUCTS); i++) {
		vec3 light_color = directional_lights[i].color * directional_lights[i].energy;
		float light_amount = pow(max(dot(view, directional_lights[i].direction), 0.0), 8.0);
""", """i < uint(MAX_DIRECTIONAL_LIGHT_DATA_STRUCTS); i++) {
		vec3 light_color = directional_lights[i].color * directional_lights[i].energy;
		vec3 light_amount = sacilma(dot(view, directional_lights[i].direction));
"""),
    ("""	fog_amount = 1.0 - exp(min(0.0, -length(vertex) * scene_data_block.data.fog_density));
""", """	fog_amount = 1.0 - exp(max(vertex.z, -scene_data_block.data.fog_depth_end) * scene_data_block.data.fog_density);
"""),
    ("""	if (abs(scene_data_block.data.fog_height_density) >= 0.0001) {
		float y = (scene_data_block.data.inv_view_matrix * vec4(vertex, 1.0)).y;

		float y_dist = y - scene_data_block.data.fog_height;

		float vfog_amount = 1.0 - exp(min(0.0, y_dist * scene_data_block.data.fog_height_density));

		fog_amount = max(vfog_amount, fog_amount);
	}
""", ""),
    # Köşe loşluğunun güneşe ve lambalara etkisi (AO_LIGHT_AFFECT) hesaplanıyor ama kullanılmıyordu.
    ("""	vec3 additive_light_color = diffuse_light + specular_light;
""", """	vec3 additive_light_color = (diffuse_light + specular_light) * ao;
"""),
    ("""#ifdef BASE_PASS
	/////////////////////// LIGHTING //////////////////////////////
""", """#if defined(BASE_PASS) || defined(USE_ADDITIVE_LIGHTING)
"""),
    ("""#ifdef USE_VERTEX_LIGHTING
	specular_light += specular_light_interp * f0;
	diffuse_light += diffuse_light_interp;
#else
""", """#ifndef BASE_PASS
#elif defined(USE_VERTEX_LIGHTING)
	specular_light += specular_light_interp * f0;
	diffuse_light += diffuse_light_interp;
#else
"""),
    ("""#ifdef BASE_PASS
#ifdef MODE_UNSHADED
	frag_color = vec4(albedo, alpha);
#else

	diffuse_light *= albedo;
	diffuse_light *= 1.0 - metallic;
	ambient_light *= 1.0 - metallic;

	frag_color = vec4(diffuse_light + specular_light, alpha);
	frag_color.rgb += emission + ambient_light;
#endif //!MODE_UNSHADED
""", """#ifdef MODE_UNSHADED
	vec3 taban = albedo;
#else
	vec3 taban = (diffuse_light * ao * albedo + ambient_light) * (1.0 - metallic) + specular_light + emission;
#endif
"""),
    ("""	frag_color.rgb = mix(frag_color.rgb, fog.rgb, fog.a);
#endif // !FOG_DISABLED

	// Tonemap before writing as we are writing to an sRGB framebuffer
	frag_color.rgb *= exposure;
#ifdef APPLY_TONEMAPPING
	frag_color.rgb = apply_tonemapping(frag_color.rgb);
#endif
	frag_color.rgb = linear_to_srgb(frag_color.rgb);

#else // !BASE_PASS
	frag_color = vec4(0.0, 0.0, 0.0, alpha);
#endif // !BASE_PASS
""", """	taban = mix(taban, fog.rgb, fog.a);
#endif
	taban *= exposure;
#ifdef BASE_PASS
	frag_color = vec4(cikis(taban), alpha);
#else
	frag_color = vec4(0.0, 0.0, 0.0, alpha);
#endif
"""),
    ("""	// Tonemap before writing as we are writing to an sRGB framebuffer
	additive_light_color *= exposure;
#ifdef APPLY_TONEMAPPING
	additive_light_color = apply_tonemapping(additive_light_color);
#endif
	additive_light_color = linear_to_srgb(additive_light_color);

	frag_color.rgb += additive_light_color;
""", """#if defined(GENIS) && !defined(APPLY_TONEMAPPING)
	frag_color.rgb += cikis(additive_light_color * exposure);
#else
	additive_light_color = cikis(taban + additive_light_color * exposure);
#ifdef BASE_PASS
	frag_color.rgb = additive_light_color;
#else
	frag_color.rgb = additive_light_color - cikis(taban);
#endif
#endif
"""),
    ("""void main() {
#ifndef RENDER_MOTION_VECTORS
""", """#ifndef MODE_RENDER_DEPTH
vec3 cikis(vec3 c) {
#ifdef APPLY_TONEMAPPING
	return linear_to_srgb(apply_tonemapping(c));
#elif defined(GENIS)
	return clamp(c, 0.0, 1e4);
#else
	c = linear_to_srgb(c);
	return c * min(1.0, 0.99 / max(0.0001, max(c.r, max(c.g, c.b)) * scene_data_block.data.luminance_multiplier));
#endif
}
#endif
void main() {
#ifndef RENDER_MOTION_VECTORS
"""),
])

GOK = ("color *= sky_energy_multiplier;", [
    TANIM,
    # Göğün yansıma küpünü okuyanlar sRGB bekler; o geçiş eskisi gibi kalır.
    ("""	color = linear_to_srgb(color);

	frag_color.rgb = color * luminance_multiplier;
""", """#if defined(APPLY_TONEMAPPING) || defined(USE_CUBEMAP_PASS) || !defined(GENIS)
	color = linear_to_srgb(color);
#endif
	frag_color.rgb = color * luminance_multiplier;
"""),
    ("""	color = srgb_to_linear(color);

#if !defined(DISABLE_FOG) && !defined(USE_CUBEMAP_PASS)
""", """	float m = max(1.0, max(color.r, max(color.g, color.b)));
	color = srgb_to_linear(color / m) * m;

#if !defined(DISABLE_FOG) && !defined(USE_CUBEMAP_PASS)
"""),
    ("""	vec3 fog_color = mix(fog_light_color.rgb, sky_color, fog_aerial_perspective);
""", """	vec3 fog_color = vec3(0.0);
	float g = fog_aerial_perspective;
"""),
    ("""			float light_amount = pow(max(dot(view, directional_lights.data[i].direction_energy.xyz), 0.0), 8.0) * M_PI;
			fog_color += light_color * light_amount * fog_sun_scatter;
		}
	}
""", """			float light_amount = 0.25 * (1.0 - g * g) / pow(1.0 + g * g - 2.0 * g * dot(view, directional_lights.data[i].direction_energy.xyz), 1.5);
			fog_color += light_color * light_amount * fog_sun_scatter;
		}
	}
	fog_color = (fog_color + 0.12 * sky_color) * fog_light_color.rgb;
"""),
])

# Işıma: parlak yerlerin çevresine yayılan ışık masaüstündeki çekirdekle (sigma 1,86 teksel) ve aynı sırayla hesaplanır: önce
# bulanıklık, sonra eşik. Basamakların payı masaüstündeki gibi 0,8 · 0,4 · 0,1; alfa kanalı basamağın numarasını taşır,
# arac/web/tampon.js de basamakları üst üste toplatır.
ISIMA = ("#ifdef MODE_UPSAMPLE", [
    ("""in vec2 uv_interp;

layout(location = 0) out vec4 frag_color;
""", """in vec2 uv_interp;
layout(location = 0) out vec4 frag_color;
#define GENIS
vec4 al(vec2 k) {
	return textureLod(source_color, uv_interp + k * pixel_size * 0.5, 0.0);
}
"""),
    ("""	vec2 half_pixel = pixel_size * 0.5;
	vec2 uv = uv_interp;
	vec3 color = textureLod(source_color, uv, 0.0).rgb * 4.0;
	color += textureLod(source_color, uv - half_pixel, 0.0).rgb;
	color += textureLod(source_color, uv + half_pixel, 0.0).rgb;
	color += textureLod(source_color, uv - vec2(half_pixel.x, -half_pixel.y), 0.0).rgb;
	color += textureLod(source_color, uv + vec2(half_pixel.x, -half_pixel.y), 0.0).rgb;
#endif // USE_MULTIVIEW
	color /= luminance_multiplier * 8.0;
""", """	vec3 color = vec3(0.0), t = vec3(0.299, 0.587, 0.114) / 12.0;
	for (int i = 0; i < 25; i++) {
		vec2 k = vec2(float(i % 5), float(i / 5)) - 2.0;
		vec3 c = al(k * 2.0).rgb / luminance_multiplier;
		color += c * exp(-0.3252 * dot(k, k)) / (8.944 + 8.944 * dot(c, t));
	}
	color /= 1.0 - dot(color, t);
#endif
"""),
    ("""	frag_color = vec4(luminance_multiplier * color, 1.0);
""", """	frag_color = vec4(color, 0.0);
"""),
    ("""	vec2 half_pixel = pixel_size * 0.5;
	vec4 color = textureLod(source_color, uv_interp, 0.0) * 4.0;
	color += textureLod(source_color, uv_interp - half_pixel, 0.0);
	color += textureLod(source_color, uv_interp + half_pixel, 0.0);
	color += textureLod(source_color, uv_interp - vec2(half_pixel.x, -half_pixel.y), 0.0);
	color += textureLod(source_color, uv_interp + vec2(half_pixel.x, -half_pixel.y), 0.0);
	frag_color = color / 8.0;
""", """	frag_color = vec4(0.0, 0.0, 0.0, 1.0);
	for (int i = 0; i < 25; i++) {
		vec2 k = vec2(float(i % 5), float(i / 5)) - 2.0;
		frag_color += al(k * 2.0) * exp(-0.3252 * dot(k, k)) / 8.944;
	}
"""),
    ("""	vec2 half_pixel = pixel_size * 0.5;

	vec4 color = textureLod(source_color, uv_interp + vec2(-half_pixel.x * 2.0, 0.0), 0.0);
	color += textureLod(source_color, uv_interp + vec2(-half_pixel.x, half_pixel.y), 0.0) * 2.0;
	color += textureLod(source_color, uv_interp + vec2(0.0, half_pixel.y * 2.0), 0.0);
	color += textureLod(source_color, uv_interp + vec2(half_pixel.x, half_pixel.y), 0.0) * 2.0;
	color += textureLod(source_color, uv_interp + vec2(half_pixel.x * 2.0, 0.0), 0.0);
	color += textureLod(source_color, uv_interp + vec2(half_pixel.x, -half_pixel.y), 0.0) * 2.0;
	color += textureLod(source_color, uv_interp + vec2(0.0, -half_pixel.y * 2.0), 0.0);
	color += textureLod(source_color, uv_interp + vec2(-half_pixel.x, -half_pixel.y), 0.0) * 2.0;

	frag_color = color / 12.0;
""", """	vec4 color = al(vec2(-2.0, 0.0)) + al(vec2(2.0, 0.0)) + al(vec2(0.0, 2.0)) + al(vec2(0.0, -2.0));
	color += (al(vec2(-1.0, 1.0)) + al(vec2(1.0)) + al(vec2(1.0, -1.0)) + al(vec2(-1.0))) * 2.0;
	color /= 12.0;
	frag_color = vec4(color.rgb * (color.a > 2.5 ? 0.25 : color.a > 1.5 ? 0.5 : 256.0), 0.0);
"""),
])

# Son geçiş: ışıma doğrusal uzayda eklenir; ekran loşluğu (SSAO) masaüstündeki gibi yalnızca gölgede kalan yerleri koyultur;
# uzaklar bulanıklaşır. Bulanıklığın başladığı uzaklığı cekirdek/pus.gd, oyunun kullanmadığı brightness değerinin içinde
# yollar: 2 + uzaklık * 8, ara sahnelerde 1024 fazlası (motor bu değeri sRGB sayıp doğrusala çevirir). Kameraların yakın
# ve uzak sınırı 0,05 ve 500 sayılır. Ara sahnede geçiş 14 m, miktar 0,07; oyunda 26 m ve 0,05'tir.
SON = ("vec4 get_glow_color(vec2 uv)", [
    TANIM,
    ("""vec4 get_glow_color(vec2 uv) {
	vec2 half_pixel = pixel_size * 0.5;

	vec4 color = textureLod(glow_color, uv + vec2(-half_pixel.x * 2.0, 0.0), 0.0);
	color += textureLod(glow_color, uv + vec2(-half_pixel.x, half_pixel.y), 0.0) * 2.0;
	color += textureLod(glow_color, uv + vec2(0.0, half_pixel.y * 2.0), 0.0);
	color += textureLod(glow_color, uv + vec2(half_pixel.x, half_pixel.y), 0.0) * 2.0;
	color += textureLod(glow_color, uv + vec2(half_pixel.x * 2.0, 0.0), 0.0);
	color += textureLod(glow_color, uv + vec2(half_pixel.x, -half_pixel.y), 0.0) * 2.0;
	color += textureLod(glow_color, uv + vec2(0.0, -half_pixel.y * 2.0), 0.0);
	color += textureLod(glow_color, uv + vec2(-half_pixel.x, -half_pixel.y), 0.0) * 2.0;

#ifdef USE_LUMINANCE_MULTIPLIER
	color = color / luminance_multiplier;
#endif

	return color / 12.0;
}
""", """vec4 al(vec2 k) {
	return textureLod(glow_color, uv_interp + k * pixel_size * 0.5, 0.0);
}
vec4 get_glow_color(vec2 uv) {
#ifdef GENIS
	vec4 color = al(vec2(-2.0, 0.0)) + al(vec2(2.0, 0.0)) + al(vec2(0.0, 2.0)) + al(vec2(0.0, -2.0));
	color += (al(vec2(-1.0, 1.0)) + al(vec2(1.0)) + al(vec2(1.0, -1.0)) + al(vec2(-1.0))) * 2.0;
	return color * 0.8 / (12.0 * 256.0);
#else
	return vec4(0.0);
#endif
}
"""),
    ("""uniform float view;
uniform float luminance_multiplier;
""", """uniform float view;
uniform float luminance_multiplier;
in vec2 uv_interp;
"""),
    ("""in vec2 uv_interp;

layout(location = 0) out vec4 frag_color;
""", """layout(location = 0) out vec4 frag_color;
vec3 oku(vec2 uv) {
	vec3 c = texture(source_color, uv).rgb;
#ifdef USE_LUMINANCE_MULTIPLIER
	c /= luminance_multiplier;
#endif
#ifdef GENIS
	return c;
#else
	return srgb_to_linear(c);
#endif
}
#ifdef USE_SOME_SSAO
float halka(vec2 uv, float k) {
	float z = 0.05 / (texture(depth_buffer, uv).r + 0.0001);
	return k < 1024.0 ? smoothstep(0.0, 26.0, z - k / 8.0) * 0.00444 : smoothstep(0.0, 14.0, z - (k - 1024.0) / 8.0) * 0.00622;
}
#endif
"""),
    ("""	vec4 color = texture(source_color, vec3(uv_interp, view));
#else
	vec4 color = texture(source_color, uv_interp);
#endif

#ifdef USE_LUMINANCE_MULTIPLIER
	color = color / luminance_multiplier;
#endif

#ifdef USE_GLOW
""", """	vec4 color = vec4(0.0);
#else
	vec4 color = vec4(oku(uv_interp), 1.0);
#endif
#ifdef USE_SOME_SSAO
	if (brightness > 1.5) {
		vec2 boy = vec2(textureSize(source_color, 0));
		float k = linear_to_srgb(vec3(brightness)).r - 2.0, m = halka(uv_interp, k);
		if (m * boy.y > 0.4) {
			vec3 t = color.rgb;
			for (int i = 1; i < 17; i++) {
				float r = sqrt(float(i) / 16.0) * m;
				vec2 p = uv_interp + vec2(cos(float(i) * 2.4) * boy.y / boy.x, sin(float(i) * 2.4)) * r;
				t += mix(t / float(i), oku(p), smoothstep(0.7 * r, r, halka(p, k)));
			}
			color.rgb = t / 17.0;
		}
	}
	color.rgb *= mix(s4ao(uv_interp), 1.0, smoothstep(0.25, 1.1, max(color.r, max(color.g, color.b))));
#endif
#ifdef USE_GLOW
"""),
    ("""	glow.rgb = clamp(glow.rgb, 0.0, srgb_white);
""", """	glow.rgb = clamp(glow.rgb, 0.0, 16.0);
"""),
    ("""	color.rgb = color.rgb + glow.rgb - (color.rgb * glow.rgb / srgb_white);
#endif // USE_GLOW

	color.rgb = srgb_to_linear(color.rgb);

#if defined(USE_SOME_SSAO)
	// Putting SSAO after the conversion to linear color, though it might be better before the glow.
	color.rgb *= s4ao(uv_interp); // The USE_SSAO_X controls the number of samples.
#endif
""", """	color.rgb = color.rgb + glow.rgb - (color.rgb * glow.rgb / 16.0);
#endif
"""),
    ("""	color.rgb = color.rgb * brightness;
""", """	color.rgb *= brightness > 1.5 ? 1.0 : brightness;
"""),
])

YAMALAR = [("sahne", SAHNE), ("gök", GOK), ("ışıma", ISIMA), ("son", SON)]


def sadelestir(metin: str) -> str:
    """Yorumları ve boş satırları atar: eklenenlere yer açılır. #CODE, #GLOBALS gibi motor işaretleri kalır."""
    metin = re.sub(r"/\*.*?\*/", "", metin, flags=re.S)
    satirlar = (re.sub(r"[ \t]*//.*$", "", s).rstrip() for s in metin.split("\n"))
    return "\n".join(s for s in satirlar if s)


def degistir(ad: str, metin: str, ciftler) -> str:
    for eski, yeni in ciftler:
        if metin.count(eski) != 1:
            sys.exit(f"yama: {ad}: bu satırlar {metin.count(eski)} kez bulundu, 1 bekleniyordu (Godot sürümü değişmiş olabilir):\n{eski}")
        metin = metin.replace(eski, yeni)
    return metin


# Bir metin veri bölümünün en başındaysa hemen önünde bölümün başlığı durur: bellekteki yeri ve boyu (iş parçacıksız motorda olur).
BASLIK = re.compile(rb"\x41[\x80-\xff]{0,4}[\x00-\x7f]\x0b[\x80-\xff]{0,4}[\x00-\x7f]")


def yamala(veri: bytearray) -> dict:
    sayi = {}
    for ad, (isaret, ciftler) in YAMALAR:
        ara, adet = 0, 0
        while (i := veri.find(isaret.encode(), ara)) >= 0:
            bas = veri.rfind(b"\0", 0, i) + 1
            if baslik := BASLIK.match(veri, bas):
                bas = baslik.end()
            son = veri.find(b"\0", i)
            yeni = sadelestir(degistir(ad, veri[bas:son].decode(), ciftler)).encode()
            if len(yeni) > son - bas:
                sys.exit(f"yama: {ad}: yeni metin {len(yeni) - (son - bas)} bayt uzun")
            veri[bas:son] = yeni + b"\0" * (son - bas - len(yeni))
            ara, adet = son, adet + 1
        if not adet:
            sys.exit(f"yama: {ad} gölgelendiricisi bulunamadı (Godot sürümü değişmiş olabilir)")
        sayi[ad] = adet
    return sayi


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    with open(sys.argv[1], "rb") as d:
        icerik = bytearray(d.read())
    bulunan = yamala(icerik)
    with open(sys.argv[2], "wb") as d:
        d.write(icerik)
    print("yama:", ", ".join(f"{a} ×{n}" for a, n in bulunan.items()))
