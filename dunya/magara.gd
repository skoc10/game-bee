extends Mekan
## Bölüm 2: devrik mangalın altından inen mağara. Kibrit, mumlar, közler ve mantarlar yolu aydınlatır.
## En dipte Kömür Arısı bekler; yenilince mağara çöker, kahraman kömür yokuşundan gazoz kapağıyla kaçar.

const DIP := Vector3(6.0, -24.0, -122.0)
const MANTAR := Color(0.20, 0.95, 0.82)
const KOR := Color(1.0, 0.42, 0.12)

var _rota: Rota
var _r := RandomNumberGenerator.new()
var _kayma: Kayma
var _kizak: Node3D


func _init() -> void:
	kimlik = "magara"
	kum = false
	_r.seed = 3


func _kur() -> void:
	ortam("res://dunya/ortam_ic.tres")
	alt = -125.0
	ic_kur("magara")
	ic_kur("magara_kayma", false)
	_rota = Rota.kur(yol)
	giris("Baslangic", Vector3(0, 0, 5.6))
	isaretle("dip", zemine(DIP))
	isaretle("cikis", zemine(Vector3(14.4, -24, -138.5)))
	_girisi_kur()
	_mantarlari_ek()
	_esyalari_sac()
	_isiklari_kur()
	_sandiklari_kur()
	_ucurumu_kur()
	_dibi_kur()


## Kabuğun duvar dibinde bir nokta: yolun s metresinde, sağda (1) ya da solda (-1), duvardan pay kadar içeride.
func kenar(s: float, taraf: float, pay := 0.7) -> Vector3:
	var yan := _rota.yan(s) * taraf
	var p := _rota.yer(s) + Vector3.UP
	var c := kabuga(p, yan)
	var n: Vector3 = c.position if not c.is_empty() else p + yan * 3.0
	return zemine(n - yan * pay - Vector3.UP)


## Ağızdan giren akşam güneşi, devrik mangaldan dökülen kömürler ve bir fotoğraf makinesi.
func _girisi_kur() -> void:
	var g := SpotLight3D.new()
	g.position = Vector3(-7.0, 13.0, 30.0)
	add_child(g)
	g.look_at(Vector3(1.0, -0.5, -4.0))
	g.light_color = Color(1.0, 0.80, 0.58)
	g.light_energy = 7.0
	g.spot_range = 60.0
	g.spot_angle = 17.0
	g.spot_attenuation = 0.35
	g.light_volumetric_fog_energy = 1.4
	g.shadow_enabled = true
	duvar(Vector3(0, 4, 10.9), Vector3(16, 12, 1))
	kapi(Vector3(0, 0.6, 9.4), "Kum Meydanı'na çık", "kum_meydani", "Magara", Callable(), 2.4)
	fotograf("Magara", zemine(Vector3(1.6, 0, -2.4)), 78.0, 0.5)
	_korlastir(koy("komur_yigini", zemine(Vector3(-6.6, 0, 3.4)), Vector3(0, 40, 0), 0.5, -0.4), 0.1)
	_korlastir(koy("komur_1", Vector3(-3.6, 0, 6.6), Vector3(0, 60, 0), 0.8, -0.1), 0.05)
	_korlastir(koy("komur_3", Vector3(4.6, 0, 7.2), Vector3(0, 200, 0), 0.9, -0.1), 0.1)
	koy("dugme", Vector3(-2.2, 0, -1.8), Vector3(6, 20, 4), 1.0, 0.05)
	koy("kibrit", Vector3(-3.2, 0, 1.2), Vector3(4, 70, 0), 0.8, 0.2)
	duvara("kok", Vector3(-1.0, 3.0, -4.0), Vector3(-0.3, 1, 0.1), 0.5, 0.5)
	duvara("kok", Vector3(2.4, 3.0, 5.0), Vector3(0.4, 1, 0.1), 0.42, 0.4)


## Karanlıkta parlayan mantarlar: yolun iki yanında, seyrek; dibe doğru azalır.
func _mantarlari_ek() -> void:
	var s := 22.0
	var taraf := 1.0
	while s < 158.0:
		var p := kenar(s, taraf, 0.75)
		var m := koy("mantar_%d" % _r.randi_range(1, 2), p, Vector3(_r.randf_range(-6, 6), _r.randf_range(0, 360), 0), _r.randf_range(0.7, 1.35), -0.06, "kabuk")
		_uzakta_gizle(m, 46.0)
		isik(p + Vector3.UP * 1.3 - _rota.yan(s) * taraf * 0.5, MANTAR, 1.5, 6.5)
		var k := duvara("mantar_%d" % _r.randi_range(1, 2), _rota.yer(s + 2.0) + Vector3.UP * _r.randf_range(1.6, 2.6), _rota.yan(s) * -taraf + Vector3.UP * 0.1, _r.randf_range(0.35, 0.6), 0.05)
		if k:
			_uzakta_gizle(k, 34.0)
		s += _r.randf_range(8.0, 12.0)
		taraf = -taraf


