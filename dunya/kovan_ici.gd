extends Mekan
## Bölüm 6: Dev Kovan'ın içi. Dipteki avludan sarmal petek yollarıyla ve kanat rüzgârıyla yukarı çıkılır;
## tepede, kuzeydeki kapının ardında Kraliçe'nin taht odası vardır. Açılar derecedir: 90 güney (giriş), -90 kuzey (taht).

const R := 22.0                      ## avlunun yarıçapı
const RY := 18.7                     ## sarmal yolun yarıçapı
const KAT1 := 12.0                   ## nöbetçilerin balkonu
const KAT2 := 26.0                   ## bebek odası
const KAT3 := 38.0                   ## taht kapısı
const TAHT := Vector3(0, KAT3, -47)  ## taht odasının ortası
const TAHT_R := 20.0
const HAVA_R := 3.7                  ## ortadaki hava sütunu
const TASLAR := [[115.0, 29.6], [126.5, 30.3], [138.0, 31.0], [149.0, 31.7]]      ## kırılgan petekler: açı, yükseklik
const BAL_ISIGI := Color(1.0, 0.64, 0.24)
const ARENA := TAHT + Vector3(0, 0, 3.2)     ## Kraliçe dövüşünün ortası
const ARENA_R := 13.0

var petek: Petek
var kafes: Kafes

var _kapi: PetekKapisi
var _sutun: HavaSutunu
var _alan: BossAlani
var _taslar: Array[KirilganPetek] = []
var _bot_inis := 0
var _bot_tas := -1


func _init() -> void:
	kimlik = "kovan_ici"
	kum = false


## Avlunun ortasına göre açı, uzaklık ve yükseklik.
static func nokta(aci: float, r: float, y: float) -> Vector3:
	var a := deg_to_rad(aci)
	return Vector3(cos(a) * r, y, sin(a) * r)


## Avlunun ortasına bakan yön (derece, 0 = +Z).
static func iceri(aci: float) -> float:
	return -90.0 - aci


## Duvar boyunca a0'dan a1'e tırmanan yolun noktaları; başı ve sonu yumuşar.
static func sarmal(a0: float, a1: float, y0: float, y1: float) -> Array[Vector3]:
	var n: Array[Vector3] = []
	var k := maxi(6, int(absf(a1 - a0) / 9.0))
	for i in k + 1:
		var u := float(i) / k
		n.append(nokta(lerpf(a0, a1, u), RY, lerpf(y0, y1, u - 0.10 * sin(TAU * u))))
	return n


static func _dilimde(x: float, z: float, a0: float, a1: float, r0: float, r1: float) -> bool:
	var r := Vector2(x, z).length()
	var a := rad_to_deg(atan2(z, x))
	return r > r0 and r < r1 and wrapf(a - a0, 0.0, 360.0) < a1 - a0


func _kur() -> void:
	ortam("res://dunya/ortam_ic.tres")
	hava.ambient_light_color = Color(0.80, 0.68, 0.66)
	hava.ambient_light_energy = 0.72
	hava.volumetric_fog_density = 0.009
	hava.volumetric_fog_albedo = Color(1.0, 0.80, 0.60)
	hava.volumetric_fog_length = 90.0
	gunes(Vector3(-0.30, 0.92, 0.22), Color(1.0, 0.86, 0.62), 2.3, 110.0)
	alt = -20.0
	petek = Petek.new()
	add_child(petek)
	_avluyu_or()
	_tahti_or()
	petek.bitir()
	_yolu_kur()
	_avluyu_dose()
	_bebek_odasi()
	_tahti_dose()


# --- örgü ------------------------------------------------------------------

func _avluyu_or() -> void:
	var duvar_r := func(a: float, y: float) -> float: return R + 0.4 + 0.6 * sin(y * 0.15) + 0.45 * sin(3.0 * a + y * 0.07)
	petek.duvar(Vector3.ZERO, 21, duvar_r, func(a: float, y: float) -> bool:
		var d := rad_to_deg(a)
		var guney := absf(wrapf(d - 90.0, -180.0, 180.0)) * 0.384      # metre olarak uzaklık
		var kuzey := absf(wrapf(d + 90.0, -180.0, 180.0)) * 0.384
		return (guney < 4.2 and y < 7.4) or (kuzey < 5.0 and y > KAT3 - 0.5 and y < KAT3 + 9.0))
	petek.kubbe(Vector3(0, 21 * Petek.SATIR, 0), R + 0.4, 15.0, 7.0, 16)
	petek.taban(0.0, Vector3.ZERO, R + 3.0, func(x: float, z: float) -> bool: return Vector2(x, z).length() < R + 3.4)
	petek.taban(0.0, Vector3(0, 0, R + 6.0), 6.0, func(x: float, z: float) -> bool: return absf(x) < 4.0 and z > R + 3.0 and z < R + 11.0)
	petek.tunel(Vector3(0, -0.06, R + 10.4), 10.6, 3.55)
	petek.yol(sarmal(42.0, -122.0, 0.0, KAT1), 3.0, 1)
	petek.taban(KAT1, Vector3.ZERO, R, func(x: float, z: float) -> bool: return _dilimde(x, z, -206.0, -118.0, 8.4, R + 1.5), 2)
	petek.taban(KAT2, Vector3.ZERO, R, func(x: float, z: float) -> bool: return _dilimde(x, z, -30.0, 68.0, 8.4, R + 1.5), 3)
	petek.yol(sarmal(62.0, 107.0, KAT2, 29.0), 3.0, 4)
	petek.yol(sarmal(156.0, 246.0, 32.2, KAT3), 3.0, 4)
	petek.taban(KAT3, Vector3.ZERO, R, func(x: float, z: float) -> bool: return _dilimde(x, z, -122.0, -58.0, 10.0, R + 1.5), 5)


