extends Mekan
## Bölüm 4: köstebek tünellerine döşenmiş oyuncak tren hattı. Bahçede kaybolan her şey burada birikmiştir.
## Ampullü galeriler, Kayıp Eşya Salonu, vagon durağı; sonra vagon kovalamacası ve dipteki hurdalıkta Demir Arı.

const SALON := Vector3(-10.0, -2.6, -42.0)
const OCAK := Vector3(36.0, -7.0, -76.0)
const DURAK := Vector3(24.0, -10.4, -119.0)
const HURDALIK := Vector3(-44.0, -84.0, -216.0)
const ON := -150.0                    ## z bundan büyükse vagondan önceki bölümdeyiz
const SARI := Color(1.0, 0.74, 0.40)

var _r := RandomNumberGenerator.new()
var _vagon: Vagon
var _binek: Node3D
var _hurda_vagonu: HurdaVagonu
var _miknatis: Node3D
var _uyuyan: Kostebek
var _parcalar: Array[Node3D] = []
var _bindi := false
var _durak_duvarlari: Array[StaticBody3D] = []


func _init() -> void:
	kimlik = "maden"
	kum = false
	_r.seed = 9


func _kur() -> void:
	ortam("res://dunya/ortam_ic.tres")
	hava.background_mode = Environment.BG_COLOR      # tünellerin birleştiği yerden gök görünmesin
	hava.background_color = Color(0.012, 0.007, 0.014)
	hava.ambient_light_color = Color(0.50, 0.47, 0.74)
	hava.ambient_light_energy = 0.78
	hava.adjustment_saturation = 1.08
	hava.volumetric_fog_albedo = Color(0.84, 0.72, 0.68)
	hava.volumetric_fog_density = 0.009
	alt = -120.0
	ic_kur("maden")
	ic_kur("maden_ray", false)
	_vagon = Vagon.new()
	_vagon.name = "VagonYolu"
	add_child(_vagon)
	_vagon.kur(Veri.al("ic_mekanlar").maden_ray.yollar[0])
	giris("Baslangic", Vector3(0, 0, 5.6))
	giris("Durak", zemine(DURAK + Vector3(-2.6, 0, 3.4)), 0.0)
	giris("Hurdalik", zemine(HURDALIK + Vector3(-11.6, 0, 3.2)), -90.0)
	isaretle("giris", Vector3(0, 0, 8.4))
	isaretle("vagon", _vagon.rota.nokta(6.4, 1.9, 0.1))
	isaretle("boss", zemine(HURDALIK))
	isaretle("cikis", zemine(Vector3(-5.6, -83.6, -223.4)))
	# hurdalıktan çıkış: yığınların arasından tünelin ağzına
	yol.append_array([isaretler.boss, zemine(HURDALIK + Vector3(18.0, 0, 1.0)), isaretler.cikis])
	_galeriyi_kur()
	_salonu_kur()
	_ocagi_kur()
	_duragi_kur()
	_sandiklari_kur()
	_hurdaligi_kur()


# --- galeriler --------------------------------------------------------------

func _galeriyi_kur() -> void:
	var g := SpotLight3D.new()
	g.position = Vector3(-7.0, 13.0, 30.0)
	add_child(g)
	g.look_at(Vector3(1.0, -0.5, -3.0))
	g.light_color = Color(1.0, 0.80, 0.58)
	g.light_energy = 6.5
	g.spot_range = 60.0
	g.spot_angle = 15.0
	g.spot_attenuation = 0.35
	g.light_volumetric_fog_energy = 1.4
	g.shadow_enabled = true
	duvar(Vector3(0, 4, 10.9), Vector3(16, 12, 1))
	kapi(Vector3(0, 0.6, 9.4), "Karakol düzlüğüne çık", "karakol", "Maden", Callable(), 2.4)
	giris("Maden", zemine(Vector3(-1.1, 0, -0.4)), -6.0)          # makine duvara dönük durur; uyanan oyuncu tünele baksın
	fotograf("Maden", zemine(Vector3(-0.5, 0, 0.3)), 90.0, 0.4)
	koy("vagon", zemine(Vector3(-2.35, 0, -5.4), 0.02), Vector3(0, 12, 0))
	koy("dugme", zemine(Vector3(-2.2, 1.6, -5.2)), Vector3(60, 30, 0), 0.62, 1.55, "yok")
	koy("misket_2", zemine(Vector3(2.7, 0, 3.4)), Vector3(0, 40, 0), 0.42, -0.06)
	koy("tahta_kup_2", zemine(Vector3(-2.7, 0, 2.6)), Vector3(0, 28, 0), 0.42, -0.04)
	Raylar.dose(rota, 1.0, rota.uzunluk - 12.0)
	# destekler ve ampul dizisi yolu durağa kadar izler
	for s: float in [7.0, 19.0, 31.0, 41.5, 74.0, 84.0, 95.0, 105.0, 131.0, 143.0, 154.0]:
		_destek(s)
	var ip: Array[Vector3] = []
	var taraf := 1.0
	var s := 3.0
	while s < 172.0:
		var c := kabuga(rota.yer(s) + Vector3.UP * 1.6, (rota.yan(s) * taraf * 0.62 + Vector3.UP).normalized())
		if not c.is_empty():
			ip.append((c.position as Vector3).lerp(rota.yer(s) + Vector3.UP * 1.6, 0.06))
		taraf = -taraf
		s += 9.5
	AmpulDizisi.ger(ip, 1.0, 0.7, 1.15)
	# kopup yola saçılmış ufak tefek
	for a: Array in [["atac", 24.0, 1.0, Vector3(70, 40, 0), 0.8, 0.3], ["raptiye", 36.0, -1.0, Vector3(150, 0, 20), 0.8, 0.45], ["makara_3", 78.0, 1.0, Vector3(90, 60, 0), 0.6, 0.9, 0.55], ["para", 91.0, -1.0, Vector3(66, 30, 10), 1.0, 0.7],
			["mandal", 100.0, 1.0, Vector3(8, 70, 0), 0.7, 0.1], ["misket_3", 137.0, -1.0, Vector3(0, 40, 0), 0.6, -0.1], ["tahta_kup_1", 148.0, 1.0, Vector3(6, 24, -8), 0.7, -0.2], ["dugme", 158.0, -1.0, Vector3(70, 40, 0), 1.0, 0.7]]:
		uzakta_gizle(koy(a[0], kenar(a[1], a[2], a[6] if a.size() > 6 else 1.1), a[3], a[4], a[5]), 60.0)      # sonuncusu duvardan uzaklık: arkasına girilmesin
	for k: Array in [[14.0, 0.4, 0.5], [44.0, -0.5, 0.6], [88.0, 0.3, 0.55], [139.0, -0.3, 0.6]]:
		duvara("kok", rota.yer(k[0]) + Vector3.UP * 2.2, Vector3(k[1], 1.0, k[1] * 0.4), k[2] * 0.7, 0.6)


