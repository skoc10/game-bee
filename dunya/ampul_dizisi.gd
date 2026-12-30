class_name AmpulDizisi
extends Node3D
## Noktalar arasına gerilmiş renkli ip ampulleri. İp, duylar ve camlar üç MultiMesh ile çizilir.

const RENKLER := [Color(1.0, 0.36, 0.16), Color(1.0, 0.74, 0.26), Color(0.26, 0.80, 1.0), Color(0.46, 1.0, 0.36), Color(1.0, 0.36, 0.80)]

static var _camlar: Mesh
static var _duylar: Mesh
static var _ip: CylinderMesh


## noktalar: ipin asıldığı yerler. isikli ise her aralığın ortasına bir ışık konur.
static func ger(noktalar: Array[Vector3], olcek := 1.0, sarkma := 0.55, aralik := 1.1, isikli := true) -> AmpulDizisi:
	var a := AmpulDizisi.new()
	Mekan.ekle(a, Vector3.ZERO)
	a._kur(noktalar, olcek, sarkma, aralik, isikli)
	return a


func _kur(noktalar: Array[Vector3], olcek: float, sarkma: float, aralik: float, isikli: bool) -> void:
	if _camlar == null:
		var m := Mekan.model_ac("noel_ampulu")
		_camlar = (m.get_node("cam") as MeshInstance3D).mesh
		_duylar = (m.get_node("duy") as MeshInstance3D).mesh
		m.free()
		_ip = CylinderMesh.new()
		_ip.top_radius = 0.022
		_ip.bottom_radius = 0.022
		_ip.height = 1.0
		_ip.radial_segments = 5
		_ip.rings = 1
		_ip.material = load("res://malzeme/plastik_siyah.tres")
	var ipler: Array[Transform3D] = []
	var ampuller: Array[Transform3D] = []
	var renkler: Array[Color] = []
	var no := 0
	for i in noktalar.size() - 1:
		var a := noktalar[i]
		var b := noktalar[i + 1]
		var n := maxi(3, roundi(a.distance_to(b) / aralik))
		var onceki := a
		for j in range(1, n + 1):
			var u := float(j) / n
			var p := a.lerp(b, u) + Vector3.DOWN * sarkma * 4.0 * u * (1.0 - u)
			ipler.append(_uzat(onceki, p))
			if j < n:
				ampuller.append(Transform3D(Basis(Vector3.UP, no * 1.7).scaled(Vector3.ONE * olcek), p))
				renkler.append(RENKLER[no % RENKLER.size()])
				no += 1
			onceki = p
		if isikli:
			var o := Mekan.simdiki.isik(a.lerp(b, 0.5) + Vector3.DOWN * (sarkma + 0.7), RENKLER[(i * 3 + 1) % RENKLER.size()].lerp(Color(1.0, 0.78, 0.52), 0.35), 3.4, 11.5, false, self)
			o.light_volumetric_fog_energy = 1.3
	_ciz(_ip, ipler, [])
	_ciz(_duylar, ampuller, [])
	_ciz(_camlar, ampuller, renkler)


static func _uzat(a: Vector3, b: Vector3) -> Transform3D:
	var yon := (b - a).normalized()
	var x := yon.cross(Vector3.FORWARD if absf(yon.z) < 0.9 else Vector3.RIGHT).normalized()
	return Transform3D(Basis(x, yon * a.distance_to(b) * 1.02, x.cross(yon)), (a + b) * 0.5)


func _ciz(ag: Mesh, yerler: Array[Transform3D], renkler: Array) -> void:
	add_child(coklu(ag, yerler, renkler, 70.0))


## Aynı ağın birçok kopyası, tek çizimde.
static func coklu(ag: Mesh, yerler: Array[Transform3D], renkler := [], uzak := 0.0) -> MultiMeshInstance3D:
	var c := MultiMesh.new()
	c.transform_format = MultiMesh.TRANSFORM_3D
	c.use_colors = not renkler.is_empty()
	c.mesh = ag
	c.instance_count = yerler.size()
	for i in yerler.size():
		c.set_instance_transform(i, yerler[i])
		if c.use_colors:
			c.set_instance_color(i, renkler[i])
	var g := MultiMeshInstance3D.new()
	g.multimesh = c
	g.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	if uzak > 0.0:
		g.visibility_range_end = uzak
		g.visibility_range_end_margin = 6.0
		g.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	return g