func _tahti_or() -> void:
	petek.duvar(TAHT, 7, func(a: float, _y: float) -> float: return TAHT_R + 0.4 * sin(3.0 * a), func(a: float, y: float) -> bool:
		var guney := absf(wrapf(rad_to_deg(a) - 90.0, -180.0, 180.0)) * 0.35
		var kuzey := absf(wrapf(rad_to_deg(a) + 90.0, -180.0, 180.0)) * 0.35
		return (guney < 4.8 and y < 9.4) or (kuzey < 5.6 and y > 3.2 and y < 15.0), 24)
	petek.kubbe(TAHT + Vector3.UP * 7 * Petek.SATIR, TAHT_R, 13.0, 4.0, 40)
	petek.taban(KAT3, TAHT, TAHT_R + 3.0, func(x: float, z: float) -> bool: return Vector2(x - TAHT.x, z - TAHT.z).length() < TAHT_R + 3.0, 6)
	petek.taban(KAT3, Vector3(0, 0, -24), 7.0, func(x: float, z: float) -> bool: return absf(x) < 4.8 and z < -21.0 and z > -30.0, 6)
	petek.tunel(TAHT + Vector3(0, -0.06, TAHT_R + 5.6), 6.4, 4.3)


# --- yol, işaretler, geçitler ----------------------------------------------

func _yolu_kur() -> void:
	yol.append_array([Vector3(0, 0, 26), Vector3(0, 0, 14), nokta(48, 14, 0)])
	yol.append_array(sarmal(40.0, -126.0, 0.0, KAT1))
	yol.append_array([nokta(-150, 15, KAT1), nokta(-165, 10, KAT1), Vector3(0, KAT1 + 2.0, 0), Vector3(0, KAT2 + 2.0, 0), nokta(18, 13, KAT2)])
	yol.append_array(sarmal(56.0, 106.0, KAT2, 29.0))
	for t: Array in TASLAR:
		yol.append(nokta(t[0], RY, t[1]))
	yol.append_array(sarmal(157.0, 248.0, 32.2, KAT3))
	yol.append_array([nokta(-90, 17, KAT3), Vector3(0, KAT3, -26), TAHT + Vector3(0, 0, 6)])
	giris("Baslangic", Vector3(0, 0, 24))
	giris("Taht", nokta(-90, 14.6, KAT3))
	isaretle("cikis", Vector3(0, 0, 26))
	isaretle("taht", TAHT + Vector3(0, 0, 5))
	isaretle("bebek", nokta(18, 13, KAT2))
	kapi(Vector3(0, 0.8, 29.0), "Kovandan çık", "kovan_kapisi", "Kovan")
	kapi(nokta(-66, 19.4, KAT3 + 0.8), "Kovanın girişine in", "kovan_ici", "Baslangic", Callable(), 2.6)
	if Oyun.gecti("kralice"):
		kapi(ARENA + Vector3(0, 0.8, 4.0), "Bahçeye dön", "kum_meydani", "Final", Callable(), 3.4)
	var g := PetekKapisi.new()      # giriş: kanatları kırılmıştır
	g.olcek = 0.64
	g.acik = true
	g.position = Vector3(0, 0, R + 0.5)
	add_child(g)
	_aydinlik(Vector3(0, 3.6, R + 11.0))
	duvar(Vector3(0, 6.0, R + 9.2), Vector3(14.0, 20.0, 1.0))      # kırık kapıdan E ile çıkılır; ardındaki boşluğa yürünmesin
	_kapi = PetekKapisi.new()
	_kapi.olcek = 0.80
	_kapi.acik = Oyun.oldu("kovan_d")
	_kapi.position = Vector3(0, KAT3, -R - 0.6)
	add_child(_kapi)
	# yelpazeci arılar havayı yukarı üfler
	_sutun = HavaSutunu.koy(Vector3(0, KAT1 - 3.0, 0), HAVA_R, KAT2 - KAT1 + 9.0)
	for i in 5:
		var a := i * 72.0
		_yelpazeci(nokta(a, HAVA_R + 0.5, KAT1 - 3.4), a)
	for t: Array in TASLAR:
		_taslar.append(KirilganPetek.koy(nokta(t[0], RY + 0.6, t[1]), deg_to_rad(iceri(t[0]))))
	for i in 3:
		Damlalik.koy(_yol_ustu(172.0 + 20.0 * i), i / 3.0)


## Dışarının ışığı: tünelin ucunu dolduran parlak bir yüz.
func _aydinlik(yer: Vector3) -> void:
	_arka_isik(yer, Vector2(9, 9), Color(1.0, 0.80, 0.62) * 1.7).rotation.y = PI
	isik(yer + Vector3(0, 0, -2.0), Color(1.0, 0.82, 0.62), 5.0, 13.0)


## Bir açıklığın ardını dolduran, kendi ışığıyla görünen düz yüz.
func _arka_isik(yer: Vector3, boy: Vector2, renk: Color) -> MeshInstance3D:
	var p := QuadMesh.new()
	p.size = boy
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = renk
	var g := MeshInstance3D.new()
	g.mesh = p
	g.material_override = m
	g.position = yer
	add_child(g)
	return g


## Üst yolun verilen açıdaki yeri.
func _yol_ustu(aci: float) -> Vector3:
	return zemine(nokta(aci, RY, lerpf(32.2, KAT3, (aci - 156.0) / 90.0) + 1.0))


