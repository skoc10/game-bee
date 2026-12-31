class_name KirilganPetek
extends StaticBody3D
## Üstüne basılınca titreyip düşen, biraz sonra yerinde yeniden biten petek.

const YARICAP := 1.62
const DAYANMA := 0.9
const DONUS := 2.6

var _m: Node3D
var _s := CollisionShape3D.new()
var _basili := 0.0
var dustu := false                     ## yerinde değil


## yon: arkasının (duvarın) yönü, radyan.
static func koy(yer: Vector3, yon: float) -> KirilganPetek:
	var p := KirilganPetek.new()
	p.rotation.y = yon
	return Mekan.ekle(p, yer)


func _ready() -> void:
	_m = Mekan.model_ac("basamak_1")
	_m.scale = Vector3.ONE * (YARICAP / 2.42)
	add_child(_m)
	var k := CylinderShape3D.new()
	k.radius = YARICAP
	k.height = 0.5
	_s.shape = k
	_s.position.y = -0.25
	add_child(_s)


func _physics_process(dt: float) -> void:
	var k := Dovus.kahraman
	if dustu or not is_instance_valid(k):
		return
	var f := k.global_position - global_position
	var ustunde := k.is_on_floor() and Vector2(f.x, f.z).length() < YARICAP + 0.25 and absf(f.y) < 0.4
	if ustunde:
		k.yer_sayma()
		if _basili == 0.0:
			Ses.cal("catla", global_position, -4.0, 1.4)
			Efekt.sac("tane", global_position - Vector3.UP * 0.4, 10, Vector3.DOWN, 2.0, 0.8, 1.0, 1.0)
		_basili += dt
	elif _basili > 0.0:
		_basili += dt      # bir kez basılan petek artık tutunamaz
	_m.position = Vector3(randf_range(-1, 1), randf_range(-0.6, 0.6), randf_range(-1, 1)) * 0.045 * smoothstep(0.0, 0.5, _basili)
	if _basili >= DAYANMA:
		_dus()


func _dus() -> void:
	dustu = true
	_basili = 0.0
	_s.set_deferred("disabled", true)
	Ses.cal("patla", global_position, -10.0, 1.6)
	var ilk := _m.scale
	var t := create_tween()
	t.set_parallel()
	t.tween_property(_m, "position:y", -17.0, 1.25).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_property(_m, "rotation", Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)), 1.25)
	t.chain().tween_interval(DONUS - 1.25)
	t.chain().tween_callback(func() -> void:
		_m.position = Vector3.ZERO
		_m.rotation = Vector3.ZERO
		_m.scale = ilk * 0.05
		_s.disabled = false
		dustu = false)
	t.chain().tween_property(_m, "scale", ilk, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