## Tünelin genişliğine uyan tahta destek.
func _destek(s: float) -> void:
	var p := rota.yer(s) + Vector3.UP * 2.2
	var yan := rota.yan(s)
	var a := kabuga(p, yan)
	var b := kabuga(p, -yan)
	var t := kabuga(p, Vector3.UP)
	if a.is_empty() or b.is_empty() or t.is_empty():
		return
	var en := (a.position as Vector3).distance_to(b.position)
	var orta: Vector3 = ((a.position as Vector3) + (b.position as Vector3)) * 0.5
	var d := model_ac("destek")
	add_child(d)
	malzeme_degis(d, "kibrit", "ahsap_maden")
	malzeme_degis(d, "ahsap_acik", "ahsap_maden")
	d.global_transform = Transform3D(Basis.looking_at((rota.ileri(s) * Vector3(1, 0, 1)).normalized()) * Basis.from_scale(Vector3(minf(1.35, en / 7.0), minf(1.4, ((t.position as Vector3).y - rota.yer(s).y - 0.1) / 5.0), 1.0)), Vector3(orta.x, zemine(orta - Vector3.UP * 2.0).y - 0.1, orta.z))
	sus_engeli(d, "destek", "ag")
	uzakta_gizle(d, 60.0)


# --- Kayıp Eşya Salonu ------------------------------------------------------

func _salonu_kur() -> void:
	for a: Array in [["ordek", Vector3(-20.6, -2.6, -34.6), Vector3(6, 118, -5), 0.78, -0.7], ["tahta_kup_1", Vector3(-15.4, -2.6, -51.2), Vector3(0, 24, 0), 1.0, -0.1], ["tahta_kup_2", Vector3(-17.8, -2.6, -49.8), Vector3(0, 58, 0), 0.85, -0.1],
			["tahta_kup_2", Vector3(-15.9, -2.6, -50.8), Vector3(4, 70, 0), 0.72, 2.9], ["kosteklisaat", Vector3(-22.6, -2.6, -40.4), Vector3(-18, 100, 8), 1.0, 0.5], ["makara_1", Vector3(-3.6, -2.8, -32.8), Vector3(0, 20, 0), 1.0, -0.1],
			["misket_1", Vector3(-0.8, -2.8, -35.6), Vector3(0, 80, 0), 0.85, -0.1], ["anahtar", Vector3(-21.4, -2.4, -46.6), Vector3(-58, 60, 0), 0.62, 4.4], ["kalem", Vector3(-13.0, -2.4, -31.6), Vector3(0, 200, 24), 0.8, 2.6],
			["metre", Vector3(-21.2, -2.8, -50.0), Vector3(0, 40, 0), 0.7, 0.0]]:
		koy(a[0], a[1], a[2], a[3], a[4])
	DevDugme.koy(zemine(Vector3(-9.6, -2.4, -48.6), -0.05), 20.0, 0.15)
	yigin(zemine(Vector3(-18.6, -2.7, -38.0)), 5.0, 2.6, 190)
	yigin(zemine(Vector3(-4.6, -3.0, -50.4)), 3.0, 1.5, 84)
	yansima(SALON + Vector3(0, 3.6, 0), Vector3(36.0, 14.0, 34.0), 0.0)
	isik(SALON + Vector3(-6.0, 5.2, 2.0), SARI, 4.5, 13.0, true)
	isik(SALON + Vector3(5.0, 4.6, -4.0), Color(1.0, 0.62, 0.42), 2.6, 10.0)
	# duvardan başını uzatmış uyuyan köstebek
	_uyuyan = Kostebek.new()
	_uyuyan.position = Vector3(8.4, -1.35, -43.4)
	_uyuyan.rotation.y = -PI * 0.5 + 0.06
	_uyuyan.uyuyor = true
	add_child(_uyuyan)
	Ses.dongu(_uyuyan, "horultu", 2.0, 9.0)
	for a: Array in [[3.6, -38.4, 1.1], [3.8, -48.6, 1.3], [2.4, -49.6, 0.7], [2.8, -37.4, 0.8]]:
		koy("kaya_%d" % _r.randi_range(1, 3), Vector3(a[0], -3.0, a[1]), Vector3(_r.randf_range(-12, 12), _r.randf_range(0, 360), 0), a[2], -0.3)
	duvar(Vector3(3.2, -0.6, -43.4), Vector3(8.2, 6.0, 7.6))
	koy("tabela", Vector3(-3.4, -2.9, -39.4), Vector3(0, -34, 0), 0.8, -0.1, "sus")
	yazi("Uyuyor!", zemine(Vector3(-3.4, -2.9, -39.4), 1.48), -34.0)
	isik(Vector3(2.6, 1.8, -44.6), Color(1.0, 0.74, 0.50), 2.6, 8.0)