func _yelpazeci(yer: Vector3, aci: float) -> void:
	var y := Yelpazeci.new()
	y.position = yer
	y.rotation_degrees = Vector3(0, iceri(aci), 0)
	add_child(y)


# --- süsler ----------------------------------------------------------------

func _avluyu_dose() -> void:
	for i in 3:
		koy("petek_sutun", nokta(-192.0 + 30.0 * i, 9.6, 0), Vector3(0, 70 * i, 0), 1.0, -0.05)
	koy("petek_sutun", nokta(-22, 13.4, 0), Vector3(0, 40, 0), 1.34, -0.05)
	koy("petek_sutun", nokta(150, 19.0, 0), Vector3(0, 120, 0), 1.1, -0.05)
	# kutudan yağmalananlar bir köşede yığılı
	var y := nokta(118, 16.4, 0)
	koy("makara_1", y, Vector3(0, 20, 0), 0.8)
	koy("makara_2", y + Vector3(2.6, 0, 1.0), Vector3(90, 50, 0), 0.7, 0.95)
	koy("makara_3", y + Vector3(-2.2, 0, -0.6), Vector3(0, 80, 0), 0.62)
	koy("dugme", y + Vector3(0.6, 0, -2.2), Vector3(70, 20, 0), 1.0, 0.72)
	koy("dugme", y + Vector3(1.8, 0, -1.9), Vector3(8, 60, 0), 0.8, 0.05)
	koy("raptiye", y + Vector3(-1.0, 0, -2.6), Vector3(150, 0, 20), 0.8, 0.45)
	bolge(y + Vector3.UP, 5.5, func() -> void: Ekran.bildir("Dikiş kutumuzdan çaldıkları makaralar!", Tema.KREM))
	sandik("kovan_1", nokta(158, 14.6, 0), iceri(158))
	sandik("kovan_2", nokta(-193, 17.2, KAT1), iceri(-193), "", {"bopcu": 3, "nektar": 1, "para": 45})
	# damlalıklardan önce, boşlukta tek başına duran bir petekte
	petek_ada(nokta(134, 11.0, 30.4), iceri(134))
	sandik("kovan_3", nokta(134, 11.0, 30.4), iceri(134) + 180.0)
	petek_ada(nokta(-32, 12.6, 8.4), iceri(-32))
	sandik("kovan_gizli", nokta(-32, 12.6, 8.4) + Vector3(-0.6, 0, 0), iceri(-32) + 168.0, "", {"nektar": 2, "bopcu": 2, "para": 60}, true)
	yatak("kovan_kristal_1", nokta(196, 20.4, 0), "bal_kristali", 4, "esya_bal_kristali", 1.7)
	yatak("kovan_kristal_2", nokta(-186, 20.6, KAT1), "bal_kristali", 4, "esya_bal_kristali", 1.7)
	yatak("kovan_kristal_3", nokta(-24, 19.6, KAT2), "bal_kristali", 4, "esya_bal_kristali", 1.7)
	for p: Array in [[-150, 9.4, KAT1], [-178, 9.0, KAT1], [-196, 14.0, KAT1], [-128, 12.0, KAT1], [-14, 9.4, KAT2], [22, 9.0, KAT2], [48, 10.0, KAT2], [-108, 11.0, KAT3], [-74, 11.0, KAT3], [80, 16.4, 27.2], [180, 16.6, 33.2], [222, 16.6, 36.0]]:
		_sarkit(nokta(p[0], p[1], p[2] - 0.6), randf_range(0.42, 0.85))
	for p: Array in [[90, 12.0, 0.0, 9.0], [10, 15.0, 0.0, 5.0], [-80, 12.0, 0.0, 9.0], [180, 13.0, 0.0, 8.0], [-140, 12.0, KAT1, 6.0], [-184, 14.0, KAT1, 6.0], [-60, 17.4, 5.0, 6.0], [4, 15.0, KAT2, 6.0], [50, 15.0, KAT2, 6.0], [92, 17.0, 28.0, 6.0], [200, 17.0, 34.6, 6.0], [238, 17.0, 37.6, 6.0], [-106, 17.0, KAT3, 6.6], [-74, 17.0, KAT3, 6.6]]:
		_fener(nokta(p[0], p[1], p[2] + p[3]), 1.0)
	for a: float in [-106.0, -74.0]:
		_sancak(nokta(a, R - 0.7, KAT3 + 9.4), iceri(a), 1.0)
	for a: float in [64.0, 116.0]:
		_sancak(nokta(a, R - 0.8, 10.0), iceri(a), 1.1)
	IsciAri.sal(Vector3(0, 6, 0), 10.0, 26.0, 9)
	fotograf("Avlu", Vector3(-4.6, 0, 12.4), -118.0, 0.5)
	var s := SpotLight3D.new()      # tepedeki açıklıktan inen mor gök ışığı
	s.position = Vector3(0, 60, 0)
	s.rotation_degrees.x = -90.0
	s.light_color = Color(0.62, 0.52, 1.0)
	s.light_energy = 6.0
	s.spot_range = 74.0
	s.spot_angle = 26.0
	s.spot_attenuation = 0.4
	s.light_volumetric_fog_energy = 0.4
	add_child(s)


## Boşlukta duran tek petek; altından bal damlar.
func petek_ada(yer: Vector3, yon: float) -> void:
	var m := koy("basamak_2", yer, Vector3(0, yon, 0), 0.86, 0.0, "yok")
	m.position = yer
	var g := StaticBody3D.new()
	var s := CollisionShape3D.new()
	var k := CylinderShape3D.new()
	k.radius = 2.05
	k.height = 0.6
	s.shape = k
	s.position.y = -0.3
	g.add_child(s)
	add_child(g)
	g.position = yer


