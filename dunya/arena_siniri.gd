class_name ArenaSiniri
extends MeshInstance3D
## Kapalı dövüş alanının kenarı: yaklaşınca beliren, altıgen petekli saydam bir duvar.

var yaricap := 14.0

var _malzeme := ShaderMaterial.new()


func _ready() -> void:
	var s := CylinderMesh.new()
	s.top_radius = yaricap + 0.4
	s.bottom_radius = yaricap + 0.4
	s.height = 9.0
	s.radial_segments = 96
	s.rings = 1
	s.cap_top = false
	s.cap_bottom = false
	mesh = s
	position.y = 2.5
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	_malzeme.shader = load("res://golgelendirici/arena.gdshader")
	_malzeme.set_shader_parameter("cevre", TAU * yaricap)
	if Mekan.simdiki and Mekan.simdiki.hava and Mekan.simdiki.hava.ambient_light_source == Environment.AMBIENT_SOURCE_COLOR:
		_malzeme.set_shader_parameter("parlaklik", 0.42)
	material_override = _malzeme
	create_tween().tween_method(func(x: float) -> void: _malzeme.set_shader_parameter("acilis", x), 0.0, 1.0, 0.8)


func _process(_dt: float) -> void:
	if is_instance_valid(Dovus.kahraman):
		_malzeme.set_shader_parameter("kahraman", Dovus.kahraman.global_position)


func kapan() -> void:
	var t := create_tween()
	t.tween_method(func(x: float) -> void: _malzeme.set_shader_parameter("acilis", x), 1.0, 0.0, 0.8)
	t.tween_callback(queue_free)
