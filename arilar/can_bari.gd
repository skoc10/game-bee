class_name CanBari
extends MeshInstance3D
## Vurulan arının üstünde kısa süre görünen can çubuğu.

static var _golge: Shader

var _malzeme := ShaderMaterial.new()
var _kalan := 0.0
var _pay := 1.0
var _iz := 1.0


func _init() -> void:
	var q := QuadMesh.new()
	q.size = Vector2(1.0, 0.13)
	mesh = q
	_malzeme.shader = load("res://golgelendirici/can_bari.gdshader")
	material_override = _malzeme
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	top_level = false
	visible = false


func goster(pay: float) -> void:
	_pay = clampf(pay, 0.0, 1.0)
	_kalan = 2.6
	visible = _pay > 0.0


func _process(dt: float) -> void:
	if not visible:
		return
	_kalan -= dt
	_iz = maxf(_pay, move_toward(_iz, _pay, dt * 0.8))
	_malzeme.set_shader_parameter("pay", _pay)
	_malzeme.set_shader_parameter("iz", _iz)
	_malzeme.set_shader_parameter("gorunur", clampf(_kalan * 2.5, 0.0, 1.0))
	if _kalan <= 0.0:
		visible = false
