class_name Tumsek
extends MeshInstance3D
## Kumun altında giden şeyin kabarttığı tümsek. Gittiği yolda iz bırakır.

static var _ag: ArrayMesh

var kabarik := 0.0                    ## 0 düz, 1 tam kabarık

var _boy := 0.0
var _son_iz := Vector3.INF
var _ses: AudioStreamPlayer3D


func _ready() -> void:
	if _ag == null:
		_ag = _kabart()
	mesh = _ag
	material_override = load("res://malzeme/kum.tres")
	_ses = Ses.dongu(self, "kum_alti", -60.0, 9.0)
	scale = Vector3(1, 0.01, 1)


## Kırık kırık, yayvan bir kubbe; kenarı kumun biraz altında biter.
static func _kabart() -> ArrayMesh:
	const HALKA := 12
	const DILIM := 40
	const R := 2.3
	var g := FastNoiseLite.new()
	g.seed = 5
	g.frequency = 0.9
	var yer := PackedVector3Array()
	var ucgen := PackedInt32Array()
	for i in HALKA + 1:
		for j in DILIM + 1:
			var a := TAU * j / DILIM
			var u := float(i) / HALKA
			var r := R * u * (1.0 + 0.10 * sin(a * 3.0 + 1.0) * u)
			var p := Vector3(cos(a) * r, 0.0, sin(a) * r)
			p.y = 0.95 * pow(cos(u * PI * 0.5), 1.4) * (1.0 + 0.55 * g.get_noise_2d(p.x, p.z)) - 0.06 * u
			yer.append(p)
	for i in HALKA:
		for j in DILIM:
			var k := i * (DILIM + 1) + j
			ucgen.append_array([k, k + DILIM + 1, k + 1, k + 1, k + DILIM + 1, k + DILIM + 2])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in ucgen:
		st.add_vertex(yer[i])
	st.index()
	st.generate_normals()
	return st.commit()


func _physics_process(dt: float) -> void:
	_boy = lerpf(_boy, kabarik, 1.0 - exp(-7.0 * dt))
	visible = _boy > 0.03
	scale = Vector3(0.7 + 0.3 * _boy, maxf(0.01, _boy), 0.7 + 0.3 * _boy)
	_ses.volume_db = lerpf(-45.0, 5.0, _boy) if visible else -80.0
	if not visible:
		return
	if _son_iz.distance_to(global_position) > 0.7:
		var gidis := global_position - _son_iz
		_son_iz = global_position
		Efekt.iz_birak(global_position, atan2(gidis.x, gidis.z), Vector2(1.9, 1.5))
		Efekt.sac("kum", global_position + Vector3.UP * 0.4 * _boy, 3, Vector3.UP, 2.4, 0.8, 1.3, 1.2)
		Efekt.sac("tane", global_position + Vector3.UP * 0.4 * _boy, 8, Vector3.UP, 3.4, 0.7, 1.2, 1.4)
