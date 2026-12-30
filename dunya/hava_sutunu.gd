class_name HavaSutunu
extends Node3D
## Yükselen hava: içinde kanatlarını açan kahramanı yukarı taşır. Başlangıç noktası sütunun dibidir.

const KALDIRMA := 9.6

static var _anlatildi := false

var r := 3.0
var boy := 20.0

var _goruntu: Array[MeshInstance3D] = []


static func koy(yer: Vector3, yaricap: float, boy_: float) -> HavaSutunu:
	var h := HavaSutunu.new()
	h.r = yaricap
	h.boy = boy_
	Mekan.ekle(h, yer)
	return h


func _ready() -> void:
	for i in 2:
		var c := CylinderMesh.new()
		c.height = boy
		c.bottom_radius = r * (0.72 if i == 0 else 0.42)
		c.top_radius = r * (1.08 if i == 0 else 0.66)
		c.radial_segments = 28
		c.rings = 6
		c.cap_top = false
		c.cap_bottom = false
		var m := ShaderMaterial.new()
		m.shader = load("res://golgelendirici/sutun.gdshader")
		m.set_shader_parameter("gurultu", load("res://malzeme/gurultu.tres"))
		m.set_shader_parameter("hiz", 0.40 + 0.22 * i)
		var g := MeshInstance3D.new()
		g.mesh = c
		g.material_override = m
		g.position.y = boy * 0.5
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		add_child(g)
		_goruntu.append(g)
	Ses.dongu(self, "ruzgar", -4.0, 6.0).position.y = boy * 0.6


## Nokta sütunun içinde mi?
func icinde(yer: Vector3, pay := 1.0) -> bool:
	var f := yer - global_position
	return Vector2(f.x, f.z).length() < r * pay and f.y > -1.0 and f.y < boy


func _physics_process(_dt: float) -> void:
	if Engine.get_physics_frames() % 5 == get_instance_id() % 5:
		var a := randf() * TAU
		var ic := Vector3(cos(a), 0.0, sin(a)) * r * randf_range(0.2, 0.9)
		Efekt.sac(["yaprak", "tane", "tane"].pick_random(), global_position + ic + Vector3.UP * randf() * boy * 0.7, 1, Vector3.UP + ic.cross(Vector3.UP).normalized() * 0.35, 8.0, 0.08, 0.9)
	var k := Dovus.kahraman
	if not is_instance_valid(k):
		return
	var f := k.global_position - global_position
	var uzak := Vector2(f.x, f.z).length()
	if not _anlatildi and uzak < r + 7.0 and absf(f.y - boy * 0.6) < boy * 0.8 and k.durum == Kahraman.Durum.SERBEST:
		_anlatildi = true
		Ekran.ogret([["zipla", "Basılı tut: kanatlarını aç, hava seni yukarı taşır"]], 8.0)
	if not icinde(k.global_position, 1.08):
		return
	k.ruzgar.y = KALDIRMA * smoothstep(1.0, 0.86, f.y / boy)
	k.ruzgar.x = -f.x * 1.1
	k.ruzgar.z = -f.z * 1.1
