class_name Sarmasik
extends Node3D
## Yerden fırlayıp bir boss'u saran dikensiz, çiçekli sarmaşıklar. Süresi dolunca çözülür.

const KOL := 5

var _hedef: Boss
var _sure := 2.0
var _yas := 0.0
var _kollar: Array[MeshInstance3D] = []


static func tut(b: Boss, sure: float) -> void:
	var s := Sarmasik.new()
	s._hedef = b
	s._sure = sure
	Mekan.ekle(s, Vector3(b.global_position.x, Mekan.zemin_yuksekligi(b.global_position), b.global_position.z))
	b.sersemlet(sure)


func _ready() -> void:
	Ses.cal("cicek", global_position, 4.0, 0.7)
	Efekt.sac("yaprak", global_position + Vector3.UP * 0.4, 34, Vector3.UP, 6.0, 0.7, 1.3, 1.4)
	var boy := maxf(1.6, _hedef.global_position.y - global_position.y + _hedef.yaricap)
	for i in KOL:
		var g := MeshInstance3D.new()
		g.mesh = _agi(boy, _hedef.yaricap * 1.05, i * TAU / KOL)
		g.material_override = load("res://malzeme/yaprak.tres")
		add_child(g)
		g.scale = Vector3(1.0, 0.02, 1.0)
		create_tween().tween_property(g, "scale:y", 1.0, 0.35 + 0.05 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_kollar.append(g)


## Dıştan içe kıvrılarak yükselen, ucu incelen sap.
static func _agi(boy: float, r: float, faz: float) -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 26
	const K := 7
	for i in N + 1:
		var u := float(i) / N
		var a := faz + u * 4.6
		var rr := lerpf(r * 1.9, r, smoothstep(0.0, 0.45, u)) * (1.0 - 0.35 * smoothstep(0.7, 1.0, u))
		var orta := Vector3(cos(a) * rr, boy * u, sin(a) * rr)
		var teget := Vector3(-sin(a) * rr * 4.6, boy, cos(a) * rr * 4.6).normalized()
		var x := teget.cross(Vector3(cos(a), 0.0, sin(a))).normalized()
		var y := x.cross(teget)
		for j in K + 1:
			var b := TAU * j / K
			var kalin := 0.13 * (1.0 - 0.8 * u) + 0.015
			var n := x * cos(b) + y * sin(b)
			s.set_normal(n)
			s.set_uv(Vector2(float(j) / K, u))
			s.add_vertex(orta + n * kalin)
	for i in N:
		for j in K:
			var p := i * (K + 1) + j
			for v: int in [p, p + 1, p + K + 1, p + 1, p + K + 2, p + K + 1]:
				s.add_index(v)
	return s.commit()


func _process(dt: float) -> void:
	_yas += dt
	if is_instance_valid(_hedef):
		global_position = global_position.lerp(Vector3(_hedef.global_position.x, global_position.y, _hedef.global_position.z), 1.0 - exp(-10.0 * dt))
	for i in _kollar.size():
		_kollar[i].rotation.y = 0.12 * sin(_yas * 9.0 + i)
	if _yas > _sure or not is_instance_valid(_hedef):
		set_process(false)
		Efekt.sac("yaprak", global_position + Vector3.UP, 20, Vector3.UP, 3.0, 0.9, 1.1, 1.2)
		var t := create_tween()
		t.tween_property(self, "scale", Vector3(1.0, 0.02, 1.0), 0.25)
		t.tween_callback(queue_free)
