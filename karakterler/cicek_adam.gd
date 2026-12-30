class_name CicekAdam
extends Node3D
## Saksısında yaşayan çiçek: rüzgârda salınır, yaklaşana hoplayarak döner, yapraklarını sallayarak konuşur.
## Çiçek halkı da aynı betikle canlanır. Yüzünün parçaları insanlarınkiyle aynı adları taşır.

var kim := "cicek_adam"              ## Sinema.konus'taki adı
var model := "cicek_adam"
var ilgi := 9.0                      ## bu kadar yakındaki kahramana döner; 0 ise dönmez
var yon := 0.0                       ## işi yokken baktığı yön
var duygu := "sakin"                 ## Beden.DUYGULAR'daki adlar
var konusuyor := false
var bak: Variant = null              ## doluysa başı buraya döner

var _p := {}
var _faz := randf() * 10.0
var _zaman := 0.0
var _hop := 0.0                      # sürmekte olan hoplamanın kalanı
var _sevinc := 0.0
var _kirpma := 2.0
var _yuz := Vector3.ZERO
var _bas := Vector3.ZERO
var _konus := 0.0


static func yeni(kim_: String, yon_derece := 0.0, model_ := "") -> CicekAdam:
	var c := CicekAdam.new()
	c.kim = kim_
	c.model = model_ if model_ != "" else kim_
	c.yon = deg_to_rad(yon_derece)
	return c


func _ready() -> void:
	add_child(Mekan.model_ac(model))
	for n: Node3D in find_children("*", "Node3D", true, false):
		_p[String(n.name)] = n
	rotation.y = yon
	add_to_group("konusan_" + kim)
	var g := StaticBody3D.new()
	var s := CollisionShape3D.new()
	var k := CylinderShape3D.new()
	k.radius = 0.42
	k.height = 1.4
	s.shape = k
	s.position.y = 0.7
	g.add_child(s)
	add_child(g)


## Sevinçten hoplar.
func sevin() -> void:
	_sevinc = 1.2


func parca(ad: String) -> Node3D:
	return _p.get(ad)


func _process(dt: float) -> void:
	_zaman += dt
	_konus = lerpf(_konus, 1.0 if konusuyor else 0.0, 1.0 - exp(-9.0 * dt))
	_don(dt)
	var t := _zaman + _faz
	var govde: Node3D = _p.govde
	_hop = maxf(0.0, _hop - dt * 3.2)
	_sevinc = maxf(0.0, _sevinc - dt)
	var zip := absf(sin(_sevinc * PI * 2.5)) * 0.22 if _sevinc > 0.0 else 0.0
	govde.position.y = sin(PI * _hop) * 0.10 + zip
	govde.rotation = Vector3(0.025 * sin(t * 1.3) + 0.05 * _konus * sin(t * 5.2), 0.0, 0.03 * sin(t * 0.9) + 0.10 * sin(PI * _hop) * signf(sin(_faz)))
	govde.scale = Vector3(1.0 + 0.04 * sin(PI * _hop), 1.0 - 0.06 * sin(PI * _hop) + zip * 0.25, 1.0 + 0.04 * sin(PI * _hop))
	_basi_kur(dt, t)
	for yan: String in ["sol", "sag"]:
		var s := 1.0 if yan == "sol" else -1.0
		var y: Node3D = _p.get("yaprak_" + yan)
		if y:
			var kalk := 0.10 * sin(t * 1.7 + s) + _konus * (0.35 + 0.42 * sin(t * 6.3 + s * 1.1)) + zip * 3.2
			y.rotation = Vector3(-0.35 * _konus * absf(sin(t * 3.1 + s)), 0.0, s * kalk)
	_yuzu_kur(dt)


## Kahramana doğru küçük hoplamalarla döner.
func _don(dt: float) -> void:
	var hedef := yon
	var k := Dovus.kahraman
	if ilgi > 0.0 and is_instance_valid(k) and k.global_position.distance_to(global_position) < ilgi:
		hedef = atan2(k.global_position.x - global_position.x, k.global_position.z - global_position.z)
	var fark := wrapf(hedef - rotation.y, -PI, PI)
	if absf(fark) > 0.55 and _hop <= 0.0:
		_hop = 1.0
	if _hop > 0.0:
		rotation.y += clampf(fark, -4.0 * dt, 4.0 * dt)


func _basi_kur(dt: float, t: float) -> void:
	var bas: Node3D = _p.bas
	var hedef := Vector3(0.05 * sin(t * 1.1), 0.12 * sin(t * 0.6), 0.07 * sin(t * 0.8))
	var nokta := Vector3.INF
	if bak is Vector3:
		nokta = bak
	elif bak is Node3D and is_instance_valid(bak):
		nokta = (bak as Node3D).global_position
	elif ilgi > 0.0 and is_instance_valid(Dovus.kahraman) and Dovus.kahraman.global_position.distance_to(global_position) < ilgi:
		nokta = Dovus.kahraman.global_position + Vector3.UP * 1.1
	if nokta != Vector3.INF:
		var yerel := global_transform.affine_inverse() * nokta - Vector3(0, 1.15, 0)
		hedef += Vector3(clampf(-atan2(yerel.y, Vector2(yerel.x, yerel.z).length()), -0.4, 0.5), clampf(atan2(yerel.x, yerel.z), -0.9, 0.9), 0.0)
	hedef += Vector3(0.10 * sin(t * 7.0), 0.0, 0.12 * sin(t * 4.1)) * _konus
	_bas = _bas.lerp(hedef, 1.0 - exp(-7.0 * dt))
	bas.rotation = _bas


func _yuzu_kur(dt: float) -> void:
	var agiz: Node3D = _p.get("agiz")
	if agiz:
		var a := (0.55 + 0.45 * sin(_zaman * 19.0) * sin(_zaman * 7.3)) if konusuyor else 0.0
		agiz.scale = agiz.scale.lerp(Vector3(1.0 - 0.2 * a, 1.0 + 2.6 * a, 1.0), 1.0 - exp(-24.0 * dt))
	_kirpma -= dt
	if _kirpma < -0.13:
		_kirpma = randf_range(1.6, 4.5)
	_yuz = _yuz.lerp(Beden.DUYGULAR[duygu], 1.0 - exp(-12.0 * dt))
	var kapali := maxf(_yuz.z, sin(clampf(-_kirpma / 0.13, 0.0, 1.0) * PI))
	for yan: String in ["sol", "sag"]:
		if _p.has("kapak_" + yan):
			(_p["kapak_" + yan] as Node3D).rotation.x = kapali * 1.30
		if _p.has("kas_" + yan):
			var kas: Node3D = _p["kas_" + yan]
			if not kas.has_meta("yer"):
				kas.set_meta("yer", kas.position)
			kas.position = kas.get_meta("yer") + Vector3(0, _yuz.x, 0)
			kas.rotation.z = -(1.0 if yan == "sol" else -1.0) * _yuz.y
