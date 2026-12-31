extends GutTest
## Barıştan sonra yeşeren Kum Meydanı ve jenerik.

var m: Mekan
var bahce: Bahce


func before_all() -> void:
	KameraKolu.fareyi_yakala = false
	Kayit.klasor = "user://test_bahce/"
	Bot.hazirla(Oyun, "son")
	Oyun.isaretle("sahne:final")
	Gecis.giris = "Baslangic"
	m = load("res://dunya/kum_meydani.tscn").instantiate()
	add_child(m)
	await wait_physics_frames(20)
	Dovus.dur = true
	bahce = m.get_node("Bahce")


func after_all() -> void:
	Dovus.dur = false
	m.free()
	Kayit.sil()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_bahce"))
	Oyun.yeni_oyun()


## Yollar kum kalır, aralarını çimen kaplar.
func test_ortu() -> void:
	assert_lt(bahce.ortu(Vector2(0, -10)), 0.05, "yolun ortası")
	assert_eq(bahce.ortu(Vector2(500, 0)), 0.0, "bahçenin dışı")
	var dolu := 0
	for x in range(-60, 50, 5):
		for z in range(-80, 30, 5):
			dolu += int(bahce.ortu(Vector2(x, z)) > 0.4)
	assert_gt(dolu, 200, "bahçenin çoğu yeşil")


## Yeşillik son tohumdan dışarı doğru yayılır.
func test_yayilir() -> void:
	bahce.yesert(20.0)
	for c: Array in bahce._cicekler:
		assert_eq((c[0] as Node3D).visible, float(c[2]) < 20.0)
	bahce.yesert(Bahce.GENIS)
	assert_true(bahce._cicekler.all(func(c: Array) -> bool: return c[0].visible))


## Abla ve Kraliçe kamptadır; meydanda düşman arı kalmamıştır.
func test_kamptakiler() -> void:
	assert_not_null(bahce.abla)
	assert_not_null(bahce.kralice)
	assert_false(Dovus.savas_var())
	Oyun.can = 5.0
	Sinema.atla = false
	bahce._abla_konus()
	Sinema.atla = true
	assert_true(await wait_until(func() -> bool: return not Sinema.acik, 6.0))
	assert_eq(Oyun.can, Oyun.en_cok_can(), "abla iyileştirir")
	Dovus.dur = true


func test_jenerik_biter() -> void:
	var y := SonYazi.new()
	add_child(y)
	watch_signals(y)
	y._process(SonYazi.SAYFA * 3.5)
	assert_signal_not_emitted(y, "bitti")
	y._process(SonYazi.SAYFA)
	assert_signal_emitted(y, "bitti")
	y.free()
