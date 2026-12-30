class_name Kablo
## Noktalardan geçen yuvarlak kablo ya da ip.

const DILIM := 10


## ornek: iki nokta arasındaki ara nokta sayısı.
static func ger(noktalar: Array[Vector3], r: float, malzeme: String, ornek := 6) -> MeshInstance3D:
	var egri := Curve3D.new()
	for i in noktalar.size():
		var once := noktalar[maxi(0, i - 1)]
		var sonra := noktalar[mini(noktalar.size() - 1, i + 1)]
		var teget := (sonra - once) / 6.0
		egri.add_point(noktalar[i], -teget, teget)
	var n := (noktalar.size() - 1) * ornek
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var boy := egri.get_baked_length()
	for i in n + 1:
		var yer := egri.sample_baked_with_rotation(boy * i / n, true)
		for j in DILIM + 1:
			var a := TAU * j / DILIM
			var dik := yer.basis.x * cos(a) + yer.basis.y * sin(a)
			st.set_normal(dik)
			st.set_uv(Vector2(float(j) / DILIM, boy * i / n))
			st.add_vertex(yer.origin + dik * r)
	for i in n:
		for j in DILIM:
			var k := i * (DILIM + 1) + j
			for q: int in [k, k + 1, k + DILIM + 1, k + 1, k + DILIM + 2, k + DILIM + 1]:
				st.add_index(q)
	var g := MeshInstance3D.new()
	g.mesh = st.commit()
	g.material_override = load("res://malzeme/%s.tres" % malzeme)
	Mekan.ekle(g, Vector3.ZERO)
	return g
