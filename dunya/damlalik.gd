class_name Damlalik
extends Node3D
## Tavandan aralıklarla düşen iri bal damlası. Yerdeki halka dolunca iner; değdiğini yapıştırır, birikinti bırakır.

const BOY := 9.0

var aralik := 2.6
var yaricap := 1.35

var _ani := 0.0


static func koy(yer: Vector3, faz := 0.0, aralik_ := 2.6) -> Damlalik:
	var d := Damlalik.new()
	d.aralik = aralik_
	d._ani = faz * aralik_
	return Mekan.ekle(d, yer)


func _physics_process(dt: float) -> void:
	var k := Dovus.kahraman
	if not is_instance_valid(k) or Dovus.dur or k.global_position.distance_to(global_position) > 24.0:
		return
	_ani += dt
	if _ani < aralik:
		return
	_ani -= aralik
	_damla()


func _damla() -> void:
	const SURE := 1.05
	Uyari.koy(global_position + Vector3.UP * 0.05, yaricap, SURE, Color(1.0, 0.62, 0.12))
	var g := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.5
	s.height = 1.5
	g.mesh = s
	g.material_override = load("res://malzeme/bal_parlak.tres")
	add_child(g)
	g.position.y = BOY
	g.scale = Vector3.ONE * 0.1
	var t := create_tween()
	t.tween_property(g, "scale", Vector3.ONE, SURE * 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(g, "position:y", 0.3, SURE * 0.55).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(func() -> void:
		g.queue_free()
		_indi())


func _indi() -> void:
	Ses.cal("bal", global_position, 0.0, 0.8)
	Efekt.sac("bal", global_position + Vector3.UP * 0.2, 16, Vector3.UP, 4.0, 0.8, 1.2, 0.4)
	if Dovus.kahramana_vur(Hasar.yeni(8.0 * Oyun.bolum_carpani(), "carpma", Vector3.UP, 2.0), global_position + Vector3.UP * 0.6, yaricap):
		Dovus.kahraman.yapiskan = 1.2
	var b: BalBirikintisi = Mekan.ekle(BalBirikintisi.new(), global_position + Vector3.UP * 0.02)
	b.kur(yaricap * 1.05, 1.3)