func _sarkit(yer: Vector3, olcek: float) -> void:
	var m := model_ac("bal_sarkit")
	m.position = yer
	m.rotation.y = randf() * TAU
	m.scale = Vector3.ONE * olcek
	add_child(m)


## Tavandan sarkan bal feneri ve ışığı. yer, asıldığı noktadır.
func _fener(yer: Vector3, olcek: float) -> void:
	var m := model_ac("bal_fener")
	m.position = yer
	m.scale = Vector3.ONE * olcek
	add_child(m)
	isik(yer - Vector3.UP * 2.3 * olcek, BAL_ISIGI, 3.2, 12.0).light_specular = 0.3


func _sancak(yer: Vector3, yon: float, olcek: float) -> void:
	var m := model_ac("sancak")
	m.position = yer
	m.rotation_degrees.y = yon
	m.scale = Vector3.ONE * olcek
	add_child(m)


## Gözlerde uyuyan larvalar. Burada dövüşülmez.
func _bebek_odasi() -> void:
	for p: Array in [[-24, 0.0], [-12, 2.3], [0, 0.0], [11, 2.3], [23, 0.0], [34, 2.3], [46, 0.0], [57, 2.3], [5, 4.5], [29, 4.5]]:
		var goz := model_ac("goz_bos")
		var yer := nokta(p[0], R - 0.5, KAT2 + 1.7 + float(p[1]))
		goz.position = yer
		goz.rotation_degrees.y = iceri(p[0])
		goz.scale = Vector3(1.12, 1.12, 0.8)
		add_child(goz)
		var l := Larva.new()
		add_child(l)
		l.position = nokta(p[0], R - 0.35, KAT2 + 0.75 + float(p[1]))
		l.rotation_degrees.y = iceri(p[0])
	sandik("kovan_altin", nokta(2, 17.4, KAT2), iceri(2), "can2")
	fotograf("Bebek", nokta(38, 12.6, KAT2), -40.0, 0.5)
	bolge(nokta(16, 13, KAT2 + 1.0), 5.0, _bebekler)


func _tahti_dose() -> void:
	malzeme_degis(koy("taht", TAHT + Vector3(0, 0, -14.4), Vector3.ZERO, 1.0, -0.02), "balmumu", "balmumu_koyu")
	var v := model_ac("vitray")
	v.position = TAHT + Vector3(0, 9.4, -TAHT_R + 0.5)
	v.scale = Vector3.ONE * 0.68
	add_child(v)
	_arka_isik(TAHT + Vector3(0, 9.2, -TAHT_R - 1.4), Vector2(19, 17), Color(1.0, 0.46, 0.12) * 0.9)
	isik(TAHT + Vector3(0, 9.0, -15.5), Color(1.0, 0.70, 0.26), 9.0, 26.0).light_volumetric_fog_energy = 1.6
	for a: float in [-150.0, -30.0, 30.0, 150.0, -178.0, -2.0]:
		var p := TAHT + nokta(a, 17.4, 0.0)
		koy("petek_sutun", p, Vector3(0, a, 0), 1.32, -0.05)
	for a: float in [-125.0, -55.0, 0.0, 180.0, 55.0, 125.0]:
		_fener(TAHT + nokta(a, 13.0, 11.0), 1.25)
	for a: float in [-118.0, -62.0, 118.0, 62.0]:
		_sancak(TAHT + nokta(a, TAHT_R - 0.9, 13.4), iceri(a), 1.3)
	if not Oyun.gecti("kralice"):
		kafes = Kafes.new()
		kafes.position = TAHT + Vector3(8.6, 5.4, -9.4)
		kafes.ip_boyu = 14.0
		add_child(kafes)


# --- olup bitenler ----------------------------------------------------------

func _basla() -> void:
	Ses.mekan_muzigi("kovan", "dovus")
	Ses.ortam("ugultu", -15.0)
	bulusma("kovan_a", Vector3(0, 0, -2), 12.5, [
		[["normal", -4.0, -2.0], ["igneci", 0.0, -6.0, 3.2], ["normal", 4.0, -2.0]],
		[["tombul", 0.0, -5.0], ["sovalye_kilic", -5.0, 0.0], ["igneci", 5.0, -4.0, 3.2]]])
	bulusma("kovan_b", nokta(-162, 15.2, KAT1), 6.6, [
		[["sovalye_mizrak", -2.0, -2.0], ["sovalye_kilic", 2.0, 2.0]],
		[["muhafiz", 0.0, 0.0], ["normal", -3.0, 3.0], ["normal", 3.0, -3.0]]], true)
	bulusma("kovan_c", nokta(196, 14.0, 34.6), 11.0, [
		[["igneci", -2.0, -3.0, 2.2], ["igneci", -2.0, 4.0, 2.2], ["normal", 2.0, 0.0, 2.0], ["parasutcu", 0.0, 2.0, 3.4]]])
	if not Oyun.oldu("kovan_d"):
		var d := bulusma("kovan_d", nokta(-90, 15.4, KAT3), 6.4, [
			[["muhafiz", -3.0, -1.5], ["muhafiz", 3.0, -1.5]],
			[["igneci", -4.0, 1.0, 3.0], ["igneci", 4.0, 1.0, 3.0], ["sovalye_mizrak", 0.0, -2.0]]], true)
		d.alan = 6.8
		d.bitti.connect(_kapi_acilir)
	fotograf("Taht", nokta(-112, 15.0, KAT3), 200.0, 0.5)
	bolge(TAHT + Vector3(0, 1, 15.5), 4.0, _odaya_girildi)
	if not Oyun.gecti("kralice"):
		_alan = boss_alani("kralice_boss", "kralice", ARENA, ARENA_R, _boss_sahnesi)
		_alan.tetik = 9.4
		_alan.muzik = "kralice"
		_alan.getir()
		var b := _alan.boss as Kralice
		b.taht = TAHT + Vector3(0, 4.6, -11.0)
		b.global_position = b.taht
		b.rotation.y = 0.0
		b.kafes = kafes
		b.yoruldu.connect(_baris)
	if not Oyun.oldu("sahne:kovan"):
		_gelis()


