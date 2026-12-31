class_name Boss
extends Dusman
## Boss'ların ortak yanı: evreler, saldırı seçimi, büyük can barı, yenilme sahnesi, bıraktığı öz ve güç.
##
## Alt sınıf saldirilar sözlüğünü doldurur. Her saldırının üç işlevi olabilir:
##   _hazirlan_<ad>(u, dt)     uyarı: u 0'dan 1'e gider
##   _basla_<ad>()             vuruşun ilk anı
##   _saldir_<ad>(dt) -> bool  bitince doğru döner
## dalis, carpma, yagmur ve savur burada hazırdır; alt sınıf mermisini ve izini değiştirir.

signal evre_degisti(yeni: int)
signal kacti

const BEKLEME := Vector2(0.7, 1.5)

## ad -> {"uyari": sn, "dinlen": sn, "evre": en erken evre, "pay": seçilme ağırlığı, "yakin": en çok uzaklık}
var saldirilar := {}
var esikler := []                    ## can payı bunların altına indikçe evre artar
var evre := 1
var saldiri := ""
var uzaklik := 4.6                   ## saldırmazken kahramana uzaklığı
var suzulme := 4.6
var yukseklik := 1.7                 ## yerden yüksekliği
var renk := Color(1.0, 0.75, 0.3)    ## saldırı işaretleri ve ışığı
var carpan := 1.0                    ## güçlenerek geri gelen eski boss'lar
var ganimet := true                  ## yenilince öz ve güç bırakır

var _sira := 1.4
var _onceki := ""
var _yon := Vector3.FORWARD
var _nokta := Vector3.ZERO
var _degdi := false
var _sayi := 0
var _aci := randf() * TAU
var _taraf := 1.0
var _ses: AudioStreamPlayer3D
var _oda_isigi: OmniLight3D


func _kur() -> void:
	agir = true
	var pay: Dictionary = Oyun.denge().yenildikce
	var yenilgi := mini(int(Oyun.yenilgi.get(tur, 0)), int(pay.en_cok))
	en_cok_can *= carpan * (1.0 - yenilgi * float(pay.can))
	can = en_cok_can
	hasar *= lerpf(1.0, carpan, 0.5) * (1.0 - yenilgi * float(pay.hasar))
	durum = Durum.SAHNE
	govde.cirpma = 9.0
	govde.hiz = 9.0
	_ses = Ses.dongu(self, "vizilti_agir", -4.0, 9.0)
	_oda_isigi = OmniLight3D.new()
	_oda_isigi.light_color = renk
	_oda_isigi.omni_range = 7.0
	_oda_isigi.light_energy = 0.0
	add_child(_oda_isigi)
	for g: GeometryInstance3D in govde.find_children("*", "GeometryInstance3D", true, false):
		g.visibility_range_begin = 1.0      # yakın plan çekimlerde silikleşmesin
		g.visibility_range_begin_margin = 0.6
	_hazirla()


## Alt sınıfın kendi hazırlığı: saldirilar, esikler, parçalar.
func _hazirla() -> void:
	pass


## Giriş sahnesinden sonra dövüşü başlatır.
func basla() -> void:
	uyanik = true
	Ekran.gostergeler.boss = self
	gec(Durum.DOLANIR)
	_sira = 0.8


func kukre() -> void:
	Ses.cal("kukre", global_position, 4.0)
	Efekt.sars(0.5)
	govde.vuruldu(-ileri(), 0.6)
	Efekt.sac("polen", global_position, 14, Vector3.UP, 5.0, 0.95, 1.6, yaricap)


# --- akıl ------------------------------------------------------------------

