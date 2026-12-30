class_name Alev
extends MeshInstance3D
## Gürültüyle titreyen alev levhası ve isteğe bağlı ışığı. Meşale, mangal, mum ve Kömür Arısı kullanır.

var boy := 0.4
var isik: OmniLight3D

var _enerji := 0.0
var _faz := randf() * 20.0


static func yeni(boyu: float, isik_enerjisi := 0.0, menzil := 6.0, golge := false) -> Alev:
	var a := Alev.new()
	a.boy = boyu
	a._enerji = isik_enerjisi
	var q := QuadMesh.new()
	q.size = Vector2(boyu * 0.72, boyu)
	q.center_offset = Vector3(0, boyu * 0.42, 0)
	a.mesh = q
	var m := ShaderMaterial.new()
	m.shader = load("res://golgelendirici/alev.gdshader")
	m.set_shader_parameter("gurultu", load("res://malzeme/gurultu.tres"))
	m.set_shader_parameter("faz", a._faz)
	a.material_override = m
	a.cast_shadow = SHADOW_CASTING_SETTING_OFF
	a.gi_mode = GI_MODE_DISABLED
	if isik_enerjisi > 0.0:
		a.isik = OmniLight3D.new()
		a.isik.light_color = Color(1.0, 0.70, 0.40)
		a.isik.omni_range = menzil
		a.isik.shadow_enabled = golge
		a.isik.position.y = boyu * 0.5
		a.add_child(a.isik)
	return a


func _process(_dt: float) -> void:
	if isik:
		var t := Time.get_ticks_msec() * 0.001 + _faz
		isik.light_energy = _enerji * (0.86 + 0.10 * sin(t * 11.0) + 0.07 * sin(t * 23.7)) if visible else 0.0


func enerji_ver(e: float) -> void:
	_enerji = e