## Kovan ilk kez içeriden görünür; ablanın sesi tepeden gelir.
func _gelis() -> void:
	Oyun.isaretle("sahne:kovan")
	Sinema.basla()
	var k := kahraman
	var yer := k.global_position
	Sinema.kamera(Vector3(-6, 41, 9), Vector3(2, 20, -6), 72.0)
	Sinema.kamera(Vector3(-4, 14, 13), Vector3(3, 12, -8), 66.0, 6.0)
	Ekran.baslik("Dev Kovan", "Bölüm 6", 2.8)
	await Sinema.bekle(4.6)
	Sinema.kamera(yer + Vector3(-1.5, 1.1, -3.2), yer + Vector3.UP * 1.0, 42.0)
	Sinema.kamera(yer + Vector3(-1.1, 1.0, -2.6), yer + Vector3.UP * 1.05, 40.0, 5.0)
	k.beden.duygu = "saskin"
	await Sinema.konus("kahraman", "Koca bir şehir bu... Petekten bir şehir!", 2.3)
	await Sinema.konus("prenses", "Kardeşim? Buradayım! En tepede!", 2.4)
	k.beden.duygu = "kizgin"
	Sinema.kamera(yer + Vector3(1.4, 0.6, 3.0), Vector3(0, 30, -12), 60.0)
	Sinema.kamera(yer + Vector3(1.1, 0.7, 2.5), Vector3(0, 40, -14), 56.0, 2.6)
	await Sinema.konus("kahraman", "Dayan abla! Geliyorum!", 2.0)
	k.beden.duygu = "sakin"
	await Sinema.bitir()


func _bebekler() -> void:
	if Oyun.oldu("sahne:bebek"):
		return
	Oyun.isaretle("sahne:bebek")
	Sinema.basla()
	var k := kahraman
	k.don(nokta(11, R, KAT2))
	Sinema.kamera(nokta(16, 14.0, KAT2 + 2.4), nokta(11, R, KAT2 + 3.6), 56.0)
	Sinema.kamera(nokta(12, 16.4, KAT2 + 2.6), nokta(11, R, KAT2 + 3.4), 44.0, 4.4)
	await Sinema.bekle(1.2)
	await Sinema.konus("kahraman", "Şşt... Bebek arılar uyuyor.", 2.0)
	await Sinema.konus("kahraman", "Benim derdim sizinle değil, Kraliçe'yle.", 2.2)
	await Sinema.bitir()


func _kapi_acilir() -> void:
	Sinema.basla()
	var yer := _kapi.global_position + Vector3.UP * 4.0
	Sinema.kamera(yer + Vector3(3.0, -1.6, 11.5), yer, 56.0)
	Sinema.kamera(yer + Vector3(1.0, -1.8, 9.0), yer + Vector3(0, 0, -6), 50.0, 3.0)
	await Sinema.bekle(0.4)
	_kapi.ac(1.8)
	Ekran.baslik("Taht Odası", "Kapısı açıldı", 1.6, true)
	await Sinema.bekle(2.4)
	await Sinema.bitir()


func _odaya_girildi() -> void:
	if Oyun.gecti("kovan") or not Oyun.gecti("kapi"):
		return
	Oyun.gorev_bitir("kovan")
	kendiliginden_kaydet("Taht")


# --- Kraliçe ---------------------------------------------------------------

