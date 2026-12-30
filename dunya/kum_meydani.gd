extends Mekan
## Bölüm 1'in mekânı ve oyunun ortası: kamp, pusu yeri, Para Arısı'nın paraları, Mağara'nın mangalı,
## Yarık'ın kıyısı, Kuru Vaha ve Fırtına Vadisi'nin girişi. İlerisi -Z'dir.

const ORTA := Vector2(-5, -10)
const YARI := 92.0

var _g := FastNoiseLite.new()


func _init() -> void:
	kimlik = "kum_meydani"
	_g.seed = 21
	_g.frequency = 0.11
	_g.fractal_octaves = 3


## Kumun yüksekliği: dalgalı ova, düzleşen alanlar, tepe, Yarık ve çevreyi kapatan kumullar.
func bicim(x: float, z: float) -> float:
	var y := _g.get_noise_2d(x, z) * 0.36 + _g.get_noise_2d(x * 0.22 + 50.0, z * 0.22) * 2.6 + 0.8
	y += 4.6 * exp(-pow((z - 33.0) / 8.0, 2.0)) * smoothstep(34.0, 12.0, absf(x))
	y = _duz(y, x, z, 0.0, 60.0, 15.0, 0.6)
	y = _duz(y, x, z, 0.0, -34.0, 17.0, 0.2)
	y = _duz(y, x, z, 8.0, -68.0, 21.0, 0.0)
	y = _duz(y, x, z, -34.0, -76.0, 12.0, 0.3)
	y = _duz(y, x, z, -62.0, 30.0, 17.0, -1.0)
	y = _duz(y, x, z, 60.0, -2.0, 9.0, 1.0)
	# çevredeki kumullar; Yarık tarafı açık kalır
	var kenar := maxf(maxf(-(x + 80.0), absf(z + 10.0) - 82.0), 0.0)
	y += 11.0 * (1.0 - exp(-kenar / 9.0)) * (0.8 + 0.5 * _g.get_noise_2d(x * 0.12, z * 0.12 + 90.0))
	# Yarık: dik inen derin boşluk
	var ucurum := 70.0 + _g.get_noise_1d(z * 0.6) * 5.0
	y -= smoothstep(ucurum, ucurum + 5.5, x) * 48.0
	return y


func _duz(y: float, x: float, z: float, mx: float, mz: float, r: float, yer: float) -> float:
	return lerpf(yer + _g.get_noise_2d(x, z) * 0.10, y, smoothstep(r * 0.62, r * 1.25, Vector2(x - mx, z - mz).length()))


func _kur() -> void:
	ortam("res://dunya/ortam.tres")
	gunes(Vector3(-0.8, 0.44, -0.36), Color(1.0, 0.735, 0.46), 3.1)
	arazi_kur(ORTA, YARI, bicim, load("res://malzeme/kum.tres"))
	alt = -9.0
	duvar(Vector3(-86, 0, -10), Vector3(2, 60, 190))
	duvar(Vector3(-5, 0, -98), Vector3(190, 60, 2))
	duvar(Vector3(-5, 0, 78), Vector3(190, 60, 2))
	var kovan := koy("kovan", Vector3(-135, 0, -60), Vector3(0, 40, 0), 1.7, 0.0, "yok")
	kovan.position.y = -5.0
	giris("Baslangic", Vector3(0, 0, 52), 0.0)
	isaretle("tepe", zemine(Vector2(0, 32)))
	isaretle("ilk_ari", zemine(Vector2(2, 16)))
	isaretle("kameraman", zemine(Vector2(-9, 2)))
	isaretle("sandik1", zemine(Vector2(12.6, -10)))
	isaretle("pusu", zemine(Vector2(0, -34)))
	isaretle("meydan", zemine(Vector2(0, -34)))
	isaretle("para1", zemine(Vector2(8, -68)))
	isaretle("kamp", zemine(Vector2(0, 52)))
	isaretle("mangal", zemine(Vector2(-31, -70)))
	isaretle("vaha", zemine(Vector2(-52, 26)))
	_kampi_kur()
	_yolu_kur()
	_pusu_yeri()
	_uzaklari_kur()
	fotograf("Kameraman", isaretler.kameraman, -90.0, 1.0, "foto1")