func _uzakta_gizle(n: Node3D, uzak: float) -> void:
	for g: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
		g.visibility_range_end = uzak
		g.visibility_range_end_margin = 4.0
		g.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF


## Çökerken mağaraya karışmış bahçe eşyaları ve tavandan sarkan kökler.
func _esyalari_sac() -> void:
	koy("para", Vector3(5.2, -2.4, -17.5), Vector3(66, 30, 10), 1.0, 0.7)
	koy("misket_2", kenar(38.0, -1.0, 1.3), Vector3(0, 40, 0), 0.7, -0.1)
	koy("raptiye", kenar(47.0, 1.0, 1.4), Vector3(150, 0, 20), 0.8, 0.45)
	koy("konserve", Vector3(12.0, -5, -40.0), Vector3(84, 30, 0), 0.8, 1.3)
	koy("makara_2", Vector3(22.6, -5, -39.0), Vector3(90, 60, 0), 0.8, 1.0)
	koy("tornavida", Vector3(-17.0, -10, -66.0), Vector3(72, 60, 0), 0.75, 1.0)
	koy("mandal", Vector3(-20.5, -10.4, -58.4), Vector3(6, 30, 10), 0.9, 0.1)
	koy("dugme", Vector3(-24.6, -11.4, -64.0), Vector3(70, 40, 0), 1.0, 0.7)
	koy("tahta_kup_1", Vector3(-22.4, -15.8, -80.6), Vector3(6, 24, -8), 0.9, -0.3)
	koy("kosteklisaat", Vector3(-35.0, -15.8, -79.0), Vector3(-20, 40, 14), 1.0, 0.4)
	koy("atac", kenar(136.0, 1.0, 1.2), Vector3(70, 40, 0), 0.9, 0.3)
	koy("ampul", Vector3(-6.4, -22.0, -110.0), Vector3(70, 20, 0), 0.8, 1.0)
	for k: Array in [[34.0, 0.4, 0.6], [52.0, -0.5, 0.7], [70.0, 0.3, 0.8], [98.0, -0.3, 0.6], [116.0, 0.4, 0.8], [140.0, -0.4, 0.6], [165.0, 0.3, 0.8]]:
		duvara("kok", _rota.yer(k[0]) + Vector3.UP * 2.2, Vector3(k[1], 1.0, k[1] * 0.4), k[2] * 0.7, 0.6)


## Kibriti tazeleyen közler ve odaları aydınlatan mumlar.
func _isiklari_kur() -> void:
	koz(kenar(30.0, -1.0, 0.9), 0.5)
	koz(kenar(84.0, 1.0, 1.0), 0.55)
	koz(kenar(118.0, -1.0, 0.9), 0.5)
	koz(kenar(158.0, 1.0, 1.2), 0.55)
	mum("mum:a", zemine(Vector3(10.4, -5, -30.6)), 0.8)
	mum("mum:b", zemine(Vector3(-2.6, -9.8, -64.4)), 0.8)
	mum("mum:c", zemine(Vector3(-26.0, -15.8, -78.6)), 0.9)
	var gorev_koz := zemine(Vector3(-14.4, -9.8, -54.6))
	koz(gorev_koz, 0.7)


## Sandıklar, kömür damarları, çatlak duvar ve yalnızca ateş böceğinin gösterdiği gizli sandık.
func _sandiklari_kur() -> void:
	sandik("magara_1", zemine(Vector3(33.0, -5, -34.4)), -40.0, "", {"bopcu": 3, "komur": 4})
	sandik("magara_2", zemine(Vector3(-33.5, -15.8, -93.6)), 30.0)
	sandik("magara_altin", zemine(Vector3(-47.0, -15.2, -84.6)), 130.0, "kibrit")
	sandik("magara_gizli", zemine(Vector3(-5.4, -9.8, -66.0)), 160.0, "", {"nektar": 2, "para": 40}, true)
	var c := CatlakDuvar.new()
	c.olay = "magara_catlak"
	c.position = zemine(Vector3(-39.6, -15.5, -89.7))
	c.rotation_degrees.y = 78.0
	c.model = "komur"
	add_child(c)
	var damarlar := [[42.0, -1.0], [58.0, 1.0], [74.0, 1.0], [104.0, 1.0], [126.0, 1.0], [147.0, -1.0]]
	for i in damarlar.size():
		var s: float = damarlar[i][0]
		var y := yatak("magara_komur_%d" % i, kenar(s, damarlar[i][1], 0.55), "komur", 3)
		y.rotation.y = _r.randf() * TAU
	yatak("magara_komur_6", zemine(Vector3(30.4, -5, -36.0)), "komur", 4, "komur_1", 0.65)