func _boss_sahnesi(b: Boss, ilk: bool) -> void:
	_kapi.kapat()
	var k := kahraman
	b.rotation.y = 0.0
	if not ilk:
		k.don(b.global_position)
		Sinema.kamera(TAHT + Vector3(3.4, 3.4, 2.0), b, 54.0)
		Sinema.kamera(TAHT + Vector3(2.2, 3.6, -1.0), b, 48.0, 1.4)
		await Sinema.bekle(0.3)
		b.kukre()
		Ekran.baslik(b.bilgi.ad, b.bilgi.unvan, 1.0)
		await Sinema.bekle(1.0)
		return
	k.konum(TAHT + Vector3(0, 0, 13.0), TAHT)
	k.yuru(TAHT + Vector3(0, 0, 9.4), 2.2)
	Sinema.kamera(TAHT + Vector3(-3.0, 1.7, 17.6), TAHT + Vector3(0.4, 5.0, -8), 56.0)
	Sinema.kamera(TAHT + Vector3(-1.8, 2.0, 14.0), TAHT + Vector3(0.8, 4.8, -10), 50.0, 4.0)
	await Sinema.bekle(2.7)
	var a := kafes.abla
	a.beden.duygu = "mutlu"
	var yuz := a.global_position + Vector3.UP * 1.0
	var on := ((k.global_position - yuz) * Vector3(1, 0, 1)).normalized()
	Sinema.kamera(yuz + on * 4.0 + on.cross(Vector3.UP) * 0.9 - Vector3.UP * 0.5, yuz, 38.0)
	Sinema.kamera(yuz + on * 3.2 + on.cross(Vector3.UP) * 0.7 - Vector3.UP * 0.4, yuz, 36.0, 2.4)
	kafes.salla(0.10)
	await Sinema.konus("prenses", "Kardeşim! Geleceğini biliyordum!", 2.3)
	k.global_position = zemine(TAHT + Vector3(0, 1, 9.4))
	k.don(b.global_position)
	k.beden.duygu = "kizgin"
	var g := k.global_position
	Sinema.kamera(g + Vector3(0.9, 1.0, -2.5), g + Vector3.UP * 1.02, 38.0)
	await Sinema.konus("kahraman", "Ablamı bırak, Kraliçe!", 1.6)
	Sinema.kamera(b.global_position + Vector3(2.6, -1.9, 6.2), b.global_position + Vector3(0, 0.3, 0), 46.0)
	Sinema.kamera(b.global_position + Vector3(1.4, -1.7, 4.9), b.global_position + Vector3(0, 0.5, 0), 42.0, 7.0)
	await Sinema.konus("kralice", "Demek o minik kanatlı sensin.", 2.0)
	await Sinema.konus("kralice", "Paramı, ateşimi, demirimi, balımı... Hepsini elimden aldın.", 3.2)
	Sinema.kamera(g + Vector3(-0.8, 0.95, -2.3), g + Vector3.UP * 1.02, 38.0)
	await Sinema.konus("kahraman", "Sen de bahçemizin çiçeklerini aldın!", 2.0)
	Sinema.kamera(b.global_position + Vector3(-1.2, -1.4, 5.6), b.global_position + Vector3(0, 0.4, 0), 46.0)
	Sinema.kamera(b.global_position + Vector3(-0.6, -1.6, 6.8), b.global_position, 52.0, 2.6)
	b.govde.silah = Vector3(0, 0.9, 0.2)
	await Sinema.konus("kralice", "Son çiçekler benim! Muhafızlar!", 1.7)
	b.kukre()
	b.govde.silah = Vector3.ZERO
	Ekran.baslik(b.bilgi.ad, b.bilgi.unvan, 1.8)
	await Sinema.bekle(1.7)
	k.beden.duygu = "sakin"


