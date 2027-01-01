class_name Damga
extends MeshInstance3D
## Yere yansıtılan işaret. Tarayıcıdaki çizicide Decal olmadığı için orada onun yerini tutar.

static var _kutu: BoxMesh

var size := Vector3.ONE:
	set(x):
		size = x
		scale = x


static func kutu() -> BoxMesh:
	if _kutu == null:
		_kutu = BoxMesh.new()
	return _kutu


static func yeni(doku: Texture2D, renk: Color, guc: float, boy: Vector3) -> Damga:
	var d := Damga.new()
	var m := ShaderMaterial.new()
	m.shader = load("res://golgelendirici/damga.gdshader")
	m.render_priority = -20
	m.set_shader_parameter("doku", doku)
	m.set_shader_parameter("renk", renk)
	m.set_shader_parameter("guc", guc)
	d.mesh = kutu()
	d.material_override = m
	d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	d.size = boy
	return d


## Ayak izleri: hepsi tek seferde çizilir.
static func izler(sayi: int, doku: Texture2D, egim: Texture2D) -> MultiMeshInstance3D:
	var g := MultiMeshInstance3D.new()
	var m := ShaderMaterial.new()
	m.shader = load("res://golgelendirici/damga.gdshader")
	m.render_priority = -30
	m.set_shader_parameter("cukur", true)
	m.set_shader_parameter("doku", doku)
	m.set_shader_parameter("egim", egim)
	g.multimesh = MultiMesh.new()
	g.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	g.multimesh.mesh = kutu()
	g.multimesh.instance_count = sayi
	g.multimesh.visible_instance_count = 0
	g.material_override = m
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF      # iz, eski yerinden yenisine kaymaz
	g.custom_aabb = AABB(Vector3.ONE * -2000.0, Vector3.ONE * 4000.0)
	return g
