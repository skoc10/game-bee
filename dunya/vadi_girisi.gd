class_name VadiGirisi
extends Node3D
## Fırtına Vadisi'nin Kum Meydanı'ndaki ağzı: kıvrılarak giren kaya yarığı, içinden savrulan kum ve dönen rüzgâr gülleri.
## Karakol'daki ikinci nöbet bitene kadar rüzgâr geçit vermez.

const YER := Vector2(-76, -78)
const YON := 60.0                     ## ağzın baktığı yön (derece)
const ZEMIN := 0.6

var _m: Mekan
var _acik := false
var _carklar := []
var _ses: AudioStreamPlayer3D
var _zaman := 0.0


## Geçidin tabanındaki düz kum; Kum Meydanı'nın bicim() işlevi çağırır.
static func bicim(y: float, x: float, z: float) -> float:
	var yerel := (Vector2(x, z) - YER).rotated(deg_to_rad(YON))          # x: yan, y: ağza doğru
	var u := smoothstep(6.5, 13.0, Vector2(yerel.x * 0.75, minf(0.0, yerel.y + 6.0) + maxf(0.0, yerel.y - 9.0)).length())
	return lerpf(ZEMIN, y, u)


func _ready() -> void:
	name = "VadiGirisi"
	_m = Mekan.simdiki
	_acik = Oyun.gecti("karakol2")
	var k := _m.koy("vadi_agzi", Vector3(YER.x, ZEMIN, YER.y), Vector3(0, YON, 0), 1.0, 0.0, "ag", self)
	k.position = Vector3(YER.x, ZEMIN, YER.y)
	_m.giris("Vadi", _nokta(0.2, 5.0), YON + 180.0)
	_m.isaretle("vadi", _nokta(1.0, -3.4))
	_m.koy("tabela", _duz(-7.6, 12.0), Vector3(0, YON + 14.0, 3), 1.0, -0.1, "yok", self)
	_m.yazi("Fırtına Vadisi", _nokta(-7.6, 12.0, 1.96), YON + 14.0)
	_m.koy("kaya_3", _duz(7.4, 10.6), Vector3(0, 40, 0), 1.2, -0.5, "ag", self)
	_m.koy("kaya_1", _duz(-9.4, 8.8), Vector3(0, 160, 0), 1.5, -0.4, "ag", self)
	for p: Array in [[-10.6, 13.4, 0.72, 16.0], [9.4, 13.6, 0.86, -14.0]]:
		var f := _m.koy("firildak", _duz(p[0], p[1]), Vector3(0, YON + float(p[3]), 4), p[2], 0.0, "ag", self)
		_carklar.append([f.find_child("cark", true, false), p[2]])
	_m.kapi(_nokta(1.6, -5.4, 0.8), "Fırtına Vadisi'ne gir", "firtina_vadisi", "Baslangic", func() -> String:
		return "" if Oyun.gecti("karakol2") else "Rüzgâr geçit vermiyor. Önce Karakol'daki işini bitir.", 3.6)
	_savrulan(110, 1.9, 9.0, false)
	_savrulan(60, 0.9, 20.0, true)
	_ses = Ses.dongu(self, "firtina", -2.0, 12.0)
	_ses.position = _nokta(0.0, 0.0, 3.0)


func _duz(yan: float, on: float) -> Vector2:
	return YER + Vector2(yan, on).rotated(-deg_to_rad(YON))


func _nokta(yan: float, on: float, ustu := 0.0) -> Vector3:
	return _m.zemine(_duz(yan, on), ustu)


## Ağızdan dışarı akan kum bulutu ya da rüzgâr çizgileri.
func _savrulan(sayi: int, omur: float, hiz: float, cizgi: bool) -> void:
	var p := GPUParticles3D.new()
	p.amount = sayi
	p.lifetime = omur
	p.local_coords = true
	p.position = Vector3(YER.x, ZEMIN + (3.4 if cizgi else 1.6), YER.y) + Basis(Vector3.UP, deg_to_rad(YON)) * Vector3(0.8, 0, -5.0)
	p.rotation_degrees.y = YON
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(Vector3(-14, -4, -8), Vector3(28, 14, 40))
	p.visibility_range_end = 95.0
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = Vector3(2.6, 3.0 if cizgi else 1.4, 1.5)
	m.direction = Vector3(0, 0.04, 1)
	m.spread = 4.0 if cizgi else 13.0
	m.initial_velocity_min = hiz * 0.7
	m.initial_velocity_max = hiz * 1.25
	m.gravity = Vector3.ZERO
	m.turbulence_enabled = not cizgi
	m.turbulence_noise_strength = 1.1
	m.turbulence_noise_scale = 3.0
	if cizgi:
		p.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Y_TO_VELOCITY
	else:
		m.angle_min = -180.0
		m.angle_max = 180.0
		m.scale_min = 0.7
		m.scale_max = 1.6
	var gecis := Gradient.new()
	gecis.offsets = PackedFloat32Array([0.0, 0.25, 0.6, 1.0])
	gecis.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color(1, 1, 1, 0.7), Color(1, 1, 1, 0)])
	var renk := GradientTexture1D.new()
	renk.gradient = gecis
	m.color_ramp = renk
	p.process_material = m
	p.draw_pass_1 = Esinti.cizgi_agi(3.4) if cizgi else Esinti.bulut_agi(Vector2(3.6, 2.6), 0.30)
	add_child(p)


func _process(dt: float) -> void:
	_zaman += dt
	var esen := 0.75 + 0.25 * sin(_zaman * 1.1) + 0.12 * sin(_zaman * 2.7)
	for c: Array in _carklar:
		(c[0] as Node3D).rotation.z -= dt * 9.0 * esen / float(c[1])
	_ses.volume_db = lerpf(-9.0, -3.0, esen)


## Vadi kapalıyken rüzgâr geçide gireni dışarı iter.
func _physics_process(_dt: float) -> void:
	var k := _m.kahraman
	if not is_instance_valid(k) or k.durum in [Kahraman.Durum.KILITLI, Kahraman.Durum.OLU, Kahraman.Durum.BINEK] or Sinema.acik:
		return
	var yerel := (Vector2(k.global_position.x, k.global_position.z) - YER).rotated(deg_to_rad(YON))
	var pay := smoothstep(5.2, 3.0, absf(yerel.x - 0.8)) * smoothstep(16.0, 4.0, yerel.y) * smoothstep(-18.0, -12.0, yerel.y)
	if pay <= 0.0:
		k.beden.esinti = k.beden.esinti.lerp(Vector3.ZERO, 0.1)
		return
	var yon := Basis(Vector3.UP, deg_to_rad(YON)) * Vector3.BACK
	k.beden.esinti = k.beden.esinti.lerp(yon * pay * (0.55 if _acik else 0.9), 0.1)
	k.surukleme = yon * pay * (1.4 if _acik else 5.0)
