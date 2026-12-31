class_name DevKibrit
extends VurulanEsya
## Yerde yatan dev kibrit. Başına vurulunca tutuşur, alevine giren arı yanar. Bir kez yanar, sonra başı kömüre döner.

const SURE := 8.0
const ALAN := 2.7
const HASAR := 16.0

var yandi := false

var _model: Node3D
var _alevler: Array[Alev] = []
var _ses: AudioStreamPlayer3D
var _kalan := 0.0
var _aralik := 0.0


## Kibriti mekâna koyar; başı kibritin kendi +X ucundadır.
static func koy(m: Mekan, yer: Variant, don := Vector3.ZERO, olcek := 1.0, ustu := 0.0) -> DevKibrit:
	var k := DevKibrit.new()
	k._model = m.koy("kibrit", yer, don, olcek, ustu)
	return Mekan.ekle(k, k._model.transform * Vector3(3.43, 0.0, 0.0))


func _ready() -> void:
	ad = "kibrit"
	ogut = "Kibritin başına vur, tutuşsun"
	yaricap = 1.1


func hazir() -> bool:
	return not yandi


func vuruldu(_yon: Vector3) -> void:
	if yandi:
		return
	yandi = true
	_kalan = SURE
	var yer := global_position
	Ses.cal("kibrit", yer, 6.0, 0.7)
	_ses = Ses.dongu(self, "alev", 0.0, 6.0)
	Efekt.sac("kivilcim", yer, 46, Vector3.UP, 7.5, 0.9, 1.6, 0.4)
	Efekt.sac("kor", yer, 40, Vector3.UP, 4.5, 0.8, 1.5, 0.5)
	Efekt.sars(0.35, yer)
	(Mekan.ekle(IsikPatlamasi.new(), yer + Vector3.UP) as IsikPatlamasi).basla(Color(1.0, 0.7, 0.35), 8.0, 10.0, 0.4)
	for i in 3:
		var a := Alev.yeni([2.7, 1.9, 1.7][i], 6.0 if i == 0 else 0.0, 13.0)
		a.position = [Vector3(0, 0.0, 0), Vector3(0.35, 0, 0.3), Vector3(-0.35, 0, -0.25)][i]
		a.scale = Vector3.ONE * 0.1
		add_child(a)
		create_tween().tween_property(a, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_alevler.append(a)
	Mekan.malzeme_degis(_model, "kibrit_bas", "komur_kor")
	for d in Dovus.alandakiler(yer + Vector3.UP * 0.6, ALAN + 0.6):
		var h := Hasar.yeni(HASAR * Oyun.hasar_carpani(""), "yanma", d.global_position - yer + Vector3.UP * 0.4, 6.0, d.global_position)
		h.agir = true
		d.hasar_al(h)


func _physics_process(dt: float) -> void:
	if _kalan <= 0.0:
		return
	_kalan -= dt
	_aralik -= dt
	if _aralik <= 0.0:
		_aralik = 0.3
		for d in Dovus.alandakiler(global_position + Vector3.UP * 0.6, ALAN):
			d.yak(1.5)
	if Engine.get_physics_frames() % 4 == 0:
		Efekt.sac("kor", global_position + Vector3.UP * 0.8, 1, Vector3.UP, 2.6, 0.5, 1.2, 0.5)
	if Engine.get_physics_frames() % 9 == 0:
		Efekt.sac("duman", global_position + Vector3.UP * 2.2, 1, Vector3.UP, 1.6, 0.3, 1.0, 0.3)
	if _kalan < 1.0:
		for a in _alevler:
			a.scale = Vector3.ONE * maxf(_kalan, 0.02)
	if _kalan <= 0.0:
		_son()


func _son() -> void:
	for a in _alevler:
		a.queue_free()
	_alevler.clear()
	_ses.queue_free()
	Ses.cal("sonme", global_position, -4.0, 0.8)
	Efekt.sac("duman", global_position + Vector3.UP * 0.4, 10, Vector3.UP, 1.6, 0.5, 1.2, 0.4)
	Mekan.malzeme_degis(_model, "kibrit_bas", "komur")