func _davran(dt: float) -> void:
	var hedef := _hedef_nokta()
	_oda_isigi.light_energy = lerpf(_oda_isigi.light_energy, 2.5 * govde.parlama, 8.0 * dt)
	if _ses:
		_ses.pitch_scale = lerpf(_ses.pitch_scale, 1.3 if durum == Durum.HAZIRLANIR else 0.9 + velocity.length() * 0.02, 5.0 * dt)
	match durum:
		Durum.DOLANIR:
			_dolan(dt, hedef)
		Durum.HAZIRLANIR:
			var u := clampf(ani / (float(saldirilar[saldiri].uyari) * _uyari_carpani()), 0.0, 1.0)
			govde.parlama = smoothstep(0.0, 0.4, u) * (0.75 + 0.25 * sin(ani * 30.0))
			call("_hazirlan_" + saldiri, u, dt)
			if u >= 1.0 and durum == Durum.HAZIRLANIR:
				_degdi = false
				_sayi = 0
				gec(Durum.SALDIRIR)
				if has_method("_basla_" + saldiri):
					call("_basla_" + saldiri)
		Durum.SALDIRIR:
			if call("_saldir_" + saldiri, dt) and durum == Durum.SALDIRIR:
				gec(Durum.TOPARLANIR)
		Durum.TOPARLANIR:
			_toparlan(dt, hedef)
		_:
			velocity = velocity.lerp(Vector3.ZERO, 1.0 - exp(-5.0 * dt))


func _dolan(dt: float, hedef: Vector3) -> void:
	_durus_sifirla()
	_aci += _taraf * dt * 0.5
	var yer := hedef + Vector3(cos(_aci), 0.0, sin(_aci)) * uzaklik
	if Dovus.arena_yaricapi > 0.0:
		yer = Dovus.arena_merkezi + ((yer - Dovus.arena_merkezi) * Vector3(1, 0, 1)).limit_length(Dovus.arena_yaricapi - yaricap)
	yer.y = Mekan.zemin_yuksekligi(yer) + yukseklik + 0.25 * sin(ani * 1.6)
	_suzul(yer, suzulme, dt, 3.0)
	_don(hedef, 3.2, dt)
	if randf() < dt * 0.25:
		_taraf = -_taraf
	_sira -= dt
	if _sira <= 0.0 and _saldirabilir() and Dovus.sira_al(self):
		_saldiri_sec()


func _saldirabilir() -> bool:
	return _kor <= 0.0 and is_instance_valid(kahraman) and kahraman.vurulabilir()


func _saldiri_sec() -> void:
	var uygun := []
	var toplam := 0.0
	for ad: String in saldirilar:
		var s: Dictionary = saldirilar[ad]
		if s.get("evre", 1) > evre or s.get("son_evre", 99) < evre or _uzaklik() > s.get("yakin", 99.0) or ad == _onceki and saldirilar.size() > 1:
			continue
		if s.has("kosul") and not (s.kosul as Callable).call():
			continue
		uygun.append(ad)
		toplam += s.get("pay", 1.0)
	if uygun.is_empty():
		_onceki = ""
		return
	var zar := randf() * toplam
	for ad: String in uygun:
		zar -= saldirilar[ad].get("pay", 1.0)
		if zar <= 0.0 or ad == uygun[-1]:
			saldir(ad)
			return


func saldir(ad: String) -> void:
	saldiri = ad
	_onceki = ad
	gec(Durum.HAZIRLANIR)
	Ses.cal("uyari", global_position, 3.0, 0.62)


func _toparlan(dt: float, hedef: Vector3) -> void:
	_durus_sifirla()
	govde.genlik = 0.35
	govde.egim = 0.28
	velocity = velocity.lerp(Vector3(0.0, (Mekan.zemin_yuksekligi(global_position) + yaricap * 0.95 - global_position.y) * 2.2, 0.0), 1.0 - exp(-4.0 * dt))
	_don(hedef, 1.0, dt)
	if ani >= float(saldirilar[saldiri].dinlen):
		govde.genlik = 0.55
		_sira = randf_range(BEKLEME.x, BEKLEME.y) * (1.0 if evre == 1 else 0.7)
		gec(Durum.DOLANIR)


func _durus_sifirla() -> void:
	govde.egim = 0.12
	govde.karin = 0.0
	govde.bacak = 0.0
	govde.bas = Vector3.ZERO
	govde.parlama = move_toward(govde.parlama, 0.0, 0.06)


func _en_alcak() -> float:
	return yaricap * 0.80


# --- hazır saldırılar ------------------------------------------------------

## Dalış: şaha kalkar, kahramanın üstünden geçecek kadar atılır.
func _hazirlan_dalis(u: float, dt: float) -> void:
	var hedef := _hedef_nokta()
	govde.egim = lerpf(0.12, -0.62, smoothstep(0.0, 0.6, u))
	govde.bacak = 0.6 * u
	govde.karin = 0.5 * u
	var geri := ((global_position - hedef) * Vector3(1, 0, 1)).normalized()
	_suzul(hedef + geri * 6.0 + Vector3.UP * (0.5 + 0.8 * u), 5.0, dt)
	if u < 0.8:
		_don(hedef, 6.0, dt)


