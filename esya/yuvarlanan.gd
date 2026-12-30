class_name Yuvarlanan
extends Node3D
## Yerde yuvarlanan dev eşya: para, kömür, teker. Önüne çıkanı ezer; üstünden atlanır ya da yana kaçılır.

var yaricap := 1.2
var hiz := 9.0
var yon := Vector3.FORWARD
var hasar := 20.0
var omur := 3.2
var disk := true                     ## para gibi yassı; değilse top gibi döner

var _yas := 0.0
var _vurdu := false
var _don := 0.0
var _g := Node3D.new()


static func yuvarla(model: Node3D, yer: Vector3, yon_: Vector3, yaricap_: float, hiz_: float, hasar_: float, disk_ := true) -> Yuvarlanan:
	var y := Yuvarlanan.new()
	y.yaricap = yaricap_
	y.yon = (yon_ * Vector3(1, 0, 1)).normalized()
	y.hiz = hiz_
	y.hasar = hasar_
	y.disk = disk_
	y._g.add_child(model)
	if disk_:
		model.rotation_degrees.z = 90.0      # yüzü yana baksın, kenarı üstünde dönsün
	y.add_child(y._g)
	Mekan.ekle(y, yer)
	y.rotation.y = atan2(y.yon.x, y.yon.z)
	y.scale = Vector3.ONE * 0.05
	y.create_tween().tween_property(y, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return y


func _physics_process(dt: float) -> void:
	_yas += dt
	var h := hiz * smoothstep(0.0, 0.35, _yas)
	global_position += yon * h * dt
	global_position.y = Mekan.zemin_yuksekligi(global_position + Vector3.UP * 1.5) + yaricap * 0.92
	_don += h * dt / yaricap
	_g.rotation.x = _don
	if disk:
		_g.rotation.z = sin(_yas * 5.0) * 0.06
	if Engine.get_physics_frames() % 3 == 0:
		Efekt.sac("kum", global_position - Vector3.UP * yaricap * 0.9, 1, Vector3.UP - yon, 2.0, 0.5)
	var k := Dovus.kahraman
	if not _vurdu and is_instance_valid(k):
		var f := k.global_position + Vector3.UP * 0.6 - global_position
		var yan := absf(f.dot(yon.cross(Vector3.UP)))
		if yan < (0.55 if disk else yaricap) and absf(f.dot(yon)) < yaricap and f.y < yaricap * 0.8:
			_vurdu = Dovus.kahramana_vur(Hasar.yeni(hasar, "carpma", yon + f.normalized() * 0.5, 8.0), k.global_position + Vector3.UP * 0.75, 1.0)
	if _yas > omur or global_position.y < Mekan.alt_sinir():
		_dagil()


func _dagil() -> void:
	set_physics_process(false)
	Efekt.sac("kum", global_position, 12, Vector3.UP, 3.0, 0.9)
	Efekt.sac("kivilcim", global_position, 12, Vector3.UP, 5.0, 0.8)
	Ses.cal("metal", global_position, -4.0)
	var t := create_tween()
	t.tween_property(self, "scale", Vector3.ONE * 0.02, 0.2)
	t.tween_callback(queue_free)
