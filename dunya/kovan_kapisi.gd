extends Mekan
## Bölüm 6: Dev Kovan'ın önündeki kum düzlüğü. Kameramanlar, çiçek halkı ve kahraman arı ordusuyla karşılaşır.
## Her dalgadan sonra kaşık mancınığı petek kapıya bir dev mısır atar; üçüncüsünde kapı kırılır. İlerisi -Z'dir.

const KAPI := Vector3(0, 0.55, -31.5)       ## petek kapının dibi
const KAPI_OLCEK := 1.7
const KOVAN := Vector3(0, -0.4, -81.0)
const KOVAN_OLCEK := 2.6
const KOVAN_R := 52.6                       ## kovanın yer düzeyindeki yarıçapı
const MANCINIK := Vector2(12.0, 17.0)
const FLAS := Vector2(-12.0, 16.0)
const MEYDAN := Vector2(0, -6)              ## dalgaların ortası
## Her dalga: arka arkaya gelen öbekler. Yükseklik verilen arılar kovanın önünden süzülerek iner.
const DALGALAR := [
	[[["normal", -6.0, -3.0], ["normal", 6.0, -4.0], ["igneci", 0.0, -8.0, 3.2], ["akinci", -3.0, -6.0, 2.8]],
		[["sovalye_kilic", 0.0, -9.0], ["normal", -5.0, -8.0], ["igneci", 6.0, -8.0, 3.0], ["parasutcu", 2.0, -5.0, 2.0]]],
	[[["tombul", 0.0, -9.0, 9.0], ["igneci", -8.0, -9.0, 11.0], ["igneci", 8.0, -9.0, 11.0]],
		[["sovalye_mizrak", -4.0, -9.0], ["akinci", 4.0, -9.0, 4.0], ["akinci", 7.0, -7.0, 4.0], ["parasutcu", -7.0, -5.0, 2.0]]],
	[[["muhafiz", -4.5, -10.0, 8.0], ["muhafiz", 4.5, -10.0, 8.0], ["igneci", 0.0, -9.0, 12.0]],
		[["sovalye_kilic", -6.0, -9.0], ["sovalye_mizrak", 6.0, -9.0], ["akinci", 0.0, -9.0, 5.0], ["normal", 3.0, -7.0], ["normal", -3.0, -7.0]]]]
## Savaşın iki yanında, uzakta dövüşenler: yalnızca görüntü.
const YANDAKILER := [Vector2(-39, 4), Vector2(-42, -12), Vector2(39, 0), Vector2(43, -15)]

var kapi_modeli: PetekKapisi
var mancinik: Mancinik
var flas: DevFlas
var kamp: Kamp

var _g := FastNoiseLite.new()
var _dostlar: Array[Node3D] = []            # Flasci ve Dikenci
var _yedek: Array[DostAri] = []             # kovanın önünde sıra bekleyen arılar
var _yandakiler := []                       # her biri: [Dikenci, DostAri, faz]
var _dalga: Bulusma
var _istem: Etkilesim                       # mancınığın ipi
var _zaman := 0.0


func _init() -> void:
	kimlik = "kovan_kapisi"
	_g.seed = 21
	_g.frequency = 0.05
	_g.fractal_octaves = 3


## Savaş alanı düzdür; iki yanı ve arkası kumula döner, kovanın önü alçak kalır.
func bicim(x: float, z: float) -> float:
	var r := Vector2(x / 33.0, (z - 8.0) / 46.0).length()
	var on := smoothstep(-22.0, -4.0, z)
	var y := _g.get_noise_2d(x * 2.0, z * 2.0) * 0.30 + _g.get_noise_2d(x * 0.4, z * 0.4) * lerpf(0.5, 2.6, smoothstep(0.8, 1.4, r))
	y += 8.0 * smoothstep(0.95, 1.75, r) * lerpf(0.10, 1.0, on)
	return lerpf(y, 0.55, smoothstep(9.0, 0.0, Vector2(x * 0.62, minf(0.0, z + 24.0) * 0.4 + maxf(0.0, z + 24.0)).length()))


