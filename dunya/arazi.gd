class_name Arazi
extends StaticBody3D
## Mekânın kum zemini. Yükseklikler bir kez hesaplanır; görünen yüzey de çarpışma da aynı ızgarayı kullanır.

const ARALIK := 0.5               ## ızgaranın göz boyu
const PARCA := 48                 ## görünen yüzeyin bir parçasındaki göz sayısı
const UFUK_GOZ := 110

var orta := Vector2.ZERO          ## alanın ortası
var yari := 60.0                  ## alanın yarı genişliği (x)
var yari_z := 0.0                 ## yarı uzunluğu; 0 ise alan karedir
var ufuk := 260.0                 ## ötesindeki kaba zeminin yarı genişliği
var bicim: Callable               ## (x, z) -> yükseklik
var malzeme: Material

var _n := 0                       # x boyunca nokta sayısı
var _m := 0                       # z boyunca nokta sayısı
var _y := PackedFloat32Array()


func kur() -> void:
	if yari_z <= 0.0:
		yari_z = yari
	_n = int(yari * 2.0 / ARALIK) + 1
	_m = int(yari_z * 2.0 / ARALIK) + 1
	_y.resize(_n * _m)
	# Önce ana iş parçacığında seyrek bir geçiş: GDScript türü belli olmayan işlemleri ilk çalışmada önbelleğe alır,
	# bunu iki iş parçacığı aynı anda yaparsa motor çöker.
	for i in range(0, _m, 12):
		for j in range(0, _n, 12):
			bicim.call(orta.x - yari + j * ARALIK, orta.y - yari_z + i * ARALIK)
	var is_no := WorkerThreadPool.add_group_task(_satir, _m)
	WorkerThreadPool.wait_for_group_task_completion(is_no)
	for i in range(0, _m - 1, PARCA):
		for j in range(0, _n - 1, PARCA):
			_ekle(_parca(i, j, mini(PARCA, _m - 1 - i), mini(PARCA, _n - 1 - j)))
	if ufuk > maxf(yari, yari_z):
		_ekle(_ufuk_agi())
	add_child(_carpisma())


## Zeminin (x, z) noktasındaki yüksekliği; görünen üçgenle birebir aynıdır.
func yukseklik(x: float, z: float) -> float:
	var u := (x - orta.x + yari) / ARALIK
	var v := (z - orta.y + yari_z) / ARALIK
	if u < 0.0 or v < 0.0 or u >= _n - 1 or v >= _m - 1:
		return bicim.call(x, z)
	var j := int(u)
	var i := int(v)
	u -= j
	v -= i
	var a := _y[i * _n + j]
	var d := _y[(i + 1) * _n + j + 1]
	if u > v:
		var b := _y[i * _n + j + 1]
		return a + (b - a) * u + (d - b) * v
	var c := _y[(i + 1) * _n + j]
	return a + (c - a) * v + (d - c) * u


func _satir(i: int) -> void:
	var z := orta.y - yari_z + i * ARALIK
	for j in _n:
		_y[i * _n + j] = bicim.call(orta.x - yari + j * ARALIK, z)


func _ekle(ag: Mesh) -> void:
	var g := MeshInstance3D.new()
	g.mesh = ag
	g.material_override = malzeme
	add_child(g)


func _nokta(i: int, j: int) -> Vector3:
	return Vector3(orta.x - yari + j * ARALIK, _y[i * _n + j], orta.y - yari_z + i * ARALIK)


func _parca(i0: int, j0: int, h: int, w: int) -> ArrayMesh:
	var yer := PackedVector3Array()
	var dik := PackedVector3Array()
	for i in range(i0, i0 + h + 1):
		for j in range(j0, j0 + w + 1):
			yer.append(_nokta(i, j))
			var dx := _y[i * _n + mini(j + 1, _n - 1)] - _y[i * _n + maxi(j - 1, 0)]
			var dz := _y[mini(i + 1, _m - 1) * _n + j] - _y[maxi(i - 1, 0) * _n + j]
			dik.append(Vector3(-dx, 2.0 * ARALIK, -dz).normalized())
	return _ag(yer, dik, h, w)


## Oyun alanının ötesi: ufka doğru büyüyen gözler. Alanın içinde kalan kısmı aşağı iner, görünmez.
func _ufuk_agi() -> ArrayMesh:
	var eksen := PackedFloat32Array()
	for i in UFUK_GOZ + 1:
		var u := float(i) / UFUK_GOZ * 2.0 - 1.0
		eksen.append(ufuk * (0.35 * u + 0.65 * u * u * u))
	var yer := PackedVector3Array()
	for z in eksen:
		for x in eksen:
			var ic := absf(x) < yari - 3.0 and absf(z) < yari_z - 3.0
			yer.append(Vector3(orta.x + x, bicim.call(orta.x + x, orta.y + z) - (6.0 if ic else 0.0), orta.y + z))
	var n := UFUK_GOZ + 1
	var dik := PackedVector3Array()
	for i in n:
		for j in n:
			var a := yer[i * n + mini(j + 1, n - 1)] - yer[i * n + maxi(j - 1, 0)]
			var b := yer[mini(i + 1, n - 1) * n + j] - yer[maxi(i - 1, 0) * n + j]
			dik.append(b.cross(a).normalized())
	return _ag(yer, dik, UFUK_GOZ, UFUK_GOZ)


static func _ag(yer: PackedVector3Array, dik: PackedVector3Array, h: int, w: int) -> ArrayMesh:
	var ucgen := PackedInt32Array()
	for i in h:
		for j in w:
			var k := i * (w + 1) + j
			ucgen.append_array([k, k + 1, k + w + 2, k, k + w + 2, k + w + 1])
	var veri := []
	veri.resize(Mesh.ARRAY_MAX)
	veri[Mesh.ARRAY_VERTEX] = yer
	veri[Mesh.ARRAY_NORMAL] = dik
	veri[Mesh.ARRAY_INDEX] = ucgen
	var ag := ArrayMesh.new()
	ag.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, veri)
	return ag


func _carpisma() -> CollisionShape3D:
	var veri := PackedFloat32Array()
	veri.resize(_y.size())
	for i in _y.size():
		veri[i] = _y[i] / ARALIK
	var sekil := HeightMapShape3D.new()
	sekil.map_width = _n
	sekil.map_depth = _m
	sekil.map_data = veri
	var dugum := CollisionShape3D.new()
	dugum.shape = sekil
	dugum.scale = Vector3.ONE * ARALIK
	dugum.position = Vector3(orta.x, 0.0, orta.y)
	return dugum