## Tünelin ortasındaki yarık: dibi kızgın kor. Çift zıplayıp süzülerek geçilir, düşen kendini kenarda bulur.
func _ucurumu_kur() -> void:
	var orta := Vector3(-10.5, -16.6, -60.0)
	for i in 40:
		var m := koy("komur_%d" % (i % 3 + 1), orta + Vector3(_r.randf_range(-3.0, 3.0), 0, lerpf(-12.0, 12.0, i / 39.0)), Vector3(0, _r.randf_range(0, 360), 0), 1.0, 0.0, "yok")
		m.scale = Vector3(1.0, 0.45, 1.0) * _r.randf_range(0.8, 1.3)
		m.position.y = orta.y - 0.15
		_korlastir(m, _r.randf_range(0.9, 1.7))
	for z: float in [-8.0, 0.0, 8.0]:
		isik(orta + Vector3(0, 2.2, z), KOR, 3.4, 9.0)
	tehlike(orta + Vector3(0, 0.6, 0), Vector3(9.0, 2.2, 30.0), true)
	var kiv := bolge(Vector3(-3.4, -9.0, -59.0), 3.2, func() -> void: Ekran.ogret([["zipla", "Havada yine zıpla, basılı tut: süzül"]], 7.0))
	kiv.name = "UcurumOgreti"


# --- dipteki oda ------------------------------------------------------------

var _parcalar: Array[Node3D] = []
var _dip_mumlari: Array[Mum] = []


func _dibi_kur() -> void:
	for a: Array in [[-14.0, -8.0, 0.9, 20], [12.5, 9.5, 0.75, 130], [3.0, 16.5, 0.7, 250], [15.0, -6.0, 0.6, 70]]:
		_korlastir(koy("komur_yigini", zemine(DIP + Vector3(a[0], 0, a[1])), Vector3(0, a[3], 0), a[2], -0.5), 0.2)
		isik(DIP + Vector3(a[0], 3.4, a[1]) * Vector3(0.9, 1, 1), KOR, 2.2, 10.0)
	for i in 3:
		var aci := i * TAU / 3.0 + 0.5
		_dip_mumlari.append(mum("", zemine(DIP + Vector3(cos(aci), 0, sin(aci)) * 11.0), 0.7))
	fotograf("Dip", zemine(Vector3(-8.0, -23.6, -111.6)), -62.0, 0.5)
	_kizak = koy("kizak", isaretler.cikis, Vector3(-7, 150, 4), 1.0, 0.12, "yok")
	if not Oyun.oldu("komur"):
		for i in 14:
			var aci := i * 2.4
			var r := 1.0 + 0.55 * i
			var m := koy("komur_%d" % (i % 3 + 1), zemine(DIP + Vector3(cos(aci) * r, 0, sin(aci) * r)), Vector3(0, i * 47, 0), 0.45 + 0.1 * (i % 3), -0.12, "yok")
			_korlastir(m, 0.15)
			_parcalar.append(m)


static func _korlastir(n: Node3D, isi: float) -> void:
	for g: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
		g.set_instance_shader_parameter("isi", isi)


# --- olup bitenler ----------------------------------------------------------

