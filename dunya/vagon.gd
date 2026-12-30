class_name Vagon
extends Surus
## Maden'deki vagon kovalamacası. Yan yana üç ray vardır: sola ve sağa basınca yandaki raya sıçranır,
## zıplayınca kopuk raydan atlanır. Madenci arılar kendi vagonlarıyla yanaşır. Gürültüye köstebek uyanır.

const RAY := 3.2                      ## rayların arası
const GECIS := 0.27                   ## yandaki raya sıçrama süresi
const ZIPLAMA := 8.6
const YERCEKIMI := 23.0
const HIZLAR := Vector2(14.0, 18.0)   ## başta ve sonda
const SARKAC := 12.0                  ## sallanan çekicin boyu

## Yolun engelleri: [s, tür, raylar]. Raylar -1 sol, 0 orta, 1 sağ.
const ENGELLER := [
	[40.0, "barikat", [0]], [56.0, "barikat", [-1, 0]], [72.0, "kopuk", [1]], [72.0, "barikat", [0]],
	[126.0, "barikat", [0, 1]], [140.0, "kopuk", [-1]], [142.0, "barikat", [1]], [157.0, "kopuk", [-1, 0, 1]],
	[232.0, "barikat", [0]], [262.0, "barikat", [-1]], [276.0, "kopuk", [0]], [277.0, "barikat", [1]], [296.0, "barikat", [0, 1]], [312.0, "kopuk", [-1]], [326.0, "barikat", [0]],
	[346.0, "cekic", [0]], [358.0, "cekic", [-1]], [359.0, "cekic", [1]], [374.0, "kopuk", [-1, 0, 1]], [390.0, "cekic", [1]],
	[418.0, "barikat", [-1, 0]], [434.0, "kopuk", [1]], [435.0, "barikat", [0]], [450.0, "barikat", [0, 1]], [466.0, "kopuk", [-1, 0, 1]], [480.0, "barikat", [0]],
]
## Para dizileri: [bas, ray, adet, zıplama payı]
const PARALAR := [
	[14.0, 0, 4, 0.0], [36.0, 1, 4, 0.0], [52.0, 1, 3, 0.0], [66.0, 1, 5, 1.5], [90.0, -1, 5, 0.0], [106.0, 1, 4, 0.0], [122.0, -1, 4, 0.0], [151.0, 0, 5, 1.5],
	[172.0, 1, 6, 0.0], [198.0, 1, 5, 0.0], [228.0, -1, 4, 0.0], [258.0, 0, 3, 0.0], [271.0, -1, 5, 0.0], [292.0, -1, 4, 0.0], [322.0, 1, 4, 0.0],
	[342.0, -1, 3, 0.0], [355.0, 0, 3, 0.0], [368.0, 0, 5, 1.5], [386.0, -1, 4, 0.0], [414.0, 1, 3, 0.0], [430.0, -1, 4, 0.0], [446.0, -1, 4, 0.0], [460.0, 1, 5, 1.5], [484.0, 1, 5, 0.0], [502.0, 0, 4, 0.0],
]
const PENCE_S := 206.0                ## köstebeğin rayları parçaladığı yer

var serit := 0
var vagoncular: Array[Dictionary] = []

var _gecis := 1.0
var _bas_x := 0.0
var _yerde := true
var _olaylar: Array[Array] = []       # [s, Callable], sıralı
var _sarkaclar: Array[Dictionary] = []
var _kostebek: Kostebek
var _pence_raylari: Array[Node3D] = []
var _ses: AudioStreamPlayer3D
var _fener: SpotLight3D
var _sarsinti := 0.0
var _r := RandomNumberGenerator.new()


# --- döşeme ----------------------------------------------------------------

func kur(noktalar: Array) -> void:
	rota = Rota.kur(noktalar)
	genis = RAY
	bitis = 2.0
	_r.seed = 21
	var kopuk := {-1: [], 0: [], 1: []}
	for e: Array in ENGELLER:
		for r: int in e[2]:
			match e[1]:
				"barikat":
					_barikat(e[0], r)
				"kopuk":
					_kopuk(e[0], r, kopuk[r])
				"cekic":
					_cekic(e[0], r)
	# köstebeğin parçalayacağı raylar ayrı döşenir, vurunca kaybolur
	for r: int in [-1, 0]:
		var no := int(PENCE_S / Raylar.BOY)
		kopuk[r].append_array([no - 1, no, no + 1])
		_pence_raylari.append(Raylar.dose(rota, (no - 1) * Raylar.BOY, (no + 2) * Raylar.BOY, r * RAY))
	for r: int in kopuk:
		Raylar.dose(rota, 0.0, rota.uzunluk, r * RAY, kopuk[r])
	_iskeleyi_kur()
	_tuneli_suse()
	_hazine_oyugu()
	_mavi_oyuk()
	for p: Array in PARALAR:
		for i: int in p[2]:
			var u: float = float(i) / maxf(1.0, float(p[2]) - 1.0)
			para_koy(p[0] + i * 2.6, p[1] * RAY, float(p[3]) * 4.0 * u * (1.0 - u))
	_olaylar = [
		[84.0, _kostebek_uyanir],
		[160.0, _kostebek_tirmanir],
		[238.0, _vagoncu_ekle.bind(-1)],
		[284.0, _vagoncu_ekle.bind(1)],
		[300.0, _vagoncu_ekle.bind(-1)],
		[402.0, _vagoncu_ekle.bind(1)],
		[409.0, _vagoncu_ekle.bind(-1)],
	]


