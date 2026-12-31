class_name Kafes
extends Node3D
## Ablanın bal kafesi: tavandan bal bir iple sarkar, ağır ağır sallanır. dus() deyince ip kopar, parmaklıkları saçılır.
## Başlangıç noktası kafesin tabanıdır.

signal kirildi

const OLCEK := 0.72

var ip_boyu := 12.0
var abla: Karakter                    ## içindeki
var dustu := false

var _m: Node3D
var _ip := MeshInstance3D.new()
var _kol := Node3D.new()              # sallanan bölüm, dönme noktası ipin tepesinde
var _zaman := randf() * 10.0
var _sallanti := 0.0
var _isik := OmniLight3D.new()


func _ready() -> void:
	add_child(_kol)
	_kol.position.y = ip_boyu + 3.4
	_m = Mekan.model_ac("bal_kafes")
	_m.scale = Vector3.ONE * OLCEK
	_m.position.y = -_kol.position.y
	_kol.add_child(_m)
	var koyu: ShaderMaterial = load("res://malzeme/bal_parlak.tres").duplicate()      # abla parmaklıkların ardında seçilsin
	koyu.set_shader_parameter("isik", 0.06)
	koyu.set_shader_parameter("acik", Color(0.80, 0.34, 0.03))
	koyu.set_shader_parameter("derin", Color(0.40, 0.09, 0.0))
	for g: MeshInstance3D in _m.find_children("parmak*", "MeshInstance3D", true, false):
		g.material_override = koyu
		g.layers = 1 << 10            # içindeki ışık parmaklıkları patlatmasın
	var c := CylinderMesh.new()
	c.top_radius = 0.24
	c.bottom_radius = 0.11
	c.height = ip_boyu
	c.radial_segments = 12
	c.rings = 10
	_ip.mesh = c
	_ip.material_override = load("res://malzeme/bal_ic.tres")
	_ip.position.y = -ip_boyu * 0.5
	_kol.add_child(_ip)
	abla = Abla.new()
	abla.position = _m.position + Vector3.UP * 0.42 * OLCEK
	_kol.add_child(abla)
	_isik.light_color = Color(1.0, 0.72, 0.42)
	_isik.light_energy = 1.6
	_isik.light_cull_mask = ~(1 << 10)
	_isik.omni_range = 5.0
	_isik.position = _m.position + Vector3(0, 2.2, 1.6)
	_kol.add_child(_isik)


func _process(dt: float) -> void:
	if dustu:
		return
	_zaman += dt
	_sallanti = move_toward(_sallanti, 0.0, dt * 0.10)
	_kol.rotation = Vector3(sin(_zaman * 0.9) * (0.018 + _sallanti), sin(_zaman * 0.31) * 0.2, sin(_zaman * 0.7 + 1.0) * (0.024 + _sallanti * 0.8))


## Düşerken kameranın izleyeceği parça.
func govde() -> Node3D:
	return _m


## Yakınına bir şey çarpınca kafes sallanır.
func salla(guc := 0.16) -> void:
	_sallanti = maxf(_sallanti, guc)


## İp kopar, kafes yere düşüp dağılır. Abla ayağa kalkmış olur.
func dus() -> void:
	if dustu:
		return
	dustu = true
	Ses.cal("catla", global_position, 4.0, 0.7)
	var yer := Vector3(global_position.x, Mekan.zemin_yuksekligi(global_position), global_position.z)
	var bas := _m.global_position
	_ip.visible = false
	_kol.rotation = Vector3.ZERO
	var sure := sqrt(2.0 * maxf(0.5, bas.y - yer.y) / 26.0)
	var t := 0.0
	var ablanin := abla.position.y - _m.position.y
	while t < sure:
		t += get_process_delta_time()
		var y := maxf(yer.y, bas.y - 13.0 * t * t)
		_m.global_position = Vector3(bas.x, y, bas.z)
		_m.rotation.z = 0.12 * t / sure
		abla.global_position = _m.global_position + Vector3.UP * ablanin
		await get_tree().process_frame
	_dagil(yer)
	_isik.queue_free()
	abla.reparent(Mekan.simdiki)
	abla.global_position = yer
	abla.global_rotation = Vector3.ZERO
	kirildi.emit()


func _dagil(yer: Vector3) -> void:
	Ses.cal("patla", yer, 4.0, 1.2)
	Ses.cal("bal", yer, 6.0, 0.7)
	Efekt.sars(0.7, yer)
	Efekt.sac("bal", yer + Vector3.UP, 60, Vector3.UP, 7.0, 0.9, 1.8, 1.2)
	Efekt.sac("polen", yer + Vector3.UP, 20, Vector3.UP, 4.0, 0.95, 2.0, 1.4)
	for g: MeshInstance3D in _m.find_children("*", "MeshInstance3D", true, false):
		if String(g.name).begins_with("parmak"):
			var disa := (g.global_transform * g.get_aabb().get_center() - yer) * Vector3(1, 0, 1)
			(Mekan.ekle(Enkaz.new(), yer) as Enkaz).kur(g, disa.normalized() * randf_range(3, 6) + Vector3.UP * randf_range(3, 7))
			g.visible = false
	# tavanı arkaya devrilir, sonra bala karışır
	var t := create_tween()
	t.tween_property(_m, "rotation:x", -1.9, 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.parallel().tween_property(_m, "position", _m.position + Vector3(0, 0.6, -1.8), 0.7)
	t.tween_interval(1.2)
	t.tween_property(_m, "scale", Vector3.ONE * 0.01, 0.5)
	t.tween_callback(func() -> void: _m.visible = false)