## Dövüşten sonra: abla çiçeği uzatır, Kraliçe özür diler, Kameraman son kareyi çeker. Sahneyi Kraliçe açmıştır.
func _baris() -> void:
	var b := _alan.boss
	var k := kahraman
	Ses.ozel_muzik("son")
	if not kafes.dustu:
		await kafes.dus()
	var a := kafes.abla as Abla
	a.rahatla()
	a.ilgi = 0.0
	Ekran.parla(Color(1.0, 0.95, 0.85), 0.9, 0.9)
	# herkes yerini alır
	var orta := zemine(ARENA + Vector3(0, 1, -1.0))
	b.global_position = orta + Vector3.UP * 0.62
	b.rotation.y = 0.0
	k.konum(orta + Vector3(-1.15, 0, 3.0), orta)
	k.don(orta)
	a.global_position = orta + Vector3(1.15, 0, 3.4)
	a.beden.duygu = "sakin"
	a.bakilan(orta)
	k.beden.duygu = "sakin"
	k.beden.bak = b
	a.beden.bak = b
	if is_instance_valid(Pet.yaninda):       # kareye girip ayak altında dolaşmasın
		Pet.yaninda.queue_free()
	var yuz := orta + Vector3.UP * 0.62
	Sinema.kamera(yuz + Vector3(-2.7, 0.55, -0.9), orta + Vector3(0.1, 0.75, 2.2), 52.0)
	Sinema.kamera(yuz + Vector3(-2.3, 0.50, -0.6), orta + Vector3(0.1, 0.80, 2.3), 48.0, 3.0)
	a.yuru(orta + Vector3(0.45, 0, 1.75), 1.6)
	await Sinema.bekle(0.5)
	await Sinema.konus("prenses", "Dur kardeşim. Bak... Yalnızca yorulmuş.", 2.4)
	for yan: String in ["sag", "sol"]:       # kılıçlar kınına girer
		k.beden.tak(yan, null)
		k.beden.bicak_goster(yan, false)
	Sinema.kamera(yuz + Vector3(-0.95, 0.05, 2.1), yuz + Vector3(0, 0.05, 0), 34.0)
	Sinema.kamera(yuz + Vector3(-0.75, 0.05, 1.75), yuz + Vector3(0, 0.05, 0), 32.0, 6.0)
	b.govde.bas = Vector3(0.5, 0, 0)
	await Sinema.konus("kralice", "Çiçekler bir bir soldu. Kovanım aç kalır diye korktum.", 3.0)
	await Sinema.konus("kralice", "Hepsini toplarsam yeter sandım.", 2.2)
	# abla elindeki çiçeği uzatır
	a.global_position = orta + Vector3(0.45, 0, 1.75)
	a.bakilan(orta)
	var cicek := Node3D.new()
	var dal := AcanCicek.yeni("vaha_pembe", 0.105, Vector3.RIGHT, 0.0)
	dal.canli = 1.0
	dal.position.y = -0.20
	cicek.add_child(dal)
	add_child(cicek)
	var ip := RemoteTransform3D.new()        # çiçek elini izler ama hep dik durur
	ip.update_rotation = false
	ip.update_scale = false
	a.beden.parca("el_sag").add_child(ip)
	ip.position = Vector3(0, -0.05, 0)
	ip.remote_path = ip.get_path_to(cicek)
	a.beden.oynat("uzat")
	Sinema.kamera(orta + Vector3(-2.7, 0.95, 1.2), orta + Vector3(0.25, 0.75, 0.9), 40.0)
	Sinema.kamera(orta + Vector3(-2.3, 0.85, 1.1), orta + Vector3(0.2, 0.7, 0.8), 38.0, 5.4)
	await Sinema.konus("prenses", "Çiçekler saklayınca değil, paylaşınca çoğalır.", 2.8)
	ip.queue_free()
	var t := create_tween()
	t.tween_property(cicek, "global_position", orta + Vector3(0.10, 0.42, 0.66), 1.1).set_trans(Tween.TRANS_SINE)
	await Sinema.bekle(1.2)
	a.beden.birak()
	Efekt.sac("yildiz", cicek.global_position + Vector3.UP * 0.3, 16, Vector3.UP, 2.0, 1.0, 1.0, 0.3)
	Efekt.sac("yaprak", cicek.global_position + Vector3.UP * 0.3, 14, Vector3.UP, 2.0, 1.0, 0.8, 0.3)
	Ses.cal("cicek", cicek.global_position)
	b.govde.bas = Vector3(-0.15, 0, 0)
	b.govde.genlik = 0.4
	b.govde.cirpma = 9.0
	Sinema.kamera(yuz + Vector3(-1.05, 0.12, 2.0), yuz + Vector3(0.05, 0.0, 0), 36.0)
	Sinema.kamera(yuz + Vector3(-0.85, 0.10, 1.75), yuz + Vector3(0.05, 0.0, 0), 34.0, 3.0)
	await Sinema.konus("kralice", "Özür dilerim, prenses. Bahçeyi birlikte yeşertelim.", 2.8)
	# iki kardeş
	k.konum(orta + Vector3(-1.5, 0, 2.6), orta + Vector3(1.5, 0, 2.6))
	a.global_position = orta + Vector3(0.2, 0, 2.6)
	a.bakilan(k.global_position)
	k.beden.bak = a
	a.beden.bak = k
	var ara := (k.global_position + a.global_position) * 0.5
	Sinema.kamera(ara + Vector3(0.5, 1.05, 3.2), ara + Vector3.UP * 0.95, 38.0)
	Sinema.kamera(ara + Vector3(0.2, 1.05, 2.6), ara + Vector3.UP * 0.95, 36.0, 4.0)
	k.beden.duygu = "mutlu"
	a.beden.duygu = "mutlu"
	await Sinema.konus("kahraman", "Abla!", 0.9)
	k.beden.oynat("sevin")
	a.beden.oynat("sevin")
	Efekt.sac("yildiz", ara + Vector3.UP * 1.6, 20, Vector3.UP, 3.0, 1.0, 1.1, 0.7)
	await Sinema.konus("prenses", "Ne kadar da büyümüşsün!", 1.8)
	cicek.global_position = orta + Vector3(0.34, 0.24, 0.95)
	await _son_fotograf(orta, k, a, b)
	for ad: String in ["kralice_boss", "vaha", "vaha_arilar"]:      # bahçeyle birlikte vahanın suyu da döner
		Oyun.isaretle(ad)
	Oyun.gorev_bitir("kralice")
	Oyun.mekan = "kum_meydani"
	Oyun.giris = "Final"
	Oyun.kaydet()
	# kamera kubbenin tepesindeki açıklığa yükselir
	Sinema.kamera(orta + Vector3(0, 8, 9), orta, 58.0)
	Sinema.kamera(orta + Vector3(0, 21, 2), orta, 66.0, 3.0)
	await Sinema.bekle(1.7)
	await Ekran.karart(1.0)
	await Sinema.bitir(0.0)
	Gecis.git("kum_meydani", "Final", 0.01)


## Kameraman adamlar koşup gelir, üçünü bir araya getirir.
func _son_fotograf(orta: Vector3, k: Kahraman, a: Abla, b: Boss) -> void:
	_kapi.ac(0.7)
	var kam: Array[Karakter] = []
	for i in 2:
		var c := karakter("kameraman", zemine(TAHT + Vector3(-1.2 + 2.4 * i, 1, 16.0 + i)), 180.0, "", "kameraman" if i == 0 else "kameraman_2")
		kam.append(c)
		c.yuru(orta + Vector3(-1.3 + 2.8 * i, 0, 7.2), 4.6)
	Sinema.kamera(orta + Vector3(-3.4, 1.0, 5.0), TAHT + Vector3(0, 1.6, 15), 48.0)
	Sinema.kamera(orta + Vector3(-3.0, 0.9, 4.6), orta + Vector3(0, 0.9, 8.4), 46.0, 2.2)
	await Sinema.konus("kameraman", "Durun, durun! Kımıldamayın! Bu kare tarihe geçecek!", 2.6)
	k.konum(orta + Vector3(-0.66, 0, 0.85), orta + Vector3(-0.3, 0, 8))
	a.global_position = orta + Vector3(0.66, 0, 0.85)
	a.bakilan(orta + Vector3(0.3, 0, 8))
	b.global_position = orta + Vector3(0, 0.62, 0.15)
	k.beden.bak = null
	a.beden.bak = null
	k.beden.oynat("foto")
	a.beden.oynat("el_salla")
	b.govde.bas = Vector3.ZERO
	Sinema.kamera(orta + Vector3(0.0, 1.0, 4.9), orta + Vector3(0, 0.85, 0.4), 36.0)
	Sinema.kamera(orta + Vector3(0.0, 1.0, 4.4), orta + Vector3(0, 0.85, 0.4), 35.0, 1.6)
	await Sinema.konus("kameraman", "Üç, iki, bir... Baaal!", 1.6)
	await FotografMakinesi.fotograf_al(get_tree(), orta + Vector3(0.0, 1.05, 3.9), orta + Vector3(0, 0.80, 0.4), 41.0)
	Ekran.parla(Color(1, 1, 1), 1.0, 0.9)
	Ses.cal("flas")
	var kare := SonKare.new()
	Ekran.add_child(kare)
	kare.gir()
	await Sinema.bekle(3.0)
	kare.cik()
	for c in kam:
		c.beden.oynat("sevin")