func _basla() -> void:
	Ses.mekan_muzigi("magara", "dovus")
	Ses.ortam("damla", -9.0)
	if Oyun.hedef().kimlik in ["magara_in", "mesale"] and not Oyun.oldu("sahne:magara"):
		Oyun.isaretle("sahne:magara")
		Ekran.baslik("Mağara", "Bölüm 2", 3.0)
	if Oyun.kibrit < 0.5:
		Oyun.kibrit = 0.5
	if not is_instance_valid(kahraman.mesale) and not Oyun.oldu("komur"):
		kahraman.mesaleyi_degistir()
	bulusma("magara_a", zemine(Vector3(16.0, -5, -34)), 9.5, [[["normal", -2.0, -2.0], ["normal", 3.0, 1.0], ["igneci", 1.0, -4.0, 2.6]]])
	bulusma("magara_b", zemine(Vector3(-23.0, -10.8, -63.0)), 8.0, [[["igneci", 0.0, -1.5, 2.6], ["normal", -2.0, 1.0], ["normal", 1.0, 2.0]]])
	var pusu := bulusma("magara_c", zemine(Vector3(-29.0, -15.8, -86)), 7.0, [
		[["tombul", 0.0, -3.0, 1.6], ["normal", -3.5, -1.0], ["normal", 3.5, -1.5]],
		[["tombul", -3.0, 1.0, 2.0], ["igneci", 3.0, 2.0, 3.0], ["normal", 0.0, -4.0]],
	], true)
	pusu.alan = 9.5
	pusu.basladi.connect(func() -> void: Ekran.ogret([["zipla", "Tombul çakılırken zıpla"], ["vurus", "Sersemken vur"]], 8.0))
	bulusma("magara_d", zemine(Vector3(-13.0, -20.6, -103.4)), 8.0, [[["igneci", -1.0, 0.0, 2.2], ["normal", 1.4, -0.6]]])
	var c := bolge(zemine(Vector3(-1.0, -22.6, -111.5)), 5.0, func() -> void: Oyun.gorev_bitir("magara_in"))
	c.name = "Dip"
	bolge(zemine(Vector3(-34.6, -15.8, -88.8)), 3.0, func() -> void:
		if not Oyun.oldu("magara_catlak"):
			Ekran.ogret([["bopcu", "Çatlak duvara bopçu at"]], 6.0))
	var alan := boss_alani("komur", "komur_arisi", isaretler.dip, 15.0, _komur_dogusu)
	alan.tetik = 9.5
	alan.basladi.connect(func(_b: Boss) -> void: Ekran.ogret([["etkiles", "Kibrit sönerse sıcak bir kordan yak"]], 9.0))
	alan.bitti.connect(_karanlik)
	if Oyun.oldu("komur"):
		_kizagi_ac()
		if Oyun.hedef().kimlik == "kayma":
			_cokme()


## Sönük sandığın kömürler kızarır, yuvarlanır, arı olur; ilk soluğuyla kibriti söndürür.
func _komur_dogusu(b: Boss, ilk: bool) -> void:
	var k := kahraman
	var orta := b.global_position
	var fark := ((k.global_position - orta) * Vector3(1, 0, 1)).normalized()
	var yan := fark.cross(Vector3.UP)
	b.rotation.y = atan2(fark.x, fark.z)
	b.visible = false
	k.don(orta)
	Sinema.kamera(k.global_position + fark * 2.2 + yan * 1.2 + Vector3.UP * 1.0, orta - Vector3.UP * 1.0, 52.0, 0.6)
	Ses.cal("gumbur", orta, -2.0, 0.7)
	var t := 0.0
	var isinma := 1.4 if ilk else 0.4
	while t < isinma and not Sinema.atla:
		t += get_process_delta_time()
		for g in _parcalar:
			_korlastir(g, 0.15 + 2.4 * t / isinma)
		if randf() < 0.4:
			Efekt.sac("kor", orta - Vector3.UP * 1.5, 1, Vector3.UP, 2.5, 0.8, 1.2, 3.0)
		await get_tree().process_frame
	Sinema.kamera(orta + fark * 8.4 + yan * 3.0 - Vector3.UP * 0.5, orta, 50.0)
	Sinema.kamera(orta + fark * 7.0 - yan * 1.6 - Vector3.UP * 0.4, orta + Vector3.UP * 0.3, 48.0, 1.9)
	Ses.cal("catla", orta, 2.0, 0.7)
	await BossAlani.topla_parcalari(b, _parcalar, 1.9 if ilk else 1.0, "kor", KOR)
	_parcalar.clear()
	b.kukre()
	Sinema.kamera(orta + fark * 5.0 + yan * 0.8 - Vector3.UP * 0.7, b, 46.0)
	Sinema.kamera(orta + fark * 4.3 + yan * 0.5 - Vector3.UP * 0.8, b, 44.0, 2.0)
	Ekran.baslik(b.bilgi.ad, b.bilgi.unvan, 1.8)
	await Sinema.bekle(1.9 if ilk else 0.9)


