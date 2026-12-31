class_name Bahce
extends Node3D
## Barıştan sonra yeşeren Kum Meydanı: çimen, çiçekler, dost arılar, kampta oturan abla ve Kraliçe.
## yesert(r) yeşilliği TOHUM'dan r metreye kadar yayar; son sahne bunu sıfırdan başlatır.

const TOHUM := Vector2(-0.5, 44.6)          ## son tohumun dikildiği yer
const GENIS := 190.0                        ## yeşilliğin son yarıçapı
const KUME := 24.0                          ## birlikte çizilen çimenin karesi
const TUTAM := 24000
const CICEK := 130
const ALAN := Rect2(-97, -102, 184, 184)    ## örtünün kapladığı yer (x, z)
const NOKTA := 184                          ## örtü resminin eni
## Kum kalan yollar
const YOLLAR := [
	[Vector2(0, 58), Vector2(0, 32), Vector2(2, 16), Vector2(0, -10), Vector2(0, -34), Vector2(8, -68)],
	[Vector2(0, -34), Vector2(-16, -58), Vector2(-34, -76), Vector2(-76, -80)],
	[Vector2(2, 10), Vector2(30, 0), Vector2(62, 0)],
	[Vector2(0, 40), Vector2(-24, 31), Vector2(-47, 25)],
	[Vector2(-10, 47), Vector2(0, 50), Vector2(10, 47)]]
const TURLER := ["vaha_pembe", "vaha_beyaz", "vaha_mavi"]

var abla: Karakter
var kralice: DostAri

var _m: Mekan
var _kum: ShaderMaterial
var _cimen: ShaderMaterial
var _g := FastNoiseLite.new()
var _resim: Image
var _cicekler := []                         # [düğüm, duruşu, tohuma uzaklığı]
var _ilk: AcanCicek                         # son tohumdan çıkan çiçek
var _soz := 0


func _ready() -> void:
	name = "Bahce"
	_m = Mekan.simdiki
	_g.seed = 8
	_g.frequency = 0.034
	_ortuyu_kur()
	_kum = (load("res://malzeme/kum.tres") as ShaderMaterial).duplicate()
	_kum.set_shader_parameter("yesil_yer", TOHUM)
	_kum.set_shader_parameter("ortu", ImageTexture.create_from_image(_resim))
	_kum.set_shader_parameter("ortu_alan", Vector4(ALAN.position.x, ALAN.position.y, ALAN.size.x, ALAN.size.y))
	for g: MeshInstance3D in _m.arazi.find_children("*", "MeshInstance3D", true, false):
		g.material_override = _kum
	_cimeni_ek()
	_cicekleri_dik()
	_ilk = AcanCicek.yeni("vaha_beyaz", 0.46, Vector3.RIGHT, 0.0)
	_ilk.position = _m.zemine(TOHUM, -0.05)
	add_child(_ilk)
	IsciAri.sal(Vector3(0, 6.5, 26), 24.0, 4.0, 4)
	IsciAri.sal(Vector3(-6, 6.0, -26), 26.0, 5.0, 4)
	IsciAri.sal(Vector3(-54, 5.0, 26), 13.0, 3.0, 3)
	yesert(GENIS)


# --- örtü -------------------------------------------------------------------

func _ortuyu_kur() -> void:
	var veri := PackedByteArray()
	veri.resize(NOKTA * NOKTA)
	var is_no := WorkerThreadPool.add_group_task(func(j: int) -> void:
		for i in NOKTA:
			var p := ALAN.position + Vector2(i + 0.5, j + 0.5) / NOKTA * ALAN.size
			veri[j * NOKTA + i] = int(_hesapla(p) * 255.0), NOKTA)
	WorkerThreadPool.wait_for_group_task_completion(is_no)
	_resim = Image.create_from_data(NOKTA, NOKTA, false, Image.FORMAT_L8, veri)


## 0 kum, 1 sık çimen.
func _hesapla(p: Vector2) -> float:
	var y := 1000.0
	for yol: Array in YOLLAR:
		for i in yol.size() - 1:
			y = minf(y, p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p, yol[i], yol[i + 1])))
	y = sqrt(y) + _g.get_noise_2d(p.x * 3.0, p.y * 3.0) * 1.6
	var u := 0.72 + _g.get_noise_2d(p.x, p.y) * 0.85
	return clampf(u, 0.0, 1.0) * smoothstep(1.5, 4.6, y)


func ortu(p: Vector2) -> float:
	var u := (p - ALAN.position) / ALAN.size * NOKTA
	if u.x < 0.0 or u.y < 0.0 or u.x >= NOKTA or u.y >= NOKTA:
		return 0.0
	return _resim.get_pixel(int(u.x), int(u.y)).r


func _cimeni_ek() -> void:
	_cimen = ShaderMaterial.new()
	_cimen.shader = load("res://golgelendirici/cimen.gdshader")
	_cimen.set_shader_parameter("merkez", TOHUM)
	var r := RandomNumberGenerator.new()
	r.seed = 31
	var kumeler := {}
	var n := 0
	for deneme in TUTAM * 4:
		if n >= TUTAM:
			break
		var p := Vector2(r.randf_range(-84, 68), r.randf_range(-95, 70))
		var o := ortu(p)
		# oyuncunun gezdiği orta kesim sık, kenarlar seyrek
		if r.randf() > o * lerpf(1.0, 0.35, smoothstep(22.0, 70.0, absf(p.x))):
			continue
		n += 1
		var boy := r.randf_range(0.40, 0.95) * lerpf(0.55, 1.15, o)
		var k := Vector2i((p / KUME).floor())
		if not kumeler.has(k):
			var bos: Array[Transform3D] = []
			kumeler[k] = bos
		(kumeler[k] as Array[Transform3D]).append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3(1.0, boy, 1.0)), Vector3(p.x, _m.arazi.yukseklik(p.x, p.y) - 0.04, p.y)))
	var ag := Cimen.yaprak(4, 0.075)
	for k: Vector2i in kumeler:
		Cimen.ek(self, kumeler[k], ag, _cimen, 78.0)


