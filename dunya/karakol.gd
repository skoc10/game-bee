extends Mekan
## Bölüm 3: Yarık'ın karşı yakasında, içine bal dökülmüş bir buz kalıbı. Ortada nöbetçiler, solda depo, sağda boss.
## Her bölüm bitince nöbet değişir: odalar dolar, yeni bir boss gelir. Maden'in girişi de bu düzlüktedir.

const ORTA := Vector3(12, 14.1, -640)
const ARA := 21.0                    ## oda ortalarının arası
const KONMA := Vector3(-3, 14, -600)
const MADEN := Vector3(-58, 14, -618)
const NOBETCILER := ["para_arisi_son", "bal_arisi", "komur_arisi", "demir_arisi", "para_arisi_son", "kum_arisi", "bal_arisi"]

var _n := 0
var _on: BalZari
var _depo: BalZari
var _oda: BalZari
var _golge: Golge
var _tahtalar: Array[Node3D] = []
var _saydam: Array[CollisionObject3D] = []     # kameranın içinden geçebildiği duvarlar


func _init() -> void:
	kimlik = "karakol"


## Kaçıncı nöbet: Bölüm 3'te 1, Demir Arı'dan sonra 2, sonra biten her bölümde ve oyun bitince her dönüşte bir artar.
## 0 ise nöbet daha değişmemiştir, odalar boştur.
static func nobet() -> int:
	if not Oyun.gecti("karakol1"):
		return 1
	if not Oyun.gecti("karakol2"):
		return 2 if Oyun.gecti("demir") else 0
	if not Oyun.gecti("kralice"):
		return 3 if Oyun.gecti("kumari") and not Oyun.oldu("nobet3") else 0
	var n := 3
	while Oyun.oldu("nobet%d" % n):
		n += 1
	return n


## Geri gelen boss'lar her nöbette güçlenir: [veri/bosslar.json'daki adı, can çarpanı]
static func nobetci(n: int) -> Array:
	var ad: String = NOBETCILER[(n - 1) % NOBETCILER.size()]
	if n < 3:
		return [ad, 1.0]
	return [ad, (4200.0 + 500.0 * minf(n - 3, 8.0)) / float(Veri.al("bosslar")[ad].can)]


func _kur() -> void:
	kum = true
	ortam("res://dunya/ortam.tres")
	gunes(Vector3(-0.62, 0.50, 0.46), Color(1.0, 0.735, 0.46), 3.1, 70.0)
	ic_kur("yarik", false)
	alt = -70.0
	_n = nobet()
	giris("Baslangic", Vector3(0, 14, -603))
	giris("Inis", Vector3(0, 14, -603))
	giris("Karakol", Vector3(4, 14, -612))
	giris("Maden", MADEN + Vector3(12, 0, 0), 90.0)
	yol = [Vector3(0, 14, -603), ORTA + Vector3(0, 0, 18), ORTA + Vector3(0, 0, 1), ORTA + Vector3(ARA * 0.5, 0, 1), ORTA + Vector3(ARA, 0, 0)]
	isaretle("cikis", zemine(KONMA + Vector3(2.0, 0, 0.6)))
	isaretle("boss", ORTA + Vector3(ARA, 0, 0))
	isaretle("giris", ORTA + Vector3(0, 0, 16))
	isaretle("maden", zemine(MADEN + Vector3(9.0, 0, 0)))
	_karakolu_kur()
	_madeni_kur()
	_duzlugu_dose()


