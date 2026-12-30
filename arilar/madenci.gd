class_name Madenci
extends Ari
## Madenci arı: matkabını çevirip dümdüz dalar, kolay kolay durmaz. Yana çekilince duvara saplanır,
## kurtulana dek savunmasız kalır. Vagondayken yerini ve saldırısını vagon.gd yönetir.

const SAPLANMA := 2.6
const SAPLI_PAYI := 1.7               ## saplıyken yediği hasar bu kadar katlanır

var vagonda := false
var matkap_hizi := 4.0                ## matkabın dönüşü (rad/sn)

var _matkap: Node3D
var _donme := 0.0
var _sapli := false
var _isik: SpotLight3D
var _ses_matkap: AudioStreamPlayer3D


func _kur() -> void:
	super()
	hazirlik = 0.95
	atilma = 15.5
	atilma_suresi = 1.05
	soluklanma = 1.1
	uzaklik = 5.6
	bekleme = Vector2(1.6, 3.0)
	agir = true
	govde.cirpma = 13.0
	_matkap = govde.parca("matkap")
	_ses_matkap = Ses.dongu(self, "matkap", -40.0, 6.0)
	_isik = SpotLight3D.new()      # alın lambası
	_isik.position = Vector3(0, 0.32, 0.55)
	_isik.rotation_degrees = Vector3(-10, 180, 0)
	_isik.light_color = Color(1.0, 0.82, 0.52)
	_isik.light_energy = 3.2
	_isik.light_volumetric_fog_energy = 2.4
	_isik.spot_range = 9.0
	_isik.spot_angle = 24.0
	_isik.spot_attenuation = 0.8
	_isik.distance_fade_enabled = true
	_isik.distance_fade_begin = 34.0
	add_child(_isik)


func _physics_process(dt: float) -> void:
	_matkabi_cevir(dt)
	if not vagonda:
		super(dt)
		return
	ani += dt
	_etkiler(dt)
	if durum == Durum.SERSEM and ani > _sersem:
		durum = Durum.DOLANIR
	if durum != Durum.YENILDI:
		govde.guncelle(dt, Vector3.ZERO)


func _matkabi_cevir(dt: float) -> void:
	_donme += matkap_hizi * dt
	if _matkap:
		_matkap.rotation.z = _donme
	if _ses_matkap:
		_ses_matkap.volume_db = lerpf(_ses_matkap.volume_db, -4.0 if matkap_hizi > 20.0 else -40.0, 1.0 - exp(-8.0 * dt))
		_ses_matkap.pitch_scale = clampf(matkap_hizi / 42.0, 0.5, 1.3)


func _dolan(dt: float, hedef: Vector3) -> void:
	matkap_hizi = lerpf(matkap_hizi, 4.0, 3.0 * dt)
	super(dt, hedef)


## Alçalır, ayaklarını yere dayar; matkabı hızlandıkça kıvılcım saçar.
func _hazirlan(dt: float, hedef: Vector3) -> void:
	var u := clampf(ani / (hazirlik * _uyari_carpani()), 0.0, 1.0)
	govde.parlama = smoothstep(0.0, 0.5, u) * (0.75 + 0.25 * sin(ani * 30.0))
	govde.egim = lerpf(0.16, 0.42, smoothstep(0.0, 0.5, u))
	govde.bacak = -0.35 * u
	matkap_hizi = lerpf(8.0, 46.0, u)
	var geri := ((global_position - hedef) * Vector3(1, 0, 1)).normalized()
	var yer := hedef + geri * 6.2
	yer.y = Mekan.zemin_yuksekligi(global_position) + 0.85
	_suzul(yer - ileri() * u * 0.6, 4.2, dt)
	if u < 0.82:
		_don(hedef, 7.0, dt)
	if randf() < u * 0.6:
		Efekt.sac("kivilcim", global_position + ileri() * 0.9 + Vector3.UP * 0.1, 2, Vector3.UP - ileri() * 0.3, 4.0, 0.8, 0.8)
	if u >= 1.0:
		_yon = ileri()
		_degdi = false
		_sapli = false
		gec(Durum.SALDIRIR)
		Ses.cal("dalis_ari", global_position, 2.0, 0.75)


func _saldir(_dt: float) -> void:
	govde.egim = 0.5
	govde.parlama = 0.6
	matkap_hizi = 50.0
	velocity = _yon * atilma
	rotation.y = atan2(_yon.x, _yon.z)
	if randf() < 0.5:
		Efekt.sac("duman" if not Mekan.kumlu() else "kum", global_position - Vector3.UP * 0.6, 1, Vector3.UP - _yon, 2.0, 0.6)
	if not _degdi and Dovus.kahramana_vur(Hasar.yeni(hasar, "sokma", _yon, 9.0), global_position + _yon * 0.6, yaricap + 0.1):
		_degdi = true
		gec(Durum.TOPARLANIR)
	elif is_on_wall() and ani > 0.08:
		_saplan()
	elif ani >= atilma_suresi:
		gec(Durum.TOPARLANIR)


## Matkap duvara girer; arı çırpınır ama bir süre çıkamaz.
func _saplan() -> void:
	velocity = Vector3.ZERO
	_sapli = true
	Ses.cal("catla", global_position, 1.0, 1.1)
	Efekt.sars(0.35, global_position)
	Efekt.sac("tane", global_position + _yon * 0.8, 24, -_yon + Vector3.UP * 0.5, 5.0, 0.8, 1.2)
	Efekt.sac("toz", global_position + _yon * 0.8, 9, -_yon, 2.6, 0.8, 1.3)
	sersemlet(SAPLANMA)
	Ekran.ogret([["vurus", "Matkabı saplandı, şimdi vur"]], 4.0)


func _sersemle(dt: float) -> void:
	if not _sapli:
		matkap_hizi = 4.0
		super(dt)
		return
	velocity = Vector3.ZERO
	matkap_hizi = 14.0 * absf(sin(ani * 7.0))
	govde.takla = Vector3.ZERO
	govde.egim = 0.2 + 0.12 * sin(ani * 24.0)
	govde.genlik = 0.75
	if ani >= _sersem:
		_sapli = false
		_itme = -_yon * 4.0
		gec(Durum.DOLANIR)


func _zayiflik(_h: Hasar) -> float:
	return SAPLI_PAYI if _sapli else 1.0


func _sersemlet_icin(h: Hasar) -> void:
	if _sapli:      # saplıyken vuruş onu kurtarmaz
		return
	if vagonda:
		durum = Durum.SERSEM
		ani = 0.0
		_sersem = 0.45
		return
	if h.agir or h.tur in ["tekme", "bopcu"]:
		sersemlet(0.7)


func _dagil(h: Hasar) -> void:
	_firlat_parca("bas_kask", h.yon * 2.0 + Vector3.UP * 7.0)
	_firlat_parca("matkap", h.yon * 3.0 + Vector3.UP * 4.0)
	super(h)
