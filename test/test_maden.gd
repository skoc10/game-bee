extends GutTest
## Maden: tünellerin düzeni, vagonun raylar arasında gezmesi, madenci arı ve Demir Arı'nın zırhı.

var maden: Mekan


func before_all() -> void:
	KameraKolu.fareyi_yakala = false
	Kayit.klasor = "user://test_maden/"
	Bot.hazirla(Oyun, "maden")
	Gecis.giris = "Baslangic"
	maden = load("res://dunya/maden.tscn").instantiate()
	add_child(maden)
	await wait_physics_frames(20)
	Dovus.dur = true


func after_all() -> void:
	Dovus.dur = false
	maden.free()
	Kayit.sil()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_maden"))
	Oyun.yeni_oyun()


func after_each() -> void:
	Efekt.temizle()


func test_yerler_zeminde() -> void:
	for ad: String in ["Baslangic", "Durak", "Hurdalik"]:
		var p: Vector3 = maden.girisler[ad][0]
		assert_almost_eq(maden.zemine(p).y, p.y, 0.7, ad + " zeminde")
	var sandiklar := maden.find_children("*", "Sandik", true, false)
	assert_gt(sandiklar.size(), 5, "en çok sandık Maden'de")
	for c: Node3D in sandiklar:
		assert_almost_eq(maden.zemine(c.global_position).y, c.global_position.y, 0.5, c.name)


## Pusula vagondan önce durağı, sonra boss'u; geri dönmek isteyene de girişi gösterir.
func test_pusula() -> void:
	assert_eq(maden.hedef_isareti(), "vagon")
	assert_eq(maden.isarete("karakol"), "giris")
	var eski := maden.kahraman.global_position
	maden.kahraman.global_position = maden.girisler.Hurdalik[0]
	assert_eq(maden.isarete("karakol"), "cikis")
	# hurdalıktan çıkarken önce tünelin ağzı gösterilir; düz çizgi hurda yığınının içinden geçerdi
	var yigin_onu: Vector3 = maden.zemine(maden.HURDALIK + Vector3(2.0, 0, -9.0))
	assert_almost_eq(maden.siradaki_nokta(yigin_onu, "cikis").x, maden.HURDALIK.x + 18.0, 0.5)
	assert_eq(maden.siradaki_nokta(maden.HURDALIK + Vector3(18.4, 0, 1.0), "cikis"), maden.isaretler.cikis)
	maden.kahraman.global_position = eski


## Her noktada geçilebilen ya da üstünden atlanabilen en az bir ray vardır ve oraya yetişilebilir.
func test_vagon_yolu_gecilebilir() -> void:
	var yol: Vagon = maden._vagon
	var liste: Array = yol.engeller.duplicate()
	liste.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.s < b.s)
	var acik := [-1, 0, 1]
	var onceki := -99.0
	var i := 0
	while i < liste.size():
		var kapali: Array = []
		var s0: float = liste[i].s
		while i < liste.size() and float(liste[i].s) - s0 < 4.0:
			if liste[i].tur != "kopuk":
				kapali.append(liste[i].serit)
			i += 1
		var simdi := [-1, 0, 1].filter(func(r: int) -> bool: return r not in kapali)
		assert_gt(simdi.size(), 0, "s=%d kapalı" % s0)
		var adim := int((s0 - onceki) / (18.0 * Vagon.GECIS + 1.0))
		for r: int in acik:
			assert_true(simdi.any(func(q: int) -> bool: return absi(q - r) <= adim), "s=%d: %d. raydan kaçış yok" % [s0, r])
		acik = simdi
		onceki = s0


func test_vagon_raylari() -> void:
	var yol := Vagon.new()
	add_child(yol)
	yol.rota = Rota.kur([[0, 0, 0], [0, 0, -40], [0, 0, -80]])
	var k := maden.kahraman
	var arac := Node3D.new()
	add_child(arac)
	yol.basla(k, arac)
	assert_eq(k.durum, Kahraman.Durum.BINEK)
	yol.raya_gec(1)
	yol._physics_process(0.1)
	assert_gt(yol.x, 0.2, "sağa sekiyor")
	yol.raya_gec(2)
	assert_eq(yol.serit, 1, "sekme bitmeden yenisi başlamaz")
	for i in 40:
		yol._physics_process(1.0 / 60.0)
	assert_almost_eq(yol.x, Vagon.RAY, 0.05, "yandaki raya oturdu")
	yol.raya_gec(2)
	assert_eq(yol.serit, 1, "dıştaki raydan öteye geçilmez")
	k.in_()
	yol.binek.free()
	yol.free()


## Matkapçı duvara saplanınca savunmasız kalır, sonra kurtulur.
func test_madenci_saplanir() -> void:
	var m := Dusman.uret("madenci") as Madenci
	Mekan.ekle(m, Vector3(0, 2, -8))
	await wait_physics_frames(2)
	m._yon = Vector3.RIGHT
	m._saplan()
	assert_eq(m.durum, Dusman.Durum.SERSEM)
	var bas: float = m.can
	m.hasar_al(Hasar.yeni(10.0, "kilic", Vector3.RIGHT))
	assert_almost_eq(bas - m.can, 10.0 * Madenci.SAPLI_PAYI, 0.1)
	for i in int((Madenci.SAPLANMA + 0.3) * 60.0):
		m._sersemle(1.0 / 60.0)
		m.ani += 1.0 / 60.0
		if m.durum != Dusman.Durum.SERSEM:
			break
	assert_eq(m.durum, Dusman.Durum.DOLANIR, "matkabını kurtardı")
	assert_eq(m._zayiflik(null), 1.0)
	m.free()


func test_demir_arinin_zirhi() -> void:
	var b := Dusman.uret("demir_arisi") as Boss
	Mekan.ekle(b, maden.isaretler.boss + Vector3.UP * 3.0)
	await wait_physics_frames(2)
	b.durum = Dusman.Durum.DOLANIR
	var bas: float = b.can
	assert_eq(b.hasar_al(Hasar.yeni(50.0, "kilic", Vector3.FORWARD)), Dusman.KESTI, "zırh kılıcı keser")
	assert_almost_eq(bas - b.can, 5.0, 0.2, "çizik kadar iner")
	b.hasar_al(Hasar.yeni(20.0, "bopcu", Vector3.FORWARD))
	assert_true(b.zirhli, "bir bopçu yetmez")
	b.hasar_al(Hasar.yeni(20.0, "bopcu", Vector3.FORWARD))
	assert_false(b.zirhli, "ikincisi söker")
	b._saldir_miknatis(0.1)
	assert_true(b.zirhli, "mıknatıs geri giydirir")
	bas = b.can
	b.vagon_carpti(Vector3.RIGHT)
	assert_false(b.zirhli, "vagon tek vuruşta söker")
	assert_lt(b.can, bas, "vagon can da yakar")
	b.free()


func test_hurda_vagonu_gidip_gelir() -> void:
	var v: HurdaVagonu = maden._hurda_vagonu
	assert_true(v.etkilesebilir())
	v.it()
	assert_false(v.etkilesebilir(), "giderken itilemez")
	for i in 200:
		v._physics_process(1.0 / 60.0)
	assert_almost_eq(v.global_position.distance_to(v.son), 0.0, 0.1, "karşı uçta durdu")
	assert_true(v.etkilesebilir(), "geri itilebilir")