## Kahramanın evi: kuma yarı gömülü dikiş kutusu ve çevresindeki makaralar.
func _kampi_kur() -> void:
	koy("dikis_kutusu", Vector2(0, 62), Vector3(-1.5, 180, 1.5), 1.0, -0.35)
	koy("makara_1", Vector2(-10.5, 57.5), Vector3(0, 20, 0), 1.0, -0.15)
	koy("makara_2", Vector2(-12.6, 60.5), Vector3(90, 35, 0), 1.0, 0.75)
	koy("makara_3", Vector2(11.5, 58.0), Vector3(0, -30, 4), 1.0, -0.2)
	koy("dugme", Vector2(7.4, 51.6), Vector3(8, 30, 4), 1.0, 0.08)
	koy("raptiye", Vector2(-7.2, 49.0), Vector3(150, 10, 20), 1.0, 0.5)
	koy("mandal", Vector2(-16.5, 50.5), Vector3(4, 62, 8), 1.0, 0.1)
	koy("misket_1", Vector2(10.4, 53.6), Vector3(0, 40, 0), 1.0, 0.3)


## Başlangıçtan pusuya giden yolun iki yanındaki kayıp eşyalar.
func _yolu_kur() -> void:
	koy("kalem", Vector2(-8.5, 35.0), Vector3(16, 30, 24), 1.0, -2.2)
	koy("kibrit", Vector2(10.0, 45.0), Vector3(4, 25, 2), 1.0, 0.12)
	koy("teneke", Vector2(27, 17), Vector3(-6, -40, 14), 1.0, -1.6)
	koy("beyzbol", Vector2(-25, 21), Vector3(30, 40, 10), 1.0, -1.4)
	koy("kaya_1", Vector2(-9.5, 17), Vector3(0, 40, 0), 0.8, -0.3)
	koy("kaya_2", Vector2(15, 5), Vector3(0, 130, 0), 1.1, -0.4)
	koy("kaya_3", Vector2(-19, -13), Vector3(0, 10, 0), 1.2, -0.4)
	koy("misket_2", Vector2(8.2, 9.0), Vector3(0, 0, 0), 1.0, 0.35)
	koy("atac", Vector2(-3.4, 7.6), Vector3(80, 25, 0), 1.0, 0.10)
	koy("konserve", Vector2(-23, -22), Vector3(82, 50, 0), 1.0, 1.0)
	koy("kosteklisaat", Vector2(23, -25), Vector3(-24, -48, 10), 1.6, -1.0)
	koy("tahta_kup_1", Vector2(17.5, -16.5), Vector3(8, 24, -6), 1.0, -0.4)
	koy("tahta_kup_2", Vector2(20.6, -13.8), Vector3(-4, 60, 9), 1.0, -0.6)
	koy("kasik", Vector2(-24, -44), Vector3(6, 118, 14), 1.0, 0.1)


## Pusu yeri: siper olan paralar ve dev düğme.
func _pusu_yeri() -> void:
	koy("para", Vector2(6.5, -39.0), Vector3(64, 20, 12), 1.0, 0.55)
	koy("para", Vector2(3.4, -26.5), Vector3(4, 0, 6), 1.0, 0.05)
	koy("dugme", Vector2(-6.4, -38.2), Vector3(58, 24, 8), 1.0, 0.42)
	koy("kibrit", Vector2(8.6, -30.5), Vector3(3, 68, 0), 1.0, 0.18)


## Meydanın uzak köşeleri: bahçe cücesi, ördek, kova, mangal, sulama kabı.
func _uzaklari_kur() -> void:
	koy("cuce", Vector2(45, 38), Vector3(-5, -128, 7), 1.0, -4.5)
	koy("ordek", Vector2(-46, -34), Vector3(-10, 62, -14), 1.0, -1.8)
	koy("calarsaat", Vector2(33, -52), Vector3(-14, 150, -8), 1.0, -2.6)
	koy("yagdanlik", Vector2(48, -28), Vector3(5, 20, -12), 1.0, -2.0)
	koy("kova", Vector2(46, -76), Vector3(74, -40, 0), 1.0, 4.6)
	koy("kurek", Vector2(-2, -90), Vector3(62, 20, 0), 1.0, 1.0)
	koy("kok", Vector2(-50, 4), Vector3(0, 30, 0), 1.0, -1.0)
	koy("dal", Vector2(30, 40), Vector3(0, 70, 0), 1.0, 0.0)
	koy("kaya_1", Vector2(52, 10), Vector3(0, 70, 0), 1.7, -0.6)
	koy("kaya_3", Vector2(38, -8), Vector3(0, 200, 0), 1.5, -0.6)
	koy("kaya_2", Vector2(-40, -56), Vector3(0, 20, 0), 1.6, -0.6)
	koy("mangal", Vector2(-36, -84), Vector3(0, 28, 0), 1.0, -1.2)
	koy("komur_yigini", Vector2(-24, -80), Vector3(0, 60, 0), 1.0, -0.2)
	koy("komur_1", Vector2(-26, -72), Vector3(0, 10, 0), 1.0, -0.1)
	koy("komur_2", Vector2(-39, -70), Vector3(20, 80, 0), 1.0, -0.1)
	koy("sulama_kabi", Vector2(-66, 34), Vector3(0, 200, 78), 1.0, 4.0)


