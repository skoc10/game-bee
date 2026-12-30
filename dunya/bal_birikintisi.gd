class_name BalBirikintisi
extends Node3D
## Yere yayılan bal. Kahramanı yavaşlatır; Bal Tuzağı'ndan çıkanı arıları yapıştırır.

var yaricap := 2.0

var _sure := 8.0
var _tuzak := false
var _yas := 0.0
var _g := MeshInstance3D.new()


func kur(r: float, sure: float, tuzak := false) -> void:
	yaricap = r
	_sure = sure
	_tuzak = tuzak
	var s := SphereMesh.new()
	s.radius = 1.0
	s.height = 2.0
	s.radial_segments = 48
	s.rings = 16
	_g.mesh = s
	_g.material_override = load("res://malzeme/bal_birikinti.tres")
	_g.scale = Vector3(0.1, 0.05, 0.1)
	add_child(_g)
	var t := create_tween()
	t.tween_property(_g, "scale", Vector3(r, 0.13, r), 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Ses.cal("bal", global_position)


func _physics_process(dt: float) -> void:
	_yas += dt
	if _yas > _sure:
		set_physics_process(false)
		var t := create_tween()
		t.tween_property(_g, "scale", Vector3(yaricap * 0.6, 0.004, yaricap * 0.6), 0.5)
		t.tween_callback(queue_free)
		return
	if _tuzak:
		for d in Dovus.dusmanlar:
			var f := d.global_position - global_position
			if Vector2(f.x, f.z).length() < yaricap and absf(f.y) < 3.5 and not d.bilgi.has("unvan"):
				d.tut(0.25)
				if d.global_position.y > global_position.y + 0.9:
					d.global_position.y -= 3.0 * dt
			elif Vector2(f.x, f.z).length() < yaricap and d.bilgi.has("unvan"):
				d.yavaslat(0.4)
	elif is_instance_valid(Dovus.kahraman):
		var f := Dovus.kahraman.global_position - global_position
		if Vector2(f.x, f.z).length() < yaricap and absf(f.y) < 0.6:
			Dovus.kahraman.yapiskan = 0.4
