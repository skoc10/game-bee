extends GutTest
## Mağara: kibrit, mum, köz, çatlak duvar, gizli sandık ve kömür damarları.

var sahne: Node3D
var k: Kahraman


func before_all() -> void:
	KameraKolu.fareyi_yakala = false
	Kayit.klasor = "user://test_magara/"
	Bot.hazirla(Oyun, "magara_in")
	Gecis.giris = "Baslangic"
	sahne = (load("res://dunya/magara.tscn") as PackedScene).instantiate()
	add_child(sahne)
	k = Dovus.kahraman
	await wait_physics_frames(20)


func after_all() -> void:
	sahne.free()
	Kayit.sil()
	DirAccess.remove_absolute("user://test_magara")
	Kayit.klasor = "user://"
	Oyun.yeni_oyun()


func _bul(tur: String) -> Array[Node]:
	return sahne.find_children("*", tur, true, false)


func test_kibrit_mumu_yakar_soner_ve_kozde_tazelenir() -> void:
	k.mesale_yak()
	assert_true(is_instance_valid(k.mesale))
	var mum: Mum = _bul("Mum")[0]
	assert_true(mum.etkilesebilir())
	mum.etkiles(k)
	assert_true(mum.yanik)
	Oyun.kibrit = 0.002
	await wait_seconds(0.6)
	assert_false(is_instance_valid(k.mesale), "biten kibrit söner")
	var koz: Koz = _bul("Koz")[0]
	assert_true(koz.etkilesebilir())
	koz.etkiles(k)
	assert_true(is_instance_valid(k.mesale))
	assert_gt(Oyun.kibrit, 0.95)


func test_catlak_duvari_yalnizca_bopcu_yikar() -> void:
	var duvar: CatlakDuvar = _bul("CatlakDuvar")[0]
	Dovus.kahraman.global_position = duvar.global_position + Vector3(3, 0.5, 0)
	k.gucler.kullan("kor_dalgasi")
	await wait_seconds(0.3)
	assert_true(is_instance_valid(duvar) and duvar.is_in_group("patlar"))
	Bopcu.patlat(duvar.global_position + Vector3(0, 1, 0), 3.0, 0.0, 0.0)
	await wait_seconds(0.2)
	assert_true(Oyun.oldu("magara_catlak"))
	assert_true(not is_instance_valid(duvar) or not duvar.is_in_group("patlar"))


func test_gizli_sandigi_ates_bocegi_gosterir() -> void:
	var gizli: Sandik = null
	for s: Sandik in _bul("Sandik"):
		if s.gizli:
			gizli = s
	assert_not_null(gizli)
	assert_false(gizli.etkilesebilir())
	gizli.parlat(true)
	assert_true(gizli.etkilesebilir())
	gizli.parlat(false)


func test_magarada_bolumun_tariflerine_yetecek_komur_var() -> void:
	var gereken := 0
	for ad: String in Veri.al("tarifler"):
		var t: Dictionary = Veri.al("tarifler")[ad]
		if int(t.bolum) == 2:
			gereken += int(t.malzeme.get("komur", 0))
	var bulunan := 0
	for y: Yatak in _bul("Yatak"):
		bulunan += y.adet if y.malzeme == "komur" else 0
	assert_gt(gereken, 0)
	assert_gte(bulunan, gereken)
