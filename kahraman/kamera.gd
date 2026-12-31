class_name KameraKolu
extends Node3D
## Kahramanı arkadan izleyen kamera. Fareyle döner; araya bir şey girerse yaklaşır.
## Dövüşte biraz geri çekilir, nişan alırken omuza iner.

@export var hedef: Node3D
@export var bakis_yuksekligi := 1.12
@export var hassasiyet := 0.0022

static var fareyi_yakala := true      ## testlerde ve kare çekerken kapatılır

var yon := 0.0                        ## yatay bakış yönü; 0 iken -Z'ye bakar
var egim := -0.10
var uzaklik := 3.4                    ## mekân ya da boss değiştirebilir
var binek_uzakligi := 7.2             ## sürüş kendi uzaklığını verir
var hiz_acisi := 5.0                  ## hızlanınca görüş bu kadar genişler (derece)

var _hiz_payi := 0.0
var _icinde := false                  # kamera kahramanın dibine girdi
var _silik := 0.0
var _omuz := 0.0
var _boy := 3.4
var _zaman := 0.0
var _gurultu := FastNoiseLite.new()
var _haric: Array[RID] = []           # kameranın çarpmadığı gövdeler

@onready var _kol: SpringArm3D = $Kol
@onready var _kamera: Camera3D = $Kol/Kamera
@onready var _aci := _kamera.fov


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_gurultu.frequency = 0.9
	global_position = _bakis_noktasi()
	_haric_tut(hedef.get_rid())


## Kamera bu gövdenin içinden geçebilir: yaklaşınca saydamlaşan bal duvarlar ve zarlar.
func gormezden_gel(govde: CollisionObject3D) -> void:
	_haric_tut(govde.get_rid())


func _haric_tut(govde: RID) -> void:
	_kol.add_excluded_object(govde)
	_haric.append(govde)


## Kolun kahramanın sağına ne kadar kayabileceği. Kol bir eşyanın içinden başlarsa o eşyaya çarpmaz ve kamera
## içine girerdi; kahraman sağıyla bir yere yaslanınca kol onun ortasına yaklaşır.
func _yana(pay: float) -> float:
	var s := PhysicsShapeQueryParameters3D.new()
	s.shape = _kol.shape
	s.collision_mask = _kol.collision_mask
	s.exclude = _haric
	s.transform.origin = global_position
	s.motion = global_basis.x * (pay + _kol.margin)
	return maxf(0.0, get_world_3d().direct_space_state.cast_motion(s)[0] * (pay + _kol.margin) - _kol.margin)


func _unhandled_input(olay: InputEvent) -> void:
	if olay is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var h: float = hassasiyet * Ayarlar.hassasiyet * (0.55 if _omuz > 0.5 else 1.0)
		yon = wrapf(yon - olay.relative.x * h, -PI, PI)
		egim = clampf(egim - olay.relative.y * h * (-1.0 if Ayarlar.ters_y else 1.0), -1.15, 0.55)
	elif olay is InputEventMouseButton and olay.pressed and fareyi_yakala and Ekran.pencere == null:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(dt: float) -> void:
	_zaman += dt / Engine.time_scale
	var kahraman := hedef as Kahraman
	var binekte := kahraman != null and kahraman.durum == Kahraman.Durum.BINEK
	var nokta := _bakis_noktasi()
	var yatay := 1.0 - exp(-20.0 * dt)
	if global_position.distance_to(nokta) > 6.0:
		global_position = nokta
	global_position = Vector3(lerpf(global_position.x, nokta.x, yatay), lerpf(global_position.y, nokta.y, 1.0 - exp(-(20.0 if binekte else 9.0) * dt)), lerpf(global_position.z, nokta.z, yatay))
	_omuz = lerpf(_omuz, 1.0 if kahraman and kahraman.nisanda else 0.0, 1.0 - exp(-11.0 * dt))
	var savas := 0.9 if Dovus.savas_var() else 0.0
	_boy = lerpf(_boy, binek_uzakligi if binekte else uzaklik + savas, 1.0 - exp(-2.4 * dt))
	_kol.spring_length = lerpf(_boy, 1.75, _omuz)
	# sarsıntı: gürültüyle titreyen küçük dönüşler
	var s := Efekt.sarsinti * Efekt.sarsinti * (1.0 if Ayarlar.sarsinti else 0.0)
	var titrek := Vector3(_gurultu.get_noise_2d(_zaman * 22.0, 0.0), _gurultu.get_noise_2d(_zaman * 22.0, 40.0), _gurultu.get_noise_2d(_zaman * 22.0, 80.0)) * s * 0.16
	rotation = Vector3(0.0, yon, 0.0)
	_kol.position = Vector3(_yana(lerpf(0.3, 0.62, _omuz)), lerpf(0.0, 0.16, _omuz), 0.0)
	_kol.rotation.x = egim
	# dar yerde kamera kahramanın dibine girince beden çabucak silikleşir, başının içine girince hiç görünmez
	if kahraman:
		# ara sahneyi başka bir kamera çeker; o sırada bu kamera duvara dayanmış olsa da kahraman görünür kalır
		var aralik := _kol.get_hit_length()
		_icinde = _kamera.current and aralik < (1.05 if _icinde else 0.85)
		var hedef_silik := 0.0 if not _icinde else (1.0 if aralik < 0.6 else 0.86)
		_silik = move_toward(_silik, hedef_silik, dt / Engine.time_scale * 7.0) if _kamera.current else 0.0
		kahraman.beden.saydamlastir(_silik)
	_kamera.rotation = titrek
	var hiz := Vector2(hedef.velocity.x, hedef.velocity.z).length() if hedef is CharacterBody3D else 0.0
	_hiz_payi = lerpf(_hiz_payi, clampf(hiz / 5.4, 0.0, 1.6), 1.0 - exp(-4.0 * dt))
	_kamera.fov = lerpf(_aci + hiz_acisi * _hiz_payi, 38.0, _omuz)


## Ekranın ortasındaki noktanın dünyadaki yeri; yolda bir arı varsa orası.
func nisan_noktasi(menzil: float) -> Vector3:
	var bas := _kamera.global_position
	var ileri := -_kamera.global_basis.z
	var son := bas + ileri * menzil
	var isin := PhysicsRayQueryParameters3D.create(bas + ileri * 1.5, son, 1 | 4)
	var c := get_world_3d().direct_space_state.intersect_ray(isin)
	return c.position if not c.is_empty() else son


func _bakis_noktasi() -> Vector3:
	return hedef.get_global_transform_interpolated().origin + Vector3.UP * bakis_yuksekligi