func _engel_ekle(ps: float, r: int, tur: String, y0: float, h: float, yari: float, dugum: Node3D) -> Dictionary:
	var e := {"s": ps, "x": r * RAY, "y": y0, "r": yari, "gx": 0.9, "h": h, "dugum": dugum, "tur": tur, "serit": r}
	engeller.append(e)
	return e


func _barikat(ps: float, r: int) -> void:
	var m := Mekan.model_ac("barikat")
	add_child(m)
	m.global_transform = Transform3D(rota.cerceve(ps) * Basis(Vector3.UP, PI + _r.randf_range(-0.12, 0.12)), rota.nokta(ps, r * RAY, 0.10))
	_engel_ekle(ps, r, "barikat", 0.0, 2.3, 0.6, m)
	Mekan.simdiki.isik(rota.nokta(ps - 0.8, r * RAY, 2.4), Color(1.0, 0.16, 0.08), 2.2, 5.5, false, m)


func _kopuk(ps: float, r: int, bos: Array) -> void:
	var no := int(ps / Raylar.BOY)
	bos.append_array([no - 1, no, no + 1])
	_kopuk_uclar(no, r)
	_engel_ekle(no * Raylar.BOY + 2.0, r, "kopuk", -8.0, 8.35, 1.7, null)


## Kopan yerin iki yanındaki kıvrılmış uçlar.
func _kopuk_uclar(no: int, r: int) -> Array[Node3D]:
	var uclar: Array[Node3D] = []
	for giden: bool in [true, false]:
		var s0 := (no - 1) * Raylar.BOY + 2.1 if giden else (no + 2) * Raylar.BOY - 2.1
		var m := Mekan.model_ac("kopuk_ray")
		add_child(m)
		m.global_transform = Transform3D(rota.cerceve(s0) * Basis(Vector3.UP, PI if giden else 0.0), rota.nokta(s0, r * RAY, -0.02))
		uclar.append(m)
	return uclar


## Tavandan sarkan çekiç: uzaktan sallanır görünür ama sen oraya varınca hep aynı rayın üstündedir.
func _cekic(ps: float, r: int) -> void:
	var kanca := Node3D.new()
	add_child(kanca)
	kanca.global_transform = Transform3D(rota.cerceve(ps), rota.nokta(ps, 0.0, SARKAC + 1.2))
	var m := Mekan.model_ac("cekic")
	m.scale = Vector3.ONE * 0.58
	m.rotation_degrees = Vector3(180, 90, 0)
	kanca.add_child(m)
	m.position.y = -SARKAC + 5.2
	var kiris := MeshInstance3D.new()
	var k := BoxMesh.new()
	k.size = Vector3(17.0, 0.6, 0.6)
	k.material = load("res://malzeme/ahsap_koyu.tres")
	kiris.mesh = k
	add_child(kiris)
	kiris.global_transform = Transform3D(rota.cerceve(ps), rota.nokta(ps, 0.0, SARKAC + 1.4))
	var e := _engel_ekle(ps, r, "cekic", 0.0, 6.0, 0.9, m)
	_sarkaclar.append({"kanca": kanca, "engel": e, "faz": 0.0 if _r.randf() < 0.5 else PI})


