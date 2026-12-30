class_name Golge
extends Node3D
## Bal duvarın içinden görünen arı gölgesi. Duvarın hemen önüne konan yassı bir kopyadır; ağır ağır gezinir, kanat çırpar.

var model := "para_arisi"
var olcek := 3.4
var gezinti := 5.0                    ## iki yana ne kadar gider

var _m: Node3D
var _kanatlar: Array[Node3D] = []
var _zaman := 0.0
var _bas := Vector3.ZERO


func _ready() -> void:
	_bas = position
	scale.z = 0.012
	_m = Mekan.model_ac(model)
	_m.scale = Vector3.ONE * olcek
	add_child(_m)
	var boya := ShaderMaterial.new()
	boya.shader = load("res://golgelendirici/golge.gdshader")
	boya.render_priority = 8              # bal duvarın parçalarından sonra çizilir
	for g: GeometryInstance3D in _m.find_children("*", "GeometryInstance3D", true, false):
		if g is MultiMeshInstance3D:
			g.visible = false             # tüyler gölgede gereksiz
			continue
		g.material_override = boya
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for k: Node3D in _m.find_children("kanat_*", "Node3D", true, false):
		_kanatlar.append(k)


func _process(dt: float) -> void:
	_zaman += dt
	var t := _zaman * 0.42
	position = _bas + Vector3(sin(t) * gezinti, 0.35 * sin(_zaman * 1.3), 0.0)
	_m.rotation = Vector3(0.10 * sin(_zaman * 0.9), lerp_angle(_m.rotation.y, PI * 0.5 * signf(cos(t)), 1.0 - exp(-3.0 * dt)), 0.0)
	for k in _kanatlar:
		k.rotation.z = (0.15 + 0.6 * sin(_zaman * 60.0)) * (1.0 if String(k.name).ends_with("sol") else -1.0)
