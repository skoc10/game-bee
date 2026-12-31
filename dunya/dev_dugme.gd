class_name DevDugme
extends VurulanEsya
## Dev düğme: vurulunca kenarı üstünde yuvarlanır, önüne çıkan arıyı ezer, kalkanı düşürür, duvardan seker.
## Durunca devrilir; yeniden vurulunca ayağa kalkıp bir daha yuvarlanır.

enum Hal { DURUYOR, KALKIYOR, YUVARLANIYOR, DEVRILIYOR }

const R := 0.92                      ## modelin yarıçapı
const HIZ := 13.5
const YOL := 27.0
const HASAR := 42.0
const EN_COK_SEKME := 4
const DONUS := 1.7                  ## yuvarlanırken önündeki arıya bu kadar hızlı döner (radyan/sn)

var hal := Hal.DURUYOR

var _devrik := 1.0                   # 0 ayakta, 1 yerde yatıyor
var _taraf := 1.0
var _yon := Vector3.BACK
var _hiz := 0.0
var _dusus := 0.0
var _gidilen := 0.0
var _sekme := 0
var _ezilen := []
var _yuva := Vector3.ZERO
var _egim := Node3D.new()            # yere değdiği noktadan devrilir
var _teker := Node3D.new()           # ortasından döner
var _govde := StaticBody3D.new()
var _sekil := CollisionShape3D.new()


## yon derece; devrik 0 ayakta, 1 yerde yatıyor.
static func koy(yer: Vector3, yon_ := 0.0, devrik := 1.0) -> DevDugme:
	var d := DevDugme.new()
	d.rotation_degrees.y = yon_
	d._devrik = devrik
	return Mekan.ekle(d, yer)


func _ready() -> void:
	ad = "dugme"
	ogut = "Düğmeye vur, yuvarlanıp arıları ezsin"
	_yuva = global_position
	var m := Mekan.model_ac("dugme")
	m.rotation_degrees.z = 90.0
	_teker.add_child(m)
	_teker.position.y = R
	_egim.add_child(_teker)
	add_child(_egim)
	var s := CylinderShape3D.new()
	s.radius = R
	s.height = 0.22
	_sekil.shape = s
	_govde.add_child(_sekil)
	add_child(_govde)
	_durus(_devrik)


func hazir() -> bool:
	return hal == Hal.DURUYOR


func vurus_yeri() -> Vector3:
	return _teker.global_position


func vuruldu(yon_: Vector3) -> void:
	if not hazir():
		return
	hal = Hal.KALKIYOR
	_yon = _nisan((yon_ * Vector3(1, 0, 1)).normalized())
	_hiz = 4.0
	_dusus = 0.0
	_gidilen = 0.0
	_sekme = 0
	_ezilen.clear()
	Ses.cal("kalkan", vurus_yeri(), 0.0, 0.7)
	Efekt.sac("kivilcim", vurus_yeri(), 10, Vector3.UP + _yon, 5.0, 0.7)
	Efekt.sac("kum", global_position, 10, Vector3.UP, 3.0, 0.8, 1.2, 0.5)
	var ilk := rotation.y
	var son := atan2(_yon.x, _yon.z)
	if absf(angle_difference(ilk, son)) > PI * 0.5:      # yuvarlağın iki yüzü bir: kısa yoldan döner
		ilk += PI
		_taraf = -_taraf
	var bas := _devrik
	var t := create_tween()
	t.tween_method(func(u: float) -> void:
		rotation.y = lerp_angle(ilk, son, u)
		_durus(bas * (1.0 - u)), 0.0, 1.0, 0.10 + 0.14 * bas)
	t.tween_callback(func() -> void: hal = Hal.YUVARLANIYOR)


## Verilen yöne yakın, henüz ezmediği bir arı varsa ona nişan alır.
func _nisan(yon_: Vector3) -> Vector3:
	var en_iyi := cos(deg_to_rad(38.0))
	var secilen := yon_
	for d in Dovus.dusmanlar:
		var f := (d.global_position - global_position) * Vector3(1, 0, 1)
		if d not in _ezilen and d.vurulabilir() and f.length() < 22.0 and f.length() > 0.5 and f.normalized().dot(yon_) > en_iyi:
			en_iyi = f.normalized().dot(yon_)
			secilen = f.normalized()
	return secilen


func _durus(devrik: float) -> void:
	_devrik = devrik
	_egim.rotation.z = devrik * PI * 0.5 * _taraf
	_egim.position.y = 0.10 * devrik
	_sekil.transform = _egim.transform * Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.UP * R)
	_sekil.disabled = hal != Hal.DURUYOR


