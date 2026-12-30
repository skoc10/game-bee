class_name Kahraman
extends CharacterBody3D
## Kahramanın hareketi. Görünüşünü beden.gd, kamerayı kamera.gd yönetir.

@export_group("Koşma")
@export var kosma_hizi := 5.4
@export var hizlanma := 32.0
@export var yavaslama := 38.0
@export var havada_hizlanma := 14.0
@export_group("Zıplama")
@export var ziplama_yuksekligi := 1.5
@export var yercekimi := 24.0
@export var dusme_carpani := 1.35     ## düşerken yerçekimi bu kadar artar, zıplama dolgun hissettirir
@export var gec_ziplama := 0.10       ## kenardan düştükten sonra zıplanabilen süre
@export var erken_ziplama := 0.12     ## yere değmeden basılan zıplamanın hatırlandığı süre

var _yerden_ayrilali := 0.0
var _zipla_istegi := INF

@onready var kamera: KameraKolu = $KameraKolu
@onready var beden: Beden = $Beden


func _physics_process(dt: float) -> void:
	var girdi := Input.get_vector("sola", "saga", "ileri", "geri")
	var istenen := Basis(Vector3.UP, kamera.yon) * Vector3(girdi.x, 0.0, girdi.y) * kosma_hizi
	var yatay := Vector3(velocity.x, 0.0, velocity.z)
	var oran := havada_hizlanma if not is_on_floor() else (hizlanma if istenen.length() > 0.1 else yavaslama)
	yatay = yatay.move_toward(istenen, oran * dt)

	_yerden_ayrilali = 0.0 if is_on_floor() else _yerden_ayrilali + dt
	_zipla_istegi = 0.0 if Input.is_action_just_pressed("zipla") else _zipla_istegi + dt
	var dikey := velocity.y - yercekimi * (dusme_carpani if velocity.y < 0.0 else 1.0) * dt
	if _zipla_istegi <= erken_ziplama and _yerden_ayrilali <= gec_ziplama:
		dikey = sqrt(2.0 * yercekimi * ziplama_yuksekligi)
		_zipla_istegi = INF
		_yerden_ayrilali = INF
	elif dikey > 0.0 and Input.is_action_just_released("zipla"):
		dikey *= 0.45    # kısa basınca kısa zıplar

	velocity = Vector3(yatay.x, dikey, yatay.z)
	var havadaydi := not is_on_floor()
	var inis_hizi := -velocity.y
	move_and_slide()
	if havadaydi and is_on_floor():
		beden.yere_in(inis_hizi)
	beden.guncelle(dt, velocity, is_on_floor(), get_floor_normal() if is_on_floor() else Vector3.UP)
