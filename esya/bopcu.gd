class_name Bopcu
extends Node3D
## Kızgın mısır tanesi. Yay çizerek uçar, değdiği yerde "bop" diye patlayıp patlamış mısıra dönüşür.

const CEKIM := 20.0

var _hiz := Vector3.ZERO
var _yas := 0.0
var _gorunen: Node3D
var _isik := OmniLight3D.new()


func _ready() -> void:
	_gorunen = Ganimet.model("bopcu")
	add_child(_gorunen)
	_isik.light_color = Color(1.0, 0.55, 0.2)
	_isik.omni_range = 3.0
	add_child(_isik)


## Hedefe varacak bir yayla fırlatır.
func at(hedef: Vector3) -> void:
	var fark := hedef - global_position
	var yatay := Vector2(fark.x, fark.z).length()
	var sure := clampf(yatay / 13.0, 0.28, 1.0)
	_hiz = Vector3(fark.x, 0.0, fark.z) / sure + Vector3.UP * (fark.y / sure + CEKIM * sure * 0.5)


func _physics_process(dt: float) -> void:
	_yas += dt
	var once := global_position
	_hiz.y -= CEKIM * dt
	global_position += _hiz * dt
	_gorunen.rotation += Vector3(11.0, 5.0, 0.0) * dt
	_isik.light_energy = 1.4 + sin(_yas * 40.0) * 0.7
	Efekt.sac("kor", global_position, 1, -_hiz.normalized(), 0.8, 0.6)
	var isin := PhysicsRayQueryParameters3D.create(once, global_position, 1 | 4)
	var c := get_world_3d().direct_space_state.intersect_ray(isin)
	if not c.is_empty():
		global_position = c.position
		patla()
	elif _yas > 4.0 or not Dovus.alandakiler(global_position, 0.25).is_empty():
		patla()


func patla() -> void:
	var v: Dictionary = Veri.al("vuruslar").bopcu
	patlat(global_position, v.yaricap, v.hasar * Oyun.hasar_carpani(""), v.guc)
	queue_free()


## Patlamanın kendisi; başka patlamalar da kullanır.
static func patlat(yer: Vector3, yaricap: float, miktar: float, guc: float) -> void:
	for d in Dovus.alandakiler(yer, yaricap):
		var h := Hasar.yeni(miktar, "bopcu", d.global_position - yer + Vector3.UP * 0.6, guc, d.global_position)
		h.agir = true
		d.hasar_al(h)
	for n: Node in Mekan.simdiki.get_tree().get_nodes_in_group("patlar"):
		if (n as Node3D).global_position.distance_to(yer) < yaricap + float(n.get_meta("yaricap", 1.0)):
			n.call("patladi", yer)
	Dovus.esyalara_vur(yer, Vector3.ZERO, yaricap)
	Efekt.sac("misir", yer + Vector3.UP * 0.3, 34, Vector3.UP, 8.0, 0.85, 1.5, 0.3)
	Efekt.sac("duman", yer, 12, Vector3.UP, 3.0, 0.9, 1.2, 0.6)
	Efekt.sac("kor", yer, 40, Vector3.UP, 7.0, 0.95, 1.4, 0.3)
	Efekt.sac("kum", yer, 18, Vector3.UP, 4.5, 0.9, 1.6, 0.6)
	Efekt.sars(0.75, yer)
	Efekt.dondur(0.06)
	Ses.cal("bop", yer, 5.0)
	var parla: IsikPatlamasi = Mekan.ekle(IsikPatlamasi.new(), yer + Vector3.UP * 0.6)
	parla.basla(Color(1.0, 0.72, 0.38), 9.0, 9.0, 0.35)
