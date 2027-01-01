// Tarayıcı sürümünün çizicisi (Compatibility) renkleri sRGB verip sRGB bekler, masaüstününki doğrusal çalışır.
// dog: çiziciden gelen rengi (source_color değişken ya da doku) doğrusala çevirir.
// cik: hesaplanan doğrusal rengi çizicinin beklediği biçime getirir. Masaüstünde ikisi de rengi olduğu gibi bırakır.
// 1'den parlak değerlerde renk tonu korunur, fazlası parlaklık olarak taşınır (arac/web/yama.py aynı yolla açar).
// ORNEK: nesneye özel değer (Cizici.deger_ver ile verilir).
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
#define ORNEK uniform
vec3 dog(vec3 c) { return c * (c * (c * 0.305306011 + 0.682171111) + 0.012522878); }
// Derinlik dokusundaki değerin izdüşüm uzayındaki z karşılığı.
float dz(float d) { return d * 2.0 - 1.0; }
vec3 cik(vec3 c) {
	float m = max(1.0, max(c.r, max(c.g, c.b)));
	return max(1.055 * pow(max(c / m, vec3(0.0)), vec3(0.416666667)) - 0.055, vec3(0.0)) * m;
}
#else
#define ORNEK instance uniform
vec3 dog(vec3 c) { return c; }
vec3 cik(vec3 c) { return c; }
float dz(float d) { return d; }
#endif
