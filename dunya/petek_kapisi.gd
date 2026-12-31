class_name PetekKapisi
extends Node3D
## Balmumundan petek kapı: altıgen çerçevede iki kanat. Önü +Z'dir, kanatları içeri (-Z) açılır.

var olcek := 1.0
var acik := false                     ## baştan açık gelsin

var _model: Node3D
var _kanat := {}                      # "sol", "sag" -> düğüm
var _kanat_engeli: Array[StaticBody3D] = []
var _engel := CollisionShape3D.new()


func _ready() -> void:
	_model = Mekan.model_ac("petek_kapi")
	_model.scale = Vector3.ONE * olcek
	add_child(_model)
	for yan: String in ["sol", "sag"]:
		_kanat[yan] = _model.find_child("kanat_" + yan, true, false)
		_kanat_engeli.append(Mekan.sus_engeli(_kanat[yan], "petek_kapi"))
	_kanatlar_dursun(false)
	var govde := StaticBody3D.new()
	add_child(govde)
	var c := _model.find_child("cerceve", true, false) as MeshInstance3D
	var s := CollisionShape3D.new()
	s.shape = c.mesh.create_trimesh_shape()
	govde.add_child(s)
	s.global_transform = c.global_transform
	var k := BoxShape3D.new()
	k.size = Vector3(10.8, 11.0, 0.9) * olcek
	_engel.shape = k
	_engel.position.y = 5.4 * olcek
	govde.add_child(_engel)
	if acik:
		acik = false
		ac(0.0)


## Kanatlar ağır ağır içeri açılır.
func ac(sure := 2.0) -> void:
	if acik:
		return
	acik = true
	_cevir(1.85, sure)
	if sure <= 0.0:
		_engel.disabled = true
		_kanatlar_dursun(true)
		return
	Ses.cal("kapi", global_position + Vector3.UP * 3.0, 6.0, 0.8)
	Efekt.sac("polen", global_position + Vector3.UP * 4.0 * olcek, 40, Vector3.BACK.rotated(Vector3.UP, global_rotation.y), 3.0, 0.8, 1.5, 3.0 * olcek)
	Efekt.sars(0.3, global_position)
	await get_tree().create_timer(sure * 0.55).timeout
	_engel.set_deferred("disabled", true)
	await get_tree().create_timer(sure * 0.45 + 0.1).timeout
	_kanatlar_dursun(acik)


## Açık duran kanadın içinden geçilmez. Dönerken engel değildir, yoksa kahramanı süpürür.
func _kanatlar_dursun(dursun: bool) -> void:
	for g in _kanat_engeli:
		g.collision_layer = Mekan.SUS_KATMANI if dursun else 0


func kapat(sure := 0.8) -> void:
	if not acik:
		return
	acik = false
	_kanatlar_dursun(false)
	_engel.set_deferred("disabled", false)
	_cevir(0.0, sure)
	Ses.cal("kapi", global_position + Vector3.UP * 3.0, 6.0, 0.65)


func _cevir(aci: float, sure: float) -> void:
	for yan: String in _kanat:
		var son := aci * (-1.0 if yan == "sol" else 1.0)
		var n: Node3D = _kanat[yan]
		if sure <= 0.0:
			n.rotation.y = son
		else:
			create_tween().tween_property(n, "rotation:y", son, sure).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)


## Gülle çarpınca kanatlar içeri göçer, gözler kopar. pay 0..1: ne kadar göçtüğü.
func gocsun(pay: float) -> void:
	for yan: String in _kanat:
		var n: Node3D = _kanat[yan]
		var y := -1.0 if yan == "sol" else 1.0
		var t := create_tween()
		t.tween_property(n, "rotation", Vector3(-0.10 * pay, y * 0.42 * pay + 0.16 * y, 0.05 * pay * y), 0.08)
		t.tween_property(n, "rotation", Vector3(-0.08 * pay, y * 0.34 * pay, 0.05 * pay * y), 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_sac(int(5 + 6 * pay))


## Kanatlar menteşelerinden kopup içeri savrulur.
func kirilsin() -> void:
	acik = true
	_engel.set_deferred("disabled", true)
	_sac(16)
	for yan: String in _kanat:
		var n: Node3D = _kanat[yan]
		var y := -1.0 if yan == "sol" else 1.0
		var t := create_tween().set_parallel()
		t.tween_property(n, "rotation", Vector3(-1.35, y * 1.1, 0.4 * y), 0.9).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		t.tween_property(n, "position", n.position + Vector3(-y * 1.6, 0.2, -3.4), 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)


## Kapıdan kopan petek gözleri.
func _sac(sayi: int) -> void:
	var orta := global_position + Vector3.UP * 5.0 * olcek
	var on := Vector3.BACK.rotated(Vector3.UP, global_rotation.y)
	for i in sayi:
		var g := Mekan.model_ac("goz_bal" if i % 3 == 0 else "goz_bos")
		var p: MeshInstance3D = g.find_children("*", "MeshInstance3D", true, false)[0]
		Mekan.ekle(g, orta + Vector3(randf_range(-3, 3), randf_range(-3, 3), 0.0) * olcek + on)
		g.scale = Vector3.ONE * randf_range(0.35, 0.62)
		(Mekan.ekle(Enkaz.new(), g.global_position) as Enkaz).kur(p, on * randf_range(5, 11) + Vector3(randf_range(-5, 5), randf_range(3, 9), 0.0))
		g.queue_free()
	Efekt.sac("bal", orta, 26, on + Vector3.UP * 0.4, 9.0, 0.6, 1.8, 2.0)
	Efekt.sac("polen", orta, 24, on, 5.0, 0.9, 2.4, 2.4)
