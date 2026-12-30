class_name Kostebek
extends Node3D
## Tünellerin sahibi. Kötü değildir; uykusundan uyandırılmıştır, gözlüğüyle de pek göremez.
## Önü +Z'dir. Hareketi buradadır, nereye gideceğini sahneler söyler.

const OLCEK := 5.4

var kosuyor := 0.0                    ## 0..1 kazarak koşma
var uyuyor := false                   ## başını ön ayaklarına koymuş, horluyor
var bakis := Vector3.ZERO             ## başın dönüşü
var kollar := {"sol": Vector3.ZERO, "sag": Vector3.ZERO}

var _model: Node3D
var _bas: Node3D
var _kol := {}
var _burun: Node3D
var _zaman := 0.0
var _titreme := 0.0
var _uyku: Node3D


func _ready() -> void:
	_model = Mekan.model_ac("kostebek_dev")
	_model.scale = Vector3.ONE * OLCEK
	add_child(_model)
	_bas = _model.find_child("kurk_bas", true, false)
	_burun = _model.find_child("bas_yuz", true, false)
	_uyku = _model.find_child("bas_uyku", true, false)
	for yan: String in ["sol", "sag"]:
		_kol[yan] = _model.find_child("kurk_kol_" + yan, true, false)
	for g: GeometryInstance3D in _model.find_children("*", "GeometryInstance3D", true, false):
		g.extra_cull_margin = 2.0


func _process(dt: float) -> void:
	_zaman += dt
	_uyku.visible = uyuyor
	_titreme = maxf(0.0, _titreme - dt)
	var k := 1.0 - exp(-14.0 * dt)
	var kos := _zaman * 13.0
	_bas.rotation = _bas.rotation.lerp(bakis + Vector3(sin(_zaman * 2.0) * 0.04 + kosuyor * 0.10 * sin(kos * 2.0), sin(_zaman * 1.3) * 0.05, kosuyor * 0.08 * sin(kos)) + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * 0.08 * _titreme, k)
	_burun.scale = Vector3.ONE * (1.0 + 0.012 * sin(_zaman * 21.0))
	for yan: String in _kol:
		var faz := kos + (0.0 if yan == "sol" else PI)
		var kaz := Vector3(-0.35 + 0.95 * sin(faz), 0.35 * cos(faz) * (1.0 if yan == "sol" else -1.0), 0.0) * kosuyor
		(_kol[yan] as Node3D).rotation = (_kol[yan] as Node3D).rotation.lerp((kollar[yan] as Vector3) + kaz, k)
	if uyuyor:      # dört saniyede bir soluk; horultu sesiyle aynı sürede
		var soluk := 0.5 - 0.5 * cos(TAU * _zaman / 4.19)
		_bas.rotation = Vector3(0.16 - 0.05 * soluk, 0.0, 0.10)
		_model.scale = Vector3(1.0, 1.0 + 0.030 * soluk, 1.0) * OLCEK
	_model.position.y = kosuyor * 0.35 * absf(sin(kos))
	_model.rotation.z = kosuyor * 0.05 * sin(kos)


## Ağzını açmadan, burnundan koca bir ses çıkarır.
func bagir(perde := 1.0) -> void:
	_titreme = 0.9
	Ses.cal("kostebek", global_position + Vector3.UP * 2.0, 6.0, perde)
	Efekt.sars(0.7)
	Efekt.sac("toz", burun_yeri(), 16, global_basis.z, 6.0, 0.5, 1.6, 0.8)


## Yüzü karanlıkta kaybolmasın diye önünde taşıdığı ışık.
func isiklandir(enerji: float) -> void:
	var o := OmniLight3D.new()
	o.position = Vector3(2.6, 6.5, 15.0)
	o.light_color = Color(1.0, 0.74, 0.46)
	o.light_energy = enerji
	o.omni_range = 21.0
	add_child(o)


func burun_yeri() -> Vector3:
	return _bas.global_transform * Vector3(0.0, -0.05, 1.45)


## Bir ön ayağını kaldırıp indirir. Ayak yere değince is_ çağrılır.
func vur(yan: String, bekleme: float, is_: Callable) -> void:
	var t := create_tween()
	t.tween_method(func(u: float) -> void: kollar[yan] = Vector3(-1.75 * u, 0.0, 0.0), 0.0, 1.0, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	t.tween_interval(bekleme)
	t.tween_method(func(u: float) -> void: kollar[yan] = Vector3(lerpf(-1.75, 0.45, u), 0.0, 0.0), 0.0, 1.0, 0.13).set_ease(Tween.EASE_IN)
	t.tween_callback(is_)
	t.tween_interval(0.5)
	t.tween_method(func(u: float) -> void: kollar[yan] = Vector3(0.45 * u, 0.0, 0.0), 1.0, 0.0, 0.5)


## Havayı koklar, sonra koca bir hapşırık.
func hapsir() -> void:
	var t := create_tween()
	for i in 3:
		t.tween_callback(func() -> void: Ses.cal("kokla", burun_yeri(), 2.0, randf_range(0.9, 1.1)))
		t.tween_property(self, "bakis", Vector3(-0.22, 0.10 * (i - 1), 0.0), 0.12)
		t.tween_property(self, "bakis", Vector3(-0.04, 0.10 * (i - 1), 0.0), 0.18)
	t.tween_property(self, "bakis", Vector3(-0.55, 0.0, 0.0), 0.35).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "bakis", Vector3(0.45, 0.0, 0.0), 0.09)
	t.tween_callback(func() -> void:
		Ses.cal("hapsuruk", burun_yeri(), 6.0)
		Efekt.sars(0.8)
		Efekt.sac("toz", burun_yeri(), 34, global_basis.z, 13.0, 0.35, 1.8, 0.6))
	t.tween_interval(0.3)
	t.tween_property(self, "bakis", Vector3.ZERO, 0.4)
