class_name Vaha
extends Node3D
## Kuru Vaha: devrilmiş sulama kabının önünde çatlamış bir göl yatağı ve boynu bükük çiçekler. Arılar suyu tıkamıştır.
## Temizlenince su akar, göl dolar, çiçekler açar, Çiçek Adam ucuzlar ve altın sandık ortaya çıkar.

const GOL := Vector2(-57, 27)
const YARICAP := 7.6                  ## göl yatağının yarıçapı
const YATAK := 1.7                    ## yatağın derinliği
const ZEMIN := -0.8
const SU := -1.2                      ## dolu gölün yüksekliği
const KAP := Vector3(-76, 2.3, 33)    ## sulama kabının yeri
const KAP_DON := Vector3(47, 107.5, 0)
const SUZGEC := Vector3(0, 9.9, 12.9) ## kabın kendi ekseninde süzgecinin ortası

## model, yönü (derece; 0 = +X, meydana bakan yan), uzaklığı, boyu, kuruyken eğimi
const BITKILER := [
	["vaha_pembe", 226, 10.4, 1.15, 34], ["vaha_beyaz", 250, 12.2, 1.10, 30], ["vaha_mavi", 206, 10.6, 1.20, 40], ["vaha_beyaz", 213, 14.6, 1.30, 26],
	["vaha_pembe", 118, 10.6, 1.00, 38], ["vaha_beyaz", 134, 13.4, 1.05, 32], ["vaha_mavi", 103, 11.8, 1.05, 36], ["vaha_pembe", 274, 9.8, 0.62, 44],
	["vaha_mavi", 240, 9.0, 0.70, 46], ["vaha_beyaz", 92, 10.0, 0.60, 42], ["vaha_mavi", 72, 9.7, 0.58, 46], ["vaha_pembe", 62, 12.2, 0.55, 40],
	["vaha_mavi", 304, 10.2, 0.52, 48], ["vaha_beyaz", 290, 12.6, 0.62, 36],
	["egrelti", 141, 15.6, 0.60, 24], ["egrelti", 262, 16.0, 0.62, 24], ["ot", 128, 9.4, 0.42, 40], ["ot", 218, 9.2, 0.46, 38],
	["ot", 258, 9.6, 0.40, 42], ["ot", 80, 9.2, 0.36, 44], ["ot", 236, 12.6, 0.50, 34], ["ot", 112, 13.6, 0.48, 34]]
## göldeki nilüferler: gölün ortasına göre yeri, boyu
const NILUFERLER := [[2.6, -3.2, 0.95], [-0.6, 4.2, 0.78], [4.4, 1.9, 0.62], [-3.4, -3.6, 0.70]]

var _m: Mekan
var _bitkiler: Array[AcanCicek] = []
var _niluferler: Array[AcanCicek] = []
var _su: MeshInstance3D
var _su_boya: ShaderMaterial
var _camur: ShaderMaterial
var _cimen: ShaderMaterial
var _akis: ShaderMaterial
var _akan: Node3D
var _ses: AudioStreamPlayer3D
var _dokulen := Vector3.ZERO
var _suzgec := Vector3.ZERO
var _canli := 0.0
var _halk: Array[CicekAdam] = []


## Göl yatağının ve kabın dayandığı kumulun yüksekliği; Kum Meydanı'nın bicim() işlevi çağırır.
static func bicim(y: float, x: float, z: float) -> float:
	var r := Vector2(x - GOL.x, z - GOL.y)
	var a := r.angle()
	var kenar := YARICAP * (1.0 + 0.07 * sin(a * 3.0 + 0.6) + 0.05 * sin(a * 5.0))
	return y - YATAK * smoothstep(kenar, kenar * 0.45, r.length())


func _ready() -> void:
	name = "Vaha"
	_m = Mekan.simdiki
	var kap := _m.koy("sulama_kabi", KAP, KAP_DON, 1.0, 0.0, "ag", self)
	kap.position = KAP
	_suzgec = kap.global_transform * SUZGEC
	var ileri := (kap.global_basis.z * Vector3(1, 0, 1)).normalized()
	_dokulen = Vector3(_suzgec.x, SU, _suzgec.z) + ileri * 1.9
	_golu_kur()
	_bitkileri_dik()
	_cimeni_ek()
	var bitti := Oyun.oldu("vaha")
	_ayarla(1.0 if bitti else 0.0)
	if bitti:
		_halki_getir(false)
		_odulleri_koy(false)
	elif Oyun.gecti("kamp1") and not Mekan.menu:
		var b := _m.bulusma("vaha_arilar", _m.zemine(Vector2(-48.0, 25.0)), 12.0, [
			[["tombul", -3.0, 0.0], ["normal", 2.0, -4.0], ["normal", 2.0, 4.0]],
			[["igneci", -5.0, -3.0, 2.6], ["igneci", -5.0, 4.0, 2.6], ["sovalye_mizrak", -2.0, 1.0]]], true)
		b.alan = 15.0
		b.bitti.connect(_uyanis)
		if Oyun.oldu("vaha_arilar"):      # arılar yenilmiş ama sahne yarıda kalmış
			_uyanis.call_deferred()


