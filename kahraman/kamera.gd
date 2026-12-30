class_name KameraKolu
extends Node3D
## Kahramanı arkadan izleyen kamera. Fareyle döner; araya bir şey girerse yaklaşır.

@export var hedef: Node3D
@export var bakis_yuksekligi := 1.12
@export var hassasiyet := 0.0022
@export var fareyi_yakala := true     ## testlerde ve kare çekerken kapatılır

var yon := 0.0                        ## yatay bakış yönü; 0 iken -Z'ye bakar
var egim := -0.10

var _hiz_payi := 0.0

@onready var _kol: SpringArm3D = $Kol
@onready var _kamera: Camera3D = $Kol/Kamera
@onready var _aci := _kamera.fov


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	yon = rotation.y
	global_position = _bakis_noktasi()
	if fareyi_yakala:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(olay: InputEvent) -> void:
	if olay is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yon = wrapf(yon - olay.relative.x * hassasiyet, -PI, PI)
		egim = clampf(egim - olay.relative.y * hassasiyet, -1.15, 0.55)
	elif olay.is_action_pressed("duraklat"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif olay is InputEventMouseButton and olay.pressed and fareyi_yakala:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(dt: float) -> void:
	var nokta := _bakis_noktasi()
	var yatay := 1.0 - exp(-20.0 * dt)
	global_position = Vector3(lerpf(global_position.x, nokta.x, yatay), lerpf(global_position.y, nokta.y, 1.0 - exp(-9.0 * dt)), lerpf(global_position.z, nokta.z, yatay))
	rotation = Vector3(0.0, yon, 0.0)
	_kol.rotation.x = egim
	var hiz := Vector2(hedef.velocity.x, hedef.velocity.z).length() if hedef is CharacterBody3D else 0.0
	_hiz_payi = lerpf(_hiz_payi, clampf(hiz / 5.4, 0.0, 1.0), 1.0 - exp(-4.0 * dt))
	_kamera.fov = _aci + 5.0 * _hiz_payi


func _bakis_noktasi() -> Vector3:
	return hedef.get_global_transform_interpolated().origin + Vector3.UP * bakis_yuksekligi
