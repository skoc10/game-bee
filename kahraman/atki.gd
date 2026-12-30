class_name Atki
extends RefCounted
## Atkının serbest ucu. Bir nokta zincirini yerçekimi, rüzgâr ve kahramanın hızıyla sallar;
## şeridi bu zincire golgelendirici/atki.gdshader büker.

const NOKTA := 9               ## atki.gdshader'daki NOKTA ile aynı olmalı
const RUZGAR := Vector3(1.5, 0.3, 0.9)

var _serit: MeshInstance3D
var _malzeme: ShaderMaterial
var _aralik: float
var _faz: float
var _zaman := 0.0
var _yer := PackedVector3Array()
var _onceki := PackedVector3Array()


func _init(serit: MeshInstance3D, boy: float, faz: float) -> void:
	_serit = serit
	_aralik = boy / (NOKTA - 1)
	_faz = faz
	_malzeme = serit.mesh.surface_get_material(0).duplicate()
	_malzeme.set_shader_parameter("boy", boy)
	_malzeme.set_shader_parameter("faz", faz)
	serit.material_override = _malzeme
	serit.custom_aabb = AABB(Vector3.ONE * -1.1, Vector3.ONE * 2.2)


## govde: kahramanın yeri ve yönü; atkının bedenin içinden geçmemesi için kullanılır.
## ek: mekânın o andaki rüzgârı.
func ilerlet(dt: float, govde: Transform3D, ek := Vector3.ZERO) -> void:
	_zaman += dt
	var kok := _serit.global_transform
	if _yer.is_empty() or _yer[0].distance_to(kok.origin) > 2.0:
		_bastan(kok)
	var esinti := RUZGAR * (0.75 + 0.45 * sin(_zaman * 1.3 + _faz) + 0.25 * sin(_zaman * 3.7 + _faz * 2.0)) + ek
	for i in range(1, NOKTA):
		var hiz := (_yer[i] - _onceki[i]) / dt
		var titrek := Vector3(sin(_zaman * 5.1 + i * 0.9 + _faz), sin(_zaman * 6.7 - i * 1.1), cos(_zaman * 4.3 + i * 0.7)) * 2.6
		_onceki[i] = _yer[i]
		_yer[i] += hiz * dt * 0.99 + (Vector3.DOWN * 6.5 + (esinti - hiz) * 3.4 + titrek) * dt * dt
	_yer[0] = kok.origin
	_onceki[0] = kok.origin
	# ilk aralık enseden arkaya doğru çıkar
	_yer[1] = _yer[1].lerp(kok.origin - kok.basis.z.normalized() * _aralik, 0.30)
	var kalca := govde * Vector3(0.0, 0.42, 0.0)
	var omuz := govde * Vector3(0.0, 0.92, 0.03)
	for tur in 6:
		for i in range(1, NOKTA):
			var fark := _yer[i] - _yer[i - 1]
			var fazla := fark * (1.0 - _aralik / maxf(fark.length(), 0.001))
			if i == 1:
				_yer[i] -= fazla
			else:
				_yer[i - 1] += fazla * 0.5
				_yer[i] -= fazla * 0.5
		for i in range(2, NOKTA):
			var yakin := Geometry3D.get_closest_point_to_segment(_yer[i], kalca, omuz)
			var disari := _yer[i] - yakin
			if disari.length() < 0.21:
				_yer[i] = yakin + disari.normalized() * 0.21
	var yerel := PackedVector3Array()
	var ters := kok.affine_inverse()
	for nokta in _yer:
		yerel.append(ters * nokta)
	_malzeme.set_shader_parameter("nokta", yerel)


func _bastan(kok: Transform3D) -> void:
	_yer.clear()
	for i in NOKTA:
		_yer.append(kok.origin + (Vector3.DOWN * 0.8 - kok.basis.z.normalized() * 0.6) * _aralik * i)
	_onceki = _yer.duplicate()