# --- olup bitenler ---------------------------------------------------------

func _basla() -> void:
	Ses.mekan_muzigi("meydan", "dovus")
	Ses.ortam("ruzgar", -13.0)
	bolge(isaretler.tepe, 5.0, _tepe)
	var ilk := bulusma("ilk_ari", isaretler.ilk_ari, 11.0, [[["normal", 0.0, 0.0]]])
	ilk.basladi.connect(func() -> void: Ekran.ogret([["vurus", "Vur"], ["siyril", "Sıyrıl"]], 14.0))
	ilk.bitti.connect(func() -> void:
		Ekran.ogret([["etkiles", "Yerdekileri topla"]], 7.0)
		Oyun.gorev_bitir("ilk_ari"))
	var s := sandik("sandik1", zemine(Vector2(14, -10.8)), -120.0, "", {"bopcu": 3, "para": 15})
	s.acildi.connect(func() -> void:
		Oyun.gorev_bitir("sandik1")
		Ekran.ogret([["bopcu", "Bopçu fırlat"], ["nisan", "Nişan al"]], 9.0))
	var pusu := bulusma("pusu", isaretler.pusu, 14.0, [
		[["sovalye_mizrak", 0.0, -4.0], ["normal", -4.5, -5.5], ["normal", 4.5, -6.0], ["normal", 0.5, -8.0, 3.0], ["normal", -2.5, -9.0, 3.4]],
	], true)
	pusu.kendiliginden = false
	pusu.bitti.connect(func() -> void: Oyun.gorev_bitir("pusu"))
	if not Oyun.oldu("pusu"):
		bolge(isaretler.pusu, 13.0, _pusu_sahnesi.bind(pusu))
	bulusma("igneciler", zemine(Vector2(-14, -52)), 11.0, [[["igneci", -3.0, -2.0, 2.6], ["igneci", 3.0, -3.0, 2.2], ["normal", 0.0, 0.0]]])
	bulusma("gezgin1", zemine(Vector2(30, 26)), 10.0, [[["normal", 0.0, 0.0], ["normal", 3.0, 2.0]]])
	bulusma("gezgin2", zemine(Vector2(-34, 8)), 10.0, [[["normal", 0.0, 0.0], ["igneci", 2.0, 3.0, 2.4]]])
	_paralari_kur()
	if not Oyun.oldu("acilis") and Oyun.hedef().kimlik == "tepe" and Gecis.giris == "Baslangic":
		_acilis()


func _tepe() -> void:
	if not Oyun.gecti("tepe"):
		Ekran.baslik("Kum Meydanı", "Bölüm 1", 3.0)
	Oyun.gorev_bitir("tepe")