func _kur() -> void:
	alt = -14.0
	ortam("res://dunya/ortam.tres")
	hava.volumetric_fog_density = 0.0046
	hava.volumetric_fog_albedo = Color(0.95, 0.66, 0.60)
	hava.ambient_light_color = Color(0.70, 0.54, 0.74)
	hava.ambient_light_energy = 1.2
	gunes(Vector3(-0.66, 0.42, 0.50), Color(1.0, 0.72, 0.44), 3.4, 95.0, true)
	arazi_kur(Vector2(0, -8), 74.0, bicim, load("res://malzeme/kum.tres"), 340.0)
	_kovani_kur()
	duvar(Vector3(-34.5, 0, 8), Vector3(2, 80, 100))
	duvar(Vector3(34.5, 0, 8), Vector3(2, 80, 100))
	duvar(Vector3(0, 0, 51.5), Vector3(80, 80, 2))
	giris("Baslangic", zemine(Vector2(0, 44)), 0.0)
	giris("Kovan", zemine(Vector2(0, -21)), 180.0)
	isaretle("cikis", zemine(Vector2(0, 48)))
	isaretle("kapi", zemine(MEYDAN))
	for z: float in [47.0, 32.0, 18.0, 4.0, -10.0, -24.0]:
		yol.append(zemine(Vector2(0, z)))
	_cepheyi_kur()
	_uzaklari_kur()


func _kovani_kur() -> void:
	var k := koy("kovan", Vector3.ZERO, Vector3.ZERO, KOVAN_OLCEK, 0.0, "yok")
	k.position = KOVAN
	for i in 6:          # kapının iki yanında kovanın eteği
		var a := deg_to_rad([-63.0, -43.5, -24.0, 24.0, 43.5, 63.0][i])
		duvar(KOVAN + Vector3(sin(a), 0, cos(a)) * (KOVAN_R + 0.6) + Vector3.UP * 20.0, Vector3(19.0, 60.0, 5.0), rad_to_deg(a))
	kapi_modeli = PetekKapisi.new()
	kapi_modeli.olcek = KAPI_OLCEK
	kapi_modeli.acik = Oyun.gecti("kapi")
	kapi_modeli.position = KAPI
	add_child(kapi_modeli)
	# kapı kırılınca görünen dehliz: karanlık, dibi bal rengi ışır
	var delik := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(27.0, 25.0)
	delik.mesh = q
	delik.position = KAPI + Vector3(0, 9.4, -4.2)
	var m := ShaderMaterial.new()
	m.shader = load("res://golgelendirici/oyuk.gdshader")
	m.set_shader_parameter("kor", Color(1.0, 0.56, 0.13))
	m.set_shader_parameter("guc", 2.4)
	m.set_shader_parameter("kor_yeri", Vector2(0.0, 0.12))
	delik.material_override = m
	delik.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(delik)
	duvar(KAPI + Vector3(0, 12.0, -3.2), Vector3(48.0, 40.0, 1.0))      # dehlize E ile girilir, içinden yürünüp arkasına çıkılmaz
	# içeriden sızan bal ışığı
	isik(KAPI + Vector3(0, 9.0, -5.0), Color(1.0, 0.62, 0.22), 5.0, 26.0)
	isik(KAPI + Vector3(-9.0, 5.0, 7.0), Color(1.0, 0.66, 0.30), 2.2, 13.0)
	isik(KAPI + Vector3(9.0, 5.0, 7.0), Color(1.0, 0.66, 0.30), 2.2, 13.0)
	for yan: float in [-1.0, 1.0]:
		koy("petek_sutun", Vector2(yan * 15.6, -21.0), Vector3(0, 40.0 * yan, 0), 1.25, -0.4)
		koy("petek_sutun", Vector2(yan * 19.0, -8.5), Vector3(0, 110.0 * yan, 0), 0.95, -0.4)
		for s: Array in [[13.4, -25.0, 17.4, 2.2], [21.6, -25.6, 19.6, 2.5]]:
			var n := model_ac("sancak")
			n.position = Vector3(yan * float(s[0]), float(s[2]), float(s[1]) - 2.2)
			n.scale = Vector3.ONE * float(s[3])
			n.rotation_degrees = Vector3(-9, yan * 13.0, 0)
			add_child(n)