## Boss yenildi: kibrit söner, her yer kararır. Kömürlerin arasında tek bir ışık kıpırdar.
func _karanlik() -> void:
	Oyun.gorev_bitir("komur")
	Sinema.basla()
	var k := kahraman
	Sinema.kamera(k.global_position + k.yon * 2.6 + Vector3.UP * 1.3, k.global_position + Vector3.UP * 0.9, 42.0)
	await Sinema.bekle(0.5)
	k.mesaleyi_sondur(true)
	for m in _dip_mumlari:
		m.sondur()
	hava.ambient_light_energy = 0.10
	await Sinema.bekle(0.9)
	k.beden.duygu = "korku"
	await Sinema.konus("kahraman", "Kibritim söndü. Hiçbir şey göremiyorum...", 2.2)
	await _pirilti()
	Oyun.guc_dolum = 1.0
	# mağara çökmeye başlar
	Ses.cal("gumbur", k.global_position, 5.0, 0.6)
	Efekt.sars(1.0)
	_tas_yagdir(10)
	k.beden.duygu = "saskin"
	var kiz: Vector3 = _kizak.global_position
	k.don(kiz)
	_kizagi_aydinlat()
	await Sinema.bekle(0.9)
	Sinema.kamera(kiz + (k.global_position - kiz).normalized() * 5.0 + Vector3.UP * 2.0, kiz + Vector3.UP * 0.4, 46.0, 0.9)
	await Sinema.konus("kahraman", "Mağara çöküyor! Şu kapakla aşağı kayabilirim!", 2.4)
	await Sinema.bitir()
	kendiliginden_kaydet("Dip")
	_kizagi_ac()
	_cokme()


