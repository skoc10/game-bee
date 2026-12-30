class_name Mermi
extends Node3D
## Boss'ların havaya fırlattığı şey: yay çizerek düşer, düşeceği yer önceden kumda görünür.

var hasar := 15.0
var yaricap := 1.3
var indi := Callable()               ## yere değince çağrılır: func(yer)
var tur := "kum"                     ## çarpınca saçılan parçacık

var _bas := Vector3.ZERO
var _son := Vector3.ZERO
var _sure := 1.0
var _yas := 0.0
var _tepe := 4.0
var _donus := Vector3(randf_range(3, 9), randf_range(-4, 4), randf_range(-6, 6))
var _gorunen: Node3D


static func firlat(gorunen: Node3D, bas: Vector3, hedef: Vector3, sure: float, hasar_: float, yaricap_ := 1.3, renk := Color(1.0, 0.30, 0.10)) -> Mermi:
	var m := Mermi.new()
	m.hasar = hasar_
	m.yaricap = yaricap_
	m._bas = bas
	m._son = Vector3(hedef.x, Mekan.zemin_yuksekligi(hedef + Vector3.UP * 2.0), hedef.z)
	m._sure = sure
	m._tepe = maxf(bas.y, m._son.y) - lerpf(bas.y, m._son.y, 0.5) + randf_range(3.0, 4.5)
	m._gorunen = gorunen
	m.add_child(gorunen)
	Mekan.ekle(m, bas)
	Uyari.koy(m._son, yaricap_, sure, renk)
	return m


func _physics_process(dt: float) -> void:
	_yas += dt
	var u := minf(1.0, _yas / _sure)
	global_position = _bas.lerp(_son, u) + Vector3.UP * _tepe * 4.0 * u * (1.0 - u)
	_gorunen.rotation += _donus * dt
	if u >= 1.0:
		set_physics_process(false)
		Dovus.kahramana_vur(Hasar.yeni(hasar, "carpma", Dovus.kahraman.global_position - _son if is_instance_valid(Dovus.kahraman) else Vector3.UP, 5.0), _son + Vector3.UP * 0.6, yaricap)
		Efekt.sac(tur, _son, 9, Vector3.UP, 4.0, 0.9, 1.0, 0.4)
		Efekt.sac("tane", _son, 9, Vector3.UP, 4.5, 0.6)
		Efekt.sars(0.16, _son)
		Ses.cal("saplan", _son, 2.0, 0.7)
		if indi.is_valid():
			indi.call(_son)
		queue_free()
