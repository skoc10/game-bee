class_name Sovalye
extends Dusman
## Şövalye arı: gazoz kapağı kalkanı önden gelen vuruşu keser. Mızraklısı uzaktan saplar, kılıçlısı üç kez savurur.
## Yavaş döner; arkasına geçen, tekme atan ya da bopçu fırlatan onu açar.

const KALKAN_ACISI := 72.0

var kilicli := false
var kalkansiz := false                ## kalkanı büsbütün düştü

var _acik := 0.0                      # kalkanın açık kalacağı süre
var _sira := 1.2
var _yon := Vector3.FORWARD
var _degdi := false
var _savurus := 0
var _taraf := 1.0


func _kur() -> void:
	kilicli = tur == "sovalye_kilic"
	agir = true
	boy = 1.25
	govde.egim = 0.08
	Ses.dongu(self, "vizilti", -8.0, 4.0).pitch_scale = 0.72


func _davran(dt: float) -> void:
	_acik = maxf(0.0, _acik - dt)
	var hedef := _hedef_nokta()
	match durum:
		Durum.BEKLER:
			_suzul(yuva, 2.0, dt)
			if is_instance_valid(kahraman) and not Dovus.dur and global_position.distance_to(hedef) < 9.0 and kahraman.vurulabilir():
				uyandir()
		Durum.DOLANIR:
			_yaklas(dt, hedef)
		Durum.HAZIRLANIR:
			_hazirlan(dt, hedef)
		Durum.SALDIRIR:
			_saldir(dt)
		Durum.TOPARLANIR:
			_toparlan(dt, hedef)
		_:
			velocity = velocity.lerp(Vector3.ZERO, 1.0 - exp(-4.0 * dt))


## Kalkanı önünde, ağır ağır yaklaşır.
func _yaklas(dt: float, hedef: Vector3) -> void:
	govde.parlama = move_toward(govde.parlama, 0.0, dt * 4.0)
	govde.silah = Vector3.ZERO
	govde.silah_don = Vector3.ZERO
	govde.egim = 0.10
	_kalkani_tut()
	var fark := (global_position - hedef) * Vector3(1, 0, 1)
	var ara := 2.1 if kilicli else 3.1
	var yan := fark.normalized().cross(Vector3.UP) * _taraf * 0.9
	var yer := hedef + (fark.normalized() * ara + yan).normalized() * ara
	yer.y = Mekan.zemin_yuksekligi(global_position) + boy
	_suzul(yer, 2.6 if not kilicli else 3.2, dt, 3.0)
	_don(hedef, 1.9, dt)
	_sira -= dt
	if ani > 3.0 and randf() < dt * 0.3:
		_taraf = -_taraf
	if _sira <= 0.0 and _uzaklik() < ara + 1.3 and _acik <= 0.0 and kahraman.vurulabilir() and Dovus.sira_al(self):
		_savurus = 0
		gec(Durum.HAZIRLANIR)
		var silah := govde.parca("kilic" if kilicli else "mizrak")
		_uyar(silah.global_position if silah else global_position, 0.8)


func _kalkani_tut() -> void:
	if _acik > 0.0:
		govde.kalkan = Vector3(0.42, -0.35, -0.25)
		govde.kalkan_don = Vector3(0.5, 1.2, 0.0)
	else:
		govde.kalkan = Vector3(-0.22, 0.02, 0.05)
		govde.kalkan_don = Vector3(0.0, 0.25, 0.0)


func _hazirlan(dt: float, hedef: Vector3) -> void:
	var sure := (0.42 if _savurus > 0 else 0.72) * _uyari_carpani()
	var u := clampf(ani / sure, 0.0, 1.0)
	govde.parlama = smoothstep(0.0, 0.4, u) * (0.75 + 0.25 * sin(ani * 30.0))
	if kilicli:
		govde.silah = Vector3(-0.15, 0.50, -0.20) * u
		govde.silah_don = Vector3(-1.0, 0.5 if _savurus % 2 == 0 else -0.7, 0.0) * u
	else:
		govde.silah = Vector3(0.0, 0.10, -0.85) * u
		govde.silah_don = Vector3(-0.05, 0.12, 0.0) * u
	govde.egim = lerpf(0.10, -0.22, u)
	velocity = velocity.lerp((global_position - hedef).normalized() * Vector3(1, 0, 1) * 0.8, 1.0 - exp(-6.0 * dt))
	_don(hedef, 2.6 * (1.0 - u * 0.6), dt)
	if u >= 1.0:
		_yon = ileri()
		_degdi = false
		gec(Durum.SALDIRIR)
		Ses.cal("savur", global_position, 0.0, 0.7)


