class_name Ari
extends Dusman
## Normal arı: kahramanın çevresinde döner, sırası gelince geri çekilip iğnesiyle dalar, sonra soluklanır.

var hazirlik := 0.75              ## saldırıdan önceki uyarı süresi
var atilma := 12.5                ## dalış hızı
var atilma_suresi := 0.52
var soluklanma := 1.15
var uzaklik := 4.4                ## dönerken kahramana uzaklığı
var bekleme := Vector2(1.4, 3.2)  ## iki saldırı arası

var _aci := randf() * TAU
var _taraf := 1.0 if randf() < 0.5 else -1.0
var _sira := 0.0
var _yon := Vector3.FORWARD
var _degdi := false
var _vizilti: AudioStreamPlayer3D


func _kur() -> void:
	_sira = randf_range(0.4, bekleme.y)
	_vizilti = Ses.dongu(self, "vizilti", -9.0, 4.0)


func _davran(dt: float) -> void:
	var hedef := _hedef_nokta()
	if _vizilti:
		_vizilti.pitch_scale = lerpf(_vizilti.pitch_scale, 1.55 if durum == Durum.HAZIRLANIR else 1.0 + velocity.length() * 0.03, 6.0 * dt)
	govde.genlik = 0.55
	match durum:
		Durum.BEKLER:
			_bekle(dt, hedef)
		Durum.DOLANIR:
			_dolan(dt, hedef)
		Durum.HAZIRLANIR:
			_hazirlan(dt, hedef)
		Durum.SALDIRIR:
			_saldir(dt)
		Durum.TOPARLANIR:
			_toparlan(dt, hedef)
		_:
			velocity = velocity.lerp(Vector3.ZERO, 1.0 - exp(-4.0 * dt))


func _bekle(dt: float, hedef: Vector3) -> void:
	_suzul(yuva + Vector3(sin(ani * 0.9), sin(ani * 1.7) * 0.6, cos(ani * 0.7)) * 0.25, 2.0, dt)
	_don(global_position + Vector3(sin(ani * 0.4 + _aci), 0.0, cos(ani * 0.4 + _aci)), 1.2, dt)
	if is_instance_valid(kahraman) and not Dovus.dur and global_position.distance_to(hedef) < 8.5 and kahraman.vurulabilir():
		uyandir()


func _dolan(dt: float, hedef: Vector3) -> void:
	_duruslari_sifirla()
	_aci += _taraf * dt * 0.62
	var yer := hedef + Vector3(cos(_aci), 0.0, sin(_aci)) * uzaklik
	yer.y = hedef.y + 0.75 + 0.45 * sin(ani * 1.3 + _aci)
	_suzul(_karada(yer, hedef), 5.2, dt, 3.6)
	_don(hedef, 4.0, dt)
	if is_on_wall():
		_taraf = -_taraf
	_sira -= dt
	if _sira <= 0.0 and _uzaklik() < uzaklik + 2.5 and _saldirabilir() and Dovus.sira_al(self):
		gec(Durum.HAZIRLANIR)
		_uyar(global_position + Vector3.UP * 0.3 + ileri() * 0.5)


func _saldirabilir() -> bool:
	return _kor <= 0.0 and is_instance_valid(kahraman) and kahraman.vurulabilir()


func _hazirlan(dt: float, hedef: Vector3) -> void:
	var u := clampf(ani / (hazirlik * _uyari_carpani()), 0.0, 1.0)
	govde.parlama = smoothstep(0.0, 0.5, u) * (0.75 + 0.25 * sin(ani * 30.0))
	govde.egim = lerpf(0.16, -0.75, smoothstep(0.0, 0.7, u))
	govde.karin = 0.9 * smoothstep(0.1, 0.8, u)
	govde.bacak = 0.5 * u
	var geri := (global_position - hedef) * Vector3(1, 0, 1)
	_suzul(hedef + geri.normalized() * 3.6 + Vector3.UP * (0.6 + 0.5 * u), 4.0, dt)
	_don(hedef, 7.0, dt)
	if u >= 1.0:
		var ongoru := kahraman.velocity * 0.16 if is_instance_valid(kahraman) else Vector3.ZERO
		_yon = (hedef + ongoru * Vector3(1, 0, 1) - Vector3.UP * 0.15 - global_position).normalized()
		_degdi = false
		gec(Durum.SALDIRIR)
		Ses.cal("dalis_ari", global_position)


func _saldir(_dt: float) -> void:
	govde.egim = -0.55
	govde.karin = 1.35
	govde.parlama = 0.6
	velocity = _yon * atilma * (1.0 if ani < atilma_suresi * 0.7 else 0.55)
	rotation.y = atan2(_yon.x, _yon.z)
	if not _degdi and Dovus.kahramana_vur(Hasar.yeni(hasar, "sokma", _yon, 6.0), global_position + _yon * 0.3, yaricap + 0.05):
		_degdi = true
		velocity = Vector3.ZERO
		gec(Durum.TOPARLANIR)
	elif ani >= atilma_suresi or (is_on_wall() and ani > 0.1):
		gec(Durum.TOPARLANIR)


func _toparlan(dt: float, hedef: Vector3) -> void:
	govde.parlama = 0.0
	_duruslari_sifirla()
	govde.genlik = 0.35
	velocity = velocity.lerp(Vector3(0.0, (hedef.y + 0.15 - global_position.y) * 1.5, 0.0) + _ayrik() * 0.5, 1.0 - exp(-3.2 * dt))
	_don(hedef, 2.0, dt)
	if ani >= soluklanma:
		_sira = randf_range(bekleme.x, bekleme.y)
		_aci = atan2(global_position.z - hedef.z, global_position.x - hedef.x)
		gec(Durum.DOLANIR)


func _duruslari_sifirla() -> void:
	govde.egim = 0.16
	govde.karin = 0.0
	govde.bacak = 0.0
	govde.parlama = move_toward(govde.parlama, 0.0, 0.1)
