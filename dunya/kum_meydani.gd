extends Mekan
## Bölüm 1'in mekânı ve oyunun ortası: kamp, pusu yeri, Para Arısı'nın paraları, Mağara'nın mangalı,
## Yarık'ın kıyısı, Kuru Vaha ve Fırtına Vadisi'nin girişi. İlerisi -Z'dir.

const ORTA := Vector2(-5, -10)
const YARI := 92.0

var _g := FastNoiseLite.new()


func _init() -> void:
	kimlik = "kum_meydani"
	_g.seed = 21
	_g.frequency = 0.11
	_g.fractal_octaves = 3


## Kumun yüksekliği: dalgalı ova, düzleşen alanlar, tepe, Yarık ve çevreyi kapatan kumullar.
func bicim(x: float, z: float) -> float:
	var y := _g.get_noise_2d(x, z) * 0.36 + _g.get_noise_2d(x * 0.22 + 50.0, z * 0.22) * 2.6 + 0.8
	y += 4.6 * exp(-pow((z - 33.0) / 8.0, 2.0)) * smoothstep(34.0, 12.0, absf(x))
	y = _duz(y, x, z, 0.0, 60.0, 15.0, 0.6)
	y = _duz(y, x, z, 0.0, -34.0, 17.0, 0.2)
	y = _duz(y, x, z, 8.0, -68.0, 21.0, 0.0)
	y = _duz(y, x, z, -34.0, -76.0, 12.0, 0.3)
	y = _duz(y, x, z, -62.0, 30.0, 17.0, -1.0)
	y = _duz(y, x, z, 60.0, -2.0, 9.0, 1.0)
	# çevredeki kumullar; Yarık tarafı açık kalır
	var kenar := maxf(maxf(-(x + 80.0), absf(z + 10.0) - 82.0), 0.0)
	y += 11.0 * (1.0 - exp(-kenar / 9.0)) * (0.8 + 0.5 * _g.get_noise_2d(x * 0.12, z * 0.12 + 90.0))
	# Yarık: dik inen derin boşluk
	var ucurum := 70.0 + _g.get_noise_1d(z * 0.6) * 5.0
	y -= smoothstep(ucurum, ucurum + 5.5, x) * 48.0
	return y


func _duz(y: float, x: float, z: float, mx: float, mz: float, r: float, yer: float) -> float:
	return lerpf(yer + _g.get_noise_2d(x, z) * 0.10, y, smoothstep(r * 0.62, r * 1.25, Vector2(x - mx, z - mz).length()))


func _kur() -> void:
	ortam("res://dunya/ortam.tres")
	gunes(Vector3(-0.8, 0.44, -0.36), Color(1.0, 0.735, 0.46), 3.1)
	arazi_kur(ORTA, YARI, bicim, load("res://malzeme/kum.tres"))
	alt = -9.0
	duvar(Vector3(-86, 0, -10), Vector3(2, 60, 190))
	duvar(Vector3(-5, 0, -98), Vector3(190, 60, 2))
	duvar(Vector3(-5, 0, 78), Vector3(190, 60, 2))
	var kovan := koy("kovan", Vector3(-135, 0, -60), Vector3(0, 40, 0), 1.7, 0.0, "yok")
	kovan.position.y = -5.0
	giris("Baslangic", Vector3(0, 0, 56), 0.0)
	giris("Kameraman", Vector3(-11, 0, 4), 60.0)
	isaretle("tepe", zemine(Vector2(0, 32)))
	isaretle("ilk_ari", zemine(Vector2(2, 16)))
	isaretle("pusu", zemine(Vector2(0, -34)))
	isaretle("meydan", zemine(Vector2(0, -34)))
	_pusu_yeri()


## Pusu yeri: siper olan paralar ve dev düğme.
func _pusu_yeri() -> void:
	koy("para", Vector2(6.5, -39.0), Vector3(64, 20, 12), 1.0, 0.55)
	koy("para", Vector2(3.4, -26.5), Vector3(4, 0, 6), 1.0, 0.05)
	koy("dugme", Vector2(-6.4, -38.2), Vector3(58, 24, 8), 1.0, 0.42)
	koy("kibrit", Vector2(8.6, -30.5), Vector3(3, 68, 0), 1.0, 0.18)


func _basla() -> void:
	bolge(isaretler.tepe, 5.0, func() -> void: Oyun.gorev_bitir("tepe"))
	bulusma("ilk_ari", isaretler.ilk_ari, 11.0, [[["normal", 0.0, 0.0]]]).bitti.connect(func() -> void: Oyun.gorev_bitir("ilk_ari"))
	bulusma("pusu", isaretler.pusu, 14.0, [
		[["sovalye_mizrak", 0.0, -4.0], ["normal", -4.5, -5.5], ["normal", 4.5, -6.0], ["normal", 0.5, -8.0, 3.0], ["normal", -2.5, -9.0, 3.4]],
	], true).bitti.connect(func() -> void: Oyun.gorev_bitir("pusu"))