## Açılış: gökyüzünden kovana, oradan dikiş kutusuna inilir; kahraman makasın iki yarısını çeker.
func _acilis() -> void:
	Oyun.isaretle("acilis")
	Sinema.basla()
	Ses.ozel_muzik("menu")
	var k := kahraman
	k.global_position = zemine(Vector2(0, 55.6), 0.02)
	k.reset_physics_interpolation()
	k.yon = Vector3(-0.35, 0, -1).normalized()
	k.beden.bicak_goster("sag", false)
	k.beden.bicak_goster("sol", false)
	var kovan := Vector3(-135, 34, -60)
	Sinema.kamera(Vector3(-30, 26, 20), Vector3(-120, 95, -60), 56.0)
	Sinema.kamera(Vector3(-36, 20, 12), kovan, 48.0, 7.5)
	await Sinema.bekle(0.8)
	await Sinema.konus("", "Unutulmuş bir bahçede, kumun içinde minik bir halk yaşardı.", 3.4)
	await Sinema.konus("", "Bahçenin çiçeklerini bir prenses korurdu. Kraliçe Arı hepsini kendine istedi.", 4.2)
	Sinema.kamera(Vector3(-26, 13, 32), Vector3(-2, 4, 60), 46.0)
	Sinema.kamera(Vector3(-7.5, 3.0, 47.5), Vector3(0, 2.0, 58), 44.0, 6.0)
	await Sinema.konus("", "Ordusu dikiş kutusunu yağmaladı, prensesi kovana götürdü.", 3.6)
	await Sinema.konus("", "Kardeşine yalnızca makasın iki yarısı kaldı.", 2.6)
	Sinema.kamera(k.global_position + Vector3(-0.9, 1.0, -2.6), k.global_position + Vector3.UP * 0.95, 38.0)
	k.beden.duygu = "kizgin"
	k.beden.oynat("kilic_cek")
	await Sinema.bekle(0.42)
	k.beden.bicak_goster("sag", true)
	k.beden.bicak_goster("sol", true)
	Ses.cal("kalkan", Vector3.INF, -8.0, 1.5)
	Efekt.sac("kivilcim", k.global_position + Vector3.UP * 1.3, 12, Vector3.UP, 4.0, 0.8)
	await Sinema.bekle(0.5)
	await Sinema.konus("kahraman", "Dayan abla. Seni o kovandan çıkaracağım.")
	k.silahi_tak()
	Ses.ozel_muzik("")
	await Sinema.bitir(1.2)
	Ekran.ogret([["ileri", "İleri"], ["sola", "Sol"], ["geri", "Geri"], ["saga", "Sağ"], ["zipla", "Zıpla, havada tut: süzül"]], 14.0)


## Pusunun ilk üç saniyesi: vızıltı kesilir, arılar açılır, şövalye kalkanını kuma vurur.
func _pusu_sahnesi(pusu: Bulusma) -> void:
	if not is_instance_valid(pusu) or pusu.arilar.is_empty():
		return
	var ilk := not Oyun.oldu("sahne:pusu")
	Oyun.isaretle("sahne:pusu")
	if ilk:
		Sinema.basla()
		var k := kahraman
		var sov: Dusman = pusu.arilar[0]
		k.don(sov.global_position)
		var on := k.yon
		var yan := on.cross(Vector3.UP)
		Sinema.kamera(k.global_position - on * 2.0 + yan * 0.9 + Vector3.UP * 0.75, sov, 46.0, 0.9)
		await Sinema.bekle(0.9)
		Sinema.kamera(sov.global_position + (k.global_position - sov.global_position).normalized() * 3.0 + yan * 1.1 - Vector3.UP * 0.55, sov, 42.0)
		sov.rotation.y = atan2(-on.x, -on.z)
		sov.govde.kalkan = Vector3(0, 0.35, 0.15)
		await Sinema.bekle(0.35)
		sov.govde.hiz = 26.0
		sov.govde.kalkan = Vector3(0, -0.75, 0.25)
		await Sinema.bekle(0.12)
		Ses.cal("kalkan", sov.global_position, 3.0, 0.7)
		Efekt.sac("kum", sov.global_position + sov.ileri() * 0.8 - Vector3.UP, 22, Vector3.UP, 4.5, 0.9, 1.2, 0.4)
		Efekt.sars(0.5)
		await Sinema.bekle(0.6)
		sov.govde.hiz = 14.0
		k.beden.oynat("kilic_cek", 1.3)
		await Sinema.bitir(0.5)
		Ekran.ogret([["vurus", "Üç kez: kombo"], ["bopcu", "Kalkanı düşürür"]], 9.0)
	if is_instance_valid(pusu):
		pusu.baslat()


# --- Para Arısı ------------------------------------------------------------

var _paralar: Array[Node3D] = []


## Kuma gömülü dev paralar. Para Arısı bunlardan doğar.
func _paralari_kur() -> void:
	if Oyun.oldu("para1"):
		koy("para", Vector2(13, -74), Vector3(50, 80, 0), 1.0, 0.3)
		koy("para", Vector2(2, -72), Vector3(5, 10, 3), 1.0, 0.0)
		return
	for i in 13:
		var aci := i * 2.4
		var r := 1.6 + 0.62 * i
		var yer := Vector2(8 + cos(aci) * r, -68 + sin(aci) * r)
		_paralar.append(koy("para", yer, Vector3([4, 62, 18, 80, 8, 40][i % 6], i * 47, [3, 10, -8][i % 3]), 1.0, [0.0, 0.45, 0.15, 0.6, 0.0, 0.3][i % 6]))
	var alan := boss_alani("para1", "para_arisi", isaretler.para1, 17.0, _para_dogusu)
	alan.tetik = 9.0
	alan.basladi.connect(func(b: Boss) -> void:
		b.kacti.connect(_para_kacisi.bind(alan, b))
		Ekran.ogret([["etkiles", "Dökülen paraları topla, yoksa geri emer"]], 10.0))


