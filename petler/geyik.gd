extends Pet
## Kıskaç, geyik böceği. Yerde koşar; kahramanın vurduğu arıyı kıskacıyla yakalayıp 1,5 saniye tutar.

const BEKLEME := 4.5

var _av: Dusman
var _bekle := 0.0
var _isiriyor := 0.0
var _bacaklar := []


func _kur() -> void:
	kahraman.vurdu.connect(func(d: Dusman) -> void:
		if _bekle <= 0.0 and _av == null:
			_av = d)
	if _model:
		_bacaklar = _model.find_children("bacak_*", "Node3D", true, false)


func _yasa(dt: float) -> void:
	_bekle = maxf(0.0, _bekle - dt)
	if _av and (not is_instance_valid(_av) or not _av.vurulabilir()):
		_av = null
		_isiriyor = 0.0
	if _isiriyor > 0.0:
		_isiriyor -= dt
		var yer := _av.global_position - Vector3.UP * _av.yaricap * 0.9
		global_position = global_position.lerp(yer, 1.0 - exp(-20.0 * dt))
		_kiskac(0.55 + 0.25 * sin(_zaman * 34.0))
		if _isiriyor <= 0.0:
			_av = null
			_bekle = BEKLEME
		return
	var hedef: Vector3
	var kos := 5.0
	if _av:
		hedef = _av.global_position
		kos = 11.0
	else:
		hedef = kahraman.global_position + kahraman.yon * 0.5 + kahraman.yon.cross(Vector3.UP) * 1.35
	var fark := (hedef - global_position) * Vector3(1, 0, 1)
	var istenen := fark.normalized() * minf(kos, fark.length() * 3.0) if fark.length() > 0.35 else Vector3.ZERO
	hiz = hiz.lerp(istenen, 1.0 - exp(-8.0 * dt))
	global_position += hiz * dt
	var taban := Mekan.zemin_yuksekligi(global_position + Vector3.UP * 0.5) + 0.02
	var sicra := 0.0
	if _av and fark.length() < 3.2:
		sicra = clampf((_av.global_position.y - taban) * (1.0 - fark.length() / 3.2), 0.0, 4.0)
	global_position.y = lerpf(global_position.y, taban + sicra, 1.0 - exp(-16.0 * dt))
	if hiz.length() > 0.4:
		rotation.y = lerp_angle(rotation.y, atan2(hiz.x, hiz.z), 1.0 - exp(-10.0 * dt))
	_yuru(hiz.length())
	_kiskac(0.0 if _av == null else -0.6)
	if _av and global_position.distance_to(_av.global_position) < _av.yaricap + 1.0:
		_isiriyor = 1.5
		_av.tut(1.5)
		var h := Hasar.yeni(6.0 * Oyun.hasar_carpani(""), "isirik", Vector3.UP, 0.5, _av.global_position)
		_av.hasar_al(h)
		Ses.cal("isirik", global_position)


func _yuru(v: float) -> void:
	for i in _bacaklar.size():
		var b: Node3D = _bacaklar[i]
		var faz := _zaman * v * 5.0 + (PI if i % 2 == 0 else 0.0)
		b.rotation = Vector3(0.0, sin(faz) * 0.35 * minf(v, 1.0), maxf(0.0, cos(faz)) * 0.25 * minf(v, 1.0) * (1.0 if String(b.name).ends_with("sol") else -1.0))
	if _model:
		_model.position.y = absf(sin(_zaman * v * 5.0)) * 0.03 * minf(v, 1.0)


func _kiskac(kapali: float) -> void:
	for yan: String in ["sol", "sag"]:
		var k := _parca("kiskac_" + yan)
		if k:
			k.rotation.y = lerpf(k.rotation.y, -kapali * 0.5 * (1.0 if yan == "sol" else -1.0), 0.4)
