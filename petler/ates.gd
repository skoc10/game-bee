extends Pet
## Pırıltı, ateş böceği. 10 metreyi aydınlatır, gizli sandıkları parlatır.

var _isik := OmniLight3D.new()
var _guc := 3.0                       # karanlık mekânda; gün ışığında yalnızca hafif bir parıltıdır
var _kanatlar := []


func _kur() -> void:
	_isik.light_color = Color(0.80, 1.0, 0.45)
	_isik.omni_range = 12.0
	_guc = 3.0 if Mekan.karanlik() else 0.5
	_isik.light_energy = _guc
	_isik.shadow_enabled = Mekan.karanlik()
	_isik.position = Vector3(0, 0.05, -0.15)
	add_child(_isik)
	if _model:
		_kanatlar = _model.find_children("kanat_*", "Node3D", true, false)


func _yasa(dt: float) -> void:
	var yan := kahraman.yon.cross(Vector3.UP)
	_suzul(kahraman.global_position + yan * 0.75 - kahraman.yon * 0.25 + Vector3.UP * (1.62 + 0.12 * sin(_zaman * 1.7)), 9.0, dt)
	_isik.light_energy = _guc * (1.0 + 0.12 * sin(_zaman * 3.1))
	for k: Node3D in _kanatlar:
		k.rotation.z = (0.2 + 0.7 * sin(_zaman * 90.0)) * (1.0 if String(k.name).ends_with("sol") else -1.0)
	if Engine.get_physics_frames() % 9 == 0:
		Efekt.sac("zerre", global_position - Vector3.UP * 0.1, 1, Vector3.DOWN, 0.5, 0.5, 0.6)
	if Engine.get_physics_frames() % 20 == 0:
		for g: Node in get_tree().get_nodes_in_group("gizli"):
			g.call("parlat", (g as Node3D).global_position.distance_to(global_position) < 10.0)
