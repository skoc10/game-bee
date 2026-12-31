extends GutTest
## Dövüş kuralları: kombo, kalkan, bopçu, ganimet ve sıra.

var kahraman: Kahraman
var sahne: Node3D


func before_each() -> void:
	KameraKolu.fareyi_yakala = false
	Oyun.yeni_oyun()
	for ad: String in ["acilis", "tepe", "ilk_ari", "pusu", "gezgin1", "gezgin2", "igneciler"]:
		Oyun.isaretle(ad)                    # sahnenin kendi arıları gelmesin
	sahne = (load("res://dunya/kum_meydani.tscn") as PackedScene).instantiate()
	add_child(sahne)
	kahraman = Dovus.kahraman
	await wait_physics_frames(5)


func after_each() -> void:
	for tus: String in ["vurus", "etkiles", "tekme"]:
		Input.action_release(tus)
	Dovus.temizle()
	sahne.free()
	Engine.time_scale = 1.0


## Kahramanın önüne, verilen uzaklığa bir arı koyar. bakan: arı kahramana mı dönük.
func _ari(tur: String, uzak := 1.6, bakan := true) -> Dusman:
	var d := Dusman.uret(tur)
	Mekan.ekle(d, kahraman.global_position + kahraman.yon * uzak + Vector3.UP * 1.2)
	d.rotation.y = kahraman.kamera.yon + (0.0 if bakan else PI)
	d.set_physics_process(false)
	return d


func _bas(tus: String) -> void:
	Input.action_press(tus)
	await wait_physics_frames(2)
	Input.action_release(tus)


func _vurus(d: Dusman, tur := "kilic", agir := false) -> int:
	var h := Hasar.yeni(10.0, tur, d.global_position - kahraman.global_position, 3.0, d.global_position)
	h.agir = agir
	return d.hasar_al(h)


func test_kombo_ariyi_yener_ve_esya_dusurur() -> void:
	var d := _ari("normal")
	for i in 3:
		await _bas("vurus")
		await wait_physics_frames(24)
	assert_eq(d.durum, Dusman.Durum.YENILDI, "üç vuruş normal arıyı yenmeli")
	await wait_physics_frames(120)
	var yerdeki := get_tree().get_nodes_in_group("ganimet").size()
	assert_gt(yerdeki, 0, "para düşmeli")
	kahraman.global_position = (get_tree().get_first_node_in_group("ganimet") as Node3D).global_position + Vector3(0.5, 0.1, 0.0)
	await wait_physics_frames(10)
	await _bas("etkiles")
	await wait_physics_frames(90)
	assert_gt(Oyun.para, 0, "E ile toplanmalı")


func test_kalkan_onden_keser_arkadan_kesmez() -> void:
	var d: Sovalye = _ari("sovalye_mizrak")
	assert_eq(_vurus(d), Dusman.KESTI)
	assert_eq(d.can, d.en_cok_can)
	var arkasi: Sovalye = _ari("sovalye_mizrak", 1.6, false)
	assert_eq(_vurus(arkasi), Dusman.VURDU)


func test_tekme_kalkani_acar_bopcu_dusurur() -> void:
	var d: Sovalye = _ari("sovalye_mizrak")
	assert_eq(_vurus(d, "tekme"), Dusman.VURDU)
	assert_eq(_vurus(d), Dusman.VURDU, "açık kalkan kesmemeli")
	var diger: Sovalye = _ari("sovalye_mizrak", 2.0)
	Bopcu.patlat(diger.global_position, 3.0, 1.0, 5.0)
	assert_true(diger.kalkansiz)
	assert_eq(_vurus(diger), Dusman.VURDU)


## Tekme, kombonun en ağır vuruşundan da güçlüdür; bu yüzden soluklanması vardır.
func test_tekme_en_guclu_vurustur() -> void:
	var v: Dictionary = Veri.al("vuruslar")
	for darbe: Dictionary in v.kilic + v.mizrak:
		assert_gt(float(v.tekme.hasar), float(darbe.hasar) * 1.5)
	Oyun.silah_ver("ayak_bicagi")
	var d := _ari("tombul")
	await _bas("tekme")
	await wait_physics_frames(20)
	assert_almost_eq(d.en_cok_can - d.can, float(v.tekme.hasar) * Oyun.hasar_carpani(""), 0.5)
	var can := d.can
	await _bas("tekme")
	await wait_physics_frames(20)
	assert_eq(d.can, can, "hemen ardından yeniden atılamaz")


func test_ayni_anda_en_cok_iki_ari_saldirir() -> void:
	var sira := []
	for i in 4:
		sira.append(Dovus.sira_al(_ari("normal", 2.0 + i)))
	assert_eq(sira, [true, true, false, false])


func test_siyrilirken_vurulmaz() -> void:
	kahraman._siyril(Vector3.ZERO)
	await wait_physics_frames(6)
	assert_false(kahraman.hasar_al(Hasar.yeni(10.0, "sokma", Vector3.BACK)))
	assert_eq(Oyun.can, Oyun.en_cok_can())
	await wait_physics_frames(60)
	assert_true(kahraman.hasar_al(Hasar.yeni(10.0, "sokma", Vector3.BACK)))
	assert_eq(Oyun.can, Oyun.en_cok_can() - 10.0)
