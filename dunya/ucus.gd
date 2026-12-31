class_name Ucus
extends Surus
## Yusufçuğun sırtında Yarık'ın içinden uçuş: dört yöne kaçılır, takla atılır, akıncılarla dövüşülür.
## Otomatik pilot açılınca Rüzgâr yolu kendi uçar, paraları toplar, engellerden kaçar; oyuncu ok atar.
## Binek üç kez vurulursa öndeki sütuna iner; dövüş orada kumda sürer, bitince yeniden kalkılır.

enum Hal { UCAR, INER, SUTUNDA, KALKAR }

const HIZ := 15.0
const EN_ALCAK := -4.2
const EN_YUKSEK := 5.2
const TAKLA := 0.62                  ## taklanın süresi
const AG_S := 266.5                  ## örümcek ağının yoldaki yeri
const DALGA := 11.0                  ## akıncılar peşimizde en çok bu kadar kalır
const VARIS := 0.3                   ## pilot, bu kadar sonra varacağı noktaya yönelir

static var pilot := false            ## otomatik pilot; bir sonraki uçuş, son bırakıldığı gibi başlar

var hal := Hal.UCAR
var arilar: Array[Dusman] = []

var _saldirilar: Array[Dictionary] = []   # {s, sayi, kuyruk}
var _dalga_ani := 0.0
var _dalga_var := false
var _takla := 0.0
var _takla_yon := 1.0
var _takla_itisi := 11.0
var _takla_bekle := 0.0                   # pilot art arda takla atmaz
var _elle := 0.0                          # oyuncu yön tuşuna basınca dümen bu kadar süre onda kalır
var _duraklar: Array[Dictionary] = []     # pilotun izlediği noktalar: {s, yer: yola göre (x, y), kapi: oradaki engeller}
var _durak := 0
var _yayi_aldi := false
var _yatis := 0.0
var _burun := 0.0
var _eski_yon := 0.0
var _zaman := 0.0
var _sallanan: Array[Dictionary] = []     # engellerden ipe asılı olanlar: {dugum, faz, asili, x …}
var _cizgiler: Array[MeshInstance3D] = []
var _ag_delik := Vector2.ZERO             # ağın yırtığı, yola göre (x, y)
var _ag_gecildi := false
var _sutunlar: Array[Dictionary] = []     # {s, yer, r}
var _inecek := {}
var _gecis_bas := Vector3.ZERO
var _gecis_son := Vector3.ZERO
var _gecis_ani := 0.0
var _sinir: ArenaSiniri
var _istem: Etkilesim
var _ses: AudioStreamPlayer3D
var _r := RandomNumberGenerator.new()


# --- hazırlık --------------------------------------------------------------

func kur() -> void:
	var v: Dictionary = Veri.al("yarik")
	rota = Rota.kur(v.rota)
	genis = 7.0
	bitis = 7.0
	_r.seed = 11
	for p: Array in v.sutunlar:
		var yer := Vector3(p[0], p[3], p[1])
		_sutunlar.append({"s": rota.en_yakin(yer), "yer": yer, "r": float(p[2])})
	_saldirilar = [
		{"s": randf_range(108.0, 138.0), "sayi": 2, "kuyruk": false},
		{"s": randf_range(292.0, 326.0), "sayi": 3, "kuyruk": true},
		{"s": randf_range(488.0, 512.0), "sayi": 2, "kuyruk": false},
	]
	_engelleri_kur()
	_duraklari_koy()
	_cizgileri_kur()


## Kökler, asılı kaşıklar, örümcek ağı ve çamaşır ipi. Para dizileri aradaki boşluğu gösterir.
func _engelleri_kur() -> void:
	_kok(86.0, -4.6, true)
	_kok(98.0, 4.8, true)
	_para_dizisi(74.0, [[-1.0, 1.0], [0.5, 1.5], [2.0, 1.5], [2.0, 1.0], [0.5, 0.5], [-1.5, 0.0], [-3.0, 0.0]])
	_kok(152.0, 0.6, false)
	_para_dizisi(146.0, [[2.5, -3.0], [2.5, -3.3], [2.5, -3.3], [2.5, -3.0]])
	_kok(178.0, -5.2, true)
	_kok(186.0, 3.6, true)
	_kok(205.0, -2.4, false)
	_para_dizisi(196.0, [[-1.0, 0.5], [-1.0, 1.6], [-1.0, 2.6], [-1.0, 3.0], [-1.0, 2.4]])
	_agi_kur()
	_can(338.0, [["kasik", -5.4, 0.62], ["anahtar", -1.0, 0.60], ["kasik", 4.2, 0.66]])
	_para_dizisi(330.0, [[1.6, 0.0], [1.6, 0.3], [1.6, 0.3], [1.6, 0.0], [1.4, -0.3]])
	_kok(420.0, -4.4, true)
	_kok(436.0, 1.6, true)
	_kok(448.0, 6.0, true)
	_para_dizisi(414.0, [[1.0, 1.0], [0.0, 1.2], [-1.2, 1.2], [-2.2, 1.0], [-3.0, 0.6], [-3.6, 0.2]])
	_camasir_kur(478.0)
	_can(562.0, [["anahtar", -3.6, 0.6], ["kasik", 1.2, 0.62], ["anahtar", 5.8, 0.6]])
	_para_dizisi(554.0, [[-1.2, 0.0], [-1.2, 0.6], [-1.2, 1.2], [-1.2, 1.8], [-1.0, 2.4]])
	_kok(598.0, 2.2, false)
	_para_dizisi(612.0, [[0.0, 0.0], [0.0, 0.4], [0.0, 0.8], [0.0, 0.8], [0.0, 0.4], [0.0, 0.0]])


