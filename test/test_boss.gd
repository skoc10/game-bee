extends GutTest
## Boss kuralları: para dökme ve geri emme, kaçış, evreler, sersemlememe, yenildikçe zayıflama, ganimet.

var sahne: Node3D
var boss: Boss


func before_all() -> void:
	KameraKolu.fareyi_yakala = false
	Oyun.yeni_oyun()
	Oyun.isaretle("acilis")
	Bot.hazirla(Oyun, "para1")
	sahne = (load("res://dunya/kum_meydani.tscn") as PackedScene).instantiate()
	add_child(sahne)
	await wait_physics_frames(10)


func after_all() -> void:
	sahne.free()
	Ekran.gostergeler.boss = null
	Oyun.yeni_oyun()


func before_each() -> void:
	Dovus.kahraman.global_position = Mekan.simdiki.zemine(Vector2(0, 50), 0.2)
	boss = Mekan.ekle(Dusman.uret("para_arisi"), Mekan.simdiki.zemine(Vector2(0, 40), 3.0))
	boss.basla()


func after_each() -> void:
	for g: Node in get_tree().get_nodes_in_group("ganimet"):
		g.queue_free()
	if is_instance_valid(boss):
		boss.queue_free()
	await wait_physics_frames(3)


func _vur(miktar: float) -> void:
	boss.hasar_al(Hasar.yeni(miktar, "kilic", Vector3.FORWARD, 3.0, boss.global_position))


func test_vuruldukca_para_doker() -> void:
	_vur(200.0)
	assert_eq(get_tree().get_nodes_in_group("ganimet").size(), 4)


## Toplanmayan iki para boss'a döner. İlk karşılaşmada para başına yarısı kadar iyileştirir.
func test_toplanmayan_para_boss_u_iyilestirir() -> void:
	for a: Array in [["para_arisi", 24.0], ["para_arisi_son", 48.0]]:
		if boss.tur != a[0]:
			boss.free()
			boss = Mekan.ekle(Dusman.uret(a[0]), Mekan.simdiki.zemine(Vector2(0, 40), 3.0))
			boss.basla()
		_vur(100.0)
		var can := boss.can
		for g: Ganimet in get_tree().get_nodes_in_group("ganimet"):
			g.donus_suresi = 0.1
		await wait_seconds(3.0)
		assert_almost_eq(boss.can, can + a[1], 1.0, a[0])


func test_yari_canda_kacar() -> void:
	watch_signals(boss)
	_vur(boss.en_cok_can * 0.7)
	assert_signal_emitted(boss, "kacti")
	assert_almost_eq(boss.can_payi(), 0.5, 0.01)
	assert_eq(boss.durum, Dusman.Durum.SAHNE)


func test_kilicla_sersemlemez_bopcuyla_sersemler() -> void:
	_vur(20.0)
	assert_ne(boss.durum, Dusman.Durum.SERSEM)
	Bopcu.patlat(boss.global_position, 3.0, 40.0, 5.0)
	assert_eq(boss.durum, Dusman.Durum.SERSEM)


func test_can_azalinca_evre_degisir() -> void:
	watch_signals(boss)
	_vur(boss.en_cok_can * 0.3)
	assert_eq(boss.evre, 2)
	assert_signal_emitted_with_parameters(boss, "evre_degisti", [2])


func test_yenildikce_zayiflar_ama_sonsuza_dek_degil() -> void:
	var pay: Dictionary = Oyun.denge().yenildikce
	var olculen := []
	for kez: int in [0, 1, int(pay.en_cok), int(pay.en_cok) + 3]:
		Oyun.yenilgi["para_arisi"] = kez
		var b: Boss = Mekan.ekle(Dusman.uret("para_arisi"), boss.global_position + Vector3(6, 0, 0))
		olculen.append([b.en_cok_can, b.hasar])
		b.queue_free()
	Oyun.yenilgi.clear()
	assert_almost_eq(olculen[1][0], olculen[0][0] * (1.0 - float(pay.can)), 1.0)
	assert_almost_eq(olculen[1][1], olculen[0][1] * (1.0 - float(pay.hasar)), 0.1)
	assert_almost_eq(olculen[2][0], olculen[0][0] * (1.0 - float(pay.can) * float(pay.en_cok)), 1.0)
	assert_eq(olculen[3], olculen[2], "en çok %d kez zayıflar" % int(pay.en_cok))


func test_kolay_modda_yara_yariya_iner_vurus_guclenir() -> void:
	var k := Dovus.kahraman
	var vurus := Oyun.hasar_carpani()
	var yaralar := []
	for kolay: bool in [false, true]:
		Ayarlar.kolay = kolay
		Oyun.can = Oyun.en_cok_can()
		k._dokunulmaz = 0.0
		assert_true(k.hasar_al(Hasar.yeni(20.0, "igne", Vector3.BACK, 1.0, k.global_position)))
		yaralar.append(Oyun.en_cok_can() - Oyun.can)
	assert_almost_eq(Oyun.hasar_carpani(), vurus * float(Oyun.denge().kolay.verilen_hasar), 0.001)
	Ayarlar.kolay = false
	Oyun.can = Oyun.en_cok_can()
	assert_almost_eq(float(yaralar[1]), float(yaralar[0]) * float(Oyun.denge().kolay.alinan_hasar), 0.01)


func test_dusen_malzeme_kendiliginden_gelir() -> void:
	var once := [Oyun.para, Oyun.adet("balmumu"), Oyun.adet("komur")]
	Boss.ganimet_sac({"para": 34, "dusen": {"balmumu": 5, "komur": 2}}, Dovus.kahraman.global_position + Vector3(3, 1.5, 3))
	await wait_seconds(3.5)
	assert_eq([Oyun.para, Oyun.adet("balmumu"), Oyun.adet("komur")], [once[0] + 34, once[1] + 5, once[2] + 2])
	assert_eq(get_tree().get_nodes_in_group("ganimet").size(), 0)


## Planın kuralı: her saldırı en az 0,6 saniye önceden görünür.
func test_her_saldiri_onceden_gorunur() -> void:
	for ad: String in Veri.al("bosslar"):
		var b: Boss = Mekan.ekle(Dusman.uret(ad), Vector3(0, 60, 40))
		assert_false(b.saldirilar.is_empty(), ad)
		for s: String in b.saldirilar:
			assert_gte(float(b.saldirilar[s].uyari), 0.6, "%s, %s" % [ad, s])
		b.free()
	for ad: String in Veri.al("arilar"):
		var a: Dusman = Mekan.ekle(Dusman.uret(ad), Vector3(0, 60, 40))
		if a is Ari:
			assert_gte((a as Ari).hazirlik, 0.6, ad)
		a.free()