func _cicekleri_dik() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 17
	var yerler: Array[Vector2] = []
	for deneme in 6000:
		if yerler.size() >= CICEK:
			break
		var p := Vector2(r.randf_range(-82, 66), r.randf_range(-94, 68))
		if ortu(p) < 0.5 or p.distance_to(TOHUM) < 9.0 or p.distance_to(Vaha.GOL) < 15.0 or p.distance_to(Vector2(0, 62)) < 11.0:
			continue
		if yerler.all(func(q: Vector2) -> bool: return q.distance_to(p) > 5.2):
			yerler.append(p)
	for i in yerler.size():
		var p := yerler[i]
		var boy := r.randf_range(0.34, 1.12) * lerpf(0.7, 1.0, smoothstep(6.0, 26.0, absf(p.x)))
		var g := MeshInstance3D.new()
		g.mesh = AcanCicek.acik_ag(TURLER[i % TURLER.size()])
		g.basis = Basis.from_euler(Vector3(r.randf_range(-0.10, 0.10), r.randf() * TAU, r.randf_range(-0.10, 0.10))).scaled(Vector3.ONE * boy)
		g.position = _m.zemine(p, -0.12)
		add_child(g)
		_cicekler.append([g, g.basis, p.distance_to(TOHUM) + r.randf() * 7.0])


# --- yeşerme ----------------------------------------------------------------

## Yeşilliği r metreye kadar yayar.
func yesert(r: float) -> void:
	_kum.set_shader_parameter("yesil_r", r)
	_cimen.set_shader_parameter("yaricap", r)
	for c: Array in _cicekler:
		var u := clampf((r - float(c[2])) / 9.0, 0.0, 1.0)
		var g: MeshInstance3D = c[0]
		g.visible = u > 0.0
		if g.visible:
			g.basis = c[1] * Basis(Vector3.UP, (1.0 - u) * 2.2).scaled(Vector3.ONE * maxf(0.01, u * (1.0 + 0.5 * sin(u * PI))))
	_ilk.visible = r > 0.0
	if r >= GENIS:
		_ilk.canli = 1.0
		_ilk.scale = Vector3.ONE * 0.46


## Son tohumdan çıkan çiçek: u 0'dan 1'e çıkarken topraktan uzar ve açar.
func filiz(u: float) -> void:
	_ilk.visible = u > 0.0
	_ilk.canli = u
	_ilk.scale = Vector3.ONE * 0.46 * maxf(0.02, smoothstep(0.0, 0.7, u))


# --- kamptakiler ------------------------------------------------------------

## Abla ve Kraliçe artık kamptadır; ikisiyle de konuşulur.
func kampa_yerles() -> void:
	if abla == null:
		abla = _m.karakter("prenses", _m.zemine(TOHUM + Vector2(-1.9, 1.5)), 40.0)
		abla.beden.duygu = "mutlu"
		_m.etkilesim(abla.position + Vector3.UP * 0.7, "Ablanla konuş", _abla_konus, 2.5)
	if kralice == null:
		kralice = DostAri.yeni("kralice", 1.05, 0.0, "kralice")
		add_child(kralice)
		kralice.position = _m.zemine(TOHUM + Vector2(2.2, -0.9), 0.95)
		_m.etkilesim(kralice.position, "Kraliçe'yle konuş", _kralice_konus, 2.5)


func _abla_konus() -> void:
	var k := _m.kahraman
	k.don(abla.global_position)
	Sinema.basla()
	var f := ((k.global_position - abla.global_position) * Vector3(1, 0, 1)).normalized()
	Sinema.kamera(k.global_position + f * 0.8 + f.cross(Vector3.UP) * 1.2 + Vector3.UP * 1.35, abla.global_position + Vector3.UP * 1.0, 40.0, 0.7)
	abla.beden.oynat("anlat")
	await Sinema.konus("prenses", [
		"Bahçe seninle güzel, %s." % Oyun.ad,
		"Karakol'un nöbetçileri artık dost. Ama güreşi hâlâ çok seviyorlar!",
		"Pusulana istediğin yeri yaz. Bütün bahçe senin."][_soz % 3])
	_soz += 1
	abla.beden.birak()
	Oyun.iyiles(Oyun.en_cok_can())
	Efekt.sac("yaprak", k.global_position + Vector3.UP, 14, Vector3.UP, 2.4, 1.0, 1.0, 0.5)
	await Sinema.bitir(0.5)


func _kralice_konus() -> void:
	var k := _m.kahraman
	k.don(kralice.global_position)
	Sinema.basla()
	var f := ((k.global_position - kralice.global_position) * Vector3(1, 0, 1)).normalized()
	Sinema.kamera(k.global_position + f * 0.9 - f.cross(Vector3.UP) * 1.3 + Vector3.UP * 1.4, kralice.global_position + Vector3.UP * 0.1, 42.0, 0.7)
	await Sinema.konus("kralice", [
		"Kovanımda bal, bahçende çiçek. Ne güzel anlaşma.",
		"Tacımı mı soruyorsun? Papatyadan bir tane örüyorlar."][_soz % 2])
	_soz += 1
	await Sinema.bitir(0.5)