## Paralar titrer, yuvarlanır, üst üste dizilir ve arı olur.
func _para_dogusu(b: Boss, ilk: bool) -> void:
	var k := kahraman
	var orta := b.global_position
	var fark := ((k.global_position - orta) * Vector3(1, 0, 1)).normalized()
	var yan := fark.cross(Vector3.UP)
	b.rotation.y = atan2(fark.x, fark.z)
	b.visible = false
	k.don(orta)
	for g: Node3D in _paralar:
		for c: Node in g.get_children():
			if c is StaticBody3D:
				c.queue_free()
	Sinema.kamera(k.global_position + fark * 2.4 + yan * 1.3 + Vector3.UP * 0.9, orta - Vector3.UP * 1.2, 52.0, 0.5)
	Ses.cal("para_yagmuru", orta, 2.0, 0.6)
	var ilkler := _paralar.map(func(g: Node3D) -> Transform3D: return g.global_transform)
	var t := 0.0
	var titreme := 1.5 if ilk else 0.5
	while t < titreme and not Sinema.atla:
		t += get_process_delta_time()
		for i in _paralar.size():
			var g := _paralar[i]
			var s := smoothstep(0.0, titreme, t) * 0.05
			g.rotation += Vector3(randf_range(-s, s), 0.0, randf_range(-s, s))
			if randf() < 0.12:
				Efekt.sac("kum", g.global_position, 2, Vector3.UP, 2.5, 0.8)
		Efekt.sarsinti = maxf(Efekt.sarsinti, 0.35 * t / titreme)
		await get_tree().process_frame
	Sinema.kamera(orta + fark * 9.0 + yan * 3.0 - Vector3.UP * 0.6, orta + Vector3.UP * 0.4, 50.0)
	Sinema.kamera(orta + fark * 7.4 - yan * 2.0 - Vector3.UP * 0.4, orta + Vector3.UP * 0.5, 48.0, 1.9)
	Ses.cal("para_yagmuru", orta, 5.0)
	t = 0.0
	while t < 1.9 and not Sinema.atla:
		t += get_process_delta_time()
		for i in _paralar.size():
			var u := smoothstep(0.0, 1.0, clampf((t - i * 0.05) / 1.2, 0.0, 1.0))
			var g := _paralar[i]
			var bas: Transform3D = ilkler[i]
			var aci := i * 2.4 + u * 7.0
			var kat := orta + Vector3(0, -1.3 + 0.21 * i, 0)
			var r := lerpf((bas.origin - orta).length(), 0.25 + 0.75 * sin(PI * i / 13.0), u)
			var yol := Vector3(orta.x + cos(aci) * r, lerpf(bas.origin.y, kat.y, u) + sin(PI * u) * 1.6, orta.z + sin(aci) * r)
			g.global_position = bas.origin.lerp(yol, smoothstep(0.0, 0.3, u))
			g.rotation += Vector3(6.0, 9.0, 2.0) * get_process_delta_time() * (1.2 - u)
			g.scale = Vector3.ONE * lerpf(1.0, 0.55, u)
		if randf() < 0.5:
			Efekt.sac("yildiz", orta, 2, Vector3.UP, 4.0, 1.0, 1.2, 1.2)
		await get_tree().process_frame
	for g: Node3D in _paralar:
		g.queue_free()
	_paralar.clear()
	Ekran.parla(Color(1.0, 0.85, 0.45), 0.6, 0.5)
	b.visible = true
	b.govde.ezilme = 0.6
	Efekt.sac("yildiz", orta, 40, Vector3.UP, 7.0, 1.0, 1.6, 1.0)
	Efekt.sac("kum", orta - Vector3.UP * 1.6, 30, Vector3.UP, 5.0, 0.95, 1.6, 1.5)
	b.kukre()
	Sinema.kamera(orta + fark * 5.2 + yan * 0.8 - Vector3.UP * 0.7, b, 46.0)
	Sinema.kamera(orta + fark * 4.4 + yan * 0.5 - Vector3.UP * 0.8, b, 44.0, 2.0)
	Ekran.baslik(b.bilgi.ad, b.bilgi.unvan, 1.8)
	await Sinema.bekle(1.9)


