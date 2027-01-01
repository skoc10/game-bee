extends GutTest
## Uçuş: otomatik pilot, havadaki akıncılar ve binekten atılan ok.

var sahne: Node3D
var k: Kahraman
var ucus: Ucus


func before_each() -> void:
	KameraKolu.fareyi_yakala = false
	Kayit.klasor = "user://test_ucus/"
	Oyun.yeni_oyun()
	Bot.hazirla(Oyun, "ucus1")
	Oyun.can = Oyun.en_cok_can()
	Oyun.silah = "ikiz"
	Oyun.canta["ok"] = 4
	Ucus.pilot = false
	sahne = (load("res://dunya/yarik.tscn") as PackedScene).instantiate()
	add_child(sahne)
	k = Dovus.kahraman
	ucus = sahne.get("_ucus")
	(ucus.get("_saldirilar") as Array).clear()      # akıncıyı test kendi koyar
	await wait_physics_frames(5)


func after_each() -> void:
	for tus: String in ["vurus", "nisan", "saga", "etkiles", "siyril"]:
		Input.action_release(tus)
	Ucus.pilot = false
	Dovus.temizle()
	sahne.free()
	Engine.time_scale = 1.0


func after_all() -> void:
	Kayit.sil()
	DirAccess.remove_absolute("user://test_ucus")
	Kayit.klasor = "user://"
	Oyun.yeni_oyun()


func _bas(tus: String) -> void:
	Input.action_press(tus)
	await wait_physics_frames(2)
	Input.action_release(tus)


## Bineğin biraz önüne, yana doğru bir akıncı koyar; kendi kendine dalmaz.
func _akinci(yana: float) -> Akinci:
	var d := ucus._ari_koy(k.global_position + ucus.rota.yan(ucus.s) * yana + ucus.rota.ileri(ucus.s) * 3.0 + Vector3.UP * 1.2, 0) as Akinci
	d._sira = 99.0
	return d


# --- otomatik pilot --------------------------------------------------------

func test_pilot_paralari_toplar_ve_carpmaz() -> void:
	var hepsi := ucus.paralar.size()
	await _bas("etkiles")
	assert_true(Ucus.pilot, "E ile açılmalı")
	while ucus.s < 640.0:
		await wait_physics_frames(20)
	assert_eq(hepsi, 50)
	assert_lte(ucus.paralar.size(), 2, "paraların neredeyse hepsi toplanmalı")
	assert_eq(Oyun.can, Oyun.en_cok_can(), "köke, kaşığa ve ağa çarpmamalı")


func test_yon_tusu_dumeni_oyuncuya_verir() -> void:
	Ucus.pilot = true
	await wait_physics_frames(30)
	Input.action_press("saga")
	await wait_physics_frames(45)
	assert_gt(ucus.x, 3.0, "pilot açıkken de tuş dinlenmeli")
	Input.action_release("saga")
	await wait_physics_frames(120)
	assert_lt(absf(ucus.x), 1.5, "bırakınca pilot yola dönmeli")
	await _bas("etkiles")
	assert_false(Ucus.pilot)


# --- akıncılar ---------------------------------------------------------------

func test_havadaki_akinci_daha_zayiftir() -> void:
	var yerde: Dusman = Mekan.ekle(Dusman.uret("akinci"), k.global_position + Vector3.UP * 30.0)
	var havada := _akinci(5.0)
	assert_lt(havada.en_cok_can, yerde.en_cok_can * 0.7)
	assert_lt(havada.hasar, yerde.hasar * 0.7)


func test_kuyruktaki_akinci_sokmadan_birakir() -> void:
	var d := _akinci(2.0)
	d.kuyruga_kon()
	await wait_physics_frames(30)
	assert_true(d.kuyrukta)
	await wait_seconds(Akinci.KUYRUK_SURESI)
	assert_false(d.kuyrukta, "süresi dolunca bırakmalı")
	assert_eq(Oyun.can, Oyun.en_cok_can())


func test_takla_kuyruktakini_silkeler() -> void:
	var d := _akinci(2.0)
	d.kuyruga_kon()
	await wait_physics_frames(30)
	await _bas("siyril")
	assert_false(d.kuyrukta)
	assert_eq(d.durum, Dusman.Durum.SERSEM)


func test_dalis_hakki_biten_akinci_pesi_birakir() -> void:
	var d := _akinci(5.0)
	d.dalis = Akinci.DALIS_HAKKI
	await wait_physics_frames(3)
	assert_false(d in ucus.arilar)


# --- ok ----------------------------------------------------------------------

func test_ucarken_yay_ele_alinir_ve_ok_harcanmaz() -> void:
	assert_eq(Oyun.silah, "yay")
	for yana: float in [-4.0, 4.0]:
		var d := _akinci(yana)
		await wait_physics_frames(20)
		await _bas("vurus")
		await wait_physics_frames(45)
		assert_true(not is_instance_valid(d) or d.can < d.en_cok_can, "yandaki arıya atılan ok değmeli (%d m)" % yana)
		if is_instance_valid(d):         # yaralı arı kalırsa sonraki ok ona da gidebilir
			ucus.arilar.erase(d)
			d.queue_free()
	assert_eq(Oyun.adet("ok"), 4)


func test_nisan_alinca_bakis_ariya_doner() -> void:
	var d := _akinci(5.0)
	Input.action_press("nisan")
	await wait_physics_frames(90)
	var kam := get_viewport().get_camera_3d()
	assert_eq(k._hedef, d)
	assert_lt(rad_to_deg((-kam.global_basis.z).angle_to(d.global_position - kam.global_position)), 8.0)