func _para_dizisi(bas: float, liste: Array) -> void:
	for i in liste.size():
		para_koy(bas + i * 4.2, liste[i][0], liste[i][1])


static func _sinirlari(n: Node3D) -> AABB:
	var k := AABB()
	var ilk := true
	for g: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		var t := Transform3D()
		var p: Node = g
		while p != n:
			t = (p as Node3D).transform * t
			p = p.get_parent()
		k = t * g.get_aabb() if ilk else k.merge(t * g.get_aabb())
		ilk = false
	return k


## Duvardan çıkıp yolu kesen kök. dik ise ortada aşağı sarkar (yer: x), değilse yolu enine geçer (yer: y).
func _kok(ps: float, yer: float, dik: bool) -> void:
	var m := Mekan.model_ac("kok_dik" if dik else "kok_yatay")
	add_child(m)
	var don := Basis(Vector3.UP, rota.cerceve(ps).get_euler().y + (PI if yer > 0.0 and dik else 0.0) + _r.randf_range(-0.12, 0.12))
	m.global_transform = Transform3D(don, rota.nokta(ps, yer if dik else 0.0, 4.0 if dik else yer))
	if dik:
		engeller.append({"s": ps, "x": yer, "y": -40.0, "r": 0.9, "gx": 1.05, "h": 60.0, "dugum": null, "tur": "kok"})
	else:
		engeller.append({"s": ps, "x": 0.0, "y": yer - 1.5, "r": 1.0, "gx": 20.0, "h": 2.7, "dugum": null, "tur": "kok"})


## Yarık'a gerilmiş ipten sarkan dev rüzgâr çanı: aralarından geçilir, değince çınlar.
func _can(ps: float, asili: Array) -> void:
	var ust := 11.0
	var ip := MeshInstance3D.new()
	var boru := CylinderMesh.new()
	boru.top_radius = 0.16
	boru.bottom_radius = 0.16
	boru.height = 74.0
	ip.mesh = boru
	ip.material_override = load("res://malzeme/ip.tres")
	add_child(ip)
	ip.global_transform = Transform3D(rota.cerceve(ps) * Basis(Vector3.BACK, PI * 0.5), rota.nokta(ps, 0.0, ust))
	for a: Array in asili:
		var kanca := Node3D.new()
		add_child(kanca)
		kanca.global_transform = Transform3D(rota.cerceve(ps), rota.nokta(ps, a[1], ust))
		var m := Mekan.model_ac(a[0])
		m.rotation_degrees = Vector3(90, 0, 0)
		m.scale = Vector3.ONE * a[2]
		kanca.add_child(m)
		var k := _sinirlari(m)
		m.position = Vector3(0, -5.0 - k.size.z * a[2] * 0.5, 0)
		var tel := MeshInstance3D.new()
		var t := CylinderMesh.new()
		t.top_radius = 0.05
		t.bottom_radius = 0.05
		t.height = 5.2
		tel.mesh = t
		tel.material_override = ip.material_override
		tel.position.y = -2.6
		kanca.add_child(tel)
		var e := {"s": ps, "x": float(a[1]), "y": ust - 5.0 - k.size.z * a[2], "r": 0.7, "gx": k.size.x * a[2] * 0.42, "h": 40.0, "dugum": kanca, "tur": "metal", "faz": _r.randf() * TAU, "asili": float(a[1])}
		engeller.append(e)
		_sallanan.append(e)


## Sallanan eşyanın verilen andaki açısı.
static func _salinim(e: Dictionary, an: float) -> float:
	return 0.075 * sin(an * 1.15 + float(e.faz))


## İlk kemeri kapatan ağ. Yırtığı, blender/mekan.py'deki ORUMCEK_DELIK ile aynı yerdedir.
func _agi_kur() -> void:
	var m := Mekan.model_ac("orumcek")
	add_child(m)
	var orta := Vector3(39.0, -17.6, -212.0)
	m.global_transform = Transform3D(rota.cerceve(AG_S).orthonormalized(), orta)
	m.global_basis = Basis(Vector3.UP, rota.cerceve(AG_S).get_euler().y)
	var delik := m.global_transform * Vector3(5.0, 1.5, 0.0) - rota.yer(AG_S)
	_ag_delik = Vector2(delik.dot(rota.yan(AG_S)), delik.y)
	for i in 7:
		var u := i / 6.0
		para_koy(AG_S - 21.0 + 5.0 * i, lerpf(_ag_delik.x * 0.4, _ag_delik.x, smoothstep(0.0, 0.7, u)), lerpf(_ag_delik.y * 0.4, _ag_delik.y, smoothstep(0.0, 0.7, u)) - 0.7)


