class_name Ari
extends Node3D
## Havada asılı duran arı. Kanat çırpar, salınır ve kahramana döner; fazla yaklaşılırsa geri süzülür.
## Dövüşmeyi Aşama 1'de öğrenecek.

const CIRPMA := 17.0           ## saniyedeki kanat çırpışı
const IZ_SAYDAMLIGI := [0.13, 0.07]

@export var cekinme := 2.4     ## kahramana en fazla bu kadar yaklaşır
@export var donme_hizi := 3.0
@export var burun := 0.16      ## öne eğikliği

var _yuva: Vector3
var _hiz := Vector3.ZERO
var _zaman := 0.0
var _kanatlar := []            # her biri: [düğüm, taraf, gecikme]
var _bacaklar: Array[Node3D] = []
var _kahraman: Node3D

@onready var _bas: Node3D = find_child("kurk_bas")
@onready var _karin: Node3D = find_child("kurk_karin")


func _ready() -> void:
	_yuva = global_position
	_zaman = _yuva.x * 1.7 + _yuva.z * 0.9     # arılar aynı anda sallanmasın
	_kahraman = get_tree().get_first_node_in_group("kahraman")
	rotation = Vector3(burun, atan2(_bakis().x, _bakis().z), 0.0)
	for kanat: MeshInstance3D in find_children("kanat_*", "MeshInstance3D", true, false):
		var taraf := 1.0 if String(kanat.name).ends_with("sol") else -1.0
		_kanatlar.append([kanat, taraf, 0.0])
		# hızlı kanadın bulanıklığı: arkasından gelen iki soluk kopya
		for i in IZ_SAYDAMLIGI.size():
			var iz: MeshInstance3D = kanat.duplicate()
			var zar: ShaderMaterial = kanat.mesh.surface_get_material(0).duplicate()
			zar.set_shader_parameter("saydam", IZ_SAYDAMLIGI[i])
			zar.set_shader_parameter("damar_renk", Color(0.75, 0.60, 0.42))
			iz.material_override = zar
			iz.transparency = 0.30 + 0.25 * i
			kanat.get_parent().add_child(iz)
			_kanatlar.append([iz, taraf, 0.010 * (i + 1)])
	for bacak: Node3D in find_children("bacak_*", "Node3D", true, false):
		_bacaklar.append(bacak)


func _physics_process(dt: float) -> void:
	_zaman += dt
	var hedef := _yuva + Vector3(sin(_zaman * 0.9) * 0.14, sin(_zaman * 1.7) * 0.10, cos(_zaman * 0.7) * 0.12)
	var bakis := _bakis()
	var yatay := Vector3(-bakis.x, 0.0, -bakis.z)
	if yatay.length() < cekinme:
		hedef += (yatay.normalized() if yatay.length() > 0.05 else Vector3.BACK) * (cekinme - yatay.length()) * 2.0 + Vector3.UP * 0.4
	_hiz += ((hedef - global_position) * 9.0 - _hiz * 4.2) * dt
	global_position += _hiz * dt
	global_position.y = maxf(global_position.y, Kum.yukseklik(global_position.x, global_position.z) + 1.0)

	rotation.y = rotate_toward(rotation.y, atan2(bakis.x, bakis.z), donme_hizi * dt)
	var yerel_hiz := global_basis.inverse() * _hiz
	rotation.x = lerpf(rotation.x, burun + clampf(yerel_hiz.z * 0.10, -0.3, 0.3), 5.0 * dt)
	rotation.z = lerpf(rotation.z, clampf(-yerel_hiz.x * 0.14, -0.4, 0.4) + sin(_zaman * 1.3) * 0.05, 5.0 * dt)
	_sallan()


## Arının kahramana bakış vektörü. Sahnede kahraman yoksa ileri bakar.
func _bakis() -> Vector3:
	if _kahraman == null:
		return Vector3.BACK * 100.0
	return _kahraman.global_position + Vector3.UP * 0.9 - global_position


func _sallan() -> void:
	for k: Array in _kanatlar:
		var aci := 0.12 + 0.55 * sin(TAU * CIRPMA * (_zaman - k[2]))
		(k[0] as Node3D).rotation = Vector3(0.0, 0.0, k[1] * aci)
	_bas.rotation = Vector3(sin(_zaman * 1.9) * 0.05, sin(_zaman * 1.1) * 0.12, 0.0)
	_karin.rotation.x = sin(_zaman * 2.3) * 0.07 - 0.03
	for i in _bacaklar.size():
		_bacaklar[i].rotation.x = sin(_zaman * 2.1 + i * 1.3) * 0.09