# --- döşeme ----------------------------------------------------------------

func _golu_kur() -> void:
	var gurultu: Texture2D = load("res://malzeme/gurultu.tres")
	_camur = ShaderMaterial.new()
	_camur.shader = load("res://golgelendirici/camur.gdshader")
	_camur.set_shader_parameter("gurultu", gurultu)
	var yatak := MeshInstance3D.new()
	yatak.mesh = _yaygi(YARICAP * 1.02, 26, 0.025)
	yatak.material_override = _camur
	yatak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(yatak)
	_su_boya = ShaderMaterial.new()
	_su_boya.shader = load("res://golgelendirici/su.gdshader")
	_su_boya.set_shader_parameter("gurultu", gurultu)
	_su_boya.set_shader_parameter("dokulme", Vector2(_dokulen.x, _dokulen.z))
	_su = MeshInstance3D.new()
	var d := CylinderMesh.new()
	d.top_radius = YARICAP * 1.06
	d.bottom_radius = d.top_radius
	d.height = 0.01
	d.cap_bottom = false
	d.radial_segments = 48
	_su.mesh = d
	_su.material_override = _su_boya
	_su.position = Vector3(GOL.x, SU, GOL.y)
	_su.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_su.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(_su)
	# süzgecin deliklerinden tel tel dökülen su
	_akis = ShaderMaterial.new()
	_akis.shader = load("res://golgelendirici/su_akis.gdshader")
	_akis.set_shader_parameter("gurultu", gurultu)
	_akis.set_shader_parameter("boy", 4.0)
	_akan = Node3D.new()
	add_child(_akan)
	var ileri := (_dokulen - _suzgec) * Vector3(1, 0, 1)
	var yan := ileri.normalized().cross(Vector3.UP)
	for i in 13:
		var a := i * 2.39996
		var u := sqrt((i + 0.5) / 13.0)
		var bas := _suzgec + yan * cos(a) * u * 1.25 + Vector3.UP * sin(a) * u * 0.95 - ileri * 0.12
		var son := _dokulen + yan * cos(a) * u * 2.0 + ileri.normalized() * sin(a) * u * 0.9 - Vector3.UP * 0.25
		var t := Kablo.ger([bas, bas.lerp(son, 0.55) + Vector3.UP * 0.5, son], 0.085 + 0.03 * sin(i * 5.0), "cam", 9)
		t.material_override = _akis
		t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		t.reparent(_akan)
	_ses = Ses.dongu(_su, "su", -60.0, 9.0)
	_ses.global_position = _dokulen


