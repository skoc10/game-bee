class_name BalZari
extends StaticBody3D
## Karakol'un kapılarına gerilmiş bal zarı. Kapalıyken içinden geçilmez ama arkası görünür; eri() deyince delinip akar.

var en := 5.6
var boy := 5.6
var acik := false                     ## baştan erimiş gelsin

var _g := MeshInstance3D.new()
var _malzeme := ShaderMaterial.new()
var _sekil := CollisionShape3D.new()
var _gecis: Tween


func _ready() -> void:
	var m := PlaneMesh.new()
	m.orientation = PlaneMesh.FACE_Z
	m.size = Vector2(en, boy)
	m.subdivide_width = 18
	m.subdivide_depth = 18
	_g.mesh = m
	_g.position.y = boy * 0.5 - 0.1
	_g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_malzeme.shader = load("res://golgelendirici/bal_zari.gdshader")
	_malzeme.set_shader_parameter("gurultu", load("res://malzeme/gurultu.tres"))
	_g.material_override = _malzeme
	add_child(_g)
	var k := BoxShape3D.new()
	k.size = Vector3(en, boy, 0.5)
	_sekil.shape = k
	_sekil.position.y = boy * 0.5
	add_child(_sekil)
	_durum(1.0 if acik else 0.0)


func _durum(x: float) -> void:
	_malzeme.set_shader_parameter("erime", x)
	_g.visible = x < 0.99
	_sekil.set_deferred("disabled", x > 0.55)


func eri(sure := 1.3) -> void:
	if acik:
		return
	acik = true
	Ses.cal("bal", global_position + Vector3.UP * 2.0, 3.0, 0.8)
	Efekt.sac("bal", global_position + Vector3.UP * boy * 0.5, 26, Vector3.DOWN, 2.0, 0.8, 1.3, 1.4)
	_gec(0.0, 1.0, sure)


func ger(sure := 0.8) -> void:
	if not acik:
		return
	acik = false
	Ses.cal("bal", global_position + Vector3.UP * 2.0, 3.0, 0.65)
	_gec(1.0, 0.0, sure)


func _gec(bas: float, son: float, sure: float) -> void:
	if _gecis:
		_gecis.kill()
	_gecis = create_tween()
	_gecis.tween_method(_durum, bas, son, sure).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