## Bizim taraf: mancınık, dev flaş, kamp ve siperler.
func _cepheyi_kur() -> void:
	mancinik = Mancinik.new()
	mancinik.position = zemine(MANCINIK)
	mancinik.rotation.y = atan2(MANCINIK.x - KAPI.x, MANCINIK.y - KAPI.z)
	mancinik.hedef = KAPI + Vector3(0, 9.5, 1.0)
	add_child(mancinik)
	flas = DevFlas.new()
	flas.position = zemine(FLAS)
	flas.rotation.y = atan2(FLAS.x, FLAS.y + 20.0)
	add_child(flas)
	kamp = Kamp.new()
	kamp.demirci_yeri = Vector2(19.0, 26.5)
	kamp.cicek_yeri = Vector2(-17.0, 24.5)
	add_child(kamp)
	koy("tabela", Vector2(5.8, 39.5), Vector3(0, -20, 3), 1.0, -0.1, "sus")
	yazi("Kovan Kapısı", zemine(Vector2(5.8, 39.5), 1.86), -20.0)
	fotograf("Kapi", zemine(Vector2(-5.0, 37.0)), -118.0)
	# siperler: aralarından geçilir
	koy("tahta_kup_1", Vector2(-6.4, 9.0), Vector3(0, 24, 0), 0.9, -0.3)
	koy("tahta_kup_2", Vector2(-9.0, 7.4), Vector3(0, -14, 0), 0.9, -0.3)
	koy("makara_1", Vector2(6.6, 8.2), Vector3(0, 30, 0), 0.72, -0.2)
	koy("makara_3", Vector2(18.4, 7.4), Vector3(0, 10, 86), 0.9, 1.1)
	koy("dugme", Vector2(3.0, 9.4), Vector3(74, 12, 0), 1.3, 0.9)
	koy("dugme", Vector2(-3.2, 9.0), Vector3(76, -16, 0), 1.3, 0.9)
	DevKibrit.koy(self, Vector2(-17.0, 6.0), Vector3(3, 24, 0), 1.0, 0.16)
	koy("mandal", Vector2(23.0, 13.0), Vector3(4, 70, 0), 1.0, 0.18)
	koy("kalem", Vector2(-23.0, 14.0), Vector3(5, 62, 7), 0.9, 0.3)
	koy("misket_1", Vector2(8.4, 26.0), Vector3.ZERO, 0.8, -0.06)
	koy("misket_3", Vector2(9.8, 28.0), Vector3.ZERO, 0.7, -0.06)
	koy("konserve", Vector2(24.0, 32.0), Vector3(0, 40, 0), 1.1, -0.4)
	koy("semsiye", Vector2(-19.5, 33.0), Vector3(8, 0, -6), 0.9, 0.0)
	sandik("kapi_s1", zemine(Vector2(-25.0, 30.0)), 120.0)
	sandik("kapi_s2", zemine(Vector2(26.0, -9.0)), -100.0, "", {"bopcu": 3, "nektar": 2, "para": 40})
	sandik("kapi_gizli", zemine(Vector2(-29.5, -24.0)), 60.0, "", {"bopcu": 2, "nektar": 3, "para": 60}, true)
	yatak("kapi_kristal", zemine(Vector2(28.0, 22.0)), "bal_kristali", 3, "hurda_2", 0.10)


func _uzaklari_kur() -> void:
	var a := koy("vadi_agzi", Vector2(0, 58.0), Vector3(0, 180, 0), 1.0, 0.0, "yok")
	a.position.y = bicim(0, 46) - 0.6
	koy("kaya_3", Vector2(-13.0, 45.0), Vector3(0, 40, 0), 1.7, -0.6)
	koy("kaya_1", Vector2(12.0, 46.5), Vector3(0, 100, 0), 1.8, -0.5)
	koy("teneke", Vector2(-44.0, 24.0), Vector3(-8, 40, 16), 1.2, -1.4, "yok")
	koy("sulama_kabi", Vector2(47.0, 20.0), Vector3(4, -60, -8), 1.0, -2.0, "yok")
	koy("cuce", Vector2(56.0, -34.0), Vector3(-6, -60, 9), 1.0, -4.0, "yok")
	koy("cekic", Vector2(-54.0, -30.0), Vector3(66, 50, 0), 1.2, 0.4, "yok")
	koy("kok", Vector2(-31.0, 38.0), Vector3(0, 60, 0), 0.9, -0.6)
	for p: Array in [[-28.0, 20.0, 0.8], [30.0, 32.0, 0.7], [-33.0, -6.0, 0.9], [31.5, -18.0, 0.8]]:
		koy("karahindiba", Vector2(p[0], p[1]), Vector3(-6, p[0] * 9.0, 0), p[2], -0.2, "yok")


