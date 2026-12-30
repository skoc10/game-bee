class_name Koz
extends Etkilesim
## Sıcak köz yığını: kibrit burada yeniden yakılır. Boss'un düşürdükleri bir süre sonra söner.

var olcek := 0.45
var omur := -1.0                     ## saniye; eksi ise hiç sönmez

var _isik := OmniLight3D.new()
var _yas := 0.0
var _faz := randf() * 9.0
var _taslar: Array[MeshInstance3D] = []


func _ready() -> void:
	super()
	metin = "Kibriti közden yak"
	mesafe = 2.3 + olcek
	for i in 3:
		var m := Mekan.model_ac("komur_%d" % (i % 3 + 1))
		m.scale = Vector3.ONE * olcek * [1.0, 0.75, 0.6][i]
		m.position = [Vector3.ZERO, Vector3(0.85, 0, 0.25), Vector3(-0.5, 0, 0.75)][i] * olcek
		m.rotation.y = i * 2.1 + _faz
		add_child(m)
		_taslar.append_array(m.find_children("*", "MeshInstance3D", true, false))
	_isik.light_color = Color(1.0, 0.42, 0.12)
	_isik.omni_range = 5.0 + 6.0 * olcek
	_isik.position.y = 1.1 * olcek + 0.35
	add_child(_isik)
	if omur > 0.0:
		var hedef := scale
		scale = Vector3.ONE * 0.1
		create_tween().tween_property(self, "scale", hedef, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(dt: float) -> void:
	_yas += dt
	var kalan := 1.0 if omur < 0.0 else clampf((omur - _yas) / 2.5, 0.0, 1.0)
	var isi := (1.25 + 0.35 * sin(_yas * 2.3 + _faz)) * kalan
	for t in _taslar:
		t.set_instance_shader_parameter("isi", isi + 0.05)
	_isik.light_energy = 1.7 * isi
	if randf() < dt * 3.0 * kalan:
		Efekt.sac("kor", global_position + Vector3.UP * olcek, 1, Vector3.UP, 1.2, 0.5, 0.8, olcek)
	if omur > 0.0 and _yas > omur:
		set_process(false)
		remove_from_group("etkilesim")
		var t := create_tween()
		t.tween_property(self, "scale", Vector3.ONE * 0.05, 0.6)
		t.tween_callback(queue_free)


func etkilesebilir() -> bool:
	var k := Dovus.kahraman
	return acik and Oyun.oldu("mesale") and is_instance_valid(k) and (not is_instance_valid(k.mesale) or Oyun.kibrit < 0.85)


func etkiles(k: Kahraman) -> void:
	k.beden.oynat("topla")
	k.mesale_yak()
	Efekt.sac("kor", global_position + Vector3.UP * olcek, 24, Vector3.UP, 3.5, 0.7)
	etkilesildi.emit(k)