func _karakolu_kur() -> void:
	var k := Node3D.new()
	k.name = "KarakolYapisi"
	k.position = ORTA
	add_child(k)
	for ad: String in ["karakol_bal", "karakol_kalip"]:
		var m := model_ac(ad)
		k.add_child(m)
		_saydam.append(carpisma_ekle(m, ad))
	_saydam.pop_back()      # kalıbın plastiği saydam değildir
	_on = _zar(Vector3(0, 0, 10.6), 0.0, 6.0, 5.6, true)
	_depo = _zar(Vector3(-ARA * 0.5, 0, 1.0), 90.0, 5.6, 5.2, _n == 0)
	_oda = _zar(Vector3(ARA * 0.5, 0, 1.0), 90.0, 5.6, 5.2, _n == 0)
	# odaların içi: çay mumları, dökülmüş paralar, depodaki yığınlar
	for p: Array in [[-7.2, -7.2], [7.2, -7.2], [-ARA - 7.0, 7.0], [ARA + 7.2, -7.2], [ARA - 7.0, 7.2]]:
		koy("cay_mumu", ORTA + Vector3(p[0], 0, p[1]), Vector3.ZERO, 0.55)
		isik(ORTA + Vector3(p[0] * 0.98, 1.7, p[1] * 0.98), Color(1.0, 0.66, 0.30), 2.0, 9.0).light_specular = 0.15
	koy("makara_1", ORTA + Vector3(-ARA - 7.0, 0, -6.6), Vector3(0, 20, 0), 0.55)
	koy("makara_3", ORTA + Vector3(-ARA - 4.9, 0, -7.5), Vector3(90, 50, 0), 0.5, 0.75)
	koy("konserve", ORTA + Vector3(-ARA + 6.6, 0, -6.8), Vector3(0, 130, 0), 0.62)
	koy("tahta_kup_1", ORTA + Vector3(-ARA + 6.4, 0, 6.6), Vector3(0, 24, 0), 0.7)
	koy("dugme", ORTA + Vector3(-ARA + 4.0, 0, 7.6), Vector3(72, 0, 0), 1.0, 0.8)
	DevDugme.koy(ORTA + Vector3(6.6, 0, 6.6), 225.0, 0.15)      # nöbet odasının köşesi
	for i in 5:
		var a: Array = [[-7.4, -4.2], [-7.8, 1.4], [-4.8, 7.6], [2.0, 7.9], [3.8, -7.8]][i]
		var y := yatak("karakol_kristal_%d" % i, ORTA + Vector3(-ARA + a[0], 0, a[1]), "bal_kristali", 3, "esya_bal_kristali", 1.5)
		y.rotation.y = i * 1.3


func _zar(yer: Vector3, yon: float, en: float, boy: float, acik: bool) -> BalZari:
	var z := BalZari.new()
	z.en = en
	z.boy = boy
	z.acik = acik
	z.position = ORTA + yer
	z.rotation_degrees.y = yon
	add_child(z)
	_saydam.append(z)
	return z


## Köstebek tepesinin ağzında tahta destek, raylar ve boş bir vagon. Bölüm 4'e dek mandallarla kapalıdır.
func _madeni_kur() -> void:
	var tepe := zemine(MADEN, -0.5)
	var m := model_ac("kostebek")
	m.position = tepe
	m.rotation_degrees.y = 90.0
	add_child(m)
	carpisma_ekle(m, "kostebek")
	koy("destek", MADEN + Vector3(7.3, 0, 0), Vector3(0, 90, 0), 1.0, -0.1)
	koy("destek", MADEN + Vector3(2.4, 0, 0), Vector3(0, 90, 0), 0.98, -0.1)
	for i in 6:
		koy("ray", MADEN + Vector3(-1.0 + 4.0 * i, 0, 0), Vector3(0, 90, 0), 1.0, -0.02, "yok")
	koy("vagon", MADEN + Vector3(16.6, 0, 0), Vector3(0, 90, 0), 1.0, 0.12)
	isik(MADEN + Vector3(5.0, 3.6, 0), Color(1.0, 0.62, 0.28), 3.0, 9.0)
	koy("tabela", MADEN + Vector3(12.5, 0, 6.2), Vector3(0, 60, 0), 0.95, -0.1, "sus")
	yazi("Maden", zemine(MADEN + Vector3(12.5, 0, 6.2), 1.77), 60.0)
	var karanlik := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.orientation = PlaneMesh.FACE_X
	p.size = Vector2(8, 8)
	karanlik.mesh = p
	var siyah := StandardMaterial3D.new()
	siyah.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	siyah.albedo_color = Color(0.012, 0.007, 0.010)
	karanlik.material_override = siyah
	karanlik.position = tepe + Vector3(-3.6, 2.6, 0)
	add_child(karanlik)
	if not Oyun.gecti("karakol1"):
		for i in 2:
			_tahtalar.append(koy("mandal", MADEN + Vector3(8.1, 0, 0), Vector3(0, 90, 32.0 if i == 0 else -30.0), 1.25, 2.2 + 0.2 * i, "yok"))
		duvar(MADEN + Vector3(8.0, 2.5, 0), Vector3(1.0, 5.0, 7.0))
	kapi(zemine(MADEN + Vector3(8.6, 0, 0), 1.0), "Maden'e gir", "maden", "Baslangic", func() -> String:
		return "" if Oyun.gecti("karakol1") else "Girişi mandallar tutuyor. Önce Karakol!", 3.6)


