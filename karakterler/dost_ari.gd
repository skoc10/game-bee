class_name DostAri
extends Node3D
## Barıştan sonraki arı: silahsızdır, olduğu yerde süzülür, yaklaşana döner, konuşurken başını sallar.

var kim := ""                         ## Sinema.konus'taki adı
var yon := 0.0                        ## işi yokken baktığı yön
var ilgi := 6.0                       ## bu kadar yakındaki kahramana döner; 0 ise dönmez
var beden := AriBedeni.new()
var konusuyor := false

var _zaman := randf() * 20.0
var _son := Vector3.INF


## silahli ise silahı, kalkanı ve tacı görünür: savaştan önce süzülen ordu.
static func yeni(model: String, olcek: float, yon_derece := 0.0, kim_ := "", silahli := false) -> DostAri:
	var a := DostAri.new()
	a.kim = kim_
	a.yon = deg_to_rad(yon_derece)
	var m := Mekan.model_ac(model)
	m.scale = Vector3.ONE * olcek
	for n: Node3D in m.find_children("*", "Node3D", true, false):
		if String(n.name).begins_with("zirh_") or (not silahli and String(n.name) in ["mizrak", "kilic", "kalkan", "bas_tac"]):
			n.visible = false
	a.beden.add_child(m)
	a.add_child(a.beden)
	return a


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	rotation.y = yon
	if kim != "":
		add_to_group("konusan_" + kim)


func _process(dt: float) -> void:
	_zaman += dt
	var don := yon
	var k := Dovus.kahraman
	if is_instance_valid(k) and k.global_position.distance_to(global_position) < ilgi:
		var f := k.global_position - global_position
		don = atan2(f.x, f.z)
	rotation.y = lerp_angle(rotation.y, don, 1.0 - exp(-4.0 * dt))
	beden.position.y = 0.11 * sin(_zaman * 1.7)
	beden.bas = Vector3(0.20 * sin(_zaman * 8.0) if konusuyor else 0.06 * sin(_zaman * 0.9), 0.0, 0.0)
	beden.guncelle(dt, (global_position - _son) / maxf(dt, 0.001) if _son.is_finite() else Vector3.ZERO)
	_son = global_position


func bakilan(nokta: Vector3) -> void:
	yon = atan2(nokta.x - global_position.x, nokta.z - global_position.z)
