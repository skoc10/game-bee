extends Boss
## Bal Arısı: gerçekten baldandır. Canının üçte biri her eksildiğinde küçük parçalara bölünür.
## Parçaların hepsi süre dolmadan yenilirse sersem birleşir; kalanlar ona geri akıp iyileştirir.

const PARCA_SURESI := 17.0
const PARCA_CANI := 90.0             ## geri akan her parçanın iyileştirmesi
const EN_COK_BIRIKINTI := 9

var _yavrular: Array[Dusman] = []
var _dagildi := false
var _dagilma_ani := 0.0
var _birikintiler: Array[Node] = []
var _iz_sayaci := 0


func _hazirla() -> void:
	renk = Color(1.0, 0.62, 0.12)
	esikler = [0.66, 0.33]
	saldirilar = {
		"dalis": {"uyari": 0.85, "dinlen": 1.5, "pay": 1.2},
		"yagmur": {"uyari": 0.85, "dinlen": 1.3, "sayi": 4},
		"savur": {"uyari": 0.75, "dinlen": 1.4, "yakin": 6.0},
		"carpma": {"uyari": 1.25, "dinlen": 2.0, "evre": 2},
	}


func _vuruldu(h: Hasar) -> void:
	super(h)
	Efekt.sac("bal", h.yer, 8, h.yon + Vector3.UP, 5.0, 0.7)


# --- yerdeki bal -----------------------------------------------------------

func _birikinti(yer: Vector3, r: float, sure: float) -> void:
	_birikintiler = _birikintiler.filter(func(b: Variant) -> bool: return is_instance_valid(b))
	if _birikintiler.size() >= EN_COK_BIRIKINTI:
		_birikintiler.pop_front().queue_free()
	var b := BalBirikintisi.new()
	Mekan.ekle(b, Vector3(yer.x, Mekan.zemin_yuksekligi(yer + Vector3.UP * 0.5) + 0.02, yer.z))
	b.kur(r, sure)
	_birikintiler.append(b)


func _dalis_izi() -> void:
	_iz_sayaci += 1
	Efekt.sac("bal", global_position + Vector3.DOWN * yaricap * 0.5, 2, Vector3.DOWN, 2.0, 0.5)
	if _iz_sayaci % 7 == 3:
		_birikinti(global_position, 1.15, 6.0)


func _carpma_izi(yer: Vector3) -> void:
	Efekt.sac("bal", yer, 40, Vector3.UP, 7.0, 0.8, 1.6, 1.0)
	_birikinti(yer, 2.6, 7.0)


func _mermi_modeli() -> Node3D:
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.38
	s.height = 0.90
	m.mesh = s
	m.material_override = load("res://malzeme/bal_koyu.tres")
	return m


func _mermi_indi(yer: Vector3) -> void:
	Efekt.sac("bal", yer + Vector3.UP * 0.2, 14, Vector3.UP, 4.0, 0.9)
	_birikinti(yer, 1.25, 6.5)


# --- bölünme ---------------------------------------------------------------

func _evreye_gec() -> void:
	super()
	_bolun.call_deferred()


func _bolun() -> void:
	if durum == Durum.YENILDI or _dagildi or can <= 0.0:
		return
	_dagildi = true
	_dagilma_ani = 0.0
	gec(Durum.SAHNE)
	collision_layer = 0
	var yer := Vector3(global_position.x, Mekan.zemin_yuksekligi(global_position), global_position.z)
	Efekt.sac("bal", global_position, 70, Vector3.UP, 8.0, 0.95, 2.0, yaricap)
	Efekt.sars(0.7)
	Ses.cal("bal", global_position, 6.0, 0.6)
	_birikinti(yer, 3.0, PARCA_SURESI)
	govde.visible = false
	Ekran.bildir("Parçaları birleşmeden yen!", Tema.BAL)
	var kac := 3 if evre == 2 else 4
	for i in kac:
		var a := TAU * i / kac + _aci
		var d := Dusman.uret("bal_yavru")
		Mekan.ekle(d, global_position + Vector3(cos(a), 0.2, sin(a)) * 1.4)
		d.oldu.connect(_eksildi.bind(d))
		_yavrular.append(d)
		d.uyandir()
		d._itme = Vector3(cos(a), 0.7, sin(a)) * 11.0
		d.govde.ezilme = 0.7


func _eksildi(d: Dusman) -> void:
	_yavrular.erase(d)
	Efekt.sac("bal", d.global_position, 20, Vector3.UP, 5.0, 0.9, 1.4, 0.4)
	if _yavrular.is_empty() and _dagildi:
		_birles(true)


func _physics_process(dt: float) -> void:
	super(dt)
	if not _dagildi or Dovus.dur:
		return
	_dagilma_ani += dt
	if randf() < dt * 5.0:
		Efekt.sac("bal", global_position - Vector3.UP * yaricap, 1, Vector3.UP, 2.4, 0.5, 1.0, 1.6)
	if _dagilma_ani > PARCA_SURESI:
		_birles(false)


## Kalan parçalar ortaya akar, boss birikintiden yükselir.
func _birles(hepsi_yenildi: bool) -> void:
	_dagildi = false
	for d: Dusman in _yavrular.duplicate():
		if not is_instance_valid(d):
			continue
		d.oldu.disconnect(_eksildi)
		d.set_physics_process(false)
		Dovus.ayril(d)
		var t := d.create_tween()
		t.tween_property(d, "global_position", global_position - Vector3.UP * yaricap, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(d, "scale", Vector3.ONE * 0.2, 0.55)
		t.tween_callback(d.queue_free)
		iyiles(PARCA_CANI)
	_yavrular.clear()
	await get_tree().create_timer(0.7).timeout
	if not is_inside_tree():
		return
	collision_layer = 4
	govde.visible = true
	govde.scale = Vector3(1.4, 0.15, 1.4)
	govde.ezilme = 0.9
	Efekt.sac("bal", global_position, 50, Vector3.UP, 6.0, 0.95, 1.6, yaricap)
	Ses.cal("bal", global_position, 5.0, 0.7)
	_sira = 0.8
	gec(Durum.DOLANIR)
	if hepsi_yenildi:
		sersemlet(2.4)
		Ekran.bildir("Sersemledi, şimdi vur!", Tema.YESIL)
	else:
		kukre()


func _parcalan() -> void:
	Efekt.sac("bal", global_position, 110, Vector3.UP, 9.0, 0.95, 2.2, 1.2)
	Ses.cal("bal", global_position, 6.0, 0.6)
	for i in 5:
		var a := TAU * i / 5.0
		_birikinti(global_position + Vector3(cos(a), 0, sin(a)) * randf_range(1.0, 2.6), randf_range(0.8, 1.6), 9.0)
