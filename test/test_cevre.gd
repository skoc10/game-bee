extends GutTest
## Çevre silahtır: vurulan dev düğme yuvarlanıp arıları ezer, başına vurulan dev kibrit tutuşur.

const YER := Vector2(-8.0, 24.0)      ## Kum Meydanı'nın düz ve boş bir köşesi

var kahraman: Kahraman
var sahne: Mekan


func before_each() -> void:
	KameraKolu.fareyi_yakala = false
	Oyun.yeni_oyun()
	for ad: String in ["acilis", "tepe", "ilk_ari", "pusu", "gezgin1", "gezgin2", "igneciler"]:
		Oyun.isaretle(ad)
	sahne = (load("res://dunya/kum_meydani.tscn") as PackedScene).instantiate()
	add_child(sahne)
	kahraman = Dovus.kahraman
	await wait_physics_frames(5)
	kahraman.global_position = sahne.zemine(YER, 0.05)
	kahraman.yon = Vector3.FORWARD
	kahraman.kamera.yon = 0.0
	await wait_physics_frames(5)


func after_each() -> void:
	Input.action_release("vurus")
	Dovus.arena_yaricapi = 0.0
	Dovus.temizle()
	sahne.free()
	Engine.time_scale = 1.0


## Kahramanın önündeki noktaya, ona dönük ve kıpırdamadan duran bir arı.
func _ari(tur: String, on: float, yan := 0.0) -> Dusman:
	var d := Dusman.uret(tur)
	Mekan.ekle(d, sahne.zemine(YER + Vector2(yan, -on), 1.0))
	d.rotation.y = 0.0
	d.set_physics_process(false)
	return d


func _vur() -> void:
	Input.action_press("vurus")
	await wait_physics_frames(2)
	Input.action_release("vurus")


## Koşul sağlanana dek bekler; olmazsa yanlış döner.
func _olana_dek(kosul: Callable, sn: float) -> bool:
	for i in int(sn * 60.0):
		if kosul.call():
			return true
		await wait_physics_frames(1)
	return false


func test_kilicla_vurulan_dugme_ariyi_yener() -> void:
	var dugme := DevDugme.koy(sahne.zemine(YER + Vector2(0, -1.6)))
	var d := _ari("normal", 7.0, 1.2)
	await _vur()
	assert_true(await _olana_dek(func() -> bool: return dugme.hal == DevDugme.Hal.YUVARLANIYOR, 1.5), "kılıç düğmeyi yuvarlamalı")
	assert_true(await _olana_dek(func() -> bool: return d.durum == Dusman.Durum.YENILDI, 2.0), "biraz yanda duran arıyı da bulup ezmeli")
	assert_eq(Oyun.can, Oyun.en_cok_can(), "düğme kahramana zarar vermez")


func test_dugme_kalkani_dusurur() -> void:
	DevDugme.koy(sahne.zemine(YER + Vector2(0, -2.0)))
	var s: Sovalye = _ari("sovalye_mizrak", 7.0)
	Dovus.esyalara_vur(kahraman.global_position, Vector3.FORWARD, 3.0)
	assert_true(await _olana_dek(func() -> bool: return s.kalkansiz, 2.0), "kalkanı düşmeli")
	assert_lt(s.can, s.en_cok_can)


func test_devrilen_dugmeye_yeniden_vurulur() -> void:
	var dugme := DevDugme.koy(sahne.zemine(YER + Vector2(0, -2.0)))
	for i in 2:
		var ilk := dugme.global_position
		dugme.vuruldu(Vector3.RIGHT)
		assert_false(dugme.hazir(), "yuvarlanırken vurulmaz")
		assert_true(await _olana_dek(dugme.hazir, 8.0), "durup devrilmeli")
		assert_gt(dugme.global_position.distance_to(ilk), 3.0)
		assert_almost_eq(dugme.global_position.y, sahne.zemine(dugme.global_position).y, 0.25, "yerde durmalı")


func test_dugme_dovus_alanindan_cikmaz() -> void:
	Dovus.arena_merkezi = sahne.zemine(YER)
	Dovus.arena_yaricapi = 8.0
	var dugme := DevDugme.koy(sahne.zemine(YER + Vector2(3.0, 0)))
	dugme.vuruldu(Vector3.RIGHT)
	var en_uzak := 0.0
	while not dugme.hazir():
		await wait_physics_frames(1)
		en_uzak = maxf(en_uzak, ((dugme.global_position - Dovus.arena_merkezi) * Vector3(1, 0, 1)).length())
	assert_gt(en_uzak, 6.0, "sınıra dek gitmeli")
	assert_lt(en_uzak, 8.0, "sınırdan sekmeli")


func test_kibrit_ariyi_yakar_kahramani_yakmaz() -> void:
	var kibrit := DevKibrit.koy(sahne, YER + Vector2(0, -2.0), Vector3(0, 90, 0), 1.0, 0.18)
	var bas := kibrit.vurus_yeri()
	var d := Dusman.uret("tombul")
	Mekan.ekle(d, bas + Vector3(1.2, 1.0, 0))
	d.uyandir()
	d.tut(6.0)
	kahraman.global_position = bas + Vector3(0, 0.2, 1.4)
	await wait_physics_frames(5)
	Dovus.esyalara_vur(kahraman.global_position, Vector3.FORWARD, 1.6)
	assert_true(kibrit.yandi, "başına vurunca tutuşmalı")
	var ilk := d.can
	assert_lt(ilk, d.en_cok_can, "tutuşurken yakınındakini yakar")
	await wait_physics_frames(150)
	assert_lt(d.can, ilk, "alevinde duran arı yanmayı sürdürür")
	assert_eq(Oyun.can, Oyun.en_cok_can(), "kahramana zarar vermez")
	assert_false(kibrit.hazir())
	assert_true(await _olana_dek(func() -> bool: return kibrit.find_children("*", "Alev", true, false).is_empty(), 8.0), "sönmeli")


func test_uzaktaki_ve_arkadaki_esyaya_degmez() -> void:
	var dugme := DevDugme.koy(sahne.zemine(YER + Vector2(0, -6.0)))
	var kibrit := DevKibrit.koy(sahne, YER + Vector2(0, 5.5), Vector3(0, 90, 0), 1.0, 0.18)
	Dovus.esyalara_vur(kahraman.global_position, Vector3.FORWARD, 2.0, 120.0)
	assert_true(dugme.hazir(), "menzil dışında")
	Dovus.esyalara_vur(kahraman.global_position, Vector3.FORWARD, 6.0, 120.0)
	assert_false(dugme.hazir())
	assert_true(kibrit.hazir(), "arkada kalan tutuşmaz")
