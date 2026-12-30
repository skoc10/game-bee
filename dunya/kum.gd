@tool
class_name Kum
extends StaticBody3D
## Kum Meydanı'nın zemini. Görünen yüzey ve çarpışma yüzeyi aynı yükseklik işlevinden üretilir.

const YARICAP := 160.0            ## görünen zeminin yarı genişliği
const OYUN_ALANI := 56.0          ## kahramanın gezebildiği alanın yarı genişliği
const GOZ := 360                  ## görünen ızgaranın bir kenarındaki göz sayısı
const CARPISMA_ARALIGI := 0.25    ## çarpışma yüzeyinin nokta aralığı

@export var malzeme: Material

static var _gurultu: FastNoiseLite


## Kumun (x, z) noktasındaki yüksekliği. Ortası alçak ve sakin, dışı kum tepeleridir.
static func yukseklik(x: float, z: float) -> float:
	if _gurultu == null:
		_gurultu = FastNoiseLite.new()
		_gurultu.seed = 21
		_gurultu.frequency = 0.11
		_gurultu.fractal_octaves = 3
	var tepe := smoothstep(3.0, 26.0, Vector2(x, z).length())
	return _gurultu.get_noise_2d(x, z) * 0.36 + _gurultu.get_noise_2d(x * 0.22 + 50.0, z * 0.22) * (0.5 + 5.2 * tepe) - 0.10 + 0.9 * tepe


func _ready() -> void:
	var gorunen := MeshInstance3D.new()
	gorunen.mesh = _yuzey()
	gorunen.material_override = malzeme
	add_child(gorunen)
	if not Engine.is_editor_hint():
		add_child(_carpisma())


## Göz aralığı ortada 20 cm, ufka doğru büyüyen tek parça ızgara.
func _yuzey() -> ArrayMesh:
	var n := GOZ + 1
	var eksen := PackedFloat32Array()
	for i in n:
		var u := float(i) / GOZ * 2.0 - 1.0
		eksen.append(YARICAP * (0.225 * u + 0.775 * u * u * u))
	var yer := PackedVector3Array()
	yer.resize(n * n)
	for i in n:
		for j in n:
			yer[i * n + j] = Vector3(eksen[j], yukseklik(eksen[j], eksen[i]), eksen[i])
	var dik := PackedVector3Array()
	dik.resize(n * n)
	for i in n:
		for j in n:
			var x_yonu := yer[i * n + mini(j + 1, GOZ)] - yer[i * n + maxi(j - 1, 0)]
			var z_yonu := yer[mini(i + 1, GOZ) * n + j] - yer[maxi(i - 1, 0) * n + j]
			dik[i * n + j] = z_yonu.cross(x_yonu).normalized()
	var ucgen := PackedInt32Array()
	ucgen.resize(GOZ * GOZ * 6)
	var s := 0
	for i in GOZ:
		for j in GOZ:
			var k := i * n + j
			for q: int in [k, k + 1, k + n + 1, k, k + n + 1, k + n]:
				ucgen[s] = q
				s += 1
	var veri := []
	veri.resize(Mesh.ARRAY_MAX)
	veri[Mesh.ARRAY_VERTEX] = yer
	veri[Mesh.ARRAY_NORMAL] = dik
	veri[Mesh.ARRAY_INDEX] = ucgen
	var ag := ArrayMesh.new()
	ag.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, veri)
	return ag


func _carpisma() -> CollisionShape3D:
	var n := int((OYUN_ALANI + 4.0) * 2.0 / CARPISMA_ARALIGI) + 1
	var orta := (n - 1) / 2.0
	var veri := PackedFloat32Array()
	veri.resize(n * n)
	for i in n:
		for j in n:
			veri[i * n + j] = yukseklik((j - orta) * CARPISMA_ARALIGI, (i - orta) * CARPISMA_ARALIGI) / CARPISMA_ARALIGI
	var sekil := HeightMapShape3D.new()
	sekil.map_width = n
	sekil.map_depth = n
	sekil.map_data = veri
	var dugum := CollisionShape3D.new()
	dugum.shape = sekil
	dugum.scale = Vector3.ONE * CARPISMA_ARALIGI
	return dugum