## Kumun yüzüne serilen yuvarlak yaygı. UV'si ortadan kenara -1..1'dir.
func _yaygi(r: float, bolum: int, ustu: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in bolum + 1:
		for j in bolum + 1:
			var u := Vector2(i, j) / bolum * 2.0 - Vector2.ONE
			var p := GOL + u * r
			st.set_uv(u)
			st.add_vertex(Vector3(p.x, _m.arazi.yukseklik(p.x, p.y) + ustu, p.y))
	for i in bolum:
		for j in bolum:
			var k := i * (bolum + 1) + j
			for q: int in [k, k + bolum + 1, k + 1, k + 1, k + bolum + 1, k + bolum + 2]:
				st.add_index(q)
	st.generate_normals()
	return st.commit()


func _bitkileri_dik() -> void:
	for i in BITKILER.size():
		var b: Array = BITKILER[i]
		var a := deg_to_rad(b[1])
		var disa := Vector3(cos(a), 0, sin(a)).rotated(Vector3.UP, sin(i * 1.7) * 0.8)
		var c := AcanCicek.yeni(b[0], b[3], disa, b[4], i * 2.4)
		c.position = _m.zemine(GOL + Vector2(cos(a), sin(a)) * float(b[2]), -0.12)
		add_child(c)
		if b[0] == "egrelti":
			c.yesert(Color(0.55, 1.15, 0.45))
		_bitkiler.append(c)
	for i in NILUFERLER.size():
		var n: Array = NILUFERLER[i]
		var c := AcanCicek.yeni("nilufer", n[2], Vector3.RIGHT, 0.0, i * 1.9)
		c.position = Vector3(GOL.x + n[0], SU + 0.02, GOL.y + n[1])
		add_child(c)
		_niluferler.append(c)


func _cimeni_ek() -> void:
	_cimen = ShaderMaterial.new()
	_cimen.shader = load("res://golgelendirici/cimen.gdshader")
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 5:      # öne kıvrılan tek yaprak
		var u := i / 4.0
		var en := 0.055 * (1.0 - u * u)
		for s: float in [-1.0, 1.0]:
			st.set_uv(Vector2(s, 1.0 - u))
			st.set_normal(Vector3(s * 0.4, 0.3, 1.0).normalized())
			st.add_vertex(Vector3(s * en, u, 0.34 * u * u))
	for i in 4:
		for q: int in [0, 1, 2, 2, 1, 3]:
			st.add_index(i * 2 + q)
	var r := RandomNumberGenerator.new()
	r.seed = 12
	var yerler: Array[Transform3D] = []
	while yerler.size() < 1500:
		var a := r.randf() * TAU
		var uzak := YARICAP * (0.92 + absf(r.randfn(0.0, 0.42)))
		var p := GOL + Vector2(cos(a), sin(a)) * uzak
		var y := _m.arazi.yukseklik(p.x, p.y)
		if y < SU + 0.02 or (absf(angle_difference(a, 0.0)) < 0.5 and r.randf() < 0.8):
			continue
		var boy := r.randf_range(0.35, 1.0) * clampf(1.9 - uzak / YARICAP * 0.6, 0.3, 1.0)
		yerler.append(Transform3D(Basis.from_euler(Vector3(r.randf_range(-0.2, 0.3), r.randf() * TAU, 0)).scaled(Vector3(1.0, boy, boy)), Vector3(p.x, y - 0.03, p.y)))
	var c := MultiMesh.new()
	c.transform_format = MultiMesh.TRANSFORM_3D
	c.mesh = st.commit()
	c.instance_count = yerler.size()
	for i in yerler.size():
		c.set_instance_transform(i, yerler[i])
	var g := MultiMeshInstance3D.new()
	g.multimesh = c
	g.material_override = _cimen
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.visibility_range_end = 70.0
	add_child(g)


# --- canlanma ---------------------------------------------------------------

## 0: kupkuru, 1: dolu göl ve açmış çiçekler.
func _ayarla(c: float) -> void:
	_canli = c
	var dolan := smoothstep(0.15, 0.75, c)
	_su.visible = c > 0.12
	_su.position.y = lerpf(ZEMIN - YATAK, SU, dolan)
	_su_boya.set_shader_parameter("akis", smoothstep(0.05, 0.2, c))
	_camur.set_shader_parameter("islak", smoothstep(0.05, 0.4, c))
	_cimen.set_shader_parameter("boy", smoothstep(0.35, 1.0, c))
	_akan.visible = c > 0.0
	_akis.set_shader_parameter("ilerle", smoothstep(0.0, 0.10, c))
	_ses.volume_db = lerpf(-50.0, -2.0, smoothstep(0.0, 0.1, c)) if c > 0.0 else -80.0
	for i in _bitkiler.size():
		_bitkiler[i].canli = (c * 1.25 - 0.30 - fposmod(i * 0.381, 1.0) * 0.5) / 0.45
	for i in _niluferler.size():
		var n := _niluferler[i]
		var u := clampf((c - 0.62 - i * 0.05) / 0.2, 0.0, 1.0)
		n.visible = u > 0.0
		n.canli = u
		n.position.y = _su.position.y + 0.02


func _process(_dt: float) -> void:
	if _canli > 0.1 and Engine.get_process_frames() % 3 == 0:
		Efekt.sac("su", _dokulen + Vector3.UP * 0.15, 3, Vector3.UP, 2.6, 0.75, 1.1, 1.5)


## Arılar gidince: kap öksürür, su fışkırır, göl dolar, çiçekler sırayla açar.
func _uyanis() -> void:
	var k := _m.kahraman
	await get_tree().create_timer(1.1).timeout
	if not is_instance_valid(k) or k.durum == Kahraman.Durum.OLU:
		return
	Sinema.basla()
	var one := Vector3(GOL.x, 0, GOL.y)
	var ic := (Vector3(_suzgec.x, 0, _suzgec.z) - one).normalized()
	var yan := ic.cross(Vector3.UP)
	k.konum(_m.zemine(Vector2(GOL.x + 10.2, GOL.y - 1.0)), one)
	Sinema.kamera(_suzgec - ic * 5.2 + yan * 2.4 + Vector3.UP * 0.6, _suzgec, 46.0)
	Ses.cal("sandik_titre", _suzgec, 2.0, 0.6)
	for i in 6:
		Efekt.sars(0.25)
		Efekt.sac("toz", _suzgec, 4, -ic, 2.5, 0.6)
		await Sinema.bekle(0.13)
	Ses.cal("patla", _suzgec, -6.0, 1.5)
	Efekt.sac("su", _suzgec, 60, -ic + Vector3.UP * 0.3, 7.0, 0.5, 1.6, 0.6)
	var t := create_tween()
	t.tween_method(_ayarla, 0.0, 1.0, 5.4)
	await Sinema.bekle(1.0)
	Sinema.kamera(one - ic * 13.5 + yan * 5.0 + Vector3.UP * 3.0, one + Vector3.UP * 1.4, 56.0)
	Sinema.kamera(one - ic * 11.0 - yan * 5.0 + Vector3.UP * 3.8, one + Vector3.UP * 1.6, 54.0, 4.8)
	k.beden.duygu = "saskin"
	for i in 5:
		await Sinema.bekle(0.62)
		var b := _bitkiler[(i * 3) % 14]
		Ses.cal("cicek", b.global_position, 0.0, 0.8 + 0.12 * i)
		Efekt.sac("yaprak", b.global_position + Vector3.UP * 4.0, 14, Vector3.UP, 3.0, 1.0, 1.2, 1.5)
	t.kill()
	_ayarla(1.0)
	Oyun.isaretle("vaha")
	_halki_getir(true)
	k.beden.duygu = "mutlu"
	k.beden.oynat("sevin")
	Ekran.baslik("Vaha uyandı", "Çiçek Adam artık yüzde 20 indirim yapıyor", 3.0)
	Ses.cal("odul")
	await Sinema.bekle(1.8)
	var s := _odulleri_koy(true)
	var yer := s.global_position
	var f := (k.global_position - yer).normalized()
	Sinema.kamera(yer + f * 4.6 + Vector3.UP * 1.7, yer + Vector3.UP * 0.5, 44.0)
	Efekt.sac("kum", yer, 24, Vector3.UP, 4.0, 0.9, 1.4, 0.8)
	Efekt.sac("yildiz", yer + Vector3.UP * 0.8, 24, Vector3.UP, 4.0, 1.0, 1.4, 0.8)
	Ses.cal("sandik_titre", yer, 0.0)
	await Sinema.bekle(1.6)
	k.beden.duygu = "sakin"
	await Sinema.bitir(0.6)
	Oyun.kaydet()


## Altın sandık ve gölden su içme.
func _odulleri_koy(canlansin: bool) -> Sandik:
	var s := _m.sandik("vaha_altin", _m.zemine(Vector2(-51.0, 35.0)), 140.0, "can")
	if canlansin:
		s.scale = Vector3.ONE * 0.05
		create_tween().tween_property(s, "scale", Vector3.ONE, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var e := _m.etkilesim(Vector3(GOL.x + YARICAP * 0.92, ZEMIN, GOL.y - 1.0), "Vaha suyundan iç", _su_ic, 2.6)
	e.name = "SuIc"
	return s


func _su_ic() -> void:
	var k := _m.kahraman
	k.don(Vector3(GOL.x, 0, GOL.y))
	k.beden.oynat("topla")
	Ses.cal("bal", k.global_position, -4.0, 1.5)
	Efekt.sac("su", k.global_position + k.yon * 0.6 + Vector3.UP * 0.3, 18, Vector3.UP, 2.4, 0.8)
	Oyun.iyiles(Oyun.en_cok_can())
	Ekran.bildir("Serin su bütün canını tazeledi", Tema.YESIL)


## Çiçek halkı göle döner.
func _halki_getir(canlansin: bool) -> void:
	for i in 3:
		var a := deg_to_rad([24.0, 332.0, 276.0][i])
		var c := CicekAdam.yeni("cicek_halki", rad_to_deg(atan2(-cos(a), -sin(a))), "cicek_halki_%d" % (i + 1))
		c.position = _m.zemine(GOL + Vector2(cos(a), sin(a)) * [9.4, 9.8, 8.9][i], -0.05)
		add_child(c)
		_halk.append(c)
		if canlansin:
			c.scale = Vector3.ONE * 0.05
			create_tween().tween_property(c, "scale", Vector3.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.25 * i)
			get_tree().create_timer(0.6 + 0.25 * i).timeout.connect(c.sevin)