func _basla_dalis() -> void:
	var hedef := _hedef_nokta()
	_yon = (hedef - global_position + Vector3.DOWN * 0.1).normalized()
	_yon.y = clampf(_yon.y, -0.35, 0.1)
	Ses.cal("dalis_ari", global_position, 4.0, 0.7)


func _saldir_dalis(_dt: float) -> bool:
	govde.egim = 0.55
	govde.parlama = 0.7
	velocity = _yon * (15.0 + evre) * (1.0 if ani < 0.62 else 0.5)
	rotation.y = atan2(_yon.x, _yon.z)
	_vurmayi_dene(yaricap + 0.15, 8.0)
	if Engine.get_physics_frames() % 2 == 0:
		_dalis_izi()
	return ani > 0.8 or (is_on_wall() and ani > 0.15)


func _dalis_izi() -> void:
	Efekt.sac("kum" if Mekan.kumlu() else "duman", Vector3(global_position.x, Mekan.zemin_yuksekligi(global_position), global_position.z), 2, Vector3.UP - _yon, 2.5, 0.5)


func _vurmayi_dene(r: float, guc: float, pay := 1.0) -> void:
	if not _degdi and Dovus.kahramana_vur(Hasar.yeni(hasar * pay, "carpma", _yon if _yon.length() > 0.1 else ileri(), guc), global_position, r):
		_degdi = true


## Yere çakılma: tepeye yükselir, gölgesi kahramanı izler, sonra düşer ve halka yayar.
func _hazirlan_carpma(u: float, dt: float) -> void:
	var hedef := _hedef_nokta()
	govde.egim = lerpf(0.12, -0.35, u)
	govde.bacak = 0.8 * u
	if u < 0.72:
		_nokta = Vector3(hedef.x, Mekan.zemin_yuksekligi(hedef), hedef.z)
	elif _sayi == 0:
		_sayi = 1
		Uyari.koy(_nokta, 2.9, 0.28 * float(saldirilar[saldiri].uyari) * _uyari_carpani() + 0.26, Color(1.0, 0.3, 0.1))
	_suzul(_nokta + Vector3.UP * 7.0, 11.0, dt, 6.0)
	_don(hedef, 6.0, dt)


func _saldir_carpma(_dt: float) -> bool:
	govde.egim = 0.9
	velocity = (_nokta - global_position).normalized() * 27.0 if ani < 0.6 else Vector3.DOWN * 27.0
	if global_position.y > Mekan.zemin_yuksekligi(global_position) + _en_alcak() + 0.35 and ani < 1.0:
		return false
	velocity = Vector3.ZERO
	_yon = _hedef_nokta() - global_position
	_vurmayi_dene(2.6, 10.0)
	Efekt.sac("kum" if Mekan.kumlu() else "duman", _nokta, 30, Vector3.UP, 6.0, 0.95, 1.7, 1.2)
	Efekt.sars(0.8, _nokta)
	Ses.cal("gumbur", _nokta, 3.0)
	SokDalgasi.yay(_nokta, hasar * 0.6, 7.0 + evre * 1.5, renk, "kum" if Mekan.kumlu() else "duman")
	_carpma_izi(_nokta)
	return true


func _carpma_izi(_yer: Vector3) -> void:
	pass


## Mermi yağmuru: havaya fırlattıkları kahramanın çevresine düşer.
func _hazirlan_yagmur(u: float, dt: float) -> void:
	var hedef := _hedef_nokta()
	govde.egim = lerpf(0.12, -0.8, u)
	govde.karin = 1.2 * u
	_suzul(global_position + ((global_position - hedef) * Vector3(1, 0, 1)).normalized() + Vector3.UP * (hedef.y + 2.6 - global_position.y), 3.0, dt)
	_don(hedef, 4.0, dt)


