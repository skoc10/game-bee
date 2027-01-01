class_name Sacinti
extends MultiMeshInstance3D
## Efekt.sac()'ın tarayıcıdaki karşılığı: bir türün bütün parçacıkları. Her parçacığın doğuş değerleri bir kez yazılır,
## gerisini golgelendirici/sacinti.gdshader hesaplar.

static var _isikli: Shader           # ışıktan etkilenen türlerin ortak gölgelendiricisi

var _an := 0.0
var _sira := 0
var _son := -1.0                     # son parçacığın söneceği an
var _omur := 1.0
var _m := ShaderMaterial.new()


static func yeni(b: Dictionary, doku: Texture2D, renk: Texture2D) -> Sacinti:
	var s := Sacinti.new()
	s._omur = b.omur
	s._m.shader = load("res://golgelendirici/sacinti.gdshader")
	if b.get("isikli", false):
		if _isikli == null:
			_isikli = Shader.new()
			_isikli.code = s._m.shader.code.replace("render_mode unshaded", "render_mode vertex_lighting")
		s._m.shader = _isikli
	var parlak: float = b.parlak if b.get("parlak", 0.0) > 2.0 else b.get("aydinlik", 1.0)
	var c := Color(parlak, parlak, parlak).srgb_to_linear()
	for d: Array in [["omur", b.omur], ["cekim", b.cekim], ["sonum", b.sonum], ["egri", Vector3(b.egri[0], b.egri[1], b.egri[2])],
			["carpan", Vector3(c.r, c.g, c.b)], ["uzun", b.has("uzun")], ["yumusak", 0.35 if b.doku == "bulut" else 0.0], ["renk", renk], ["doku", doku]]:
		s._m.set_shader_parameter(d[0], d[1])
	var levha := QuadMesh.new()
	levha.size = Vector2(b.boy, b.boy * b.get("uzun", 1.0))
	levha.material = s._m
	s.multimesh = MultiMesh.new()
	s.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	s.multimesh.mesh = levha
	s.multimesh.instance_count = b.adet
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF      # doğuş değerleri bir kezde geçerli olmalı
	s.custom_aabb = AABB(Vector3.ONE * -2000.0, Vector3.ONE * 4000.0)
	s.multimesh.custom_aabb = s.custom_aabb
	s.temizle()
	return s


func sac(yer: Vector3, hiz: Vector3, boy: float) -> void:
	var b := Basis(hiz, Vector3(boy, randf() * TAU, randf_range(0.7, 1.3)), Vector3(_an, randf_range(0.55, 1.0), 0.0))
	multimesh.set_instance_transform(_sira, Transform3D(b, yer))
	_sira = (_sira + 1) % multimesh.instance_count
	_son = _an + _omur
	visible = true


## Hiç parçacık yokken de kısa bir süre çizdirir.
func hazirla() -> void:
	_son = maxf(_son, _an + 0.05)
	visible = true


func temizle() -> void:
	for i in multimesh.instance_count:
		multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3(-1000.0, 1.0, 0.0)), Vector3.ZERO))
	_son = -1.0
	visible = false


func _process(dt: float) -> void:
	_an += dt
	if _an > _son:
		visible = false
	elif visible:
		_m.set_shader_parameter("an", _an)
