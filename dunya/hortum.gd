class_name Hortum
extends Node3D
## Kum hortumu: döne döne kahramanın peşine takılır, değdiğini havaya savurup dağılır. Havada kanat açan yumuşak iner.

const BOY := 6.0
const SAVURMA := 11.5

static var _son_vurus := 0             # hortumlar üst üste savurmasın diye son vurulan an (fizik adımı)

var hasar := 15.0
var omur := 7.5
var hiz := 3.5

var _yas := 0.0
var _faz := randf() * TAU
var _kaymalar: Array[ShaderMaterial] = []


static func cikar(yer: Vector3, hasar_: float, omur_ := 7.5) -> Hortum:
	var h := Hortum.new()
	h.hasar = hasar_
	h.omur = omur_
	Mekan.ekle(h, Vector3(yer.x, Mekan.zemin_yuksekligi(yer), yer.z))
	return h


func _ready() -> void:
	for i in 2:
		var c := CylinderMesh.new()
		c.height = BOY
		c.bottom_radius = 0.34 if i == 0 else 0.16
		c.top_radius = 1.75 if i == 0 else 0.95
		c.radial_segments = 26
		c.rings = 14
		c.cap_top = false
		c.cap_bottom = false
		var m := ShaderMaterial.new()
		m.shader = load("res://golgelendirici/hortum.gdshader")
		m.set_shader_parameter("gurultu", load("res://malzeme/gurultu.tres"))
		m.set_shader_parameter("faz", _faz + i)
		m.render_priority = i
		_kaymalar.append(m)
		var g := MeshInstance3D.new()
		g.mesh = c
		g.material_override = m
		g.position.y = BOY * 0.5
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(g)
	Ses.dongu(self, "ruzgar", 0.0, 5.0)
	scale = Vector3.ONE * 0.05
	create_tween().tween_property(self, "scale", Vector3.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _physics_process(dt: float) -> void:
	_yas += dt
	var k := Dovus.kahraman
	var sonu := clampf((omur - _yas) / 0.8, 0.0, 1.0)
	for m in _kaymalar:
		m.set_shader_parameter("opak", sonu)
	if _yas >= omur:
		queue_free()
		return
	var yon := Vector3(cos(_faz), 0, sin(_faz))
	if is_instance_valid(k) and k.gorunmez <= 0.0:
		yon = ((k.global_position - global_position) * Vector3(1, 0, 1)).normalized()
	yon = yon.rotated(Vector3.UP, 0.9 * sin(_yas * 1.7 + _faz))
	global_position += yon * hiz * dt * minf(1.0, _yas)
	if Dovus.arena_yaricapi > 0.0:
		var f := (global_position - Dovus.arena_merkezi) * Vector3(1, 0, 1)
		global_position = Dovus.arena_merkezi * Vector3(1, 0, 1) + f.limit_length(Dovus.arena_yaricapi) + Vector3.UP * global_position.y
	global_position.y = Mekan.zemin_yuksekligi(global_position + Vector3.UP * 2.0)
	if Engine.get_physics_frames() % 3 == 0:
		var a := _yas * 11.0
		Efekt.sac("kum", global_position + Vector3(cos(a), 0.1, sin(a)) * 0.7, 1, Vector3(-sin(a), 0.8, cos(a)), 3.2, 0.3, 1.1)
		Efekt.sac("tane", global_position, 1, Vector3.UP, 7.0, 0.35)
	if sonu < 1.0 or _yas < 0.7 or Engine.get_physics_frames() - _son_vurus < 110 or not is_instance_valid(k):
		return
	var f := k.global_position - global_position
	if Vector2(f.x, f.z).length() < 1.15 and f.y < BOY - 1.0:
		if Dovus.kahramana_vur(Hasar.yeni(hasar, "carpma", f + Vector3.UP * 0.1, 3.0), global_position + Vector3.UP * (f.y + 0.75), 1.4):
			k.velocity.y = SAVURMA
			Ses.cal("savur", global_position, 2.0, 0.6)
			omur = minf(omur, _yas + 0.8)
			_son_vurus = Engine.get_physics_frames()
