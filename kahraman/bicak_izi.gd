class_name BicakIzi
extends MeshInstance3D
## Savrulan bıçağın arkasında kalan ışıklı iz. Son anların bıçak yerlerinden bir şerit örer.

const OMUR := 0.13
const ARA := 4                  ## iki kayıt arasına konan nokta sayısı

var acik := false
var renk := Color.WHITE
var dip := 0.34                 ## izin elden uzaklığı
var uc := 1.08

var _kayit := []                # her biri: [dip noktası, uç noktası, yaş]
var _ag := ImmediateMesh.new()


func _init() -> void:
	top_level = true
	mesh = _ag
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	var m := ShaderMaterial.new()
	m.shader = load("res://golgelendirici/iz.gdshader")
	material_override = m


func ilerlet(silah: Transform3D, dt: float) -> void:
	for k: Array in _kayit:
		k[2] += dt
	while not _kayit.is_empty() and _kayit[0][2] > OMUR:
		_kayit.pop_front()
	if acik:
		_kayit.append([silah.origin + silah.basis.z * dip, silah.origin + silah.basis.z * uc, 0.0])
	_ag.clear_surfaces()
	if _kayit.size() < 3:
		return
	global_transform = Transform3D.IDENTITY
	_ag.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var n := _kayit.size()
	for i in n - 1:
		var a: Array = _kayit[maxi(i - 1, 0)]
		var b: Array = _kayit[i]
		var c: Array = _kayit[i + 1]
		var d: Array = _kayit[mini(i + 2, n - 1)]
		for j in ARA + (1 if i == n - 2 else 0):
			var u := float(j) / ARA
			var tazelik := 1.0 - lerpf(b[2], c[2], u) / OMUR
			for yan in 2:
				_ag.surface_set_color(Color(renk, tazelik))
				_ag.surface_set_uv(Vector2(tazelik, yan))
				_ag.surface_add_vertex((b[yan] as Vector3).cubic_interpolate(c[yan], a[yan], d[yan], u))
	_ag.surface_end()