func _duzlugu_dose() -> void:
	for a: Array in [["kaya_3", -24.0, -596.0, 40, 1.5], ["kaya_1", -30.0, -604.0, 100, 1.6], ["kaya_2", 30.0, -600.0, 20, 1.5], ["kaya_3", 58.0, -622.0, 210, 1.9], ["kaya_1", 64.0, -634.0, 80, 1.7],
			["konserve", 40.0, -608.0, 30, 1.0], ["dal", -44.0, -664.0, 60, 1.0], ["yagdanlik", 66.0, -658.0, 200, 1.0], ["anahtar", 22.0, -604.0, 64, 0.7], ["tahta_kup_2", -30.0, -648.0, 24, 1.0]]:
		koy(a[0], Vector3(a[1], 14, a[2]), Vector3(0, a[3], 0), a[4], -0.25)
	fotograf("Karakol", zemine(Vector3(-10.0, 14, -610.0)), 205.0, 0.5)
	koy("tabela", Vector3(5.4, 14, -604.4), Vector3(0, 60, 0), 0.95, -0.1, "sus")
	yazi("Karakol", zemine(Vector3(5.4, 14, -604.4), 1.77), 60.0)


# --- olup bitenler ----------------------------------------------------------

## İniş sahnesi yalnızca uçup gelince oynar.
func _varis_girisi() -> String:
	return "Baslangic" if Gecis.giris == "Inis" else super()


func _basla() -> void:
	for d in _saydam:
		kahraman.kamera.gormezden_gel(d)
	Ses.mekan_muzigi("karakol", "dovus")
	Ses.ortam("ruzgar", -16.0)
	etkilesim(zemine(KONMA, 0.8), "Rüzgâr'a bin, Kum Meydanı'na dön", _don, 2.6).set_meta("kapi", "kum_meydani")
	if _n > 0:
		_nobeti_kur()
	if Gecis.giris == "Inis":
		_inis()
	elif Oyun.hedef().kimlik == "karakol2" and not Oyun.oldu("sahne:nobet2"):
		_nobet_degisti()


func _nobeti_kur() -> void:
	var ad := "nobet%d" % _n
	var dalgalar := [
		[["sovalye_mizrak", -2.6, -3.4], ["sovalye_kilic", 2.6, -3.4]],
		[["sovalye_kilic", -4.0, -2.0], ["igneci", 0.0, -5.0, 3.2], ["normal", 4.0, -2.0]],
	]
	if _n > 1:
		dalgalar[1].append(["sovalye_mizrak", 0.0, -2.0])
	if _n > 2:
		dalgalar[0].append(["tombul", 0.0, -5.4, 1.8])
	var b := bulusma(ad + "_giris", ORTA, 7.6, dalgalar, true)
	b.sinir = false
	b.alan = 12.4
	b.basladi.connect(func() -> void:
		_on.ger()
		Ekran.baslik("%d. Nöbet" % _n, "Nöbetçileri geç", 1.8))
	b.bitti.connect(_nobetciler_bitti)
	if Oyun.oldu(ad + "_giris"):
		_depo.eri(0.01)
		_oda.eri(0.01)
	var g := nobetci(_n)
	var alan := boss_alani(ad, g[0], ORTA + Vector3(ARA, 0, 0), 12.4, _boss_sahnesi)
	alan.sinir = false
	alan.tetik = 7.4
	alan.carpan = g[1]
	alan.ganimet = _n < 3
	alan.getir()
	alan.boss.rotation.y = PI * 0.5
	alan.boss.visible = _n != 2      # Bal Arısı yerdeki baldan doğar
	_golge = Golge.new()
	_golge.model = alan.boss.bilgi.model
	_golge.position = ORTA + Vector3(ARA, 3.5, 12.35)
	add_child(_golge)
	alan.bitti.connect(_boss_bitti)
	# depo: ilk nöbette altın sandık, her nöbette iki sandık
	var d := ORTA + Vector3(-ARA, 0, 0)
	sandik("karakol_altin", d + Vector3(0, 0, -7.0), 0.0, "kanat")
	sandik(ad + "_s1", d + Vector3(-7.0, 0, -1.6), 90.0)
	sandik(ad + "_s2", d + Vector3(-3.0, 0, 5.4), 180.0, "", {"nektar": 2, "para": 30 + 15 * mini(_n, 6)} if _n > 1 else {"ok": 12, "para": 30})