# --- olup bitenler ----------------------------------------------------------

func _basla() -> void:
	Ses.mekan_muzigi("kovan", "dovus")
	Ses.ortam("ruzgar", -16.0)
	kapi(zemine(Vector2(0, 49.0), 0.8), "Fırtına Vadisi'ne dön", "firtina_vadisi", "Arka")
	if Oyun.gecti("kapi"):
		_kapi_acik(true)
		return
	_istem = etkilesim(mancinik.global_transform * Vector3(-3.2, 0.9, -3.0), "Mancınığı ateşle", _ates, 3.0)
	_istem.acik = false
	_orduyu_diz()
	kendi_isine()


## Dostlar sıraya, arılar kovanın önüne dizilir.
func _orduyu_diz() -> void:
	var y := 0
	for d: Array in [[-4.6, 5.6, false], [5.0, 5.2, true], [10.6, 4.4, false]]:
		_dostlar.append(ekle(Flasci.ac(zemine(Vector2(d[0], d[1])), 180.0, d[2]), zemine(Vector2(d[0], d[1]))))
	for d: Array in [[-1.8, 4.6], [2.2, 5.0], [-8.4, 4.6], [7.8, 4.8]]:
		y += 1
		_dostlar.append(ekle(Dikenci.ac(zemine(Vector2(d[0], d[1])), 180.0, y % 3 + 1), zemine(Vector2(d[0], d[1]))))
	var kalan: int = [14, 9, 4][_atilan()]
	for i in kalan:
		var a := deg_to_rad(lerpf(-34.0, 34.0, float(i % 7) / 6.0))
		var sira := i / 7
		var t: Array = [["sovalye_ari", 0.95], ["ari", 0.85], ["igneci", 0.85], ["sovalye_kilic", 0.95], ["akinci", 0.85]][(i * 3) % 5]
		var b := DostAri.yeni(t[0], t[1], 0.0, "", true)
		b.ilgi = 60.0
		_yedek.append(b)
		ekle(b, KOVAN + Vector3(sin(a), 0, cos(a)) * (KOVAN_R + 3.0) + Vector3.UP * (11.0 + 4.6 * sira + 2.4 * cos(a * 5.0)))
		uzakta_gizle(b, 85.0)
	for i in YANDAKILER.size():
		var p: Vector2 = YANDAKILER[i]
		var c := Dikenci.ac(zemine(p), 0.0, i % 3 + 1)
		ekle(c, zemine(p))
		var b := DostAri.yeni("ari" if i % 2 else "akinci", 0.85, 0.0, "", true)
		b.ilgi = 0.0
		ekle(b, zemine(p, 2.0))
		_yandakiler.append([c, b, i * 1.7])
	IsciAri.sal(KOVAN + Vector3(0, 34, 10), 58.0, 26.0, 7)


func _process(dt: float) -> void:
	_zaman += dt
	for y: Array in _yandakiler:
		var c: Dikenci = y[0]
		var b: DostAri = y[1]
		if not is_instance_valid(c) or not is_instance_valid(b):
			continue
		var t: float = _zaman + y[2]
		var dal := fmod(t, 2.6)
		var r := lerpf(3.2, 1.0, smoothstep(1.7, 2.0, dal) * (1.0 - smoothstep(2.05, 2.5, dal)))
		b.global_position = c.global_position + Vector3(cos(t * 1.1) * r, 1.9 + 0.35 * sin(t * 2.0), sin(t * 1.1) * r)
		b.bakilan(c.global_position)
		c.yon = atan2(b.global_position.x - c.global_position.x, b.global_position.z - c.global_position.z)
		if dal > 1.95 and dal - dt <= 1.95:
			c.saplat()
			Efekt.sac("polen", b.global_position, 4, Vector3.UP, 3.0, 0.8)


