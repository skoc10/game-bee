class_name DevFlas
extends Node3D
## Kameramanların en büyük flaşı: şemsiyenin önündeki ampul. E ile patlar, bütün arılar gözlerini ovuşturur;
## sonra yavaş yavaş yeniden dolar. Şemsiyenin çukuru -Z'ye bakar.

signal patladi

const DOLUM := 14.0
const KORLUK := 4.0

var _istem: Etkilesim
var _dolu := 1.0
var _cam: StandardMaterial3D
var _isik := OmniLight3D.new()
var _parlak: SpotLight3D
var _zaman := 0.0


func _ready() -> void:
	var ayak := Mekan.model_ac("kalem")
	ayak.scale = Vector3.ONE * 0.52
	ayak.rotation_degrees = Vector3(0, 0, -90)
	ayak.position = Vector3(0, 1.4, 0.9)
	add_child(ayak)
	var s := Mekan.model_ac("semsiye")
	s.scale = Vector3.ONE * 0.42
	s.rotation_degrees.x = 78.0
	s.position = Vector3(0, 4.3, -1.6)
	add_child(s)
	var a := Mekan.model_ac("ampul")
	a.scale = Vector3.ONE * 0.52
	a.position = Vector3(0, 4.5, 0.4)
	add_child(a)
	_cam = StandardMaterial3D.new()          # buzlu cam: doldukça içinden ışır
	_cam.albedo_color = Color(0.90, 0.86, 0.80)
	_cam.roughness = 0.16
	_cam.emission_enabled = true
	_cam.emission = Color(1.0, 0.95, 0.82)
	(a.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).set_surface_override_material(0, _cam)
	_isik.light_color = Color(1.0, 0.93, 0.78)
	_isik.omni_range = 7.0
	_isik.position = a.position + Vector3(0, 0.5, -1.3)
	add_child(_isik)
	_parlak = SpotLight3D.new()
	_parlak.light_color = Color(0.96, 0.98, 1.0)
	_parlak.spot_range = 70.0
	_parlak.spot_angle = 60.0
	_parlak.spot_attenuation = 0.5
	_parlak.light_energy = 0.0
	_parlak.shadow_enabled = false
	_parlak.position = _isik.position
	add_child(_parlak)
	var g := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var k := CylinderShape3D.new()
	k.radius = 0.55
	k.height = 5.0
	c.shape = k
	c.position = Vector3(0, 2.5, 0.8)
	g.add_child(c)
	add_child(g)
	_istem = Etkilesim.new()
	_istem.metin = "Dev flaşı patlat"
	_istem.mesafe = 3.0
	_istem.position = Vector3(0, 0.8, 0)
	_istem.etkilesildi.connect(func(_k: Kahraman) -> void: patlat())
	add_child(_istem)


func dolu() -> bool:
	return _dolu >= 1.0


func patlat() -> void:
	if not dolu():
		return
	_dolu = 0.0
	_istem.acik = false
	patladi.emit()
	Ses.cal("flas", global_position, 8.0, 0.7)
	Ekran.parla(Color.WHITE, 0.95, 0.7)
	Efekt.sars(0.35, global_position)
	_parlak.light_energy = 40.0
	create_tween().tween_property(_parlak, "light_energy", 0.0, 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	var kac := 0
	for d in Dovus.dusmanlar.duplicate():
		if d.uyanik and d.vurulabilir():
			d.kor_et(KORLUK)
			Efekt.sac("yildiz", d.global_position + Vector3.UP * d.yaricap, 5, Vector3.UP, 1.8, 0.8, 1.0, 0.4)
			kac += 1
	if kac > 0:
		Ekran.bildir("Arıların gözü kamaştı!", Tema.BAL)


func _process(dt: float) -> void:
	_zaman += dt
	if _dolu < 1.0:
		_dolu += dt / DOLUM
		if _dolu >= 1.0:
			_dolu = 1.0
			_istem.acik = true
			Ses.cal("sec", global_position, -2.0, 1.2)
	var u := pow(_dolu, 1.6) * (1.0 + (0.16 * sin(_zaman * 4.0) if dolu() else 0.0))
	_cam.emission_energy_multiplier = 0.1 + 2.6 * u
	_isik.light_energy = 1.7 * u
