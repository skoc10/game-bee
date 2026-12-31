class_name Ok
extends Node3D
## Uçan ok ya da iğne. Arıya ya da dünyaya saplanınca durur.

var tasiyan := Vector3.ZERO          ## binekten atılan ok bineğin hızını da taşır; yoksa birlikte giden arının gerisinde kalırdı
var hedef: Dusman                    ## doluysa ok ona doğru kıvrılır

var _hiz := Vector3.ZERO
var _hasar := 10.0
var _yas := 0.0
var _dustu := false
var _dusman_mi := false              # doğruysa kahramanı vurur
var _uzaklik := 0.0


func at(yon: Vector3, hasar: float) -> void:
	_hasar = hasar
	_hiz = yon * float(Veri.al("vuruslar").yay.hiz)
	_kur("ok")


## İğneci arının iğnesi.
func igne_at(yon: Vector3, hasar: float, hiz := 13.0) -> void:
	_dusman_mi = true
	_hasar = hasar
	_hiz = yon * hiz
	_kur("igne")


func _kur(ad: String) -> void:
	add_child(Ganimet.model(ad) if _dusman_mi else (load("res://model/silah_ok.glb") as PackedScene).instantiate() if ResourceLoader.exists("res://model/silah_ok.glb") else Ganimet.model("igne"))
	_yonel()


func _yonel() -> void:
	if _hiz.length() > 0.1:
		look_at(global_position + _hiz, Vector3.UP if absf(_hiz.normalized().y) < 0.98 else Vector3.BACK, true)


func _physics_process(dt: float) -> void:
	_yas += dt
	if _dustu:
		if _yas > 6.0:
			queue_free()
		return
	var once := global_position
	if is_instance_valid(hedef) and hedef.vurulabilir():
		var fark := hedef.global_position - global_position
		if fark.dot(_hiz) > 0.0:
			_hiz = _hiz.slerp(fark.normalized() * _hiz.length(), 1.0 - exp(-14.0 * dt))
	elif not _dusman_mi:
		_hiz.y -= 5.0 * dt
	global_position += (_hiz + tasiyan) * dt
	_uzaklik += _hiz.length() * dt
	_yonel()
	if Engine.get_physics_frames() % 2 == 0:
		Efekt.sac("zerre", once, 1, -_hiz.normalized(), 0.3, 0.3, 0.7, 0.02)
	if _dusman_mi:
		var govde := Dovus.kahraman.global_position + Vector3.UP * 0.75 if is_instance_valid(Dovus.kahraman) else Vector3.INF
		var yakin := Geometry3D.get_closest_point_to_segment(govde, once, global_position)
		if yakin.distance_to(govde) < 0.62 and Dovus.kahramana_vur(Hasar.yeni(_hasar, "igne", _hiz, 3.5), yakin, 0.6):
			queue_free()
			return
	else:
		var pay := 0.1 if tasiyan == Vector3.ZERO else 0.45      # uçarken ok atmak zor, arı daha geniş sayılır
		for d in Dovus.dusmanlar:
			var yakin := Geometry3D.get_closest_point_to_segment(d.global_position, once, global_position)
			if d.vurulabilir() and yakin.distance_to(d.global_position) < d.yaricap + pay:
				var h := Hasar.yeni(_hasar, "ok", _hiz, 3.0, yakin)
				if d.hasar_al(h) == Dusman.VURDU:
					Ses.cal("saplan", yakin)
					queue_free()
				else:
					Efekt.sac("kivilcim", yakin, 12, -_hiz.normalized() + Vector3.UP, 5.0, 0.6)
					Ses.cal("kalkan", yakin)
					_hiz = Vector3(randf_range(-2, 2), 4.0, randf_range(-2, 2))
					_dusman_mi = false
					_hasar = 0.0
					_dustu = true
					_yas = 5.6
				return
	var c := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(once, global_position, 1))
	if not c.is_empty():
		global_position = c.position
		if not _dusman_mi:
			Dovus.esyalara_vur(global_position, _hiz.normalized(), 0.3)
		_dustu = true
		_yas = 0.0
		Ses.cal("saplan", global_position, -8.0)
		Efekt.sac("tane", global_position, 6, c.normal, 2.0, 0.5)
	elif _uzaklik > 90.0:
		queue_free()
