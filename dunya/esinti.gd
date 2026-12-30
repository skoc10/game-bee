class_name Esinti
extends Node3D
## Fırtınanın soluğu: birkaç saniye diner, ıslığı duyulur, sonra eser. Siperde olmayan kahramanı önüne katar.
## Arılar, rüzgâr gülleri ve toz da şiddetini buradan okur.

signal esti
signal dindi

enum Evre { SAKIN, ISLIK, ESIYOR }

const SIPER := 8.0                    ## siperin arkasında rüzgârın kesildiği uzaklık
const SISI := 3.4                     ## eserken sis bu kadar kat artar

static var simdiki: Esinti

var yon := Vector3.BACK               ## estiği yön
var guc := 1.0                        ## 0 olunca fırtına biter
var sakin := 5.4
var islik := 1.5                      ## esmeden önceki uyarı
var sure := 3.8
var hiz := 4.2                        ## siperde olmayanı bu hızla sürükler (m/sn)
var acik := true                      ## yanlışken yeni esinti başlamaz
var evre := Evre.SAKIN
var ani := 0.0
var siddet := 0.0                     ## o anki şiddet, 0..1
var siperde := false                  ## kahraman bir şeyin arkasında mı

var _cizgiler: GPUParticles3D
var _bulut: GPUParticles3D
var _ses: AudioStreamPlayer3D
var _sis := 0.0
var _sayi := 0


func _enter_tree() -> void:
	simdiki = self


func _exit_tree() -> void:
	if simdiki == self:
		simdiki = null


func _ready() -> void:
	_cizgiler = _parcacik(170, 1.15, 30.0, Vector3(26, 8, 26), cizgi_agi(), true)
	_bulut = _parcacik(70, 2.6, 15.0, Vector3(26, 2.4, 26), bulut_agi(), false)
	_ses = Ses.dongu(self, "firtina", -40.0, 30.0)
	if Mekan.simdiki.hava:
		_sis = Mekan.simdiki.hava.volumetric_fog_density


## Şu anda, verilen yerde rüzgârın kahramana değen payı (0 siper, 1 açık).
func degen(yer: Vector3) -> float:
	var uzay := get_world_3d().direct_space_state
	var pay := 1.0
	for y: float in [0.35, 1.15]:
		var bas := yer + Vector3.UP * y
		if not uzay.intersect_ray(PhysicsRayQueryParameters3D.create(bas, bas - yon * SIPER, 1)).is_empty():
			pay -= 0.5
	return pay


## Bir sonraki esintiye kalan süre; eserken 0.
func kalan() -> float:
	return sakin - ani if evre == Evre.SAKIN else 0.0


func _physics_process(dt: float) -> void:
	ani += dt
	match evre:
		Evre.SAKIN:
			if ani >= sakin and acik and guc > 0.0 and not Sinema.acik:
				_gec(Evre.ISLIK)
				Ses.cal("islik", Vector3.INF, -3.0 + 4.0 * guc, 1.0, 0.03)
				_sayi += 1
				if _sayi <= 2 and is_instance_valid(Dovus.kahraman) and degen(Dovus.kahraman.global_position) > 0.0:
					Ekran.bildir("Esinti geliyor, bir şeyin arkasına geç!", Tema.KIRMIZI)
		Evre.ISLIK:
			if ani >= islik:
				_gec(Evre.ESIYOR)
				esti.emit()
		Evre.ESIYOR:
			if ani >= sure or guc <= 0.0:
				_gec(Evre.SAKIN)
				dindi.emit()
	var hedef: float = [0.0, 0.22 * minf(1.0, ani / islik), 1.0][evre] * guc
	siddet = move_toward(siddet, hedef, dt / (0.45 if hedef > siddet else 1.0))
	_kahramani_it()


func _gec(yeni: Evre) -> void:
	evre = yeni
	ani = 0.0


