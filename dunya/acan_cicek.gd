class_name AcanCicek
extends Node3D
## Susuzken boynu bükük ve kapalı duran bitki. canli 0'dan 1'e çıkınca doğrulur, rengi gelir, taç yaprakları açılır.

const KURU := Color(0.40, 0.26, 0.13)          ## kuru sap ve yaprak
const SOLUK := Color(0.72, 0.52, 0.34)         ## solmuş taç yaprağının çarpanı

var canli := 0.0: set = _canlan

var _bas: Node3D
var _boy := 1.0
var _dik := Basis.IDENTITY
var _bukuk := Basis.IDENTITY
var _boyun := Basis.IDENTITY
var _yapraklar := []                           # [düğüm, eksen, kapanma açısı]
var _boyalar := []                             # [malzeme, canlı rengi, kuru rengi]


## model dikilir. yan: kuruyken devrildiği yön, egim: ne kadar devrildiği (derece), don: kendi çevresinde dönüşü.
static func yeni(model: String, boy: float, yan: Vector3, egim: float, don := 0.0) -> AcanCicek:
	var c := AcanCicek.new()
	var n := Mekan.model_ac(model)
	c.add_child(n)
	c._boy = boy
	var eksen := Vector3.UP.cross(yan).normalized()
	c._dik = Basis(Vector3.UP, don)
	c._bukuk = Basis(eksen, deg_to_rad(egim)) * c._dik
	c._bas = n.find_child("bas", true, false) as Node3D
	if c._bas:
		c._boyun = Basis((c._dik.inverse() * eksen).normalized(), deg_to_rad(28.0 + egim))
		for y: Node3D in c._bas.get_children():
			if not y.name.begins_with("petal_"):
				continue
			var g := y as MeshInstance3D
			var o := g.get_aabb().get_center()
			var disa := Vector3(o.x, 0.0, o.z).normalized()
			c._yapraklar.append([y, disa.cross(Vector3.UP), deg_to_rad(86.0) - atan2(o.y, Vector2(o.x, o.z).length())])
	var esler := {}                            # aynı malzeme bir kez çoğaltılır
	for g: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for s in g.mesh.get_surface_count():
			var m := g.get_active_material(s) as BaseMaterial3D
			if m == null:
				continue
			if not esler.has(m):
				var e := m.duplicate() as BaseMaterial3D
				esler[m] = e
				var kuru := e.albedo_color * SOLUK if e.albedo_texture or e.vertex_color_use_as_albedo else KURU
				kuru.a = 1.0
				c._boyalar.append([e, e.albedo_color, kuru])
			g.set_surface_override_material(s, esler[m])
	c._canlan(0.0)
	return c


static var _aciklar := {}


## Açmış bitkinin tek parça ağı: çok sayıda çiçeği ucuza çizmek için. Uzaktayken seyrek hâli çizilir.
static func acik_ag(model: String) -> ArrayMesh:
	if _aciklar.has(model):
		return _aciklar[model]
	var n := Mekan.model_ac(model)
	var yuzler := {}                           # malzeme -> SurfaceTool
	for g: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		var t := g.transform
		var ust := g.get_parent() as Node3D
		while ust and ust != n:
			t = ust.transform * t
			ust = ust.get_parent() as Node3D
		for s in g.mesh.get_surface_count():
			var m := g.get_active_material(s)
			if not yuzler.has(m):
				yuzler[m] = SurfaceTool.new()
			(yuzler[m] as SurfaceTool).append_from(g.mesh, s, t)
	var kaba := ImporterMesh.new()
	for m: Material in yuzler:
		var st: SurfaceTool = yuzler[m]
		st.index()
		kaba.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays(), [], {}, m)
	kaba.generate_lods(60.0, 25.0, [])
	var ag := kaba.get_mesh()
	n.free()
	_aciklar[model] = ag
	return ag


## Canlıyken alacağı rengi değiştirir.
func yesert(renk: Color) -> void:
	for b: Array in _boyalar:
		b[1] = renk
	_canlan(canli)


func _canlan(u: float) -> void:
	canli = clampf(u, 0.0, 1.0)
	var dogrul := smoothstep(0.0, 0.65, canli)
	var ac := smoothstep(0.35, 1.0, canli)
	ac += sin(ac * PI) * 0.12
	basis = Basis(_bukuk.get_rotation_quaternion().slerp(_dik.get_rotation_quaternion(), dogrul)).scaled(Vector3.ONE * _boy * lerpf(0.74, 1.0, dogrul))
	if _bas:
		_bas.basis = Basis(_boyun.get_rotation_quaternion().slerp(Quaternion.IDENTITY, dogrul))
	for i in _yapraklar.size():
		var y: Array = _yapraklar[i]
		var kapali: float = y[2] + sin(i * 2.7) * 0.16 * (1.0 - dogrul)
		(y[0] as Node3D).basis = Basis(y[1], kapali * (1.0 - ac))
	for b: Array in _boyalar:
		(b[0] as BaseMaterial3D).albedo_color = (b[2] as Color).lerp(b[1], dogrul)