func _saldir(dt: float) -> void:
	govde.hiz = 30.0
	var sure := 0.26 if kilicli else 0.30
	var hiz := 7.0 if kilicli else 11.0
	if kilicli:
		govde.silah = Vector3(0.10, -0.25, 0.75)
		govde.silah_don = Vector3(1.0, -0.9 if _savurus % 2 == 0 else 0.9, 0.0)
	else:
		govde.silah = Vector3(0.12, -0.05, 1.05)
		govde.silah_don = Vector3(0.05, 0.10, 0.0)
	govde.egim = 0.38
	velocity = velocity.lerp(_yon * hiz, 1.0 - exp(-26.0 * dt)) if ani < sure * 0.8 else velocity.lerp(Vector3.ZERO, 1.0 - exp(-14.0 * dt))
	if not _degdi and ani > 0.05:
		var uc := global_position + _yon * (1.25 if kilicli else 1.75) - Vector3.UP * 0.25
		_degdi = Dovus.kahramana_vur(Hasar.yeni(hasar, "sokma", _yon, 8.0), uc, 0.85 if kilicli else 0.65) or (not kilicli and Dovus.kahramana_vur(Hasar.yeni(hasar, "sokma", _yon, 8.0), global_position + _yon * 0.7, 0.6))
	if ani >= sure:
		_savurus += 1
		if kilicli and _savurus < 3 and not _degdi and _uzaklik() < 4.0:
			durum = Durum.HAZIRLANIR
			ani = 0.0
		else:
			gec(Durum.TOPARLANIR)


## Saldırıdan sonra soluklanır: kalkanı iner, önünden vurulabilir.
func _toparlan(dt: float, hedef: Vector3) -> void:
	govde.hiz = 8.0
	govde.parlama = 0.0
	govde.kalkan = Vector3(0.30, -0.40, -0.10)
	govde.kalkan_don = Vector3(0.6, 0.8, 0.0)
	govde.silah = Vector3(0.0, -0.30, 0.10)
	govde.silah_don = Vector3(0.30, 0.0, 0.0)
	govde.egim = 0.30
	velocity = velocity.lerp(Vector3(0.0, (Mekan.zemin_yuksekligi(global_position) + boy - global_position.y) * 2.0, 0.0), 1.0 - exp(-5.0 * dt))
	_don(hedef, 0.8, dt)
	if ani > 1.25:
		govde.hiz = 14.0
		_sira = randf_range(1.0, 2.1)
		gec(Durum.DOLANIR)


# --- kalkan ----------------------------------------------------------------

func _keser(h: Hasar) -> bool:
	if kalkansiz or h.tur in ["bopcu", "yanma", "isirik"]:
		return false
	if h.tur == "tekme" or h.etki == "kalkan_kirar" and h.agir:
		kalkani_ac(2.0)
		return false
	if _acik > 0.0 or durum in [Durum.TOPARLANIR, Durum.SERSEM]:
		return false
	return ileri().dot(-(h.yon * Vector3(1, 0, 1)).normalized()) > cos(deg_to_rad(KALKAN_ACISI))


func _kesildi(h: Hasar) -> void:
	govde.vuruldu(h.yon, 0.35)
	govde.kalkan = Vector3(-0.22, 0.02, -0.30)
	_itme = h.yon * 1.2


func kalkani_ac(sure: float) -> void:
	_acik = maxf(_acik, sure)
	Ses.cal("kalkan_acil", global_position)
	Efekt.sac("kivilcim", global_position + ileri() * 0.8, 20, Vector3.UP + ileri(), 6.0, 0.8)
	sersemlet(0.5)


## Bopçu kalkanı elinden alır: havada döne döne uçar.
func kalkani_dusur(yon: Vector3) -> void:
	if kalkansiz:
		return
	kalkansiz = true
	_firlat_parca("kalkan", yon * 4.0 + Vector3.UP * 7.5)


func hasar_al(h: Hasar) -> int:
	if h.tur == "bopcu":
		kalkani_dusur(h.yon)
	return super(h)


func _sersemlet_icin(h: Hasar) -> void:
	if h.agir or h.tur == "tekme":
		sersemlet(1.1 if h.tur == "bopcu" else 0.6)


func _dagil(h: Hasar) -> void:
	# bitiriş: miğferi uçar, takımı kuma düşer
	Efekt.yavaslat(0.22, 0.75)
	_firlat_parca("yuksuk", h.yon * 2.5 + Vector3.UP * 7.0)
	_firlat_parca("kalkan", h.yon * 3.0 + Vector3.UP * 4.0)
	_firlat_parca("mizrak", h.yon * 1.5 + Vector3.UP * 4.5)
	_firlat_parca("kilic", h.yon * 1.5 + Vector3.UP * 4.5)
	super(h)