func _camasir_kur(ps: float) -> void:
	var m := Mekan.model_ac("camasir")
	add_child(m)
	var kay := 4.4
	m.global_basis = Basis(Vector3.UP, rota.cerceve(ps).get_euler().y)
	m.global_position = rota.nokta(ps, kay, 13.0)
	for e: Array in [[-20.5, 2.3], [-11.5, 2.4], [8.6, 4.5], [20.0, 2.2]]:
		engeller.append({"s": ps, "x": float(e[0]) + kay, "y": -3.6, "r": 0.8, "gx": e[1], "h": 40.0, "dugum": null, "tur": "kumas"})
	_para_dizisi(ps - 8.0, [[0.6, 0.6], [1.4, 1.0], [2.2, 1.2], [3.0, 1.0], [3.6, 0.6]])


## Hız hissi: yolun çevresinde asılı duran, içinden geçilen ince rüzgâr çizgileri.
func _cizgileri_kur() -> void:
	var q := QuadMesh.new()
	q.size = Vector2(0.045, 9.0)
	q.orientation = PlaneMesh.FACE_Y
	var mat := ShaderMaterial.new()
	mat.shader = load("res://golgelendirici/ruzgar.gdshader")
	q.material = mat
	for i in 18:
		var g := MeshInstance3D.new()
		g.mesh = q
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(g)
		_cizgiyi_koy(g, randf_range(0.0, 46.0))
		_cizgiler.append(g)


func _cizgiyi_koy(g: MeshInstance3D, ileride: float) -> void:
	var a := randf() * TAU
	var r := randf_range(4.0, 11.0)
	var ps := s + ileride
	g.set_meta("s", ps)
	g.global_transform = Transform3D(rota.cerceve(ps) * Basis(Vector3.BACK, a), rota.nokta(ps, x * 0.6 + cos(a) * r, y * 0.6 + sin(a) * r * 0.8))


# --- sürüş -----------------------------------------------------------------

func basla(k: Kahraman, b: Node3D) -> void:
	(b as Yusufcuk).suren = true
	(b as Yusufcuk).can = 3
	(b as Yusufcuk).yere_indi.connect(_yoruldu)
	b.scale = Vector3.ONE
	_eski_yon = _yonu(rota.ileri(s))
	bitti.connect(_yayi_birak)
	super(k, b)
	_yayi_al()
	hiz = 9.0
	k.kamera.egim = -0.16
	k.kamera.binek_uzakligi = 8.2
	_ses = Ses.dongu(b, "kanat_buyuk", -6.0, 9.0)
	Ekran.gostergeler.binek_can = 3


func _exit_tree() -> void:
	Ekran.gostergeler.binek_can = -1
	Ekran.gostergeler.pilot = -1
	Ekran.gostergeler.hedef = null
	Ekran.gostergeler.nisan = false


## Havada yay ele alınır, yere inince önceki silaha dönülür.
func _yayi_al() -> void:
	if "yay" in Oyun.silahlar and Oyun.silah != "yay":
		_yayi_aldi = true
		Oyun.silah_sec("yay")


func _yayi_birak() -> void:
	if _yayi_aldi and Oyun.silah == "yay":
		Oyun.silah_sec(Oyun.yakin_silah)
	_yayi_aldi = false


static func _yonu(v: Vector3) -> float:
	return atan2(v.x, v.z)


func _physics_process(dt: float) -> void:
	if not is_instance_valid(kahraman) or not is_instance_valid(binek):
		return
	_zaman += dt
	Ekran.gostergeler.binek_can = (binek as Yusufcuk).can if kahraman.durum == Kahraman.Durum.BINEK else -1
	Ekran.gostergeler.pilot = int(pilot) if kahraman.durum == Kahraman.Durum.BINEK else -1
	arilar = arilar.filter(func(d: Dusman) -> bool: return is_instance_valid(d) and d.durum != Dusman.Durum.YENILDI)
	match hal:
		Hal.UCAR:
			_saldirilari_yurut(dt)
			super(dt)
			if suruyor and not _inecek.is_empty() and s >= float(_inecek.s) - 27.0:
				_gecise_basla(Hal.INER, (_inecek.yer as Vector3) + Vector3.UP * 0.75)
		Hal.INER, Hal.KALKAR:
			_gecis(dt)
		Hal.SUTUNDA:
			_sutunda()
	(binek as Yusufcuk).hiz = kahraman.velocity if kahraman.durum == Kahraman.Durum.BINEK else Vector3.ZERO


