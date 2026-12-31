class_name Mancinik
extends Node3D
## Kaşık mancınığı: makaranın üstünde tahterevalli gibi duran tahta kaşık. Mandal ağırlığı bırakınca misket sapa düşer,
## kepçedeki dev mısır havalanıp kapıda patlar. Önü -Z'dir.

signal vardi                          ## mısır hedefe çarptı

const KASIK := 0.72
const MIL := Vector3(0, 2.55, 0)      ## kaşığın döndüğü yer
const KOL := 2.0                      ## milin kaşığın ortasından sapa doğru uzaklığı (modelin kendi ölçüsüyle)
const KEPCE_YERDE := deg_to_rad(17.0)
const KEPCE_HAVADA := deg_to_rad(-19.0)
const TEPE := 12.1                    ## çatının tepesi
const UCUS := 1.35
const MISIR := 8.0                    ## dev mısırın boyu, bopçuya göre

var hedef := Vector3.ZERO
var hazir := false                    ## kepçe dolu

var _kasik := Node3D.new()
var _misir: Node3D
var _agirlik: Node3D
var _mandal: Node3D
var _yigin: Array[Node3D] = []
var _ucan: Node3D
var _u := 0.0
var _bas := Vector3.ZERO


func _ready() -> void:
	var makara := Mekan.model_ac("makara_2")
	makara.rotation_degrees.z = 90.0
	makara.scale = Vector3(0.80, 1.15, 0.80)
	makara.position = Vector3(2.2, 1.24, 0)
	add_child(makara)
	add_child(_kasik)
	_kasik.position = MIL
	_kasik.rotation.x = KEPCE_YERDE
	var k := Mekan.model_ac("kasik")
	k.scale = Vector3.ONE * KASIK
	k.position = Vector3(0, -0.4 * KASIK, KOL * KASIK)
	_kasik.add_child(k)
	_misir = _misir_ac(MISIR)
	_misir.position = Vector3(0, 1.25, (6.6 + KOL) * KASIK)
	_kasik.add_child(_misir)
	_misir.visible = false
	# kamera kaşığın ve mısırın içine girmesin
	var kabuk := StaticBody3D.new()
	kabuk.collision_layer = Mekan.KAMERA_KATMANI
	kabuk.collision_mask = 0
	for p: Array in [[Vector3(1.7, 1.3, 10.4), Vector3(0, 0.2, -1.5)], [Vector3(5.2, 1.9, 6.4), Vector3(0, 0.5, 6.2)], [Vector3(3.0, 2.4, 3.0), Vector3(0, 2.0, 6.2)]]:
		var s := CollisionShape3D.new()
		var kutu := BoxShape3D.new()
		kutu.size = p[0]
		s.shape = kutu
		s.position = p[1]
		kabuk.add_child(s)
	_kasik.add_child(kabuk)
	_catiyi_kur()
	for i in 3:
		var m := _misir_ac(MISIR * 0.8)
		m.position = Vector3(4.8 + 1.7 * (i % 2), 1.0 + 1.5 * float(i == 2), 5.2 + 0.6 * i)
		add_child(m)
		Mekan.sus_engeli(m, "misir_yigini")
		_yigin.append(m)
	var govde := StaticBody3D.new()
	add_child(govde)
	for p: Array in [[Vector3(4.4, 2.5, 2.5), Vector3(0, 1.25, 0)], [Vector3(4.4, 1.7, 5.6), Vector3(0, 0.8, 6.2)], [Vector3(0.8, 8.0, 0.8), Vector3(-3.0, 4.0, -6.6)], [Vector3(0.8, 8.0, 0.8), Vector3(3.0, 4.0, -6.6)]]:
		var s := CollisionShape3D.new()
		var kutu := BoxShape3D.new()
		kutu.size = p[0]
		s.shape = kutu
		s.position = p[1]
		govde.add_child(s)


func _misir_ac(olcek: float) -> Node3D:
	var m := Ganimet.model("bopcu")
	m.scale = Vector3.ONE * olcek
	return m


## İki kalemden çatı; tepesindeki mandal misketi tutar.
func _catiyi_kur() -> void:
	for yan: float in [-1.0, 1.0]:
		var k := Mekan.model_ac("kalem")
		k.scale = Vector3.ONE * 0.9
		k.rotation = Vector3(0, 0, yan * -1.315 + PI * 0.5 * (1.0 - yan))
		k.position = Vector3(yan * 1.62, TEPE * 0.5, -6.6)
		add_child(k)
	_mandal = Mekan.model_ac("mandal")
	_mandal.scale = Vector3.ONE * 0.72
	_mandal.rotation_degrees.z = -90.0
	_mandal.position = Vector3(0, TEPE - 1.9, -6.6)
	add_child(_mandal)
	_agirlik = Mekan.model_ac("misket_2")
	_agirlik.scale = Vector3.ONE * 0.92
	_agirlik.position = _asili()
	add_child(_agirlik)
	var ip: Array[Vector3] = [global_transform * Vector3(0, TEPE - 0.4, -6.6), global_transform * Vector3(-1.9, 6.0, -5.2), global_transform * Vector3(-3.2, 1.2, -3.4)]
	Kablo.ger(ip, 0.05, "ip", 8)