## Kaç mısır atıldı (0..3).
func _atilan() -> int:
	var n := 0
	while n < 3 and Oyun.oldu("atis_%d" % (n + 1)):
		n += 1
	return n


## Savaşın kaldığı yerden sürer: ilk gelişte sahne, sonra sıradaki dalga ya da atış.
func kendi_isine() -> void:
	var n := _atilan()
	if n > 0:
		kapi_modeli.gocsun(0.35 * n)
	if not Oyun.oldu("sahne:kapi"):
		_dalgayi_hazirla(1)
		_gelis()
		return
	if Oyun.oldu("dalga_%d" % (n + 1)):
		_atis_zamani()
		return
	_dalgayi_hazirla(n + 1)
	await get_tree().create_timer(1.2).timeout
	_dalga_basla(n + 1)


func _dalgayi_hazirla(no: int) -> void:
	_dalga = Bulusma.new()
	_dalga.olay = "dalga_%d" % no
	_dalga.dalgalar = DALGALAR[no - 1]
	_dalga.kendiliginden = false
	_dalga.position = zemine(MEYDAN)
	add_child(_dalga)
	_dalga.bitti.connect(_dalga_bitti.bind(no))


func _dalga_basla(no: int) -> void:
	for d in _dostlar:
		d.set("savasta", true)
	isaretle("kapi", zemine(MEYDAN))
	for i in mini(5, _yedek.size()):         # sıradakiler dövüşe iner
		var b: DostAri = _yedek.pop_back()
		var t := b.create_tween()
		t.tween_property(b, "global_position", b.global_position + Vector3(0, -6, 9), 0.7).set_ease(Tween.EASE_IN)
		t.tween_callback(b.queue_free)
	_dalga.baslat()
	if no == 1:
		Ekran.ogret([["Dev flaş", "Şemsiyenin altında patlat, bütün arılar kör olsun"]], 10.0)
	else:
		Ekran.baslik("%s dalga" % ["Birinci", "İkinci", "Üçüncü"][no - 1], "Muhafızlar geliyor!" if no == 3 else "", 1.6)


func _dalga_bitti(no: int) -> void:
	for d in _dostlar:
		d.set("savasta", false)
		if d is CicekAdam:
			(d as CicekAdam).sevin()
	await get_tree().create_timer(0.8).timeout
	if not is_inside_tree():
		return
	Sinema.konus("demirci", ["Mısır kepçede! İpi çek, kapıyı sarsalım!", "Kapı çatırdıyor! Bir mısır daha!", "Son mısır bu. Nefesini tut!"][no - 1], 2.8)
	_atis_zamani()


func _atis_zamani() -> void:
	mancinik.doldur()
	_istem.acik = true
	isaretle("kapi", _istem.position)
	Ekran.ogret([["etkiles", "Mancınığın ipini çek"]], 7.0)


## Mancınık atar, kapı biraz daha göçer; üçüncüsünde kırılır.
func _ates() -> void:
	if not mancinik.hazir or Dovus.savas_var():
		return
	_istem.acik = false
	var no := _atilan() + 1
	var son := no >= 3
	Sinema.basla(false)
	var c := mancinik.global_transform
	kahraman.konum(zemine(c * Vector3(-4.2, 0, -2.4)), c * Vector3(0, 0, -6))
	kahraman.beden.oynat("cek")
	Sinema.kamera(c * Vector3(-14.5, 4.6, 6.5), c * Vector3(0, 3.8, 0.6), 50.0)
	Sinema.kamera(c * Vector3(-13.0, 4.8, 7.5), c * Vector3(0, 4.8, 0.6), 50.0, 0.8)
	mancinik.ates()
	await Sinema.bekle(0.95)
	Sinema.kamera(c * Vector3(-8.5, 4.4, 9.0), KAPI + Vector3(3.0, 15.0, 0), 56.0)
	Sinema.kamera(c * Vector3(-8.0, 5.0, 2.0), KAPI + Vector3(0, 10.0, 0), 44.0, 1.25)
	await mancinik.vardi
	Oyun.isaretle("atis_%d" % no)
	Oyun.kaydet()
	if son:
		await _kapi_kirilir()
		return
	kapi_modeli.gocsun(0.35 * no)
	await Sinema.bekle(1.0)
	mancinik.kur()
	kahraman.beden.birak()
	await Sinema.bitir(0.0)
	_dalgayi_hazirla(no + 1)
	Sinema.konus("kralice", ["Kapımı sarsan kim? Saldırın!", "Muhafızlar! O kaşığı kırın!"][no - 1], 2.4)
	await get_tree().create_timer(1.4).timeout
	if is_inside_tree():
		_dalga_basla(no + 1)