func ilerle(dt: float, yana: float) -> void:
	var dikey := Input.get_axis("geri", "ileri") if kahraman.girdi_acik() else 0.0
	if kahraman._tuket("etkiles"):
		pilotu_cevir()
	_elle = 0.5 if absf(yana) + absf(dikey) > 0.1 else maxf(0.0, _elle - dt)
	_takla_bekle = maxf(0.0, _takla_bekle - dt)
	var kendi := pilot and _elle <= 0.0      # dümen pilotta
	if kendi:
		var p := _pilotun_yonu()
		yana = p.x
		dikey = p.y
		_pilot_kacsin()
	var agir := arilar.any(func(d: Dusman) -> bool: return d is Akinci and (d as Akinci).kuyrukta)
	hiz = move_toward(hiz, HIZ * (1.3 if not _inecek.is_empty() else 1.0), (7.0 if hiz < HIZ else 12.0) * dt)
	if agir and not kendi:      # kuyruğa konan akıncı dümeni biraz bozar; pilot bununla baş eder
		yana = yana * 0.85 + 0.3 * sin(_zaman * 1.9)
		dikey = dikey * 0.85 - 0.1 + 0.2 * sin(_zaman * 1.3)
	if kahraman._tuket("siyril"):
		_takla_at(signf(yana) if absf(yana) > 0.1 else (1.0 if x < 0.0 else -1.0), 0.0 if kendi else 11.0)
	_takla = maxf(0.0, _takla - dt)
	var istenen := yana * 10.0 + (_takla_yon * _takla_itisi if _takla > 0.0 else 0.0)
	hiz_x = lerpf(hiz_x, istenen, 1.0 - exp(-(9.0 if _takla > 0.0 else 5.5) * dt))
	hiz_y = lerpf(hiz_y, dikey * 7.5, 1.0 - exp(-5.0 * dt))
	y += hiz_y * dt
	var en_alcak := maxf(EN_ALCAK, _kumun_ustu())
	if y < en_alcak or y > EN_YUKSEK:
		y = clampf(y, en_alcak, maxf(en_alcak, EN_YUKSEK))
		hiz_y = 0.0
	if _ses:
		_ses.pitch_scale = 0.9 + hiz * 0.012 + absf(hiz_x) * 0.01
	if Engine.get_physics_frames() % 5 == 0:
		Efekt.sac("zerre", binek.global_position - rota.ileri(s) * 1.6, 1, -rota.ileri(s), 2.0, 0.5, 0.8, 0.5)


## Takla bineği döndürür, bir an vurulmaz kılar, kuyruğa konanı silkeler. itis: yana ne kadar savrulduğu.
func _takla_at(taraf: float, itis: float) -> void:
	if _takla > 0.0:
		return
	_takla = TAKLA
	_takla_yon = taraf
	_takla_itisi = itis
	kahraman._dokunulmaz = maxf(kahraman._dokunulmaz, TAKLA * 0.8)
	Ses.cal("siyril", Vector3.INF, -3.0)
	Efekt.sac("toz", binek.global_position, 10, -rota.ileri(s), 5.0, 0.7, 1.0, 0.8)
	for d in arilar:
		(d as Akinci).silkelen(-rota.yan(s) * taraf)


## Uçuş yolu, kumulun sırtından Yarık'a inerken kumun altında kalır; orada yol bu kadar yükselir, sonra uçurumdan dalınır.
static func _sirt(ps: float) -> float:
	return 9.6 * smoothstep(24.0, 54.0, ps) * (1.0 - smoothstep(55.0, 78.0, ps))


## Kumulun üstünde inilebilecek en alçak yer, yola göre.
func _kumun_ustu() -> float:
	if s > 60.0:
		return -INF
	var yer := rota.nokta(s, x, _sirt(s))
	var c := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(yer + Vector3.UP * 8.0, yer + Vector3.DOWN * 8.0, 1))
	return c.position.y + 1.2 - yer.y if not c.is_empty() else -INF


func yerlestir(dt: float) -> void:
	var gidis := rota.ileri(s) + Vector3.UP * (_sirt(s + 0.8) - _sirt(s - 0.8)) / 1.6
	var on := gidis.normalized()
	var yon := _yonu(on)
	var donus := wrapf(yon - _eski_yon, -PI, PI) / maxf(dt, 0.001)
	_eski_yon = yon
	_yatis = lerpf(_yatis, clampf(-hiz_x * 0.07 + donus * 0.55, -0.85, 0.85), 1.0 - exp(-8.0 * dt))
	_burun = lerpf(_burun, asin(clampf(on.y, -0.9, 0.9)) * 0.8 + hiz_y * 0.045, 1.0 - exp(-8.0 * dt))
	var takla := -_takla_yon * TAU * smoothstep(0.0, 1.0, 1.0 - _takla / TAKLA) if _takla > 0.0 else 0.0
	var titrek := 0.05 * sin(_zaman * 2.1)
	(binek as Yusufcuk).kondur(kahraman, rota.nokta(s, x, y + _sirt(s) + 0.2 * sin(_zaman * 1.7)), yon - hiz_x * 0.012, _burun, _yatis + takla + titrek)
	kahraman.velocity = gidis * hiz + rota.yan(s) * hiz_x + Vector3.UP * hiz_y
	_kamerayi_cevir(on, dt)


## Arılar varken ve pilot açıkken kamera, bakınan oyuncuyu daha geç yola döndürür.
func _kamerayi_cevir(on: Vector3, dt: float) -> void:
	var kam := kahraman.kamera
	var pay := kamerayi_cevir(on, 3.4, 3.0 if pilot or not arilar.is_empty() else 1.0, dt)
	kam.egim = lerpf(kam.egim, -0.15 + asin(clampf(on.y, -0.9, 0.9)) * 0.55, 1.0 - exp(-2.2 * pay * dt))