## Para ve düğmelerden parlayan bir tepe: içi toprak kubbe, üstü sikke.
func yigin(p: Vector3, r: float, boy: float, sayi: int, olcek := 3.0) -> void:
	var kubbe := MeshInstance3D.new()
	var kure := SphereMesh.new()
	kure.radius = r * 0.96
	kure.height = boy * 1.84
	kure.radial_segments = 40
	kure.rings = 14
	kure.material = load("res://malzeme/hazine.tres")
	kubbe.mesh = kure
	kubbe.position = p
	add_child(kubbe)
	carpisma_ekle(kubbe, "yigin_%d_%d" % [int(r * 10), int(boy * 10)], "kabuk")
	# sikkeler kubbeden taşar: yalnızca kameranın çarptığı daha geniş bir kabuk, aralarına girmesini önler
	var genis := kure.duplicate() as SphereMesh
	genis.radius += 0.7
	genis.height += 1.4
	var kamera_kabugu := StaticBody3D.new()
	kamera_kabugu.collision_layer = KAMERA_KATMANI
	kamera_kabugu.collision_mask = 0
	kamera_kabugu.position = p
	var sekil := CollisionShape3D.new()
	sekil.shape = genis.create_convex_shape(true, true)
	kamera_kabugu.add_child(sekil)
	add_child(kamera_kabugu)
	var paralar: Array[Transform3D] = []
	var dugmeler: Array[Transform3D] = []
	for i in sayi:
		var u := sqrt((i + 0.5) / sayi)
		var aci := i * 2.4
		var q := Vector3(cos(aci) * r * u, boy * 0.92 * sqrt(maxf(0.0, 1.0 - u * u)), sin(aci) * r * u)
		var dik := Vector3(q.x / r / r, q.y / boy / boy, q.z / r / r).normalized()
		var x := dik.cross(Vector3.FORWARD.rotated(Vector3.UP, _r.randf() * TAU)).normalized()
		var don := Basis(x, dik, x.cross(dik)) * Basis.from_euler(Vector3(_r.randf_range(-0.5, 0.5), _r.randf() * TAU, _r.randf_range(-0.5, 0.5)))
		(dugmeler if i % 7 == 3 else paralar).append(Transform3D(don * Basis.from_scale(Vector3.ONE * _r.randf_range(0.85, 1.2) * olcek), p + q))
	for a: Array in [["esya_para", paralar], ["dugme", dugmeler]]:
		var m := model_ac(a[0])
		var don := Transform3D(Basis(Vector3.RIGHT, PI * 0.5)) if a[0] == "esya_para" else Transform3D(Basis.from_scale(Vector3.ONE * 0.22))
		var liste: Array[Transform3D] = []
		liste.assign((a[1] as Array).map(func(t: Transform3D) -> Transform3D: return t * don))
		var c := AmpulDizisi.coklu((m.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh, liste, [], 60.0 if olcek < 4.0 else 130.0)
		if a[0] == "esya_para":
			c.material_override = load("res://malzeme/sikke_hazine.tres")
		add_child(c)
		m.free()


# --- ocak ve durak ----------------------------------------------------------

## Madencilerin demir çıkardığı oda.
func _ocagi_kur() -> void:
	for a: Array in [["vagon", OCAK + Vector3(5.4, 0, 6.0), Vector3(0, 118, 0), 1.0, 0.0], ["konserve", OCAK + Vector3(-8.4, 0, 4.6), Vector3(0, 30, 0), 0.9, -0.1], ["konserve", OCAK + Vector3(-7.4, 0, 7.6), Vector3(86, 70, 0), 0.8, 1.5],
			["tahta_kup_1", OCAK + Vector3(-9.2, 0, -2.0), Vector3(0, 14, 0), 0.8, -0.1], ["tornavida", OCAK + Vector3(9.0, 0, -5.4), Vector3(-10, 0, 24), 0.55, 3.6], ["hurda_2", OCAK + Vector3(1.4, 0, 9.8), Vector3(0, 40, 0), 0.62, -0.1]]:
		koy(a[0], a[1], a[2], a[3], a[4])
	isik(OCAK + Vector3(0, 5.4, 0), SARI, 5.0, 14.0, true)
	var yerler := [[Vector3(9.6, 0, -1.4), 3], [Vector3(6.6, 0, -8.4), 4], [Vector3(-3.4, 0, -9.6), 3], [Vector3(-10.0, 0, 1.4), 4]]
	for i in yerler.size():
		yatak("maden_demir_%d" % i, zemine(OCAK + yerler[i][0]), "demir", yerler[i][1], "kaya_1", 0.62).rotation.y = i * 1.4
	for a: Array in [[99.0, 1.0], [125.0, -1.0], [146.0, -1.0], [36.0, 1.0]]:
		yatak("maden_demir_y%d" % int(a[0]), kenar(a[0], a[1], 0.6), "demir", 3, "kaya_1", 0.55)


## Vagon durağı: buz çubuğundan peronlar, asılı saat, yanan sinyal.
func _duragi_kur() -> void:
	var tahta_ := BoxMesh.new()
	tahta_.size = Vector3(0.9, 0.22, 2.7)
	tahta_.material = load("res://malzeme/ahsap_acik.tres")
	var liste: Array[Transform3D] = []
	for taraf: float in [-1.0, 1.0]:
		for i in 9:
			liste.append(Transform3D(Basis.from_euler(Vector3(0, PI * 0.5 + _r.randf_range(-0.04, 0.04), 0)), Vector3(DURAK.x + taraf * 6.5, zemine(DURAK + Vector3(taraf * 6.5, 0, -3.0 - i * 0.95)).y + 0.24, DURAK.z - 3.0 - i * 0.95)))
	add_child(AmpulDizisi.coklu(tahta_, liste))
	for taraf: float in [-1.0, 1.0]:
		var p := zemine(DURAK + Vector3(taraf * 6.5, 0, -6.8))
		duvar(p + Vector3.UP * 0.17, Vector3(2.7, 0.36, 8.7))
	var saat := koy("kosteklisaat", DURAK + Vector3(0, 0, -8.0), Vector3.ZERO, 0.72, 6.2, "yok")
	saat.rotation_degrees.x = 8.0
	koy("tabela", DURAK + Vector3(-6.6, 0, -1.4), Vector3(0, 24, 0), 0.95, -0.1, "sus")
	yazi("Hurdalık", zemine(DURAK + Vector3(-6.6, 0, -1.4), 1.77), 24.0)
	koy("teneke", DURAK + Vector3(11.2, 0, 2.2), Vector3(0, 40, 0), 0.62, -0.2)
	koy("konserve", DURAK + Vector3(8.6, 0, 5.2), Vector3(0, 80, 0), 0.7, -0.1)
	koy("makara_2", DURAK + Vector3(-11.0, 0, -2.4), Vector3(0, 10, 0), 0.8, -0.1)
	koy("cay_mumu", DURAK + Vector3(6.6, 0, -11.2), Vector3.ZERO, 0.45, 0.3, "yok")
	isik(DURAK + Vector3(6.6, 1.7, -11.2), Color(0.45, 1.0, 0.40), 3.0, 7.0)
	isik(DURAK + Vector3(0, 6.6, -2.0), SARI, 5.0, 14.0, true)
	_durak_duvarlari = [duvar(Vector3(24, -6, -137.5), Vector3(20, 14, 1)),
		duvar(Vector3(31.0, -6, -135.6), Vector3(4.0, 14, 5.0)),      # maden ile tünelin kabukları burada üst üste biner; arasına girilmesin
		duvar(Vector3(17.1, -6, -135.0), Vector3(3.6, 14, 6.0))]
	var kamp := Kamp.new()
	kamp.demirci_yeri = DURAK + Vector3(-6.0, 0, 9.0)
	kamp.cicek_yeri = null
	if not Oyun.oldu("demirci_maden"):
		kamp.selam = kamp.maden_selami
	add_child(kamp)
	_binek = model_ac("vagon")
	add_child(_binek)
	var c := _vagon.rota.cerceve(5.0)
	_binek.global_transform = Transform3D(c * Basis(Vector3.UP, PI), _vagon.rota.nokta(5.0, 0.0, 0.12))
	_durak_duvarlari.append(sus_engeli(_binek, "vagon"))


## Sandıklar, çatlak duvar ve yalnızca ateş böceğinin gösterdiği gizli sandık. En çok sandık bu bölümdedir.
func _sandiklari_kur() -> void:
	sandik("maden_1", zemine(Vector3(-44.2, -3.2, -41.6)), 105.0, "", {"bopcu": 3, "demir": 3})
	sandik("maden_2", zemine(Vector3(67.6, -7.4, -79.8)), -40.0)
	sandik("maden_3", zemine(DURAK + Vector3(-10.4, 0, 3.8)), 120.0, "", {"bopcu": 2, "nektar": 1})
	sandik("maden_4", zemine(Vector3(36.5, -9.4, -107.1)), 205.0)
	sandik("maden_altin", zemine(Vector3(58.0, -10.8, -130.0)), -35.0, "guc")
	sandik("maden_gizli", zemine(Vector3(-11.2, -2.6, -52.6)), 0.0, "", {"nektar": 2, "para": 60}, true)
	var c := CatlakDuvar.new()
	c.olay = "maden_catlak"
	c.position = zemine(Vector3(46.6, -10.6, -119.7))
	c.rotation_degrees.y = -80.0
	c.model = "kaya_1"
	add_child(c)


# --- hurdalık ----------------------------------------------------------------

func _hurdaligi_kur() -> void:
	var o := zemine(HURDALIK)
	for a: Array in [["hurda_1", 18.5, 40, 1.5], ["hurda_2", 19.0, 75, 1.6], ["hurda_1", 19.5, 110, 1.7], ["hurda_2", 18.8, 146, 1.45], ["hurda_1", 18.6, 214, 1.5], ["hurda_2", 19.4, 250, 1.7], ["hurda_1", 19.2, 286, 1.55], ["hurda_2", 18.6, 322, 1.5]]:
		var aci := deg_to_rad(a[2])
		koy(a[0], o + Vector3(cos(aci), 0, sin(aci)) * float(a[1]), Vector3(0, _r.randf_range(0, 360), 0), a[3], -0.4)
	for a: Array in [["yagdanlik", 20.0, 92, Vector3(0, 200, 0), 0.9, -0.3], ["teneke", 20.5, 128, Vector3(0, 20, 10), 1.0, -0.4], ["calarsaat", 20.0, 268, Vector3(-8, 0, 6), 0.9, -0.5], ["anahtar", 19.0, 232, Vector3(-64, 50, 0), 0.75, 6.0],
			["konserve", 17.0, 60, Vector3(86, 20, 0), 1.0, 1.9], ["balikkutusu", 17.4, 304, Vector3(0, 40, 0), 0.8, 0.1], ["cekic", 20.0, 160, Vector3(0, 40, 14), 0.62, 5.6], ["kosteklisaat", 17.6, 338, Vector3(-24, -50, 0), 0.8, 0.4]]:
		var aci := deg_to_rad(a[2])
		koy(a[0], o + Vector3(cos(aci), 0, sin(aci)) * float(a[1]), a[3], a[4], a[5])
	# ortadan geçen ray ve üstündeki ağır vagon
	var ray := Rota.kur([o + Vector3(-15.0, 0.02, 0), o + Vector3(0, 0.02, 0), o + Vector3(15.0, 0.02, 0)])
	Raylar.dose(ray, 0.0, ray.uzunluk)
	_hurda_vagonu = HurdaVagonu.new()
	_hurda_vagonu.bas = o + Vector3(-12.2, 0.14, 0)
	_hurda_vagonu.son = o + Vector3(12.2, 0.14, 0)
	add_child(_hurda_vagonu)
	# tavandan sarkan mıknatıs
	var t := kabuga(o + Vector3.UP * 3.0, Vector3.UP)
	_miknatis = model_ac("miknatis")
	_miknatis.scale = Vector3.ONE * 1.15
	_miknatis.position = Vector3(o.x, minf((t.position as Vector3).y if not t.is_empty() else o.y + 19.0, o.y + 18.6), o.z)
	_miknatis.rotation_degrees.y = 24.0
	add_child(_miknatis)
	# tepeden süzülen soğuk ışık ve kenarlardaki ampuller
	var g := SpotLight3D.new()
	add_child(g)
	g.global_position = o + Vector3(6.0, 18.0, 5.0)
	g.look_at(o + Vector3(0, 0, 0))
	g.light_color = Color(0.72, 0.86, 1.0)
	g.light_energy = 9.0
	g.spot_range = 34.0
	g.spot_angle = 40.0
	g.spot_attenuation = 0.5
	g.light_volumetric_fog_energy = 1.8
	g.shadow_enabled = true
	var ip: Array[Vector3] = []
	for i in 9:
		var aci := i * TAU / 8.0 + 0.3
		var c := kabuga(o + Vector3.UP * 5.6, Vector3(cos(aci), 0.12, sin(aci)))
		if not c.is_empty():
			ip.append((c.position as Vector3).lerp(o + Vector3.UP * 6.0, 0.05))
	AmpulDizisi.ger(ip, 1.4, 1.4, 1.5)
	yansima(o + Vector3.UP * 11.0, Vector3(54.0, 26.0, 54.0), -6.0)
	fotograf("Hurdalik", zemine(HURDALIK + Vector3(-10.0, 0, 2.8)), 13.0, 0.5)
	sandik("maden_5", zemine(HURDALIK + Vector3(2.0, 0, -11.2)), -6.0, "", {"bopcu": 3, "nektar": 2})
	if not Oyun.oldu("demir"):
		for i in 16:
			var aci := i * 2.4
			var r := 1.2 + 0.5 * i
			var ad: String = ["esya_demir", "raptiye", "esya_demir", "atac", "konserve"][i % 5]
			var m := koy(ad, zemine(o + Vector3(cos(aci) * r, 0, sin(aci) * r)), Vector3(_r.randf_range(-30, 30), i * 47, 0), {"konserve": 0.3, "raptiye": 0.8, "atac": 0.8}.get(ad, 2.2), 0.12, "yok")
			_parcalar.append(m)
	# çıkış: hurdalığın doğusundaki küçük oda
	var cik: Vector3 = isaretler.cikis
	sandik("maden_altin2", zemine(Vector3(-1.6, -83.6, -227.6)), -50.0, "hasar")
	isik(cik + Vector3(0, 3.0, 0), SARI, 3.4, 9.0)
	koy("tabela", zemine(cik + Vector3(1.2, 0, 2.8)), Vector3(0, 220, 0), 0.8, -0.1, "sus")
	yazi("Karakol", zemine(cik + Vector3(1.2, 0, 2.8), 1.48), 220.0)
	kapi(cik + Vector3.UP * 0.8, "Karakol düzlüğüne çık", "karakol", "Maden", func() -> String:
		return "" if Oyun.oldu("demir") else "Önce hurdalıktakiyle görüşmelisin", 3.0)


# --- olup bitenler ----------------------------------------------------------

func _onde() -> bool:
	return not is_instance_valid(kahraman) or kahraman.global_position.z > ON


## Vagondan önceki bölümde Karakol'un yolu girişten, dipte hurdalığın öbür ucundan gider.
func isarete(aranan: String) -> String:
	var a := super(aranan)
	return "giris" if a == "cikis" and _onde() else a


func hedef_isareti() -> String:
	var a := super()
	return "vagon" if a == "boss" and _onde() else a


func _basla() -> void:
	Ses.mekan_muzigi("maden", "dovus")
	Ses.ortam("damla", -14.0)
	if not Oyun.oldu("sahne:maden") and Gecis.giris == "Baslangic":
		Oyun.isaretle("sahne:maden")
		Ekran.baslik("Maden", "Bölüm 4", 3.0)
	bulusma("maden_a", zemine(Vector3(-6.0, -1.6, -23.0)), 8.0, [[["madenci", 0.6, -4.0, 1.4], ["normal", -1.6, -1.6]]])
	var s := bulusma("maden_b", zemine(SALON + Vector3(-1.0, 0, 0)), 9.0, [
		[["madenci", -4.0, -5.0, 1.4], ["igneci", 3.0, -6.0, 3.0], ["normal", -3.0, 3.0]],
		[["madenci", 2.0, 5.0, 1.4], ["madenci", -5.0, -2.0, 1.4], ["normal", 3.0, -5.0]],
	])
	s.alan = 11.0
	s.basladi.connect(func() -> void: Ekran.ogret([["siyril", "Matkaplı daldı mı yana kaç, duvara saplansın"]], 8.0))
	bulusma("maden_c", zemine(Vector3(13.0, -5.4, -69.0)), 8.5, [[["igneci", 3.0, -0.6, 2.4], ["normal", 0.0, 0.8], ["normal", 4.0, 1.0]]])
	var o := bulusma("maden_d", zemine(OCAK), 8.0, [
		[["sovalye_mizrak", 2.0, -4.0], ["madenci", -5.0, -2.0, 1.4], ["normal", 4.0, 2.0]],
		[["sovalye_kilic", -3.0, -4.0], ["madenci", 5.0, -2.0, 1.4], ["igneci", 0.0, 5.0, 3.2]],
	], true)
	o.alan = 9.5
	bulusma("maden_e", zemine(Vector3(40.0, -8.6, -98.0)), 8.5, [[["madenci", 0.6, -3.0, 1.4], ["tombul", -1.0, 0.0, 1.6]]])
	bulusma("maden_f", zemine(DURAK + Vector3(0, 0, 3.0)), 8.0, [[["sovalye_mizrak", -3.0, -4.0], ["madenci", 3.0, -5.0, 1.4], ["igneci", 0.0, -6.0, 3.0]]])
	if not Oyun.oldu("sahne:salon"):
		bolge(zemine(Vector3(-8.6, -2.2, -31.4)), 3.4, _salon_sahnesi)
	bolge(zemine(DURAK + Vector3(0, 0, 4.0)), 5.5, func() -> void: Oyun.gorev_bitir("maden"))
	bolge(zemine(Vector3(41.0, -10.5, -118.0)), 3.6, func() -> void:
		if not Oyun.oldu("maden_catlak"):
			Ekran.ogret([["bopcu", "Çatlak duvara bopçu at"]], 6.0))
	etkilesim(_binek.global_position + Vector3.UP * 0.8, "Vagona atla", _vagona_bin, 3.2).name = "VagonIstemi"
	var alan := boss_alani("demir", "demir_arisi", isaretler.boss, 15.5, _demir_dogusu)
	alan.tetik = 9.0
	alan.bitti.connect(_demir_bitti)


## Salona ilk giriş: kamera yığınları gezer, uyuyan köstebeği gösterir.
func _salon_sahnesi() -> void:
	Oyun.isaretle("sahne:salon")
	Sinema.basla()
	var k := kahraman
	k.don(SALON)
	k.beden.duygu = "saskin"
	Sinema.kamera(SALON + Vector3(3.0, 2.2, 8.4), Vector3(-19.0, 0.6, -38.0), 56.0, 0.0)
	Sinema.kamera(SALON + Vector3(0.6, 2.6, 5.4), Vector3(-19.0, 0.2, -44.0), 52.0, 3.0)
	await Sinema.konus("kahraman", "Vay canına! Bahçede kaybolan her şey buradaymış!", 2.8)
	Sinema.kamera(SALON + Vector3(-0.6, 2.9, 1.0), _uyuyan.burun_yeri() + Vector3.UP * 2.0, 52.0)
	Sinema.kamera(SALON + Vector3(2.2, 2.6, 0.0), _uyuyan.burun_yeri() + Vector3.UP * 2.0, 48.0, 2.6)
	await Sinema.bekle(0.6)
	await Sinema.konus("kahraman", "Şşş... Toplayan da bu galiba. Uyandırmayayım.", 2.4)
	await Sinema.bitir()


# --- vagon -------------------------------------------------------------------

func _vagona_bin() -> void:
	if _bindi or Dovus.savas_var():
		if not _bindi:
			Ekran.bildir("Önce arıları temizle", Tema.KIRMIZI)
		return
	_bindi = true
	Oyun.gorev_bitir("maden")
	get_node("VagonIstemi").queue_free()
	for d in _durak_duvarlari:      # vagon içlerinden geçerken kamera takılmasın, kahraman vagona sığsın
		d.queue_free()
	Ses.ozel_muzik("ucus")
	Ses.cal("zipla")
	Ses.cal("metal", _binek.global_position, 2.0, 0.8)
	_vagon.s = 5.0
	_vagon.bitti.connect(_vagon_uctu)
	_vagon.basla(kahraman, _binek)


## Rayın sonu: vagon oyuktan fırlar, hurdalığa çakılır. Köstebek deliğe sığmaz, bir hapşırıkla geri döner.
func _vagon_uctu() -> void:
	var k := kahraman
	var hiz := _vagon.rota.ileri(_vagon.s) * 16.0 + Vector3.UP * 3.0
	var yer := _binek.global_position
	var taban := zemine(HURDALIK).y
	Sinema.basla(false)
	Sinema.kamera(Vector3(-49.0, taban + 2.4, -224.0), _binek, 58.0)
	Ses.cal("firlat", Vector3.INF, 0.0, 0.6)
	var t := 0.0
	while yer.y > taban + 0.7 and t < 3.0:
		var dt := get_process_delta_time()
		t += dt
		hiz.y -= 15.0 * dt
		yer += hiz * dt
		_binek.global_position = yer
		_binek.rotate_object_local(Vector3.RIGHT, 0.9 * dt)
		k.global_position = _binek.global_transform * Vector3(0, 0.76 + t * 0.5, -0.15)
		await get_tree().process_frame
		if not is_inside_tree():
			return
	# çakılma
	Efekt.sars(1.0)
	Efekt.yavaslat(0.3, 0.5)
	Ses.cal("patla", yer, 0.0, 0.8)
	Ses.cal("metal", yer, 5.0, 0.6)
	Efekt.sac("duman", yer, 34, Vector3.UP, 5.0, 0.95, 2.2, 1.6)
	Efekt.sac("kivilcim", yer, 60, Vector3.UP + Vector3.RIGHT, 9.0, 0.9, 1.4, 0.8)
	_vagon._firlat(_binek, Vector3(6, 5, 0))
	k.in_()
	k.global_position = zemine(Vector3(yer.x + 1.6, taban, HURDALIK.z + 2.4), 0.05)
	k.reset_physics_interpolation()
	k.yon = Vector3.RIGHT
	k.kilitle()
	k.beden.oynat("siyril")
	k.kamera.yon = -PI * 0.5
	k.kamera.egim = -0.10
	if is_instance_valid(Pet.yaninda):
		Pet.yaninda.visible = true
	Ses.ozel_muzik("")
	Oyun.gorev_bitir("vagon")
	Oyun.mekan = kimlik
	Oyun.giris = "Hurdalik"
	Oyun.kaydet()
	await Sinema.bekle(1.0)
	if not Oyun.oldu("sahne:kostebek"):
		Oyun.isaretle("sahne:kostebek")
		await _kostebek_bakar()
	await Sinema.bitir(0.6)


func _kostebek_bakar() -> void:
	var k := kahraman
	var delik := _vagon.rota.yer(_vagon.rota.uzunluk)
	var m := Kostebek.new()
	add_child(m)
	m.isiklandir(8.0)
	m.global_position = delik + Vector3(-19.0, 1.2, 0)
	m.rotation = Vector3(0.12, PI * 0.5, 0)
	Efekt.sars(0.9)
	Ses.cal("gumbur", delik, 5.0, 0.7)
	Efekt.sac("toz", delik, 30, Vector3.RIGHT, 7.0, 0.8, 2.4, 2.0)
	m.create_tween().tween_property(m, "global_position", delik + Vector3(2.6, 0.9, 0), 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	k.don(delik)
	k.beden.duygu = "korku"
	Sinema.kamera(k.global_position + Vector3(7.0, 1.3, -4.4), delik + Vector3(0, -4.0, 0), 52.0)
	await Sinema.bekle(0.5)
	m.bagir(0.95)
	await Sinema.bekle(1.0)
	await Sinema.konus("kahraman", "Özür dilerim! Uyandırmak istememiştim!", 2.2)
	Sinema.kamera(delik + Vector3(21.0, -1.6, -5.0), m.burun_yeri() + Vector3.UP * 1.5, 44.0)
	m.hapsir()
	await Sinema.bekle(2.3)
	Ses.cal("kostebek", delik, 0.0, 1.35)
	m.create_tween().tween_property(m, "global_position", delik + Vector3(-22.0, 1.2, 0), 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	k.beden.duygu = "mutlu"
	Sinema.kamera(k.global_position + k.yon * 2.6 + Vector3.UP * 1.2, k.global_position + Vector3.UP * 0.95, 42.0)
	await Sinema.konus("kahraman", "Çok yaşa...", 1.2)
	m.queue_free()


# --- Demir Arı ---------------------------------------------------------------

## Mıknatıs uğuldar, yerdeki hurda havalanıp bir arıya dönüşür.
func _demir_dogusu(b: Boss, ilk: bool) -> void:
	b.set("vagon", _hurda_vagonu)
	b.set("miknatis", _miknatis)
	var k := kahraman
	var orta := b.global_position
	var fark := ((k.global_position - orta) * Vector3(1, 0, 1)).normalized()
	var yan := fark.cross(Vector3.UP)
	b.rotation.y = atan2(fark.x, fark.z)
	b.visible = false
	k.don(orta)
	var isik_ := isik(_miknatis.global_position + Vector3.DOWN * 11.0, Color(0.45, 0.80, 1.0), 0.0, 16.0)
	create_tween().tween_property(isik_, "light_energy", 6.0, 1.0)
	var ses := Ses.dongu(_miknatis, "miknatis", 0.0, 20.0)
	Sinema.kamera(k.global_position + fark * 2.0 + yan * 1.4 + Vector3.UP * 0.8, orta + Vector3.UP * 5.0, 58.0)
	Sinema.kamera(k.global_position + fark * 1.6 + yan * 1.0 + Vector3.UP * 0.9, orta + Vector3.UP * 1.0, 54.0, 1.5)
	await Sinema.bekle(1.4 if ilk else 0.4)
	Sinema.kamera(orta + fark * 9.0 + yan * 3.0 - Vector3.UP * 0.8, orta + Vector3.UP * 0.6, 50.0)
	Sinema.kamera(orta + fark * 7.6 - yan * 1.6 - Vector3.UP * 0.6, orta + Vector3.UP * 0.3, 48.0, 2.0)
	await BossAlani.topla_parcalari(b, _parcalar, 2.0 if ilk else 1.0, "kivilcim", Color(0.6, 0.85, 1.0))
	_parcalar.clear()
	ses.queue_free()
	Ses.cal("metal", orta, 6.0, 0.5)
	b.kukre()
	Sinema.kamera(orta + fark * 5.6 + yan * 0.9 - Vector3.UP * 0.9, b, 46.0)
	Sinema.kamera(orta + fark * 4.7 + yan * 0.5 - Vector3.UP * 0.9, b, 44.0, 2.0)
	Ekran.baslik(b.bilgi.ad, b.bilgi.unvan, 1.8)
	await Sinema.bekle(1.9 if ilk else 0.9)
	isik_.queue_free()


func _demir_bitti() -> void:
	Oyun.gorev_bitir("demir")
	kendiliginden_kaydet("Hurdalik")
	Ekran.bildir("Çıkış açıldı: Karakol", Tema.YESIL)


func bot_yap(b: Bot, k: Kahraman, _dt: float) -> bool:
	if _bindi and k.durum == Kahraman.Durum.BINEK:
		if _vagon.suruyor:
			_vagon.bot(b)
		return true
	return false