func _kapi_kirilir() -> void:
	Efekt.yavaslat(0.35, 0.5)
	kapi_modeli.kirilsin()
	isik(KAPI + Vector3(0, 8.0, -2.0), Color(1.0, 0.70, 0.30), 9.0, 34.0)
	Sinema.kamera(KAPI + Vector3(-15.0, 3.0, 25.0), KAPI + Vector3(0, 9.0, 0), 56.0)
	Sinema.kamera(KAPI + Vector3(-8.0, 2.2, 20.0), KAPI + Vector3(0, 8.0, 0), 52.0, 2.6)
	Ses.cal("odul", Vector3.INF, 0.0)
	for b in _yedek:
		b.create_tween().tween_property(b, "global_position", b.global_position + Vector3(randf_range(-30, 30), 40, -40), 3.0).set_ease(Tween.EASE_IN)
	await Sinema.bekle(2.5)
	for b in _yedek:
		b.queue_free()
	_yedek.clear()
	_kapi_acik(false)
	var k := kahraman
	k.beden.birak()
	k.konum(zemine(Vector2(-0.9, 6.4)), Vector3(1.4, 0, 6.2))
	var f: Flasci = _dostlar[0]
	f.global_position = zemine(Vector2(1.0, 6.2))
	for d in _dostlar:
		if d == f:
			f.savasta = false
			f.bakilan(Vector3(-3.0, 0, 2.6))
			f.beden.oynat("anlat")
		elif d is Flasci:
			(d as Flasci).beden.oynat("sevin")
		else:
			(d as CicekAdam).duygu = "mutlu"
			(d as CicekAdam).sevin()
	Sinema.kamera(Vector3(-2.6, 1.7, 1.2), Vector3(0.3, 1.3, 6.6), 50.0)
	Sinema.kamera(Vector3(-1.9, 1.5, 2.4), Vector3(0.3, 1.2, 6.4), 44.0, 2.8)
	await Sinema.konus("kameraman", "Kapı açıldı! Biz burayı tutarız, sen ablana koş!", 2.8)
	Oyun.gorev_bitir("kapi")
	f.beden.birak()
	f.savasta = true
	k.konum(k.global_position, KAPI)
	k.kamera.yon = 0.0
	await Sinema.bitir(0.6)
	kendiliginden_kaydet("Kovan")


## Kapı kırıldıktan sonra: yol açıktır, dostlar kapının önünde bekler.
func _kapi_acik(yeni_gelis: bool) -> void:
	isaretle("kapi", zemine(Vector2(0, -31.0)))
	kapi(zemine(Vector2(0, -32.0), 0.9), "Dev Kovan'a gir", "kovan_ici", "Baslangic", Callable(), 4.2)
	if not yeni_gelis:
		for i in _dostlar.size():
			var d := _dostlar[i]
			d.set("yuva", zemine(Vector2(lerpf(-11.0, 11.0, i / float(_dostlar.size() - 1)), -13.0 - 3.0 * absf(sin(i * 2.0)))))
			d.set("savasta", true)           # savaş bittiği için yalnızca yerlerine giderler
		return
	for y: Array in _yandakiler:
		y[1].queue_free()
	_yandakiler.clear()
	var no := 0
	for p: Vector2 in [Vector2(-9.5, -17.0), Vector2(9.0, -16.0), Vector2(-6.0, -13.0), Vector2(6.4, -12.6), Vector2(-12.6, -12.0)]:
		no += 1
		var d: Node3D = Flasci.ac(zemine(p), 0.0, no == 2) if no < 3 else Dikenci.ac(zemine(p), 0.0, no - 2)
		ekle(d, zemine(p))
		d.set("ilgi", 9.0)
		d.set("duygu", "mutlu")
	if Oyun.gecti("kralice"):                  # barıştan sonra arılar da dosttur
		IsciAri.sal(Vector3(0, 6, 0), 22.0, 9.0, 8)
		Ses.mekan_muzigi("meydan", "dovus")