## Ateş böceği bir kömürün altında sıkışmıştır; kurtarılınca kahramanın yanında kalır.
func _pirilti() -> void:
	if "ates" in Oyun.petler:
		return
	var k := kahraman
	var yan := k.yon.cross(Vector3.UP)
	var yer := zemine(k.global_position + k.yon * 3.0 + yan * 0.8)
	var tas := koy("komur_2", yer, Vector3(0, 30, 0), 0.42, 0.10, "yok")
	_korlastir(tas, 0.0)
	var bocek := model_ac("pet_ates")
	bocek.position = yer + Vector3(0.0, 0.10, 0.45)
	add_child(bocek)
	var isik_ := isik(yer + Vector3(0, 0.5, 0.6), Color(0.80, 1.0, 0.45), 0.0, 9.0, true)
	k.don(yer)
	Sinema.kamera(yer + Vector3(1.2, 0.8, 2.0), yer + Vector3.UP * 0.3, 40.0, 0.6)
	for i in 3:
		create_tween().tween_property(isik_, "light_energy", 2.2, 0.16)
		Ses.cal("pet_yara", yer, -4.0, 1.2)
		await Sinema.bekle(0.35)
		create_tween().tween_property(isik_, "light_energy", 0.1, 0.25)
		await Sinema.bekle(0.35)
	k.beden.duygu = "saskin"
	isik_.light_energy = 1.4
	await k.yuru(yer + (k.global_position - yer).normalized() * 0.9)
	k.don(yer)
	k.beden.oynat("topla")
	await Sinema.bekle(0.3)
	var t := create_tween().set_parallel()
	t.tween_property(tas, "position", yer + Vector3(-1.4, 0.0, -0.6), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(tas, "rotation:z", 2.4, 0.5)
	Ses.cal("catla", yer, -6.0, 1.3)
	Efekt.sac("toz", yer, 8, Vector3.UP, 1.6, 0.9)
	await Sinema.bekle(0.35)
	# sevinçle etrafında uçar
	Ses.cal("pet", yer)
	create_tween().tween_property(isik_, "light_energy", 5.5, 0.5)
	create_tween().tween_property(hava, "ambient_light_energy", 0.42, 1.2)
	Sinema.kamera(k.global_position + k.yon * 2.9 + yan * 0.9 + Vector3.UP * 1.3, k.global_position + Vector3.UP * 1.15, 42.0, 0.8)
	k.beden.duygu = "mutlu"
	Oyun.pet_ver("ates")
	var p: Dictionary = Veri.al("petler").ates
	Ekran.baslik(p.lakap, p.aciklama, 2.6, true)
	var u := 0.0
	while u < 2.8 and not Sinema.atla:
		var dt := get_process_delta_time()
		u += dt
		var aci := u * 3.4
		var hedef := k.global_position + Vector3(cos(aci) * 0.95, 1.25 + 0.35 * sin(u * 2.0), sin(aci) * 0.95)
		bocek.global_position = bocek.global_position.lerp(hedef, 1.0 - exp(-6.0 * dt))
		bocek.rotation.y = -aci
		isik_.global_position = bocek.global_position + Vector3.UP * 0.1
		for kan: Node3D in bocek.find_children("kanat_*", "Node3D", true, false):
			kan.rotation.z = (0.2 + 0.7 * sin(u * 90.0)) * (1.0 if String(kan.name).ends_with("sol") else -1.0)
		if randf() < 0.5:
			Efekt.sac("zerre", bocek.global_position, 1, Vector3.DOWN, 0.6, 0.6, 0.7)
		await get_tree().process_frame
	bocek.queue_free()
	isik_.queue_free()
	tas.queue_free()
	hava.ambient_light_energy = 0.42
	Pet.cagir(k)


func _tas_yagdir(sayi: int) -> void:
	for i in sayi:
		var yer := kahraman.global_position + Vector3(randf_range(-7, 7), 7.0, randf_range(-7, 7))
		var m := model_ac("komur_%d" % randi_range(1, 3))
		add_child(m)
		m.scale = Vector3.ONE * randf_range(0.15, 0.4)
		m.position = yer
		var e: Enkaz = Mekan.ekle(Enkaz.new(), yer)
		e.kur(m.find_children("*", "MeshInstance3D", true, false)[0], Vector3(randf_range(-1, 1), -4.0, randf_range(-1, 1)))
		m.queue_free()
	Efekt.sac("toz", kahraman.global_position + Vector3.UP * 5.0, 20, Vector3.DOWN, 3.0, 0.6, 2.0, 5.0)


## Kahraman kapağa binene kadar mağara sallanır.
func _cokme() -> void:
	while is_inside_tree() and is_instance_valid(kahraman) and _kayma == null:
		await get_tree().create_timer(2.2).timeout
		if not is_inside_tree() or _kayma != null or Dovus.dur or not is_instance_valid(kahraman):
			continue
		Efekt.sars(0.6)
		Ses.cal("gumbur", kahraman.global_position, 0.0, randf_range(0.6, 0.8))
		_tas_yagdir(4)


## Çöken tavandan kapağın üstüne bir gün ışığı huzmesi düşer; kaçış yolu uzaktan görünür.
func _kizagi_aydinlat() -> void:
	if has_node("KizakIsigi"):
		return
	var g := SpotLight3D.new()
	g.name = "KizakIsigi"
	add_child(g)
	g.global_position = _kizak.global_position + Vector3(1.6, 8.5, 2.4)
	g.look_at(_kizak.global_position)
	g.light_color = Color(1.0, 0.86, 0.62)
	g.spot_range = 14.0
	g.spot_angle = 17.0
	g.spot_attenuation = 0.4
	g.light_volumetric_fog_energy = 2.2
	g.shadow_enabled = true
	g.light_energy = 0.0
	create_tween().tween_property(g, "light_energy", 9.0, 0.8)
	Efekt.sac("toz", _kizak.global_position + Vector3.UP * 3.0, 14, Vector3.DOWN, 2.0, 0.5, 1.6, 1.6)


func _kizagi_ac() -> void:
	_kizagi_aydinlat()
	var e := etkilesim(_kizak.global_position + Vector3.UP * 0.4, "Kapağa atla", _kaymaya_basla, 2.8)
	e.name = "KizakIstemi"


func _kaymaya_basla() -> void:
	if _kayma:
		return
	_kayma = Kayma.new()
	add_child(_kayma)
	_kayma.kur(Veri.al("ic_mekanlar").magara_kayma.yollar[0])
	_kayma.bitti.connect(_ciktik)
	Ses.ozel_muzik("ucus")
	Ses.cal("zipla")
	Ses.cal("gumbur", kahraman.global_position, 4.0, 0.6)
	_kayma.basla(kahraman, _kizak)


## Gün ışığına fırlar, Kum Meydanı'na düşer.
func _ciktik() -> void:
	Oyun.gorev_bitir("kayma")
	Ekran.parla(Color(1.0, 0.94, 0.82), 1.0, 1.4)
	Gecis.git("kum_meydani", "Kayma", 0.35)


## Bot kayarken engellerden kaçar.
func bot_yap(b: Bot, k: Kahraman, _dt: float) -> bool:
	if _kayma and k.durum == Kahraman.Durum.BINEK:
		_kayma.bot(b)
		return true
	return false