func _process(dt: float) -> void:
	super(dt)
	for g in _cizgiler:
		if float(g.get_meta("s")) < s - 9.0:
			_cizgiyi_koy(g, randf_range(34.0, 50.0))
		g.visible = hal == Hal.UCAR and suruyor
	for e in _sallanan:
		var aci := _salinim(e, _zaman)
		(e.dugum as Node3D).rotation.z = aci
		e.x = float(e.asili) + sin(aci) * 11.0


func _degenler() -> void:
	super()
	if not _ag_gecildi and s >= AG_S:
		_ag_gecildi = true
		if Vector2(x, y + 0.6).distance_to(_ag_delik) > 3.7:
			hiz = 4.0
			Efekt.sac("tuy", binek.global_position, 40, Vector3.UP, 5.0, 1.0, 1.3, 1.6)
			Ses.cal("saplan", binek.global_position, 2.0, 0.7)
			_yarala(rota.ileri(s))
		else:
			Ses.cal("topla", Vector3.INF, -3.0, 1.3)


func carpti(e: Dictionary) -> void:
	hiz *= 0.4
	var yer := binek.global_position + rota.ileri(s)
	match e.tur:
		"metal":
			Ses.cal("kalkan", yer, 2.0, 0.6)
			Efekt.sac("kivilcim", yer, 22, Vector3.UP - rota.ileri(s), 6.0, 0.8)
		"kumas":
			Ses.cal("saplan", yer, 0.0, 0.6)
			Efekt.sac("toz", yer, 22, Vector3.UP, 4.0, 0.9, 1.4, 1.2)
		_:
			Ses.cal("catla", yer, 2.0)
			Efekt.sac("tane", yer, 26, Vector3.UP, 5.0, 0.9, 1.4)
			Efekt.sac("yaprak", yer, 10, Vector3.UP, 4.0, 0.9)
	if absf(float(e.get("gx", e.r))) > 8.0:
		hiz_y = 9.0 * signf(y + 0.65 - (float(e.y) + float(e.h) * 0.5) + 0.01)
	else:
		hiz_x = signf(x - float(e.x) + 0.01) * 9.0
	_yarala(rota.ileri(s))


func _yarala(yon: Vector3) -> void:
	kahraman.hasar_al(Hasar.yeni(8.0 * Oyun.bolum_carpani(), "carpma", yon, 0.0, binek.global_position))


# --- akıncılar -------------------------------------------------------------

func _saldirilari_yurut(dt: float) -> void:
	if not _saldirilar.is_empty() and s >= float(_saldirilar[0].s) and arilar.is_empty() and _inecek.is_empty():
		_saldir(_saldirilar.pop_front())
	if arilar.is_empty():
		if _dalga_var and _inecek.is_empty():
			_dalga_bitti()
		return
	_dalga_ani += dt
	if not _inecek.is_empty():
		return
	for d: Akinci in arilar.duplicate():
		if d.bikti() or _dalga_ani > DALGA and not d.kuyrukta and d.durum != Dusman.Durum.SALDIRIR:
			_vazgecir(d)


## Akıncılar düşünce ya da vazgeçince Rüzgâr biraz toparlanır.
func _dalga_bitti() -> void:
	_dalga_var = false
	var y_ := binek as Yusufcuk
	if y_.can < 3:
		y_.can += 1
		Ses.cal("pet", Vector3.INF, -4.0)
		Efekt.sac("yildiz", binek.global_position + Vector3.UP * 0.6, 12, Vector3.UP, 2.4, 0.9)
		Ekran.bildir("Rüzgâr toparlandı", Tema.YESIL)


func _saldir(dalga: Dictionary) -> void:
	_dalga_ani = 0.0
	_dalga_var = true
	Ses.cal("uyari", Vector3.INF, 0.0, 0.8)
	Ekran.bildir("Akıncılar geliyor!", Tema.KIRMIZI)
	var satir := [["vurus", "Basılı tut, ok at" if Oyun.silah == "yay" else "Yaklaşınca vur"], ["siyril", "Takla at, kurtul"]]
	if not pilot:
		satir.append(["etkiles", "Otomatik pilot"])
	Ekran.ogret(satir, 6.0)
	for i: int in dalga.sayi:
		var yan := -1.0 if i % 2 == 0 else 1.0
		var d := _ari_koy(rota.nokta(s - 12.0 - i * 3.0, yan * 10.0, y + 6.0 + i), 0)
		(d as Akinci)._taraf = -yan
		(d as Akinci)._sira = 1.3 + i * 0.9
		if dalga.kuyruk and i == dalga.sayi - 1:
			var t := d.create_tween()
			t.tween_interval(2.6)
			t.tween_callback(_kuyruga_kondur.bind(d))


func _kuyruga_kondur(d: Akinci) -> void:
	if hal == Hal.UCAR and d.vurulabilir() and _inecek.is_empty():
		d.kuyruga_kon()
		Ses.cal("pet_yara", Vector3.INF, -2.0)
		Ekran.bildir("Biri kuyruğa kondu! %s ile silkele." % Ayarlar.tus_adi("siyril"), Tema.KIRMIZI)