## İlk geliş: dev kovan, karşı karşıya iki ordu, Kraliçe'nin sesi ve hücum.
func _gelis() -> void:
	Oyun.isaretle("sahne:kapi")
	Sinema.basla()
	Ses.ozel_muzik("kralice")
	var k := kahraman
	var yer := k.global_position
	var ece := DostAri.yeni("kralice", 2.5, 0.0, "kralice", true)
	ece.ilgi = 0.0
	ekle(ece, KAPI + Vector3(0, 27.0, 7.0))
	Sinema.kamera(yer + Vector3(-5.0, 1.0, 6.0), KAPI + Vector3(0, 30, 0), 62.0)
	Sinema.kamera(yer + Vector3(-2.6, 3.6, 1.0), KAPI + Vector3(0, 24, 0), 58.0, 4.4)
	Ekran.baslik("Kovan Kapısı", "Bölüm 6", 2.6)
	await Sinema.bekle(3.6)
	k.konum(zemine(Vector2(0.2, 2.6)), KAPI)
	k.beden.duygu = "kizgin"
	Sinema.kamera(Vector3(-18.0, 3.4, -4.6), Vector3(4.0, 2.6, -3.0), 54.0)
	Sinema.kamera(Vector3(-15.0, 2.6, -4.2), Vector3(4.0, 2.4, -2.4), 52.0, 3.4)
	await Sinema.konus("kameraman", "İşte geldi! Flaşlar dolu, dikenler sivri. Hepimiz buradayız!", 3.0)
	Sinema.kamera(KAPI + Vector3(-6.0, 20.0, 20.0), ece, 44.0)
	Sinema.kamera(KAPI + Vector3(-3.4, 23.5, 16.0), ece, 38.0, 3.0)
	ece.beden.silah = Vector3(-0.5, 0, 0)
	await Sinema.konus("kralice", "Bu bahçe benim! Kapımdan tek bir ayak bile geçemez!", 3.0)
	var yuz := k.global_position + Vector3.UP * 0.98
	Sinema.kamera(yuz + Vector3(1.5, 0.0, -2.3), yuz, 40.0)
	Sinema.kamera(yuz + Vector3(1.1, -0.05, -1.8), yuz, 38.0, 1.8)
	k.silahi_tak()
	await Sinema.konus("kahraman", "Ablamı geri ver!", 1.6)
	# hücum
	Ses.cal("kukre", KAPI + Vector3(0, 20, 6), 6.0, 0.8)
	create_tween().tween_property(ece, "global_position", KAPI + Vector3(0, 56, -20), 2.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	for d in _dostlar:
		d.set("hucum", true)
		d.set("yuva", d.global_position + Vector3(0, 0, -11.0))
	k.beden.duygu = "sakin"
	Sinema.kamera(Vector3(-3.4, 1.0, -5.0), Vector3(1.0, 1.5, 4.0), 60.0)
	Sinema.kamera(Vector3(-2.6, 1.7, -13.0), Vector3(0.8, 1.4, -2.0), 62.0, 2.1)
	_kos(k, zemine(Vector2(0.2, -5.0)))
	await Sinema.bekle(2.1)
	for d in _dostlar:
		d.set("hucum", false)
	ece.queue_free()
	Ses.ozel_muzik("")
	await Sinema.bitir(0.5)
	_dalga_basla(1)


func _kos(k: Kahraman, nokta: Vector3) -> void:
	await k.yuru(nokta, 5.0)


# --- bot -------------------------------------------------------------------

## Mancınık doluysa ipe koşar.
func bot_yap(b: Bot, k: Kahraman, dt: float) -> bool:
	if _istem == null or not _istem.acik or Dovus.savas_var() or k.durum != Kahraman.Durum.SERBEST:
		return false
	var fark := (_istem.global_position - k.global_position) * Vector3(1, 0, 1)
	if fark.length() > 1.8:
		b.git(k, _istem.global_position, dt, 0.8)
	else:
		b._bas_an("etkiles", 20)
	return true