func _kahramani_it() -> void:
	var k := Dovus.kahraman
	if not is_instance_valid(k):
		return
	if siddet < 0.25 or k.durum in [Kahraman.Durum.KILITLI, Kahraman.Durum.OLU, Kahraman.Durum.BINEK] or Sinema.acik:
		k.beden.esinti = k.beden.esinti.lerp(yon * siddet * 0.3, 0.1)
		return
	var pay := degen(k.global_position)
	siperde = pay < 0.3
	k.surukleme = yon * hiz * siddet * pay * (1.3 if k.beden.suzuluyor else 1.0)
	k.beden.esinti = k.beden.esinti.lerp(yon * siddet * (0.15 + 0.85 * pay), 0.12)


func _process(dt: float) -> void:
	var kamera := get_viewport().get_camera_3d()
	if kamera:
		global_position = kamera.global_position
	_cizgiler.amount_ratio = clampf(siddet, 0.02, 1.0)
	_cizgiler.emitting = siddet > 0.06
	_bulut.amount_ratio = clampf(siddet, 0.02, 1.0)
	_bulut.emitting = siddet > 0.04
	_ses.volume_db = lerpf(-34.0, 1.0, sqrt(siddet)) if siddet > 0.01 else -60.0
	_ses.pitch_scale = 0.85 + 0.25 * siddet
	if Mekan.simdiki.hava:
		var h := Mekan.simdiki.hava
		h.volumetric_fog_density = lerpf(h.volumetric_fog_density, _sis * (1.0 + (SISI - 1.0) * siddet) * lerpf(0.4, 1.0, guc), 1.0 - exp(-2.0 * dt))
	if siddet > 0.5 and not Sinema.acik:
		Efekt.sarsinti = maxf(Efekt.sarsinti, 0.16 * siddet)


## Kameranın çevresinde rüzgârla akan parçacıklar.
func _parcacik(sayi: int, omur: float, hizi: float, kutu: Vector3, ag: Mesh, boyuna: bool) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = sayi
	p.lifetime = omur
	p.local_coords = false
	p.emitting = false
	p.draw_pass_1 = ag
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(Vector3.ONE * -60.0, Vector3.ONE * 120.0)
	p.position = -yon * hizi * omur * 0.5 + Vector3.UP * (1.0 if boyuna else -0.8)
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = kutu
	m.direction = yon
	m.spread = 3.0 if boyuna else 9.0
	m.initial_velocity_min = hizi * 0.8
	m.initial_velocity_max = hizi * 1.2
	m.gravity = Vector3.ZERO
	m.turbulence_enabled = not boyuna
	m.turbulence_noise_strength = 1.4
	m.turbulence_noise_scale = 4.0
	if boyuna:
		p.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Y_TO_VELOCITY
	else:
		m.angle_min = -180.0
		m.angle_max = 180.0
		m.scale_min = 0.6
		m.scale_max = 1.5
	var gecis := Gradient.new()
	gecis.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
	gecis.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	var renk := GradientTexture1D.new()
	renk.gradient = gecis
	m.color_ramp = renk
	p.process_material = m
	add_child(p)
	return p


## Rüzgâr çizgisi.
static func cizgi_agi(boy := 6.5) -> Mesh:
	var q := QuadMesh.new()
	q.size = Vector2(0.05, boy)
	var m := ShaderMaterial.new()
	m.shader = load("res://golgelendirici/ruzgar.gdshader")
	q.material = m
	return q


## Savrulan kum bulutu.
static func bulut_agi(olcu := Vector2(7.0, 4.2), koyuluk := 0.20) -> Mesh:
	var q := QuadMesh.new()
	q.size = olcu
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(0.98, 0.78, 0.58, koyuluk)
	m.albedo_texture = Efekt.doku("bulut")
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.proximity_fade_enabled = true
	m.proximity_fade_distance = 1.6
	m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	m.distance_fade_min_distance = 0.8
	m.distance_fade_max_distance = 6.0
	m.disable_receive_shadows = true
	q.material = m
	return q