func _physics_process(dt: float) -> void:
	if hal != Hal.YUVARLANIYOR:
		return
	_hiz = move_toward(_hiz, HIZ if _gidilen < YOL - 5.0 else 4.0, 42.0 * dt)
	var kac := _yon.signed_angle_to(_nisan(_yon), Vector3.UP)
	_yon = _yon.rotated(Vector3.UP, clampf(kac, -DONUS * dt, DONUS * dt))
	rotation.y = atan2(_yon.x, _yon.z)
	var adim := _hiz * dt
	var orta := global_position + Vector3.UP * R
	var c := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(orta, orta + _yon * (R + adim + 0.05), 1, [_govde.get_rid()]))
	if not c.is_empty() and absf((c.normal as Vector3).y) < 0.6:
		_sek(c.normal)
		return
	var sonra := global_position + _yon * adim
	if Dovus.arena_yaricapi > 0.0:
		var disa := (sonra - Dovus.arena_merkezi) * Vector3(1, 0, 1)
		if disa.length() > Dovus.arena_yaricapi - 0.5 and disa.dot(_yon) > 0.0:
			_sek(-disa)
			return
	var zemin := Mekan.zemin_yuksekligi(sonra + Vector3.UP * 1.2)
	_dusus = _dusus + 24.0 * dt if zemin < global_position.y - 0.06 else 0.0
	sonra.y = maxf(zemin, global_position.y - _dusus * dt)
	global_position = sonra
	_teker.rotation.x += adim / R
	_egim.rotation.z = sin(_gidilen * 0.9) * 0.07
	_gidilen += adim
	if Engine.get_physics_frames() % 3 == 0:
		Efekt.sac("kum", global_position, 1, Vector3.UP - _yon, 2.4, 0.5)
	_onundekileri_ez()
	if sonra.y < Mekan.alt_sinir() or zemin < sonra.y - 14.0:
		_yerine_don()
	elif _gidilen > YOL:
		_devril()


func _onundekileri_ez() -> void:
	var orta := global_position + Vector3.UP * R
	for d: Dusman in Dovus.dusmanlar.duplicate():
		var f := d.global_position - orta
		if d in _ezilen or not d.vurulabilir() or absf(f.dot(_yon)) > R + d.yaricap * 0.5 or absf(f.dot(_yon.cross(Vector3.UP))) > 0.5 + d.yaricap or absf(f.y) > 1.6 + d.yaricap:
			continue
		_ezilen.append(d)
		var h := Hasar.yeni(HASAR * Oyun.hasar_carpani("") * (2.5 if d.bilgi.has("unvan") else 1.0), "carpma", _yon + Vector3.UP * 0.35, 8.0, d.global_position)
		h.agir = true
		if d is Sovalye:
			(d as Sovalye).kalkani_dusur(_yon)
		if d.hasar_al(h) != Dusman.YOK:
			Efekt.dondur(0.08)
			Efekt.sars(0.4)
			Efekt.sac("kivilcim", d.global_position, 24, Vector3.UP + _yon, 7.0, 0.8, 1.2)
			Ses.cal("vurus_agir", d.global_position, 3.0, 0.8)


func _sek(normal: Vector3) -> void:
	_sekme += 1
	Ses.cal("kalkan", global_position + Vector3.UP * R, -2.0, 0.6)
	Efekt.sac("kivilcim", global_position + Vector3.UP * R + _yon * R, 12, Vector3.UP - _yon, 5.0, 0.8)
	if _sekme > EN_COK_SEKME:
		_devril()
		return
	normal = (normal * Vector3(1, 0, 1)).normalized()
	var yeni := (_yon.bounce(normal) * Vector3(1, 0, 1)).normalized()
	_yon = _nisan(yeni if yeni.dot(normal) > 0.1 else normal)
	if _yon.dot(normal) < 0.1:
		_yon = normal
	rotation.y = atan2(_yon.x, _yon.z)
	_hiz *= 0.8
	_ezilen.clear()


func _devril() -> void:
	hal = Hal.DEVRILIYOR
	_taraf = -1.0 if randf() < 0.5 else 1.0
	Ses.cal("kalkan", global_position, -6.0, 0.8)
	var t := create_tween()
	t.tween_method(_durus, 0.0, 1.0, 0.8).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	t.tween_callback(func() -> void:
		hal = Hal.DURUYOR
		_durus(1.0))


## Boşluğa düşen düğme ilk durduğu yerde yeniden belirir.
func _yerine_don() -> void:
	hal = Hal.DURUYOR
	global_position = _yuva
	_durus(1.0)
	scale = Vector3.ONE * 0.05
	create_tween().tween_property(self, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