## Rayların altı boşsa kibritten ayaklar ve boyuna kirişler taşır.
func _iskeleyi_kur() -> void:
	var m := Mekan.model_ac("iskele")
	var ag: Mesh = (m.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	m.free()
	var kirisler: Array[Transform3D] = []
	var ayaklar: Array[Transform3D] = []
	var bos := ENGELLER.filter(func(e: Array) -> bool: return e[1] == "kopuk" and (e[2] as Array).size() == 3).map(func(e: Array) -> float: return e[0])
	var ps := 4.0
	while ps < rota.uzunluk:
		var c := Mekan.simdiki.kabuga(rota.yer(ps) + Vector3.UP * 0.6, Vector3.DOWN)
		var derin: float = rota.yer(ps).y - (c.position as Vector3).y if not c.is_empty() else 30.0
		if derin > 1.6 and not bos.any(func(b: float) -> bool: return absf(b + 1.0 - ps) < 4.5):
			var on := rota.ileri(ps) * Vector3(1, 0, 1)
			var don := Basis.looking_at(on.normalized())
			for i in ceili(derin / 9.0):
				ayaklar.append(Transform3D(don * Basis.from_scale(Vector3.ONE * (1.0 + 0.36 * i)), rota.yer(ps) + Vector3.DOWN * (0.05 + 9.0 * i * (1.0 + 0.18 * (i - 1)))))
			for r in [-1.42, -0.62, 0.62, 1.42]:
				kirisler.append(Raylar.parca_yeri(rota, ps - 2.0, r * RAY, -0.28))
				kirisler.append(Raylar.parca_yeri(rota, ps + 2.0, r * RAY, -0.28))
		ps += 8.0
	var kutu := BoxMesh.new()
	kutu.size = Vector3(0.36, 0.34, 4.1)
	kutu.material = load("res://malzeme/ahsap_koyu.tres")
	for liste: Array in [[ag, ayaklar], [kutu, kirisler]]:
		var yerler: Array[Transform3D] = liste[1]
		for i in range(0, yerler.size(), 24):
			add_child(AmpulDizisi.coklu(liste[0], yerler.slice(i, i + 24), [], 170.0))


## Dar tünellerde destekler ve üstlerinden geçen renkli ampuller: hız hissi verir, dönemeci önceden gösterir.
func _tuneli_suse() -> void:
	var m := Mekan.simdiki
	var ip: Array[Vector3] = []
	var ps := 9.0
	var taraf := 1.0
	while ps < rota.uzunluk - 6.0:
		var t := m.kabuga(rota.yer(ps) + Vector3.UP, Vector3.UP)
		var tavan: float = (t.position as Vector3).y - rota.yer(ps).y if not t.is_empty() else 30.0
		var yanlar := [m.kabuga(rota.yer(ps) + Vector3.UP * 2.0, rota.yan(ps)), m.kabuga(rota.yer(ps) + Vector3.UP * 2.0, -rota.yan(ps))]
		if tavan < 9.5 and yanlar.all(func(c: Dictionary) -> bool: return not c.is_empty() and (c.position as Vector3).distance_to(rota.yer(ps)) < 8.5):
			var d := Mekan.model_ac("destek")
			add_child(d)
			Mekan.malzeme_degis(d, "kibrit", "ahsap_maden")
			Mekan.malzeme_degis(d, "ahsap_acik", "ahsap_maden")
			d.global_transform = Transform3D(Basis.looking_at((rota.ileri(ps) * Vector3(1, 0, 1)).normalized()) * Basis.from_scale(Vector3(1.66, 1.34, 1.5)), rota.yer(ps) + Vector3.DOWN * 0.15)
			Mekan.uzakta_gizle(d, 110.0)
			ip.append(rota.nokta(ps, 3.6 * taraf, 5.9))
			taraf = -taraf
		else:
			if ip.size() > 1:
				AmpulDizisi.ger(ip.duplicate(), 1.25, 0.8, 1.5)
			ip.clear()
		ps += 12.5
	if ip.size() > 1:
		AmpulDizisi.ger(ip, 1.25, 0.8, 1.5)
	# köstebeğin düşürdükleri: duvar diplerinde
	# [model, ölçek, yerden yükseklik, dönüş, yarı eni]
	var esyalar := [["para", 0.8, 0.75, Vector3(76, 0, 0), 0.2], ["misket_1", 0.42, -0.1, Vector3.ZERO, 0.5], ["dugme", 1.0, 0.75, Vector3(76, 0, 0), 0.2], ["raptiye", 0.8, 0.4, Vector3(140, 0, 20), 0.45], ["misket_3", 0.36, -0.1, Vector3.ZERO, 0.45],
		["makara_2", 0.32, 0.45, Vector3(90, 90, 0), 0.5], ["atac", 0.9, 0.6, Vector3(82, 0, 0), 0.2], ["konserve", 0.26, -0.05, Vector3(0, 40, 0), 0.55], ["tahta_kup_1", 0.34, -0.1, Vector3(0, 30, 0), 0.6], ["para", 0.6, 0.55, Vector3(70, 0, 0), 0.25]]
	ps = 15.0
	var no := 0
	while ps < rota.uzunluk - 20.0:
		var c := m.kabuga(rota.yer(ps) + Vector3.UP * 0.9, rota.yan(ps) * taraf)
		var e: Array = esyalar[no % esyalar.size()]
		var yeri := Vector2(rota.yer(ps).x, rota.yer(ps).z).distance_to(Vector2((c.position as Vector3).x, (c.position as Vector3).z)) - float(e[4]) * 0.8 if not c.is_empty() else 99.0
		if yeri < 7.0 and yeri - float(e[4]) > 4.3:
			var o := Mekan.model_ac(e[0])
			add_child(o)
			o.scale = Vector3.ONE * float(e[1])
			o.global_position = m.zemine(rota.yer(ps) + rota.yan(ps) * taraf * yeri, float(e[2]))
			o.rotation_degrees = (e[3] as Vector3) + Vector3(0, rad_to_deg(atan2(-rota.yan(ps).x * taraf, -rota.yan(ps).z * taraf)), 0)
			Mekan.uzakta_gizle(o, 70.0)
			no += 1
		taraf = -taraf
		ps += 9.0


## İlk büyük oyuk: dibinde köstebeğin yıllardır biriktirdiği altın parıltılı hazine.
func _hazine_oyugu() -> void:
	var m := Mekan.simdiki
	var o := m.zemine(Vector3(-88.0, -61.0, -112.0))
	m.call("yigin", o + Vector3(3, 0, 2), 17.0, 11.0, 420, 4.6)
	for a: Array in [["ordek", Vector3(-9, 8.2, -9), Vector3(8, 40, -10), 1.25], ["kosteklisaat", Vector3(9, 10.4, -5), Vector3(-30, 30, 14), 1.7], ["misket_1", Vector3(13, 5.0, 11), Vector3.ZERO, 2.4], ["tahta_kup_1", Vector3(-12, 5.6, 9), Vector3(14, 30, 8), 2.0],
			["kasik", Vector3(4, 11.4, 9), Vector3(-34, 60, 0), 0.9], ["calarsaat", Vector3(-2, 10.6, 0), Vector3(-16, 200, 8), 1.1], ["dugme", Vector3(15, 6.0, -11), Vector3(40, 30, 0), 4.0], ["makara_1", Vector3(-15, 2.4, -2), Vector3(70, 30, 0), 1.7]]:
		var e := Mekan.model_ac(a[0])
		add_child(e)
		e.scale = Vector3.ONE * float(a[3])
		e.global_position = o + a[1]
		e.rotation_degrees = a[2]
	var isik := m.isik(o + Vector3(4, 19.0, 3), Color(1.0, 0.66, 0.22), 16.0, 44.0, true, self)
	isik.light_volumetric_fog_energy = 2.2
	isik.distance_fade_enabled = false
	m.isik(o + Vector3(-14, 9.0, 13), Color(1.0, 0.50, 0.16), 9.0, 26.0, false, self).distance_fade_enabled = false
	_huzme(rota.yer(196.0) + Vector3(5, 15.5, -3), rota.yer(202.0) + Vector3(-6, -6, 0), Color(1.0, 0.82, 0.58), 14.0, 30.0)
	for ip: Array in [[Vector3(-27, 34, -14), Vector3(26, 38, 12)], [Vector3(-24, 40, 18), Vector3(27, 33, -16)]]:
		var a := m.kabuga(o + Vector3(0, (ip[0] as Vector3).y, 0), ((ip[0] as Vector3) * Vector3(1, 0, 1)).normalized())
		var b := m.kabuga(o + Vector3(0, (ip[1] as Vector3).y, 0), ((ip[1] as Vector3) * Vector3(1, 0, 1)).normalized())
		if not a.is_empty() and not b.is_empty():
			AmpulDizisi.ger([a.position, b.position] as Array[Vector3], 2.4, 3.2, 2.6)


## İkinci oyuk: tavandaki çatlaklardan ay ışığı süzülür, kirişlerden dev çekiçler sallanır.
func _mavi_oyuk() -> void:
	var m := Mekan.simdiki
	_huzme(rota.yer(352.0) + Vector3(6, 19.0, 4), rota.yer(362.0) + Vector3(0, -4, 0), Color(0.46, 0.72, 1.0), 20.0, 34.0)
	_huzme(rota.yer(380.0) + Vector3(-7, 18.0, 2), rota.yer(388.0) + Vector3(0, -6, 0), Color(0.50, 0.86, 1.0), 16.0, 28.0)
	m.isik(rota.yer(366.0) + Vector3(0, -15, 0), Color(0.30, 0.36, 1.0), 10.0, 36.0, false, self).distance_fade_enabled = false
	m.isik(rota.yer(338.0) + Vector3(0, 5, 0), Color(0.62, 0.40, 1.0), 4.0, 20.0, false, self)


func _huzme(yer: Vector3, bak: Vector3, renk: Color, enerji: float, aci: float) -> void:
	var g := SpotLight3D.new()
	add_child(g)
	g.global_position = yer
	g.look_at(bak, Vector3.UP if absf((bak - yer).normalized().y) < 0.99 else Vector3.RIGHT)
	g.light_color = renk
	g.light_energy = enerji
	g.light_volumetric_fog_energy = 2.4
	g.spot_range = 60.0
	g.spot_angle = aci
	g.spot_attenuation = 0.45
	g.shadow_enabled = true


# --- sürüş -----------------------------------------------------------------

func basla(k: Kahraman, b: Node3D) -> void:
	k.binek_durusu = ""      # vagonda ayakta durur
	super(k, b)
	hiz = 3.0
	k.kamera.egim = -0.24
	k.kamera.binek_uzakligi = 6.4
	k.kamera.hiz_acisi = 9.0
	_fener = SpotLight3D.new()       # vagonun ön feneri
	_fener.position = Vector3(0.0, 1.25, 1.75)
	_fener.rotation_degrees = Vector3(-7, 180, 0)
	_fener.light_color = Color(1.0, 0.86, 0.62)
	_fener.light_energy = 9.0
	_fener.light_volumetric_fog_energy = 1.1
	_fener.spot_range = 48.0
	_fener.spot_angle = 31.0
	_fener.spot_attenuation = 0.7
	_fener.shadow_enabled = true
	b.add_child(_fener)
	_ses = Ses.dongu(b, "ray", -3.0, 14.0)
	if is_instance_valid(Pet.yaninda):
		Pet.yaninda.visible = false
	Ekran.ogret([["sola", "Sol raya sıçra"], ["saga", "Sağ raya sıçra"], ["zipla", "Zıpla"], ["vurus", "Vur"]], 9.0)


func taban(_x: float) -> float:
	return 0.12


func _physics_process(dt: float) -> void:
	super(dt)
	if not suruyor:
		return
	while not _olaylar.is_empty() and s >= float(_olaylar[0][0]):
		(_olaylar.pop_front()[1] as Callable).call()
	_vagonculari_yurut(dt)


func ilerle(dt: float, _yana: float) -> void:
	var istenen := lerpf(HIZLAR.x, HIZLAR.y, clampf(s / rota.uzunluk, 0.0, 1.0))
	hiz = move_toward(hiz, istenen, (6.0 if hiz < istenen else 14.0) * dt)
	if kahraman.girdi_acik():
		if Input.is_action_just_pressed("sola"):
			raya_gec(serit - 1)
		elif Input.is_action_just_pressed("saga"):
			raya_gec(serit + 1)
	_gecis = minf(1.0, _gecis + dt / GECIS)
	var yeni := lerpf(_bas_x, serit * RAY, smoothstep(0.0, 1.0, _gecis))
	hiz_x = (yeni - x) / dt
	if _yerde and kahraman._tuket("zipla"):
		hiz_y = ZIPLAMA
		_yerde = false
		Ses.cal("zipla", Vector3.INF, -4.0)
		Efekt.sac("kivilcim", binek.global_position, 10, Vector3.UP, 4.0, 0.8)
	if not _yerde:
		hiz_y -= YERCEKIMI * dt
		y += hiz_y * dt
		if y <= 0.0:
			_yerde = true
			_indi()
	else:
		y = 0.42 * sin(PI * _gecis) if _gecis < 1.0 else 0.0
	_sarsinti = maxf(0.0, _sarsinti - dt)
	Efekt.sarsinti = maxf(Efekt.sarsinti, 0.13 + 0.25 * _sarsinti)
	if y < 0.05:
		if randf() < 0.55:
			var t := binek.global_transform
			Efekt.sac("kivilcim", t * Vector3(0.7 if randf() < 0.5 else -0.7, 0.32, -1.0), 1, -rota.ileri(s) + Vector3.UP * 0.4, 5.0, 0.4, 0.8)
	if _ses:
		_ses.volume_db = -3.0 if y < 0.05 else -28.0
		_ses.pitch_scale = 0.6 + hiz * 0.027


## Yandaki raya sıçrar. Orada bir madenci varsa vagonlar çarpışır.
func raya_gec(yeni: int) -> void:
	if absi(yeni) > 1 or _gecis < 0.72:
		return
	_bas_x = x
	serit = yeni
	_gecis = 0.0
	Ses.cal("metal", Vector3.INF, -8.0, 1.3)
	Efekt.sac("kivilcim", binek.global_position + Vector3.UP * 0.3, 16, Vector3.UP, 5.0, 0.9)
	for v in vagoncular:
		if int(v.serit) == yeni and absf(float(v.s) - s) < 3.4 and is_instance_valid(v.d):
			_tokustur(v)


func _indi() -> void:
	y = 0.0
	hiz_y = 0.0
	Efekt.sars(0.35)
	Ses.cal("metal", Vector3.INF, -5.0, 0.9)
	Efekt.sac("kivilcim", binek.global_position + Vector3.UP * 0.3, 22, Vector3.UP - rota.ileri(s), 6.0, 0.8)


func yerlestir(dt: float) -> void:
	super(dt)
	var burun := clampf(hiz_y * 0.035, -0.3, 0.3) if not _yerde else 0.0
	binek.global_basis = binek.global_basis * Basis(Vector3.RIGHT, -burun)
	for ad: String in ["teker_on", "teker_arka"]:
		var t := binek.find_child(ad, true, false) as Node3D
		if t:
			t.rotation.x += hiz * dt / 0.33
	kahraman.global_position = binek.global_transform * Vector3(0.0, 0.76, -0.15)


func _process(dt: float) -> void:
	super(dt)
	for a in _sarkaclar:
		var ara: float = float(a.engel.s) - s
		var px: float = float(a.engel.x) + 5.6 * sin(TAU * ara / 40.0 + float(a.faz)) * clampf(ara / 9.0, 0.0, 1.0)
		(a.kanca as Node3D).rotation.z = asin(clampf(px / SARKAC, -0.95, 0.95))


func carpti(e: Dictionary) -> void:
	var on := rota.ileri(s)
	_sarsinti = 0.6
	Efekt.sars(0.6)
	match e.tur:
		"barikat":
			hiz *= 0.5
			_firlat(e.dugum, on * 14.0 + Vector3.UP * 6.0)
			Ses.cal("catla", binek.global_position, 3.0)
			Efekt.sac("tane", binek.global_position + on + Vector3.UP, 26, Vector3.UP + on, 7.0, 0.8, 1.3)
			e.h = 0.0
		"kopuk":
			hiz *= 0.55
			hiz_y = 6.5
			_yerde = false
			y = maxf(y, 0.05)
			Ses.cal("metal", binek.global_position, 4.0, 0.6)
			Efekt.sac("kivilcim", binek.global_position, 40, Vector3.UP - on, 8.0, 0.8, 1.3)
		"cekic":
			hiz *= 0.5
			Ses.cal("kalkan", binek.global_position, 5.0, 0.55)
			Efekt.sac("kivilcim", binek.global_position + Vector3.UP * 1.5, 36, Vector3.UP - on, 8.0, 0.9, 1.3)
		"kostebek":
			hiz *= 0.4
			_bas_x = x
			serit = mini(1, serit + 1)
			_gecis = 0.0
			Ses.cal("gumbur", binek.global_position, 0.0, 1.3)
	kahraman.hasar_al(Hasar.yeni(9.0 * Oyun.bolum_carpani(), "carpma", on, 0.0, binek.global_position))


## Modelin ağını enkaz olarak savurur.
func _firlat(m: Node3D, hiz_: Vector3) -> void:
	if not is_instance_valid(m):
		return
	for g: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		var e: Enkaz = Mekan.ekle(Enkaz.new(), g.global_position)
		e.kur(g, hiz_ + Vector3(randf_range(-1, 1), randf_range(0, 2), randf_range(-1, 1)))
	m.queue_free()


# --- madenci vagonları -----------------------------------------------------

func _vagoncu_ekle(taraf: int) -> void:
	var r := taraf if taraf != serit else (0 if serit != 0 else -taraf)
	var v := Mekan.model_ac("vagon")
	add_child(v)
	var d := Dusman.uret("madenci") as Madenci
	d.vagonda = true
	Mekan.ekle(d, rota.nokta(s - 24.0, r * RAY, 1.6))
	d.collision_mask = 0
	d.uyandir()
	var bilgi := {"d": d, "v": v, "s": s - 24.0, "serit": r, "x": r * RAY, "hal": "yanas", "an": 0.0, "can": d.can, "egil": 0.0, "y": 0.0, "hy": 0.0, "bakti": -1.0}
	vagoncular.append(bilgi)
	d.oldu.connect(_vagoncu_dustu.bind(bilgi))
	Ses.dongu(v, "ray", -8.0, 9.0).pitch_scale = 1.2
	if vagoncular.size() == 1:
		Ses.cal("uyari", Vector3.INF, 0.0, 0.8)
		Ekran.bildir("Madenciler vagonla geliyor!", Tema.KIRMIZI)
		Ekran.ogret([["vurus", "Yanaşınca vur"]], 5.0)


func _vagoncu_dustu(v: Dictionary) -> void:
	vagoncular.erase(v)
	if is_instance_valid(v.v):
		var yan: Vector3 = rota.yan(float(v.s)) * signf(float(v.x) - x + 0.01)
		_firlat(v.v, rota.ileri(s) * hiz * 0.7 + Vector3.UP * 5.0 + yan * 4.0)
		Ses.cal("metal", Vector3.INF, 0.0, 0.7)


## Bizim vagonla toslaşan madenci savrulur, canı yanar.
func _tokustur(v: Dictionary) -> void:
	var d: Madenci = v.d
	var yan := signf(float(v.x) - _bas_x + 0.01)
	Efekt.sars(0.5)
	Ses.cal("metal", Vector3.INF, 3.0, 0.7)
	Efekt.sac("kivilcim", d.global_position, 30, Vector3.UP, 7.0, 0.9, 1.2)
	var h := Hasar.yeni(d.en_cok_can * 0.55, "guc", rota.yan(s) * yan, 6.0, d.global_position)
	h.agir = true
	d.hasar_al(h)
	if not d.vurulabilir():
		return
	var kacis := int(v.serit) + int(yan)
	if absi(kacis) <= 1:
		v.serit = kacis
	else:
		v.hal = "geri"      # yanda yer yoksa geride kalır
		v.an = 0.0


func _vagonculari_yurut(dt: float) -> void:
	for v: Dictionary in vagoncular.duplicate():
		var d: Madenci = v.d
		if not is_instance_valid(d) or not d.vurulabilir():
			continue
		v.an += dt
		if d.can < float(v.can):      # vurulunca saldırısı yarıda kalır
			v.can = d.can
			if v.hal == "hazir":
				v.hal = "dinlen"
				v.an = 0.0
		var ara: float = float(v.s) - s
		var vuran := vagoncular.filter(func(o: Dictionary) -> bool: return o != v and o.hal in ["hazir", "vur"]).size()
		match v.hal:
			"yanas":
				if absf(ara - 0.7) < 1.4 and v.an > 0.9 and absi(int(v.serit) - serit) == 1 and vuran == 0 and not Dovus.dur:
					v.hal = "hazir"
					v.an = 0.0
					d._uyar(d.global_position + Vector3.UP * 0.4)
			"hazir":
				var u := clampf(float(v.an) / (0.95 * d._uyari_carpani()), 0.0, 1.0)
				d.govde.parlama = smoothstep(0.0, 0.4, u) * (0.75 + 0.25 * sin(d.ani * 30.0))
				d.matkap_hizi = lerpf(6.0, 46.0, u)
				v.egil = lerpf(float(v.egil), -0.7 * signf(x - float(v.x)), 1.0 - exp(-7.0 * dt))
				if u >= 1.0:
					v.hal = "vur"
					v.an = 0.0
					v.yon = signf(x - float(v.x) + 0.001)
					v.degdi = false
					Ses.cal("dalis_ari", d.global_position, 2.0, 0.9)
			"vur":
				v.egil = lerpf(float(v.egil), 2.1 * float(v.yon), 1.0 - exp(-22.0 * dt))
				if v.an > 0.07 and not v.degdi and absf(ara) < 3.2 and y < 1.0 and absf(float(v.x) + RAY * float(v.yon) - x) < 1.2:
					v.degdi = true
					Efekt.sac("kivilcim", kahraman.global_position + Vector3.UP * 0.6, 20, Vector3.UP, 6.0, 0.9)
					kahraman.hasar_al(Hasar.yeni(d.hasar, "sokma", rota.yan(s) * float(v.yon), 0.0, kahraman.global_position))
				if v.an > 0.34:
					v.hal = "dinlen"
					v.an = 0.0
			"dinlen":
				d.govde.parlama = 0.0
				d.matkap_hizi = lerpf(d.matkap_hizi, 4.0, 4.0 * dt)
				v.egil = lerpf(float(v.egil), 0.0, 1.0 - exp(-4.0 * dt))
				if v.an > 1.5:
					v.hal = "yanas"
					v.an = 0.0
			"geri":
				if v.an > 1.4:
					v.hal = "yanas"
					v.an = 0.0
		_vagoncu_yolu(v, dt, ara)


## Madenci engeli görünce raydan kaçar ya da atlar; iki yan da doluysa barikata çarpar.
func _vagoncu_yolu(v: Dictionary, dt: float, ara: float) -> void:
	var d: Madenci = v.d
	var hedef_ara := -12.0 if v.hal == "geri" else 0.7
	v.s = float(v.s) + maxf(4.0, hiz + clampf((hedef_ara - ara) * 1.7, -7.0, 9.0)) * dt
	for e in engeller:
		if int(e.serit) != int(v.serit) or float(e.h) <= 0.0 or float(e.s) < float(v.s) - 1.0 or float(e.s) - float(v.s) > 10.0:
			continue
		if float(e.s) - float(v.s) < 0.9:
			if e.tur == "barikat" and float(v.y) < 0.2:
				_firlat(e.dugum, rota.ileri(s) * 12.0 + Vector3.UP * 5.0)
				e.h = 0.0
				d.hasar_al(Hasar.yeni(d.en_cok_can * 2.0, "guc", -rota.ileri(s), 4.0, d.global_position))
				return
		elif e.tur == "kopuk":
			if float(e.s) - float(v.s) < 4.6 and float(v.y) <= 0.0:
				v.hy = ZIPLAMA * 0.9
				v.y = 0.01
		elif float(v.bakti) != float(e.s):
			v.bakti = e.s
			for r: int in [0, int(v.serit) + 1, int(v.serit) - 1]:
				if absi(r) <= 1 and absi(r - int(v.serit)) == 1 and r != serit and not _dolu(r, float(e.s)) and randf() < 0.75:
					v.serit = r
					break
	if float(v.y) > 0.0:
		v.hy = float(v.hy) - YERCEKIMI * dt
		v.y = maxf(0.0, float(v.y) + float(v.hy) * dt)
	# oyuncu uzak raya geçtiyse ortaya yaklaşır
	if absi(int(v.serit) - serit) == 2 and v.hal == "yanas" and not _dolu(0, float(v.s) + 7.0) and float(v.an) > 0.7:
		v.serit = 0
	v.x = move_toward(float(v.x), int(v.serit) * RAY, 9.0 * dt)
	var arac: Node3D = v.v
	var c := rota.cerceve(float(v.s))
	var yatis: float = float(v.egil) * -0.16
	arac.global_transform = Transform3D((c * Basis(Vector3.BACK, yatis)).orthonormalized() * Basis(Vector3.UP, PI), rota.nokta(float(v.s), float(v.x), float(v.y) + 0.12))
	for ad: String in ["teker_on", "teker_arka"]:
		(arac.find_child(ad, true, false) as Node3D).rotation.x += hiz * dt / 0.33
	d.global_position = rota.nokta(float(v.s), float(v.x) + float(v.egil), float(v.y) + 1.85 - 0.15 * absf(float(v.egil)))
	var bak := kahraman.global_position - d.global_position
	d.rotation.y = lerp_angle(d.rotation.y, atan2(bak.x, bak.z) if v.hal in ["hazir", "vur"] else atan2(rota.ileri(s).x, rota.ileri(s).z), 1.0 - exp(-9.0 * dt))


func _dolu(r: int, ps: float) -> bool:
	return engeller.any(func(e: Dictionary) -> bool: return int(e.serit) == r and float(e.h) > 0.0 and absf(float(e.s) - ps) < 5.0)


# --- köstebek --------------------------------------------------------------

## Arkadaki duvar patlar, köstebek burnunu uzatır. Kamera kısa bir an öne geçip geriye bakar.
func _kostebek_uyanir() -> void:
	_kostebek = Kostebek.new()
	add_child(_kostebek)
	_kostebek.kosuyor = 1.0
	var geri := 15.0
	Ses.ozel_muzik("boss")
	Ses.cal("gumbur", Vector3.INF, 3.0, 0.7)
	Efekt.sars(1.0)
	Sinema.basla(false)
	_kostebek.isiklandir(7.0)
	Sinema.kamera(rota.nokta(s + 26.0, -1.7, 1.9), binek, 62.0)
	var t := 0.0
	var bagirdi := false
	while t < 1.75 and is_inside_tree():
		t += get_process_delta_time()
		geri = lerpf(17.0, 12.0, t / 1.75)
		_kostebegi_koy(s - geri)
		if not bagirdi and t > 0.25:
			bagirdi = true
			_kostebek.bagir()
			_tas_dok(rota.yer(s - 8.0), 7)
		if randf() < 0.5:
			Efekt.sac("toz", rota.nokta(s - geri + 6.0, _r.randf_range(-4, 4), 0.6), 2, Vector3.UP, 4.0, 0.8, 1.8, 1.0)
		await get_tree().process_frame
	if not is_inside_tree():
		return
	_kostebegi_koy(s - 24.0)
	await Sinema.bitir(0.0)
	Ekran.bildir("Köstebek uyandı! Durma!", Tema.KIRMIZI)
	kahraman.beden.duygu = "korku"
	t = 0.0
	while t < 1.2 and is_inside_tree():      # kameranın gerisinde kalır, sesi ve tozu gelir
		t += get_process_delta_time()
		_kostebegi_koy(s - lerpf(24.0, 44.0, t / 1.2))
		await get_tree().process_frame
	if is_instance_valid(_kostebek):
		_kostebek.queue_free()
		_kostebek = null


func _kostebegi_koy(ps: float) -> void:
	if is_instance_valid(_kostebek):
		_kostebek.global_transform = Transform3D(rota.cerceve(ps) * Basis(Vector3.UP, PI), rota.nokta(ps, 0.0, 1.5))


## Büyük oyukta iskeleye tırmanır, pençesiyle iki rayı parçalar.
func _kostebek_tirmanir() -> void:
	var k := Kostebek.new()
	add_child(k)
	_kostebek = k
	var on := rota.ileri(PENCE_S)
	var son := rota.nokta(PENCE_S + 8.5, -9.4, -1.6)
	k.global_position = son + Vector3.DOWN * 17.0
	k.rotation = Vector3(-0.80, atan2(-on.x, -on.z) + 0.25, 0.0)
	k.bakis = Vector3(0.62, 0.15, 0.0)
	k.kollar.sag = Vector3(-0.7, 0.0, 0.0)
	k.isiklandir(8.0)
	Ses.cal("gumbur", son, 4.0, 0.8)
	Efekt.sars(0.6)
	var t := k.create_tween()
	t.tween_property(k, "global_position", son, 0.95).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_callback(k.bagir.bind(1.1))
	for r: int in [-1, 0]:
		_kizil_ray(r)
	_engel_ekle(PENCE_S + 7.0, -1, "kostebek", 0.0, 12.0, 6.0, null)
	k.get_tree().create_timer(1.05).timeout.connect(func() -> void:
		if is_instance_valid(k):
			k.vur("sol", 0.35, _raylar_parcalandi))
	await get_tree().create_timer(6.0).timeout
	if is_instance_valid(k):
		k.queue_free()


## Parçalanacak raylar önceden kızarır.
func _kizil_ray(r: int) -> void:
	for i in 5:
		var o := Mekan.simdiki.isik(rota.nokta(PENCE_S - 6.0 + i * 3.0, r * RAY, 0.7), Color(1.0, 0.12, 0.04), 0.0, 4.2, false, self)
		var t := o.create_tween().set_loops(5)
		t.tween_property(o, "light_energy", 5.0, 0.17)
		t.tween_property(o, "light_energy", 0.8, 0.17)
		t.finished.connect(o.queue_free)


func _raylar_parcalandi() -> void:
	var no := int(PENCE_S / Raylar.BOY)
	var yer := rota.nokta(PENCE_S, -RAY * 0.5, 0.3)
	Ses.cal("patla", yer, 0.0, 1.2)
	Ses.cal("catla", yer, 3.0, 0.8)
	Efekt.sars(0.9)
	Efekt.sac("tane", yer, 60, Vector3.UP, 9.0, 0.9, 1.6, 2.0)
	Efekt.sac("toz", yer, 24, Vector3.UP, 5.0, 0.9, 2.2, 2.0)
	for r in _pence_raylari:
		r.queue_free()
	_pence_raylari.clear()
	for r: int in [-1, 0]:
		_kopuk_uclar(no, r)
		_engel_ekle(no * Raylar.BOY + 2.0, r, "kopuk", -8.0, 8.35, 1.8, null)
		for i in 3:      # havaya savrulan traversler
			var t := MeshInstance3D.new()
			var kutu := BoxMesh.new()
			kutu.size = Vector3(2.3, 0.18, 0.36)
			kutu.material = load("res://malzeme/ahsap_koyu.tres")
			t.mesh = kutu
			add_child(t)
			t.global_position = rota.nokta(PENCE_S + i - 1.0, r * RAY, 0.4)
			_firlat_ag(t, Vector3(randf_range(-4, 4), randf_range(7, 12), randf_range(-4, 4)))


func _firlat_ag(g: MeshInstance3D, hiz_: Vector3) -> void:
	var e: Enkaz = Mekan.ekle(Enkaz.new(), g.global_position)
	e.kur(g, hiz_)
	g.queue_free()


func _tas_dok(yer: Vector3, sayi: int) -> void:
	Efekt.sac("toz", yer + Vector3.UP * 3.0, 18, Vector3.DOWN, 5.0, 0.9, 2.4, 3.0)
	for i in sayi:
		var m := Mekan.model_ac("kaya_%d" % randi_range(1, 3))
		add_child(m)
		m.scale = Vector3.ONE * randf_range(0.35, 0.8)
		m.global_position = yer + Vector3(randf_range(-4, 4), randf_range(3, 6), randf_range(-3, 3))
		_firlat(m, rota.ileri(s) * randf_range(2, 9) + Vector3.UP * randf_range(-1, 4))


# --- bot -------------------------------------------------------------------

func bot(b: Bot) -> void:
	var en_iyi := serit
	var puan := -INF
	for r: int in [-1, 0, 1]:
		var p := -absf(r - serit) * 0.6
		for e in engeller:
			var ara: float = float(e.s) - s
			if int(e.serit) == r and float(e.h) > 0.0 and ara > -0.5 and ara < hiz * 1.25:
				p -= (3.0 if e.tur == "kopuk" else 60.0) / maxf(2.0, ara)
		for v in vagoncular:
			if int(v.serit) == r and absf(float(v.s) - s) < 4.0:
				p += 0.8      # toslamak da vurmaktır
		if p > puan:
			puan = p
			en_iyi = r
	if en_iyi != serit:
		b._bas_an("saga" if en_iyi > serit else "sola", 10)
	for e in engeller:
		var ara: float = float(e.s) - s
		if int(e.serit) == serit and e.tur == "kopuk" and float(e.h) > 0.0 and ara > 0.0 and ara < hiz * 0.33:
			b._bas_an("zipla", 8)
	for v in vagoncular:
		if absf(float(v.s) - s) < 3.0 and absi(int(v.serit) - serit) == 1:
			b._bas_an("vurus", 14)