func _saldir_yagmur(dt: float) -> bool:
	var kac: int = saldirilar.yagmur.get("sayi", 6) + evre
	velocity = velocity.lerp(Vector3.ZERO, 1.0 - exp(-5.0 * dt))
	_don(_hedef_nokta(), 3.0, dt)
	if ani > 0.15 * _sayi and _sayi < kac:
		var h := _hedef_nokta()
		var yer := h + (Vector3.ZERO if _sayi % 3 == 0 else Vector3(randf_range(-3.6, 3.6), 0.0, randf_range(-3.6, 3.6)))
		if _sayi % 3 == 0 and is_instance_valid(kahraman):
			yer += kahraman.velocity * Vector3(1, 0, 1) * 0.6
		_sayi += 1
		govde.vuruldu(Vector3.UP, 0.3)
		var m := Mermi.firlat(_mermi_modeli(), global_position + Vector3.UP * yaricap * 0.8, yer, randf_range(0.95, 1.25), hasar * 0.7, 1.35, renk.lerp(Color(1.0, 0.25, 0.08), 0.6))
		m.indi = _mermi_indi
		Ses.cal("firlat", global_position, 0.0, 0.8)
	return _sayi >= kac and ani > 0.15 * kac + 0.5


func _mermi_modeli() -> Node3D:
	return Node3D.new()


func _mermi_indi(_yer: Vector3) -> void:
	pass


## Savurma: yakındaki kahramana dönerek vurur.
func _hazirlan_savur(u: float, dt: float) -> void:
	govde.egim = lerpf(0.12, 0.35, u)
	govde.yatis = 0.5 * u
	velocity = velocity.lerp(Vector3.ZERO, 1.0 - exp(-6.0 * dt))
	_suzul(_hedef_nokta() + ((global_position - _hedef_nokta()) * Vector3(1, 0, 1)).normalized() * 2.4 + Vector3.UP * 0.4, 4.5, dt)
	if _sayi == 0:
		_sayi = 1
		Uyari.koy(Vector3(global_position.x, Mekan.zemin_yuksekligi(global_position), global_position.z), 3.4, float(saldirilar[saldiri].uyari) * _uyari_carpani(), renk)


func _basla_savur() -> void:
	Ses.cal("savur", global_position, 4.0, 0.6)
	Efekt.sac("kum" if Mekan.kumlu() else "duman", global_position - Vector3.UP, 16, Vector3.UP, 4.0, 0.95, 1.3, 1.5)


func _saldir_savur(dt: float) -> bool:
	rotation.y += dt * 17.0
	velocity = velocity.lerp(Vector3.ZERO, 1.0 - exp(-8.0 * dt))
	_yon = _hedef_nokta() - global_position
	if ani > 0.06:
		_vurmayi_dene(3.0, 9.0)
	if ani > 0.42:
		govde.yatis = 0.0
		return true
	return false


# --- hasar ve evreler ------------------------------------------------------

func _vuruldu(h: Hasar) -> void:
	super(h)
	while evre <= esikler.size() and can_payi() < esikler[evre - 1] and can > 0.0:
		evre += 1
		_evreye_gec()
		evre_degisti.emit(evre)


## Evre değişince kısa bir an sersemler, kükrer ve hızlanır.
func _evreye_gec() -> void:
	sersemlet(1.0)
	Efekt.yavaslat(0.3, 0.6)
	Efekt.sac("yildiz", global_position, 26, Vector3.UP, 5.0, 1.0, 1.4, yaricap)
	Ekran.parla(renk, 0.25, 0.4)
	kukre()
	suzulme += 0.8


func _sersemlet_icin(h: Hasar) -> void:
	if durum == Durum.SAHNE or durum == Durum.YENILDI:
		return
	if h.tur in ["bopcu", "guc"] and durum != Durum.SALDIRIR:
		sersemlet(0.9)


func sersemlet(sure: float) -> void:
	super(sure)
	govde.takla = Vector3.ZERO
	govde.yatis = 0.0


func tut(_sure: float) -> void:
	yavaslat(1.0)


func iyiles(miktar: float) -> void:
	can = minf(en_cok_can, can + miktar)


## Botun kaçacağı nokta: çakılma işaretinin dışı ya da dökülen eşyanın yanı.
func bot_nokta(k: Kahraman) -> Vector3:
	if saldiri == "carpma" and durum == Durum.HAZIRLANIR and ani > 0.5 * float(saldirilar.carpma.uyari):
		var f := (k.global_position - _nokta) * Vector3(1, 0, 1)
		return _nokta + (f.normalized() if f.length() > 0.2 else Vector3.RIGHT) * 6.0
	if durum in [Durum.DOLANIR, Durum.TOPARLANIR]:
		for g: Ganimet in get_tree().get_nodes_in_group("ganimet"):
			if g.sahip == self and g.etkilesebilir() and g.global_position.distance_to(k.global_position) < 4.5 and g._yas > 3.0:
				return g.global_position
	return Vector3.INF