## Yarı canı kalınca Yarık'ın üstünden Karakol'a kaçar; oyunun adı görünür. Kumdan bir dost çıkar.
func _para_kacisi(alan: BossAlani, b: Boss) -> void:
	alan.bitir()
	Sinema.basla()
	var k := kahraman
	var orta := b.global_position
	k.don(orta)
	b.set_physics_process(false)
	var fark := ((k.global_position - orta) * Vector3(1, 0, 1)).normalized()
	Sinema.kamera(orta + fark * 5.0 + Vector3(0, 0.3, 0), b, 46.0)
	b.kukre()
	for i in 12:
		Ganimet.birak("para", 1, orta, 1.4)
	await Sinema.bekle(1.0)
	var hedef := Vector3(150, 24, -40)
	var ufuk := ((hedef - k.global_position) * Vector3(1, 0, 1)).normalized()
	Sinema.kamera(k.global_position - ufuk * 3.0 + ufuk.cross(Vector3.UP) * 1.0 + Vector3.UP * 1.3, b, 48.0, 0.6)
	k.don(hedef)
	Ses.cal("kanat_buyuk", orta, 0.0)
	var t := 0.0
	while t < 5.2 and not Sinema.atla:
		var dt := get_process_delta_time()
		t += dt
		if t > 0.8 and t < 0.8 + dt:
			Ekran.baslik("ARI OYUNU", "", 3.4)
		var u := t / 5.2
		var yeni := orta.lerp(hedef, u * u) + Vector3.UP * sin(PI * minf(u * 1.3, 1.0)) * 6.0
		b.govde.guncelle(dt, (yeni - b.global_position) / maxf(dt, 0.001) * 0.2)
		b.rotation.y = lerp_angle(b.rotation.y, atan2(ufuk.x, ufuk.z), 4.0 * dt)
		b.global_position = yeni
		if randf() < 0.3:
			Efekt.sac("yildiz", b.global_position, 1, Vector3.DOWN, 1.0, 0.6)
		await get_tree().process_frame
	b.queue_free()
	await _geyik_sahnesi()
	Oyun.gorev_bitir("para1")
	await Sinema.bitir()
	kendiliginden_kaydet("Kameraman")


## Para Arısı'nın kalktığı yerde sırtüstü kalmış bir geyik böceği vardır: ısıran pet.
func _geyik_sahnesi() -> void:
	if "geyik" in Oyun.petler:
		return
	var k := kahraman
	var yer := zemine(k.global_position + Vector3(-2.6, 0, -1.4))
	var bocek := model_ac("pet_geyik")
	bocek.position = yer + Vector3.UP * 0.55
	bocek.rotation = Vector3(0, 0.6, PI)
	add_child(bocek)
	var tik := create_tween().set_loops()
	tik.tween_property(bocek, "rotation:x", 0.18, 0.12)
	tik.tween_property(bocek, "rotation:x", -0.18, 0.12)
	k.don(yer)
	Sinema.kamera(yer + Vector3(-1.6, 0.9, 1.8), yer + Vector3.UP * 0.35, 40.0, 0.7)
	Ses.cal("pet_yara", yer)
	await Sinema.bekle(1.0)
	await k.yuru(yer + (k.global_position - yer).normalized() * 0.95)
	k.don(yer)
	k.beden.oynat("topla")
	await Sinema.bekle(0.25)
	tik.kill()
	Ses.cal("zipla", yer)
	var t := create_tween().set_parallel()
	t.tween_property(bocek, "rotation", Vector3(0, atan2(k.global_position.x - yer.x, k.global_position.z - yer.z), 0), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(bocek, "position", yer, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	Efekt.sac("kum", yer, 12, Vector3.UP, 2.5, 0.9)
	await Sinema.bekle(0.8)
	Ses.cal("pet", yer)
	Efekt.sac("yildiz", yer + Vector3.UP * 0.5, 14, Vector3.UP, 2.6, 0.9)
	k.beden.duygu = "mutlu"
	Oyun.pet_ver("geyik")
	var p: Dictionary = Veri.al("petler").geyik
	Ekran.baslik(p.lakap, p.aciklama, 2.8)
	Sinema.kamera(yer + Vector3(-0.6, 0.55, 1.5), yer + Vector3.UP * 0.4, 36.0, 2.4)
	await Sinema.bekle(2.8)
	bocek.queue_free()
	Pet.cagir(k)
	Ekran.ogret([["pet", "Peti çağır ya da değiştir"]], 7.0)