func _ari_koy(yer: Vector3, maske: int) -> Dusman:
	var d := Dusman.uret("akinci")
	Mekan.ekle(d, yer)
	(d as Akinci).havalan()
	d.collision_mask = maske
	d.uyandir()
	arilar.append(d)
	return d


## Bıkan ya da yetişemeyen akıncı geride kalır.
func _vazgecir(d: Dusman) -> void:
	d.gec(Dusman.Durum.SAHNE)
	Dovus.ayril(d)
	arilar.erase(d)
	var t := d.create_tween()
	t.tween_interval(1.4)
	t.tween_callback(d.queue_free)


# --- sütuna iniş -----------------------------------------------------------

func _yoruldu() -> void:
	for p in _sutunlar:
		if float(p.s) > s + 34.0:
			_inecek = p
			Ekran.bildir("Rüzgâr yoruldu, sütuna iniyor!", Tema.KIRMIZI)
			return
	(binek as Yusufcuk).can = 1      # önde sütun yok: son bir gayretle karşıya varır


func _gecise_basla(yeni: Hal, son: Vector3) -> void:
	hal = yeni
	suruyor = false
	_takla = 0.0
	_kam_yolu = NAN
	_gecis_ani = 0.0
	_gecis_bas = binek.global_position
	_gecis_son = son


## Rota ile sütun arasındaki kavisli iniş ve kalkış.
func _gecis(dt: float) -> void:
	var sure := 2.0
	_gecis_ani += dt
	var u := smoothstep(0.0, 1.0, minf(1.0, _gecis_ani / sure))
	var on := rota.ileri(s)
	var a := _gecis_bas + (on * 11.0 if hal == Hal.INER else Vector3.UP * 5.0)
	var b := _gecis_son + (Vector3.UP * 3.5 if hal == Hal.INER else -on * 11.0)
	var yer := _gecis_bas.bezier_interpolate(a, b, _gecis_son, u)
	var hiz_v := (yer - binek.global_position) / maxf(dt, 0.001)
	var yatay := Vector3(hiz_v.x, 0.0, hiz_v.z)
	var yon := lerp_angle(binek.rotation.y, _yonu(yatay if yatay.length() > 1.5 else kahraman.yon), 1.0 - exp(-6.0 * dt))
	_burun = lerpf(_burun, 0.35 if hal == Hal.INER and u > 0.55 else 0.0, 1.0 - exp(-5.0 * dt))
	_yatis = lerpf(_yatis, 0.0, 1.0 - exp(-6.0 * dt))
	(binek as Yusufcuk).kondur(kahraman, yer, yon, _burun, _yatis)
	kahraman.velocity = hiz_v.limit_length(HIZ)
	_kamerayi_cevir(Vector3(sin(yon), -0.1, cos(yon)), dt)
	if _gecis_ani < sure:
		return
	if hal == Hal.INER:
		_kon()
	else:
		hal = Hal.UCAR
		suruyor = true
		hiz = 11.0
		x = 0.0
		y = 0.0
		hiz_x = 0.0
		hiz_y = 0.0
		_eski_yon = _yonu(rota.ileri(s))


func _kon() -> void:
	hal = Hal.SUTUNDA
	_dalga_var = false
	_yayi_birak()
	var orta: Vector3 = _inecek.yer
	var r: float = _inecek.r
	var yer := Mekan.simdiki.zemine(orta + Vector3.UP * 2.0)
	(binek as Yusufcuk).indir(kahraman, yer + Vector3.UP * 0.05)
	binek.global_position = Mekan.simdiki.zemine(orta + Vector3.UP * 2.0 - rota.ileri(s) * (r - 2.6)) + Vector3.UP * 0.62
	binek.rotation = Vector3(0, _yonu(rota.ileri(s)), 0)
	binek.reset_physics_interpolation()
	binek.set_physics_process(false)
	Efekt.sac("kum", yer, 26, Vector3.UP, 4.0, 0.95, 1.4, 1.2)
	Ses.cal("inis", yer)
	Efekt.sars(0.3)
	if _ses:
		_ses.volume_db = -40.0
	for d in arilar:
		if d is Akinci:
			(d as Akinci).kuyrukta = false
		d.collision_mask = 1
	for i in maxi(0, 2 - arilar.size()):
		_ari_koy(yer + Vector3(cos(i * 2.1) * 7.0, 6.0 + i, sin(i * 2.1) * 7.0), 1)
	Dovus.arena_merkezi = yer
	Dovus.arena_yaricapi = r - 0.9
	_sinir = ArenaSiniri.new()
	_sinir.yaricap = r - 0.9
	add_child(_sinir)
	_sinir.global_position = yer + Vector3.UP * 2.5
	Mekan.simdiki.isaretle("cikis", binek.global_position)


