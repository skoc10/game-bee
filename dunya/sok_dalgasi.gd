class_name SokDalgasi
extends MeshInstance3D
## Yere çakılan boss'un yaydığı halka. Zıplayan ya da sıyrılan kahramana değmez.

var hiz := 10.0
var en_cok := 9.0                    ## bu yarıçapta söner
var hasar := 15.0
var tur := "kum"                     ## halkadan saçılan parçacık

var _r := 0.6
var _vurdu := false


static func yay(yer: Vector3, hasar_: float, en_cok_ := 9.0, renk := Color(1.0, 0.72, 0.35), tur_ := "kum") -> SokDalgasi:
	var d := SokDalgasi.new()
	d.hasar = hasar_
	d.en_cok = en_cok_
	d.tur = tur_
	var m := TorusMesh.new()
	m.inner_radius = 0.86
	m.outer_radius = 1.0
	m.rings = 72
	m.ring_segments = 6
	d.mesh = m
	var mal := StandardMaterial3D.new()
	mal.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mal.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mal.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mal.albedo_color = Color(renk * 1.6, 0.8)
	d.material_override = mal
	d.cast_shadow = SHADOW_CASTING_SETTING_OFF
	d.gi_mode = GI_MODE_DISABLED
	Mekan.ekle(d, yer + Vector3.UP * 0.12)
	return d


func _physics_process(dt: float) -> void:
	_r += hiz * dt
	scale = Vector3(_r, 0.35 + _r * 0.08, _r)
	(material_override as StandardMaterial3D).albedo_color.a = 0.85 * (1.0 - _r / en_cok)
	for i in 5:
		var y := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
		var yer := global_position + y * _r
		yer.y = Mekan.zemin_yuksekligi(yer) + 0.1 if Mekan.simdiki and Mekan.simdiki.arazi else yer.y
		Efekt.sac(tur, yer, 1, Vector3.UP + y * 0.4, 2.2, 0.5, 0.8, 0.2)
	var k := Dovus.kahraman
	if not _vurdu and is_instance_valid(k):
		var f := k.global_position - global_position
		if absf(Vector2(f.x, f.z).length() - _r) < 0.42 and f.y < 0.55 and f.y > -2.0 and k.is_on_floor():
			_vurdu = Dovus.kahramana_vur(Hasar.yeni(hasar, "carpma", f, 6.0), k.global_position + Vector3.UP * 0.75, 1.0)
	if _r >= en_cok:
		queue_free()