func _nobetciler_bitti() -> void:
	_on.eri()
	_depo.eri()
	_oda.eri()
	Ekran.bildir("Bal kapılar açıldı", Tema.BAL)


func _boss_sahnesi(b: Boss, ilk: bool) -> void:
	_oda.ger(0.6)
	_golge.queue_free()
	var k := kahraman
	var orta := b.global_position
	var fark := ((k.global_position - orta) * Vector3(1, 0, 1)).normalized()
	var yan := fark.cross(Vector3.UP)
	if _n == 1:
		# arkası dönük, paralarını sayıyor; sesi duyunca döner
		b.rotation.y = atan2(-fark.x, -fark.z)
		k.don(orta)
		Sinema.kamera(k.global_position + fark * 2.0 + yan * 0.9 + Vector3.UP * 1.5, orta, 46.0)
		if ilk:
			await Sinema.konus("kahraman", "Bu sefer kaçacak yerin yok.", 1.7)
		Sinema.kamera(orta + fark * 4.6 - yan * 1.4 - Vector3.UP * 0.4, orta, 44.0, 0.5)
		create_tween().tween_property(b, "rotation:y", b.rotation.y + PI, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await Sinema.bekle(0.75)
		b.kukre()
		Ekran.baslik(b.bilgi.ad, b.bilgi.unvan, 1.8)
		Sinema.kamera(orta + fark * 3.9 - yan * 0.8 - Vector3.UP * 0.6, b, 42.0, 1.8)
		await Sinema.bekle(1.8 if ilk else 0.8)
	elif _n == 2:
		await _baldan_dogus(b, ilk, fark, yan)
	else:
		await BossAlani.tanit(b, ilk)


## Duvarlardan süzülen bal ortada birikir, birikintiden Bal Arısı yükselir.
func _baldan_dogus(b: Boss, ilk: bool, fark: Vector3, yan: Vector3) -> void:
	var orta := b.global_position
	var yer := zemine(ORTA + Vector3(ARA, 0, 0), 0.02)
	b.rotation.y = atan2(fark.x, fark.z)
	b.visible = false
	kahraman.don(orta)
	Sinema.kamera(yer + fark * 6.2 + yan * 2.4 + Vector3.UP * 2.4, yer + Vector3.UP * 0.4, 48.0)
	var g := BalBirikintisi.new()
	ekle(g, yer)
	g.kur(3.0, 6.0)
	for i in 10:
		var a := i * 2.4
		Efekt.sac("bal", yer + Vector3(cos(a) * 5.0, 3.6, sin(a) * 5.0), 5, -Vector3(cos(a), 0.5, sin(a)), 6.0, 0.1, 1.3)
		if i % 3 == 0:
			Ses.cal("bal", yer, 0.0, 0.7 + 0.06 * i)
		await Sinema.bekle(0.14 if ilk else 0.05)
	Sinema.kamera(yer + fark * 5.0 + yan * 0.9 + Vector3.UP * 0.9, orta, 46.0, 1.6)
	b.visible = true
	b.position.y = yer.y - 0.6
	b.govde.scale = Vector3(1.5, 0.2, 1.5)
	b.govde.ezilme = 0.9
	Efekt.sac("bal", yer, 60, Vector3.UP, 7.0, 0.9, 1.8, 1.4)
	Ses.cal("bal", yer, 6.0, 0.55)
	create_tween().tween_property(b, "position:y", orta.y, 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await Sinema.bekle(1.0)
	b.position.y = orta.y
	b.kukre()
	Ekran.baslik(b.bilgi.ad, b.bilgi.unvan, 1.8)
	await Sinema.bekle(1.6 if ilk else 0.8)


func _boss_bitti() -> void:
	_oda.eri()
	if _n == 1:
		Oyun.gorev_bitir("karakol1")
		kendiliginden_kaydet("Karakol")
		await _maden_acilir()
		await bolum_sonu()
	elif _n == 2:
		Oyun.gorev_bitir("karakol2")
		kendiliginden_kaydet("Karakol")
		await get_tree().create_timer(1.0).timeout
		Sinema.basla()
		await Sinema.konus("kahraman", "Karakol temiz. Kovana giden tek yol Fırtına Vadisi.", 2.4)
		await Sinema.bitir()
		await bolum_sonu()
	else:
		kendiliginden_kaydet("Karakol")
		Ekran.bildir("%d. nöbet bitti. Dönünce yenisi gelecek." % _n, Tema.BAL)


## Para Arısı yenilince uzaktaki Maden'in girişini tutan mandallar düşer.
func _maden_acilir() -> void:
	await get_tree().create_timer(0.8).timeout
	Sinema.basla()
	await Sinema.konus("kahraman", "Bu iğneler, bu demirler... Hepsi Maden'den geliyor.", 2.4)
	var yer := zemine(MADEN + Vector3(8.0, 0, 0), 2.0)
	Sinema.kamera(yer + Vector3(10.0, 1.2, 5.4), yer, 46.0)
	Sinema.kamera(yer + Vector3(8.0, 0.6, 3.6), yer, 42.0, 2.4)
	await Sinema.bekle(0.7)
	for t in _tahtalar:
		var g: MeshInstance3D = t.find_children("*", "MeshInstance3D", true, false)[0]
		(ekle(Enkaz.new(), t.global_position) as Enkaz).kur(g, Vector3(randf_range(3, 5), randf_range(2, 4), randf_range(-2, 2)))
		t.queue_free()
		Ses.cal("patla", yer, -3.0, 1.3)
		Efekt.sac("toz", yer, 24, Vector3.RIGHT + Vector3.UP, 5.0, 0.8, 1.6, 1.2)
		await Sinema.bekle(0.3)
	_tahtalar.clear()
	Ekran.baslik("Maden", "Yolu açıldı", 1.6, true)
	await Sinema.bekle(1.5)
	await Sinema.bitir()
	for d in get_children():      # görünmez duvar kalkar
		if d is StaticBody3D and d.position.distance_to(MADEN + Vector3(8.0, 2.5, 0)) < 0.5:
			d.queue_free()


## Demir Arı'dan sonra: içeriden yeni bir gölge geçer.
func _nobet_degisti() -> void:
	Oyun.isaretle("sahne:nobet2")
	Sinema.basla()
	var d := ORTA + Vector3(ARA, 2.6, 9.8)
	Sinema.kamera(d + Vector3(-9, 2.0, 15.0), d, 44.0)
	Sinema.kamera(d + Vector3(-4, 1.2, 12.0), d, 40.0, 2.6)
	Ses.cal("kukre", d, -4.0, 0.8)
	await Sinema.konus("kameraman", "Karakol'da nöbet değişti! Bu seferki baldan!", 2.6)
	await Sinema.bitir()


# --- geliş ve gidiş ----------------------------------------------------------

func _inis() -> void:
	var konma := zemine(KONMA, 0.62)
	await Yusufcuk.kon(self, konma, Vector3(8, 15, 46), Vector3(-5.0, 1.4, -4.6), zemine(KONMA + Vector3(3.4, 0, -1.2)))
	Pet.cagir(kahraman)
	if _n == 1 and not Oyun.oldu("sahne:karakol"):
		Oyun.isaretle("sahne:karakol")
		kahraman.don(ORTA)
		var d := ORTA + Vector3(ARA, 2.4, 9.8)
		Sinema.kamera(KONMA + Vector3(6.0, 3.4, 3.0), ORTA + Vector3(4, 3.0, 8), 50.0)
		Sinema.kamera(KONMA + Vector3(9.0, 3.0, -8.0), ORTA + Vector3(6, 3.0, 8), 46.0, 2.6)
		Ekran.baslik("Karakol", "Bölüm 3", 2.4)
		await Sinema.bekle(2.6)
		Sinema.kamera(d + Vector3(-7, 1.0, 13.0), d, 42.0)      # bal duvarın arkasındaki gölge
		Sinema.kamera(d + Vector3(-3, 0.6, 10.5), d, 38.0, 2.4)
		Ses.cal("kukre", d, -6.0, 0.9)
		await Sinema.konus("kahraman", "Şu gölge... Para Arısı orada!", 2.2)
	await Sinema.bitir()


func _don() -> void:
	await Yusufcuk.kalk(self, zemine(KONMA, 0.62), Vector3(6.0, 4.0, 42.0), Vector3(-4.4, 1.6, -2.6))
	Gecis.git("kum_meydani", "Yusufcuk", 0.01)
