extends GutTest
## Kayıt, görev sırası, sandık, fotoğraf makinesi ve pencereler.

var sahne: Node3D
var kahraman: Kahraman


func before_all() -> void:
	Kayit.klasor = "user://test_ilerleme/"
	KameraKolu.fareyi_yakala = false
	Oyun.yeni_oyun()
	Oyun.isaretle("acilis")
	Bot.hazirla(Oyun, "foto1")
	sahne = (load("res://dunya/kum_meydani.tscn") as PackedScene).instantiate()
	add_child(sahne)
	kahraman = Dovus.kahraman
	await wait_physics_frames(20)


func after_all() -> void:
	sahne.free()
	Kayit.sil()
	DirAccess.remove_absolute("user://test_ilerleme")
	Kayit.klasor = "user://"
	Oyun.yeni_oyun()


func test_kayit_geri_yuklenir() -> void:
	var once := Oyun.durum()
	Oyun.ad = "Deneme"
	Oyun.sure = 12.5
	Oyun.para = 321
	Oyun.canta = {"igne": 7}
	Oyun.petler = ["geyik"]
	Oyun.isaretle("bir_olay")
	var yazilan := Oyun.durum()
	assert_true(Oyun.kaydet())
	Oyun.yeni_oyun()
	assert_eq(Oyun.para, 0)
	Oyun.yukle_durum(Kayit.oku())
	for alan: String in Oyun.SAKLANAN:
		assert_eq(Oyun.durum()[alan], yazilan[alan], alan)
	Oyun.yukle_durum(once)


func test_bozuk_kayitta_yedek_okunur() -> void:
	Kayit.yaz({"para": 5})
	Kayit.yaz({"para": 9})
	var d := FileAccess.open(Kayit.klasor + "kayit.json", FileAccess.WRITE)
	d.store_string("{ yarım kal")
	d.close()
	assert_eq(int(Kayit.oku().get("para", -1)), 5)
	Kayit.sil()
	assert_false(Kayit.var_mi())


func test_sirasiz_biten_gorev_sirasi_gelince_gecilir() -> void:
	var once := Oyun.durum()
	Oyun.yeni_oyun()
	Oyun.gorev_bitir("ilk_ari")
	assert_eq(Oyun.hedef().kimlik, "tepe")
	Oyun.gorev_bitir("tepe")
	assert_eq(Oyun.hedef().kimlik, "foto1")
	Oyun.yukle_durum(once)


func test_fotograf_kaydeder_ve_iyilestirir() -> void:
	Oyun.isaretle("tanisma_kameraman")
	Oyun.can = 20.0
	var makine: FotografMakinesi = sahne.find_children("*", "FotografMakinesi", true, false)[0]
	kahraman.global_position = makine.global_position + Vector3(1, 0.2, 1)
	await makine.cek()
	assert_eq(Oyun.can, Oyun.en_cok_can())
	assert_true(Oyun.gecti("foto1"))
	assert_eq(Kayit.oku().giris, "Kameraman")
	assert_false(Sinema.acik)
	assert_eq(kahraman.durum, Kahraman.Durum.SERBEST)


func test_sandik_bir_kez_acilir() -> void:
	var s: Sandik = sahne.find_children("*", "Sandik", true, false)[0]
	kahraman.global_position = s.global_position + s.global_basis.z * 1.6 + Vector3.UP * 0.2
	await wait_physics_frames(5)
	var once := Oyun.adet("bopcu")
	await s.etkiles(kahraman)
	assert_eq(Oyun.adet("bopcu"), once + 3)
	assert_false(s.etkilesebilir())
	assert_true(Oyun.oldu("sandik1"))
	assert_true((kahraman.beden.parca("makas_sag") as Node3D).visible, "kılıçlar ele geri gelir")


func test_pencereler_oyunu_durdurur_ve_kapanir() -> void:
	for ad: String in ["duraklat", "canta", "demirci", "dukkan"]:
		var p := Ekran.ac_pencere("res://arayuz/%s.gd" % ad) as Pencere
		assert_not_null(p, ad)
		assert_true(get_tree().paused, ad)
		p.geri_tusu()
		assert_false(get_tree().paused, ad)
		assert_null(Ekran.pencere)


func test_demirci_malzemeyi_harcar() -> void:
	var once := Oyun.durum()
	Oyun.para = 100
	Oyun.canta = {"igne": 8, "balmumu": 9}
	Oyun.silahlar = ["ikiz"]
	var p := Ekran.ac_pencere("res://arayuz/demirci.gd")
	p.set("_secili", "mizrak")
	p.call("_uret")
	assert_eq(p.get("uretilen"), "", "bölümü gelmemiş silah üretilmez")
	p.set("_secili", "ayak_bicagi")
	p.call("_uret")
	assert_eq(p.get("uretilen"), "ayak_bicagi")
	assert_eq([Oyun.para, Oyun.adet("igne"), Oyun.adet("balmumu")], [80, 0, 1])
	assert_null(Ekran.pencere)
	Oyun.yukle_durum(once)


func test_vaha_dukkani_ucuzlatir() -> void:
	var once := Oyun.durum()
	var dukkan := load("res://arayuz/dukkan.gd") as GDScript
	var tam: int = dukkan.call("fiyat", "yay")
	Oyun.isaretle("vaha")
	assert_eq(dukkan.call("fiyat", "yay"), roundi(tam * 0.8))
	Oyun.yukle_durum(once)


func test_tus_degisince_digeriyle_yer_degistirir() -> void:
	var g := InputEventKey.new()
	g.physical_keycode = KEY_G
	Ayarlar.tus_ata("etkiles", g)
	assert_eq(Ayarlar.tus_adi("etkiles"), "G")
	assert_eq(Ayarlar.tus_adi("bopcu"), "E")
	Ayarlar.tuslari_sifirla()
	assert_eq(Ayarlar.tus_adi("etkiles"), "E")
