class_name Ganimet
extends Node3D
## Yere düşen eşya. Saçılır, kumun üstünde parlar; E'ye basınca yakındakilerin hepsi toplanır.

const TOPLAMA := 3.2           ## E'ye basınca bu uzaklıktakiler gelir

var ad := "para"
var adet := 1
var mesafe := 2.4
var sahip: Node                ## doluysa belli süre sonra ona geri döner (Para Arısı'nın paraları)
var donus_suresi := -1.0
var gelir := false             ## boss'tan düşenler E beklemeden kahramana uçar

var _hiz := Vector3.ZERO
var _yerde := false
var _yas := 0.0
var _ilk_y := INF
var _cekilen: Node3D
var _cekilme := 0.0
var _gorunen: Node3D
var _isik: OmniLight3D


static func birak(esya: String, sayi: int, yer: Vector3, guc := 1.0) -> Ganimet:
	var g := Ganimet.new()
	g.ad = esya
	g.adet = sayi
	var aci := randf() * TAU
	g._hiz = Vector3(cos(aci), 0.0, sin(aci)) * randf_range(1.2, 2.6) * guc + Vector3.UP * randf_range(3.6, 5.2) * guc
	return Mekan.ekle(g, yer)


func _ready() -> void:
	add_to_group("etkilesim")
	add_to_group("ganimet")
	_gorunen = model(ad)
	add_child(_gorunen)
	if ad == "para" and adet > 3:
		var ikinci := model(ad)
		ikinci.position = Vector3(0.16, 0.05, 0.10)
		ikinci.rotation = Vector3(0.6, 1.0, 0.3)
		_gorunen.add_child(ikinci)
	var bilgi: Dictionary = Veri.al("esyalar")[ad]
	if bilgi.get("nadir", false):
		_isik = OmniLight3D.new()
		_isik.light_color = Veri.renk(bilgi.renk)
		_isik.omni_range = 3.0
		_isik.light_energy = 1.6
		add_child(_isik)


## Eşyanın elde ve yerde görünen küçük modeli. Silah için "silah_demir", gelişme için "gelisme_can" gibi tam ad da verilebilir.
static func model(esya: String) -> Node3D:
	for yol: String in ["res://model/esya_%s.glb" % esya, "res://model/silah_%s.glb" % esya, "res://model/%s.glb" % esya, "res://model/hazir/%s.gltf" % esya, "res://model/esya_para.glb"]:
		if ResourceLoader.exists(yol):
			return (load(yol) as PackedScene).instantiate()
	return Node3D.new()


func etkilesim_metni() -> String:
	return "Topla"


func etkilesebilir() -> bool:
	return _yerde and _cekilen == null


func etkiles(kahraman: Kahraman) -> void:
	kahraman.beden.oynat("topla")
	for g: Ganimet in get_tree().get_nodes_in_group("ganimet"):
		if g._cekilen == null and g.global_position.distance_to(kahraman.global_position) < TOPLAMA:
			g.cek(kahraman)


func cek(kime: Node3D) -> void:
	_cekilen = kime
	_cekilme = 0.0
	remove_from_group("etkilesim")


func _physics_process(dt: float) -> void:
	_yas += dt
	if _cekilen:
		_cek(dt)
		return
	if gelir and _yas > 1.5 and is_instance_valid(Dovus.kahraman):
		cek(Dovus.kahraman)
		return
	if _ilk_y == INF:
		_ilk_y = global_position.y
	elif global_position.y < _ilk_y - 4.5 and is_instance_valid(Dovus.kahraman):
		cek(Dovus.kahraman)      # çukura düşen eşya kaybolmaz, kahramana uçar
		return
	if not _yerde:
		_hiz.y -= 16.0 * dt
		if Mekan.simdiki.arazi == null:      # içeride duvardan geçmesin
			var c := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position, global_position + _hiz * Vector3(1, 0, 1) * (dt + 0.05), 1))
			if not c.is_empty():
				_hiz = (_hiz * Vector3(1, 0, 1)).bounce(c.normal) * 0.4 + Vector3.UP * _hiz.y
		global_position += _hiz * dt
		var taban := Mekan.zemin_yuksekligi(global_position) + 0.16
		if global_position.y <= taban and _hiz.y < 0.0:
			global_position.y = taban
			if _hiz.y < -2.2:
				_hiz = Vector3(_hiz.x * 0.5, -_hiz.y * 0.34, _hiz.z * 0.5)
			else:
				_yerde = true
	if _gorunen:
		_gorunen.rotation.y += dt * (1.6 if _yerde else 9.0)
		_gorunen.position.y = 0.10 + 0.05 * sin(_yas * 2.6) if _yerde else 0.0
	if _yerde and Engine.get_physics_frames() % 34 == get_instance_id() % 34:
		Efekt.sac("zerre", global_position + Vector3.UP * 0.25, 1, Vector3.UP, 0.8, 0.4, 0.8, 0.25)
	if donus_suresi > 0.0 and _yas > donus_suresi:
		if is_instance_valid(sahip):
			cek(sahip)
		else:
			donus_suresi = -1.0


func _cek(dt: float) -> void:
	if not is_instance_valid(_cekilen):
		_cekilen = null
		return
	_cekilme += dt
	var hedef := _cekilen.global_position + Vector3.UP * (0.8 if _cekilen is Kahraman else 0.0)
	global_position = global_position.lerp(hedef, 1.0 - exp(-(4.0 + _cekilme * 40.0) * dt)) + Vector3.UP * dt * maxf(0.0, 2.5 - _cekilme * 9.0)
	scale = Vector3.ONE * clampf(1.1 - _cekilme, 0.4, 1.0)
	if global_position.distance_to(hedef) < 0.35 or _cekilme > 1.2:
		if _cekilen is Kahraman:
			Oyun.ekle(ad, adet)
			Ses.cal("para" if ad == "para" else "topla", Vector3.INF, -7.0)
			Efekt.sac("zerre", global_position, 5, Vector3.UP, 1.5, 0.9)
		elif _cekilen.has_method("para_dondu"):
			_cekilen.para_dondu(self)
		queue_free()
