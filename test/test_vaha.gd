extends GutTest
## Kum Meydanı'nın sonradan açılan iki yeri: Kuru Vaha ve Fırtına Vadisi'nin ağzı.

var m: Mekan


func before_all() -> void:
	KameraKolu.fareyi_yakala = false
	Kayit.klasor = "user://test_vaha/"
	Bot.hazirla(Oyun, "karakol1")
	Gecis.giris = "Baslangic"
	m = load("res://dunya/kum_meydani.tscn").instantiate()
	add_child(m)
	await wait_physics_frames(20)
	Dovus.dur = true


func after_all() -> void:
	Dovus.dur = false
	m.free()
	Kayit.sil()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_vaha"))
	Oyun.yeni_oyun()


func test_vaha_uyanir() -> void:
	var v: Vaha = m.get_node("Vaha")
	assert_false(v._su.visible, "başta kupkuru")
	assert_lt(v._bitkiler[0].canli, 0.1, "çiçekler solgun")
	v._ayarla(1.0)
	assert_true(v._su.visible)
	assert_almost_eq(v._su.position.y, Vaha.SU, 0.01, "göl doldu")
	for c in v._bitkiler:
		assert_almost_eq(c.canli, 1.0, 0.01, "hepsi açtı")
	v._ayarla(0.0)


## Göl yatağı çevresinden alçak, kıyısı yürünecek kadar yatıktır.
func test_gol_yatagi() -> void:
	var orta := m.zemine(Vaha.GOL).y
	var kiyi := m.zemine(Vaha.GOL + Vector2(Vaha.YARICAP + 2.0, 0)).y
	assert_between(kiyi - orta, 1.2, 2.2)
	assert_lt(orta, Vaha.SU)
	assert_gt(kiyi, Vaha.SU, "su kıyıdan taşmaz")


func test_su_icince_can_dolar() -> void:
	var v: Vaha = m.get_node("Vaha")
	Oyun.can = 10.0
	v._su_ic()
	assert_eq(Oyun.can, Oyun.en_cok_can())


## Karakol'daki ikinci nöbet bitene kadar vadi kapalıdır ve rüzgâr gireni iter.
func test_vadi_kapisi() -> void:
	assert_eq(m.isarete("firtina_vadisi"), "vadi")
	assert_eq(m.isarete("kovan"), "vadi", "kovana vadiden geçilir")
	assert_almost_eq(m.zemine(m.isaretler.vadi).y, m.isaretler.vadi.y, 0.5)
	var g: VadiGirisi = m.get_node("VadiGirisi")
	var k := m.kahraman
	var eski := k.global_position
	k.global_position = m.isaretler.vadi
	k.surukleme = Vector3.ZERO
	g._physics_process(1.0 / 60.0)
	assert_gt(k.surukleme.length(), 3.0, "kapalıyken geri iter")
	g._acik = true
	k.surukleme = Vector3.ZERO
	g._physics_process(1.0 / 60.0)
	assert_lt(k.surukleme.length(), 2.0, "açılınca yürünebilir")
	g._acik = false
	k.surukleme = Vector3.ZERO
	k.global_position = eski
	var kapi: Etkilesim = null
	for e in get_tree().get_nodes_in_group("etkilesim"):
		if e.has_meta("kapi") and e.get_meta("kapi") == "firtina_vadisi":
			kapi = e
	assert_not_null(kapi, "vadinin kapısı var")
