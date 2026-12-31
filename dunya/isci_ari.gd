class_name IsciAri
extends Node3D
## Kendi işine bakan arı: geniş halkalar çizerek uçar, dövüşe karışmaz.

var orta := Vector3.ZERO
var r := 12.0
var hiz := 3.2

var _a := randf() * TAU
var _faz := randf() * TAU
var _beden := AriBedeni.new()


## Verilen noktanın çevresinde uçan işçiler: yarıçapları ve yükseklikleri biraz farklıdır.
static func sal(orta_: Vector3, r_: float, boy: float, adet: int) -> void:
	for i in adet:
		var a := IsciAri.new()
		a.orta = orta_ + Vector3.UP * boy * i / maxf(1.0, adet - 1)
		a.r = r_ * randf_range(0.75, 1.15)
		a.hiz = randf_range(2.6, 4.4) * (1.0 if i % 3 else -1.0)
		Mekan.ekle(a, a.orta)


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var m := Mekan.model_ac("ari")
	m.scale = Vector3.ONE * 0.8
	_beden.add_child(m)
	add_child(_beden)
	Mekan.uzakta_gizle(_beden, 70.0)
	_uc(0.016)


func _process(dt: float) -> void:
	_uc(dt)


func _uc(dt: float) -> void:
	_a += hiz / r * dt
	var yer := orta + Vector3(cos(_a) * r, sin(_a * 2.3 + _faz) * 1.7 + 0.2 * sin(_a * 21.0), sin(_a) * r)
	var h := (yer - global_position) / maxf(dt, 0.001)
	global_position = yer
	if h.length() < 30.0:
		rotation.y = atan2(h.x, h.z)
		_beden.guncelle(dt, h)