func _sutunda() -> void:
	# sütundan düşeni Rüzgâr yakalar; uzağa savrulan arı geri gelir
	var orta: Vector3 = _inecek.yer
	if kahraman.global_position.y < orta.y - 2.5 and kahraman.durum != Kahraman.Durum.BINEK:
		kahraman.dustu()
		kahraman.global_position = Mekan.simdiki.zemine(orta + Vector3.UP * 2.0, 0.3)
		kahraman.reset_physics_interpolation()
		Ses.cal("pet", orta)
	for d in arilar:
		var uzak := d.global_position - orta
		if Vector2(uzak.x, uzak.z).length() > float(_inecek.r) + 7.0 or uzak.y < -3.0:
			d.global_position = orta + Vector3(uzak.x, 0, uzak.z).limit_length(float(_inecek.r) - 2.0) + Vector3.UP * 5.0
			d.reset_physics_interpolation()
	if not arilar.is_empty() or is_instance_valid(_istem) or is_instance_valid(_sinir) and _sinir.is_queued_for_deletion():
		return
	Dovus.arena_yaricapi = 0.0
	if is_instance_valid(_sinir):
		_sinir.kapan()
	(binek as Yusufcuk).can = 3
	Ses.cal("pet", binek.global_position)
	Efekt.sac("yildiz", binek.global_position + Vector3.UP * 0.6, 14, Vector3.UP, 2.6, 0.9)
	Ekran.bildir("Rüzgâr dinlendi", Tema.YESIL)
	_istem = Mekan.simdiki.etkilesim(binek.global_position + Vector3.UP * 0.4, "Rüzgâr'a bin", _kalk, 2.8)


func _kalk() -> void:
	if hal != Hal.SUTUNDA:
		return
	_istem.queue_free()
	_istem = null
	binek.set_physics_process(true)
	(binek as Yusufcuk).bindir(kahraman)
	_yayi_al()
	s = float(_inecek.s) + 16.0
	_inecek = {}
	if _ses:
		_ses.volume_db = -6.0
	Efekt.sac("kum", binek.global_position, 26, Vector3.UP, 5.0, 0.95, 1.4, 1.2)
	Ses.cal("kanat", binek.global_position)
	_gecise_basla(Hal.KALKAR, rota.nokta(s, 0.0, 0.0))


# --- otomatik pilot --------------------------------------------------------

func pilotu_cevir() -> void:
	pilot = not pilot
	_elle = 0.0
	Ses.cal("pet", Vector3.INF, -3.0, 1.15 if pilot else 0.9)
	Ekran.bildir("Rüzgâr uçuruyor, sen ok at!" if pilot else "Dümen sende", Tema.YESIL if pilot else Tema.BAL)


## Pilotun izleyeceği yol: bütün paralar, ağın yırtığı ve engellerin arası. Aynı yerdeki engeller tek bir kapıdır;
## kapının girişinde, ortasında ve çıkışında aynı boşlukta durulur.
func _duraklari_koy() -> void:
	var liste: Array[Dictionary] = [{"s": 0.0, "yer": Vector2.ZERO}, {"s": AG_S, "yer": _ag_delik - Vector2(0, 0.6)}, {"s": rota.uzunluk + 20.0, "yer": Vector2.ZERO}]
	for p in paralar:
		liste.append({"s": p.s, "yer": Vector2(p.x, float(p.y) - 0.6)})
	liste.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.s < b.s)
	var kapilar := {}
	for e in engeller:
		if not kapilar.has(e.s):
			var i := liste.find_custom(func(d: Dictionary) -> bool: return d.s > e.s)
			var pay := inverse_lerp(float(liste[i - 1].s), float(liste[i].s), float(e.s))
			kapilar[e.s] = {"s": e.s, "yari": float(e.r) + 0.6, "yer": (liste[i - 1].yer as Vector2).lerp(liste[i].yer, pay), "engeller": []}
		kapilar[e.s].engeller.append(e)
	for k: Dictionary in kapilar.values():
		for uzak: float in [-1.0, 0.0, 1.0]:
			liste.append({"s": float(k.s) + uzak * float(k.yari), "yer": k.yer})
	liste.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.s < b.s)
	for d in liste:
		for k: Dictionary in kapilar.values():
			if absf(float(k.s) - float(d.s)) <= float(k.yari) + 0.01:
				d.kapi = k
	_duraklar = liste


## Pilotun basacağı yön: (yana, dikey), her biri -1 ile 1 arasında. Az ilerideki noktaya tam vaktinde varacak hızı ister.
## Paraların çizgisi bir engelde kesiliyorsa önce boşluktan geçer, ötesine sonra bakar.
func _pilotun_yonu() -> Vector2:
	while _durak < _duraklar.size() - 2 and float(_duraklar[_durak + 1].s) <= s:
		_durak += 1
	var ileride := s + maxf(hiz * VARIS, 2.0)
	var i := _durak
	while i < _duraklar.size() - 2 and float(_duraklar[i + 1].s) < ileride:
		i += 1
		if _duraklar[i].has("kapi") and _kapinin_boslugu(_duraklar[i].kapi) != Vector2.INF:
			ileride = float(_duraklar[i].s)
	var a := _duraklar[i]
	var b := _duraklar[i + 1]
	var yer := _duragin_yeri(a).lerp(_duragin_yeri(b), clampf(inverse_lerp(float(a.s), float(b.s), ileride), 0.0, 1.0))
	var istek := (yer - Vector2(x, y)) / maxf((ileride - s) / maxf(hiz, 4.0), 0.12) / Vector2(10.0, 7.5)
	return istek.clamp(-Vector2.ONE, Vector2.ONE)


