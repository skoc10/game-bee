class_name Cimen
## Çimen yaprağının ağı ve bir öbek çimeni tek seferde çizen MultiMesh.


## Öne kıvrılan yaprak; adet birden çoksa aynı dipten çıkan bir tutam.
static func yaprak(adet := 1, en := 0.055) -> ArrayMesh:
	var r := RandomNumberGenerator.new()
	r.seed = 3
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for a in adet:
		var t := Transform3D.IDENTITY
		if adet > 1:
			t = Transform3D(Basis.from_euler(Vector3(r.randf_range(-0.1, 0.35), TAU * a / adet + r.randf(), 0)).scaled(Vector3.ONE * r.randf_range(0.6, 1.0)), Vector3(r.randf_range(-0.22, 0.22), 0, r.randf_range(-0.22, 0.22)))
		for i in 5:
			var u := i / 4.0
			for s: float in [-1.0, 1.0]:
				st.set_uv(Vector2(s, 1.0 - u))
				st.set_normal((t.basis * Vector3(s * 0.4, 0.3, 1.0)).normalized())
				st.add_vertex(t * Vector3(s * en * (1.0 - u * u), u, 0.34 * u * u))
		for i in 4:
			for q: int in [0, 1, 2, 2, 1, 3]:
				st.add_index(a * 10 + i * 2 + q)
	return st.commit()


## uzak: bundan ötesi çizilmez.
static func ek(ust: Node3D, yerler: Array[Transform3D], ag: Mesh, malzeme: Material, uzak: float) -> MultiMeshInstance3D:
	var c := MultiMesh.new()
	c.transform_format = MultiMesh.TRANSFORM_3D
	c.mesh = ag
	c.instance_count = yerler.size()
	for i in yerler.size():
		c.set_instance_transform(i, yerler[i])
	var g := MultiMeshInstance3D.new()
	g.multimesh = c
	g.material_override = malzeme
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.visibility_range_end = uzak
	ust.add_child(g)
	return g
