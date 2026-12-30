class_name CamDalga
extends Node3D
## Cam Kılıç'ın her üçüncü vuruşta fırlattığı ışıktan yay.

var _yon := Vector3.FORWARD
var _yas := 0.0
var _vurulan := []
var _malzeme: ShaderMaterial


func atil(yon: Vector3) -> void:
	_yon = yon
	rotation.y = atan2(yon.x, yon.z)
	var g := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(3.4, 1.7)
	g.mesh = q
	_malzeme = ShaderMaterial.new()
	_malzeme.shader = load("res://golgelendirici/dalga.gdshader")
	g.material_override = _malzeme
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(g)
	Ses.cal("cam", global_position)


func _physics_process(dt: float) -> void:
	_yas += dt
	global_position += _yon * 17.0 * dt
	if _malzeme:
		_malzeme.set_shader_parameter("yas", _yas / 0.75)
	for d in Dovus.alandakiler(global_position, 1.3):
		if d not in _vurulan:
			_vurulan.append(d)
			d.hasar_al(Hasar.yeni(14.0 * Oyun.hasar_carpani("cam"), "guc", _yon, 4.0, d.global_position))
	if _yas > 0.75:
		queue_free()