func _duragin_yeri(d: Dictionary) -> Vector2:
	var bosluk := _kapinin_boslugu(d.kapi) if d.has("kapi") else Vector2.INF
	return bosluk if bosluk != Vector2.INF else d.yer as Vector2


## Paraların çizgisi kapıdan geçemiyorsa ona en yakın boşluk; geçebiliyorsa Vector2.INF. Sallanan engelin, varılacağı
## andaki yeri hesaba katılır. Dümeni oyuncudan yeni alan pilot, yetişebileceği boşluğu seçer.
func _kapinin_boslugu(k: Dictionary) -> Vector2:
	var kare := Engine.get_physics_frames()
	var ara := float(k.s) - s
	if k.has("bosluk") and (ara < 0.0 or kare - int(k.bakildi) < 5):
		return k.bosluk
	k.bakildi = kare
	var sure := maxf(0.0, ara / maxf(hiz, 4.0))
	var yol := Vector2(9.0, 6.5) * maxf(0.0, sure - 0.15)
	var istenen := (k.yer as Vector2).clamp(Vector2(x, y) - yol, Vector2(x, y) + yol)
	k.bosluk = Vector2.INF
	for pay: float in [0.45, 0.25, 0.08]:      # önce rahat geçilen, yoksa dar bir boşluk
		if not _kapali(k, istenen, sure, pay):
			if istenen.distance_to(k.yer) > 0.3 or pay < 0.4:
				k.bosluk = istenen
			return k.bosluk
		var en_yakin := INF
		for i in 100:
			var p := Vector2(lerpf(-genis + 0.1, genis - 0.1, i / 69.0), istenen.y) if i < 70 else Vector2(istenen.x, lerpf(EN_ALCAK, EN_YUKSEK, (i - 70) / 29.0))
			var uzak := p.distance_squared_to(istenen)
			if uzak < en_yakin and not _kapali(k, p, sure, pay):
				en_yakin = uzak
				k.bosluk = p
		if en_yakin < INF:
			break
	return k.bosluk


## Bu kadar süre sonra kapıdan geçen binek engellerden birine çarpar mı?
func _kapali(k: Dictionary, p: Vector2, sure: float, pay: float) -> bool:
	for e: Dictionary in k.engeller:
		var ex: float = float(e.asili) + sin(_salinim(e, _zaman + sure)) * 11.0 if e.has("asili") else float(e.x)
		if absf(ex - p.x) < float(e.get("gx", e.r)) + 0.45 + pay and p.y < float(e.y) + float(e.h) + pay and p.y + 1.3 + pay > float(e.y):
			return true
	return false


## Pilot, dalan akıncıdan ve kuyruğa konandan olduğu yerde takla atarak kurtulur; ama her dalışa yetişemez.
func _pilot_kacsin() -> void:
	if _takla_bekle > 0.0:
		return
	for d: Akinci in arilar:
		if d.kuyrukta and d.ani > 1.2 or d.durum == Dusman.Durum.SALDIRIR and d.ani < 0.2:
			_takla_bekle = 4.0
			_takla_at(1.0 if x < 0.0 else -1.0, 0.0)
			return


# --- bot -------------------------------------------------------------------

## Komut satırında pilot=1 varsa dümeni otomatik pilota bırakır, bos=1 varsa hiç dövüşmez.
func bot(b: Bot) -> void:
	if b.arg.has("pilot"):
		if not pilot:
			b._bas_an("etkiles", 20)
	else:
		_bot_ucur(b)
	if b.arg.has("bos"):
		return
	for d in arilar:
		if d.vurulabilir() and d.global_position.distance_to(kahraman.global_position) < 4.0 or Oyun.silah == "yay":
			b._bas_an("vurus", 45 if b._acemi else 12)
		if d.durum == Dusman.Durum.SALDIRIR and d.ani < 0.1 and b._rastgele.randf() < (0.04 if b._acemi else 0.3):
			b._bas("siyril")


func _bot_ucur(b: Bot) -> void:
	var en_iyi := Vector2(x, y)
	var puan := -INF
	for i in 11:
		for j in 7:
			var yer := Vector2(lerpf(-genis, genis, i / 10.0), lerpf(EN_ALCAK, EN_YUKSEK, j / 6.0))
			var p := -yer.distance_to(Vector2(x, y)) * 0.2 - yer.length() * 0.1
			for e in engeller:
				var ara: float = e.s - s
				if ara > -1.5 and ara < 30.0 and absf(float(e.x) - yer.x) < float(e.get("gx", e.r)) + 1.3 and yer.y < float(e.y) + float(e.h) + 0.9 and yer.y + 2.0 > float(e.y):
					p -= 90.0 / maxf(4.0, ara)
			if not _ag_gecildi and AG_S - s < 40.0:
				p -= yer.distance_to(_ag_delik - Vector2(0, 0.6)) * 4.0
			if p > puan:
				puan = p
				en_iyi = yer
	if absf(en_iyi.x - x) > 0.4:
		b._bas("saga" if en_iyi.x > x else "sola")
	if absf(en_iyi.y - y) > 0.4:
		b._bas("ileri" if en_iyi.y > y else "geri")