## Kanat açmadan boşluğa düşen kahraman dibe çakılmaz, son bastığı yere döner.
func _physics_process(_dt: float) -> void:
	var k := kahraman
	if is_instance_valid(k) and not k.is_on_floor() and k.zemini().y - k.global_position.y > 9.0 and k.velocity.y < -11.0:
		k.dustu()


## Uyuyan bebek arı: ağır ağır soluk alır, arada bir "z" bırakır.
class Larva extends Node3D:
	var _m: Node3D
	var _z := randf() * 6.0

	func _ready() -> void:
		_m = Mekan.model_ac("larva")
		_m.scale = Vector3.ONE * 0.92
		add_child(_m)
		Mekan.uzakta_gizle(_m, 60.0)

	func _process(dt: float) -> void:
		_z += dt
		var s := sin(_z * 1.4)
		_m.scale = Vector3(1.0 + 0.012 * s, 1.0 + 0.03 * s, 1.0 + 0.02 * s) * 0.92


## Havayı yukarı süren arı: yerinde durur, kanatlarını var gücüyle çırpar.
class Yelpazeci extends Node3D:
	var _b := AriBedeni.new()
	var _yer := Vector3.ZERO
	var _t := randf() * 6.0

	func _ready() -> void:
		var m := Mekan.model_ac("ari")
		m.scale = Vector3.ONE * 1.05
		_b.add_child(m)
		add_child(_b)
		_b.cirpma = 26.0
		_b.genlik = 0.8
		_b.egim = -0.55
		_yer = position

	func _process(dt: float) -> void:
		_t += dt
		position = _yer + Vector3.UP * 0.22 * sin(_t * 1.7)
		_b.guncelle(dt, Vector3.ZERO)


# --- bot -------------------------------------------------------------------

## Hava sütununu ve kırılgan petekleri geçer; kalan yolu bot kendi yürür.
func bot_yap(b: Bot, k: Kahraman, _dt: float) -> bool:
	if k.durum != Kahraman.Durum.SERBEST or Dovus.savas_var() or hedef_isareti() == "cikis":
		return false
	var p := k.global_position
	var r := Vector2(p.x, p.z).length()
	var a := rad_to_deg(atan2(p.z, p.x))
	# birinci kattan sütuna, sütundan bebek odasına
	if p.y > KAT1 - 4.0 and p.y < KAT2 + 9.0 and r < 11.5 and wrapf(a + 206.0, 0.0, 360.0) < 90.0 and p.y < KAT2 - 1.0 or r < 9.0 and p.y > KAT1 - 4.0 and p.y < KAT2 + 9.0 and not k.is_on_floor():
		var hedef := Vector3.ZERO if p.y < KAT2 + 2.6 else nokta(18, 14, KAT2)
		_bot_yonel(b, k, hedef)
		if not k.is_on_floor() or r < 10.2:
			if not k.is_on_floor() or b._tik % 24 < 14:
				b._bas("zipla")
		return true
	# kırılgan petekler: yolun ucundan ucuna sekerek
	if p.y > 27.0 and p.y < 34.5 and wrapf(a, 0.0, 360.0) > 98.0 and wrapf(a, 0.0, 360.0) < 155.0 and r > 14.0:
		var aci := wrapf(a, 0.0, 360.0)
		if k.is_on_floor():          # hedef, en son basılan petekten sonrakidir
			_bot_tas = -1 if aci < 132.0 else TASLAR.size() - 1
			for i in TASLAR.size():
				if p.distance_to(nokta(TASLAR[i][0], RY + 0.6, TASLAR[i][1])) < 2.2:
					_bot_tas = i
		var hedef := nokta(161.0, RY, 33.0)
		if _bot_tas + 1 < TASLAR.size():
			if _bot_tas < 0 and k.is_on_floor() and _taslar.any(func(t: KirilganPetek) -> bool: return t.dustu):
				return true          # petekler yerine gelene dek bekler
			hedef = nokta(TASLAR[_bot_tas + 1][0], RY + 0.4, TASLAR[_bot_tas + 1][1])
		_bot_yonel(b, k, hedef)
		var fark := ((hedef - p) * Vector3(1, 0, 1)).length()
		if k.is_on_floor():
			_bot_inis = 0
			if fark < 4.3 and b._tik % 12 < 6:
				b._bas("zipla")
		elif k.velocity.y > 1.5:
			b._bas("zipla")
		else:                       # iki adım bırakıp yeniden basar: ikinci zıplama, sonra süzülme
			_bot_inis += 1
			if _bot_inis > 2 and (fark > 0.9 or _bot_inis < 16):
				b._bas("zipla")
		return true
	return false


static func _bot_yonel(b: Bot, k: Kahraman, hedef: Vector3) -> void:
	var f := (hedef - k.global_position) * Vector3(1, 0, 1)
	k.kamera.yon = atan2(-f.x, -f.z)
	if f.length() > 0.5:
		b._bas("ileri")
