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


## Boss dövüşünde vagon itmek de E'dir: yanındaki makinenin istemi araya girmez.
func test_dovusurken_fotograf_istemi_cikmaz() -> void:
	var makine: FotografMakinesi = sahne.find_children("*", "FotografMakinesi", true, false)[0]
	assert_true(makine._istem.etkilesebilir())
	var ari: Dusman = Dusman.uret("normal")
	sahne.add_child(ari)
	ari.global_position = makine.global_position + Vector3(3, 1, 0)
	ari.uyandir()
	await wait_physics_frames(2)
	assert_false(makine._istem.etkilesebilir())
	ari.free()
	await wait_physics_frames(2)
	assert_true(makine._istem.etkilesebilir())


func test_kamera_acik_yeri_secer() -> void:
	var orta: Vector3 = sahne.zemine(Vector2(0, 52), 30.0)      # açık havada, yerden yüksekte
	var d: StaticBody3D = sahne.duvar(orta + Vector3(2, 0, 0), Vector3(0.5, 4, 4))
	await wait_physics_frames(2)
	assert_eq(Sinema.acik_yer(orta, [orta + Vector3(4, 0, 0), orta - Vector3(4, 0, 0)]), orta - Vector3(4, 0, 0))
	assert_lt(Sinema.acik_yer(orta, [orta + Vector3(4, 0, 0)]).x, orta.x + 1.75, "hepsi kapalıysa duvarın önünde kalır")
	d.free()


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
	assert_eq([Oyun.para, Oyun.adet("igne"), Oyun.adet("balmumu")], [80, 2, 3])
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


## Bir sahne kapanırken kamera kahramana süzülür; o sırada başlayan yeni sahneyi eskisi kapatmamalı.
func test_ust_uste_binen_sahneler_kahramani_birakir() -> void:
	var oyun_kamerasi := get_viewport().get_camera_3d()
	Sinema.basla()
	Sinema.kamera(kahraman.global_position + Vector3(0, 2, 4), kahraman.global_position)
	await wait_process_frames(3)
	Sinema.bitir(0.5)
	await wait_process_frames(3)
	Sinema.basla()
	Sinema.kamera(kahraman.global_position + Vector3(4, 2, 0), kahraman.global_position)
	await wait_seconds(0.8)
	assert_true(Sinema.acik, "ikinci sahne sürüyor")
	assert_eq(kahraman.durum, Kahraman.Durum.KILITLI)
	await Sinema.bitir(0.2)
	assert_false(Sinema.acik)
	assert_eq(kahraman.durum, Kahraman.Durum.SERBEST)
	assert_eq(get_viewport().get_camera_3d(), oyun_kamerasi)


func test_dukkan_eksigi_soyler() -> void:
	var once := Oyun.durum()
	var dukkan := load("res://arayuz/dukkan.gd") as GDScript
	Oyun.para = 0
	Oyun.canta = {}
	assert_eq(dukkan.call("eksik"), "", "parasız oyuncu dükkâna yollanmaz")
	Oyun.para = 200
	assert_ne(dukkan.call("eksik"), "")
	Oyun.yukle_durum(once)