func _asili() -> Vector3:
	return Vector3(0, TEPE - 4.9, -6.6)


## Ağırlığın sapa değdiği yer.
func _sapta() -> Vector3:
	return MIL + Vector3(0, 0.45 + 1.1, 0) + Basis(Vector3.RIGHT, _kasik.rotation.x) * Vector3(0, 0, -6.6)


## Kepçeye yeni mısır konur.
func doldur() -> void:
	if hazir:
		return
	hazir = true
	if not _yigin.is_empty():
		var y: Node3D = _yigin.pop_back()
		var t := create_tween()
		t.tween_property(y, "scale", Vector3.ONE * 0.05, 0.3)
		t.tween_callback(y.queue_free)
	_misir.visible = true
	_misir.scale = Vector3.ONE * 0.1
	create_tween().tween_property(_misir, "scale", Vector3.ONE * MISIR, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Ses.cal("zipla", global_position, 0.0, 0.6)


## Mandal açılır, misket düşer, kaşık döner, mısır uçar. Mısır hedefe varınca biter.
func ates() -> void:
	if not hazir:
		return
	hazir = false
	Ses.cal("tik", global_position + Vector3.UP * 6.0, 6.0, 0.6)
	var t := create_tween()
	t.tween_property(_mandal, "scale", Vector3(0.72, 0.95, 0.72), 0.10)
	t.tween_property(_agirlik, "position", _sapta(), 0.42).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await t.finished
	Ses.cal("vurus_agir", global_position, 6.0, 0.6)
	Efekt.sac("toz", global_transform * Vector3(0, 0.6, -6.0), 14, Vector3.UP, 4.0, 0.9, 1.6, 1.0)
	Efekt.sars(0.5, global_position)
	t = create_tween().set_parallel()
	t.tween_property(_kasik, "rotation:x", KEPCE_HAVADA, 0.13).set_ease(Tween.EASE_IN)
	t.tween_method(func(_x: float) -> void: _agirlik.position = _sapta(), 0.0, 1.0, 0.13)
	await t.finished
	_ucur()
	Ses.cal("firlat", global_position, 6.0, 0.6)
	t = create_tween()
	t.tween_property(_kasik, "rotation:x", KEPCE_HAVADA * 0.82, 0.10)
	t.tween_property(_kasik, "rotation:x", KEPCE_HAVADA, 0.35).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await vardi


func _ucur() -> void:
	_bas = _misir.global_position
	_misir.visible = false
	_ucan = _misir_ac(MISIR)
	Mekan.ekle(_ucan, _bas)
	_u = 0.0


func _physics_process(dt: float) -> void:
	if _ucan == null:
		return
	_u += dt / UCUS
	var u := minf(1.0, _u)
	_ucan.global_position = _bas.lerp(hedef, u) + Vector3.UP * 8.0 * 4.0 * u * (1.0 - u)
	_ucan.rotation += Vector3(7.0, 2.0, 3.0) * dt
	Efekt.sac("kor", _ucan.global_position, 2, Vector3.UP, 1.0, 0.9, 1.6, 0.6)
	Efekt.sac("duman", _ucan.global_position, 1, Vector3.UP, 0.6, 0.9, 1.6, 0.4)
	if _u >= 1.0:
		_ucan.queue_free()
		_ucan = null
		_patla()
		vardi.emit()


func _patla() -> void:
	for i in 3:
		Efekt.sac("misir", hedef + Vector3(randf_range(-4, 4), randf_range(-3, 4), 1.0), 44, Vector3(0, 0.7, 1), 19.0, 0.9, 6.5, 2.0)
	Efekt.sac("duman", hedef + Vector3(0, 0, 2), 34, Vector3(0, 0.4, 1), 10.0, 0.95, 8.0, 4.0)
	Efekt.sac("kor", hedef, 80, Vector3(0, 0.5, 1), 18.0, 0.95, 5.0, 2.0)
	Efekt.sars(1.0)
	Ses.cal("patla", hedef, 10.0, 0.7)
	Ses.cal("bop", hedef, 10.0, 0.5)
	(Mekan.ekle(IsikPatlamasi.new(), hedef + Vector3(0, 0, 4)) as IsikPatlamasi).basla(Color(1.0, 0.72, 0.38), 16.0, 34.0, 0.5)


## Misket yerine çekilir, kepçe yere iner.
func kur(sure := 1.4) -> void:
	_mandal.scale = Vector3.ONE * 0.72
	var t := create_tween().set_parallel()
	t.tween_property(_agirlik, "position", _asili(), sure).set_trans(Tween.TRANS_SINE)
	t.tween_property(_kasik, "rotation:x", KEPCE_YERDE, sure * 0.8).set_trans(Tween.TRANS_SINE).set_delay(sure * 0.2)