# --- yenilme ---------------------------------------------------------------

func _yenil(h: Hasar) -> void:
	durum = Durum.YENILDI
	ani = 0.0
	collision_layer = 0
	velocity = Vector3.ZERO
	Dovus.ayril(self)
	Oyun.deneyim_ver(int(bilgi.deneyim))
	Ekran.gostergeler.boss = null
	Dovus.dusman_oldu.emit(self)
	Efekt.yavaslat(0.18, 1.3)
	Ses.ozel_muzik("")
	_yikil(h)


## Boss'un sonu: titrer, içinden ışık taşar, malzemesine dağılır. Ardından öz ve güç gösterilir.
func _yikil(_h: Hasar) -> void:
	set_physics_process(false)
	Sinema.basla()
	var k := Dovus.kahraman
	var yan := ((k.global_position - global_position) * Vector3(1, 0, 1)).normalized() if is_instance_valid(k) else Vector3.BACK
	Sinema.kamera(global_position + yan * 5.5 + yan.cross(Vector3.UP) * 2.0 + Vector3.UP * 0.8, self, 46.0)
	Sinema.kamera(global_position + yan * 3.8 + yan.cross(Vector3.UP) * 1.2 + Vector3.UP * 0.4, self, 40.0, 1.7)
	Ses.cal("kukre", global_position, 5.0, 1.25)
	var t := 0.0
	while t < 1.7 and not Sinema.atla:
		t += get_process_delta_time()
		govde.parlama = t
		govde.position = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.05 * t
		_oda_isigi.light_energy = 4.0 * t
		if randf() < 0.4:
			Efekt.sac("yildiz", global_position, 1, Vector3.UP, 5.0, 1.0, 1.5, yaricap)
		await get_tree().process_frame
	Efekt.sac("polen", global_position, 40, Vector3.UP, 6.0, 0.95, 2.2, yaricap)
	Efekt.sac("zerre", global_position, 90, Vector3.UP, 8.0, 0.95, 1.6, yaricap)
	Efekt.sac("yildiz", global_position, 40, Vector3.UP, 7.0, 1.0, 1.8, yaricap)
	Efekt.sars(1.0)
	Ekran.parla(Color(1.0, 0.92, 0.75), 0.7, 0.7)
	Ses.cal("patla", global_position, 6.0)
	Ses.cal("muzik_zafer")
	govde.visible = false
	_parcalan()
	ganimet_sac(bilgi, global_position)
	await Sinema.bekle(1.5)
	if ganimet and bilgi.has("oz"):
		await _odul_ver()
	await Sinema.bitir(0.6)
	oldu.emit()
	queue_free()


## Alt sınıf: gövdesi hangi malzemedense ona dağılır.
func _parcalan() -> void:
	pass


## Boss'un parasını ve kılıcının malzemesini saçar; hepsi kahramana kendiliğinden uçar.
static func ganimet_sac(boss_bilgisi: Dictionary, yer: Vector3) -> void:
	var para := int(boss_bilgisi.get("para", 0))
	for i in mini(para, 10):
		Ganimet.birak("para", para / 10 + (1 if i < para % 10 else 0), yer, 1.3).gelir = true
	for ad: String in boss_bilgisi.get("dusen", {}):
		var kalan := int(boss_bilgisi.dusen[ad])
		while kalan > 0:
			Ganimet.birak(ad, mini(kalan, 2), yer, 1.4).gelir = true
			kalan -= 2


func _odul_ver() -> void:
	var esya: Dictionary = Veri.al("esyalar")[bilgi.oz]
	Oyun.ekle(bilgi.oz)
	if bilgi.guc in Oyun.gucler:
		return
	Oyun.guc_ver(bilgi.guc)
	var g: Dictionary = Veri.al("gucler")[bilgi.guc]
	if is_instance_valid(kahraman):
		await Odul.goster(bilgi.oz, g.ad, "%s   Kullanmak için %s" % [g.aciklama, Ayarlar.tus_adi("ozel_guc")], Veri.renk(esya.renk), 3.0)
