class_name Kralice
extends Boss
## Kraliçe Arı. Önce tahtından şövalyelerini gönderir, sonra kendi iner. İkinci evrede yenilen boss'ların parçalarını
## zırh diye kuşanır: her parça bir boss'un saldırısını verir, kırılınca saldırı da gider. Son evrede zırhsız ve hızlıdır;
## o sırada ablanın kafesi düşer, abla dövüşe katılır.

signal yoruldu                       ## dövüş bitti, küçülüp yere indi; sahneyi mekân sürdürür

const DALGALAR := [
	[["sovalye_kilic", -4.0], ["sovalye_mizrak", 4.0]],
	[["muhafiz", 0.0], ["igneci", -6.0], ["igneci", 6.0]]]
const PARCALAR := ["kum", "bal", "demir", "komur", "para"]      # kırılma sırası
const ZIRH := {
	"kum": ["Cam omuzluklar", Color(0.55, 0.85, 1.0), "tane"],
	"bal": ["Bal karınlık", Color(1.0, 0.62, 0.12), "bal"],
	"demir": ["Demir miğfer", Color(0.75, 0.80, 0.90), "kivilcim"],
	"komur": ["Kor kabuk", Color(1.0, 0.42, 0.10), "kor"],
	"para": ["Para göğüslük", Color(1.0, 0.80, 0.25), "kivilcim"]}
const ZIRH_PAYI := 0.6                ## zırhlıyken hafif vuruşların payı
const CAGIRMA_ARASI := 17.0
const MOR := Color(0.72, 0.38, 1.0)
const ALTIN := Color(1.0, 0.76, 0.26)

var taht := Vector3.ZERO              ## dalgalar sürerken durduğu yer
var kafes: Kafes
var giyili: Array[String] = []

var _tahtta := false
var _dalga := -1
var _muhafizlar: Array[Dusman] = []
var _cagirma := 6.0
var _dalis_no := 0
var _soylenen := {}


func _hazirla() -> void:
	renk = ALTIN
	esikler = [0.66, 0.33]
	uzaklik = 5.2
	yukseklik = 2.0
	saldirilar = {
		"dalis": {"uyari": 0.85, "dinlen": 1.4, "son_evre": 2, "pay": 1.1},
		"savur": {"uyari": 0.75, "dinlen": 1.2, "yakin": 5.5, "pay": 1.2},
		"saplama": {"uyari": 1.0, "dinlen": 2.1, "pay": 1.2},
		"igne": {"uyari": 0.8, "dinlen": 1.0, "pay": 0.9},
		"yagmur": {"uyari": 0.85, "dinlen": 1.2, "sayi": 4, "kosul": func() -> bool: return evre != 2 or "bal" in giyili},
		"cagir": {"uyari": 0.9, "dinlen": 0.6, "son_evre": 2, "pay": 1.4, "kosul": func() -> bool: return _cagirma <= 0.0 and _yasayan() == 0},
		"hortum": {"uyari": 0.95, "dinlen": 1.2, "evre": 2, "son_evre": 2, "pay": 1.5, "kosul": func() -> bool: return "kum" in giyili and get_tree().get_nodes_in_group("hortum").is_empty()},
		"carpma": {"uyari": 1.2, "dinlen": 1.9, "evre": 2, "pay": 1.2, "kosul": func() -> bool: return evre == 3 or "demir" in giyili},
		"halka": {"uyari": 1.0, "dinlen": 1.7, "evre": 2, "son_evre": 2, "pay": 1.2, "kosul": func() -> bool: return "komur" in giyili},
		"yuvarla": {"uyari": 0.75, "dinlen": 1.1, "evre": 2, "son_evre": 2, "pay": 1.3, "kosul": func() -> bool: return "para" in giyili},
		"uclu": {"uyari": 0.8, "dinlen": 1.7, "evre": 3, "pay": 2.0},
	}
	for ad: String in PARCALAR:
		_zirh_goster(ad, false)


func _zirh_goster(ad: String, acik: bool) -> void:
	var p := govde.parca("zirh_" + ad)
	if p:
		p.visible = acik


# --- birinci evre: şövalyeler ----------------------------------------------

## Dalgalar bir kez oynanır; yeniden denenen dövüşte Kraliçe hemen iner. Son evreyi gören oyuncu ikinciden başlar.
func basla() -> void:
	uyanik = true
	Ekran.gostergeler.boss = self
	if Oyun.oldu("kralice:evre3"):
		can = en_cok_can * esikler[0]
		_ilerle()
		gec(Durum.DOLANIR)
		_sira = 1.6
	elif Oyun.oldu("kralice:evre2") or taht == Vector3.ZERO:
		super()
	else:
		gec(Durum.SAHNE)
		_tahtta = true
		_gonder()


func _gonder() -> void:
	_dalga += 1
	if _dalga >= DALGALAR.size():
		_in()
		return
	Ses.cal("kukre", global_position, 0.0, 1.35)
	govde.silah = Vector3(0.0, 0.5, 0.5)
	for k: Array in DALGALAR[_dalga]:
		_uret(k[0], taht + Vector3(k[1], 1.0, 6.0))
	await get_tree().create_timer(0.8).timeout
	govde.silah = Vector3.ZERO


## Kraliçe'nin çağırdığı arı: eşya bırakmaz, dövüş bitince çekilir.
func _uret(ad: String, yer: Vector3) -> void:
	var d := Dusman.uret(ad)
	d.ganimetsiz = true
	Mekan.ekle(d, yer)
	d.uyandir()
	d.oldu.connect(_eksildi.bind(d.get_instance_id()))
	Efekt.sac("polen", yer, 16, Vector3.UP, 4.0, 0.9, 1.6, 0.6)
	_muhafizlar.append(d)


func _yasayan() -> int:
	return _muhafizlar.filter(func(d: Variant) -> bool: return is_instance_valid(d) and d.durum != Durum.YENILDI).size()


func _eksildi(_no: int) -> void:
	if not _tahtta or _yasayan() > 0:
		return
	_muhafizlar.clear()
	await get_tree().create_timer(1.1).timeout
	if is_inside_tree() and _tahtta and not Dovus.dur:
		_gonder()


## Tahtından iner.
func _in() -> void:
	_tahtta = false
	_soyle("Beceriksizler! Kendim hallederim!")
	kukre()
	gec(Durum.DOLANIR)
	_sira = 1.4


## Dövüş sürerken söylediği söz; oyunu durdurmaz.
func _soyle(metin: String) -> void:
	if not Sinema.acik:
		Sinema.konus("kralice", metin, 2.2)


func _davran(dt: float) -> void:
	if _tahtta:
		_suzul(taht + Vector3(0.0, 0.22 * sin(ani * 1.5), 0.0), 6.0, dt, 3.0)
		_don(_hedef_nokta(), 2.5, dt)
		govde.egim = 0.0
		return
	_cagirma -= dt
	super(dt)


func _durus_sifirla() -> void:
	super()
	govde.silah = Vector3.ZERO
	govde.silah_don = Vector3.ZERO


# --- asa -------------------------------------------------------------------

## Saplama: yükselir, asasını gösterdiği yere saplar. Asa bir süre yerde takılı kalır; vurmanın tam sırasıdır.
func _hazirlan_saplama(u: float, dt: float) -> void:
	var hedef := _hedef_nokta()
	govde.egim = lerpf(0.12, -0.75, smoothstep(0.0, 0.7, u))
	govde.silah = Vector3(0.0, 1.2, -0.6) * smoothstep(0.1, 0.8, u)
	govde.bacak = 0.5 * u
	if u < 0.62:
		_nokta = Vector3(hedef.x, Mekan.zemin_yuksekligi(hedef), hedef.z)
	elif _sayi == 0:
		_sayi = 1
		Uyari.koy(_nokta, 2.2, 0.38 * float(saldirilar.saplama.uyari) * _uyari_carpani() + 0.14, renk.lerp(Color(1.0, 0.25, 0.1), 0.6))
	var geri := ((global_position - _nokta) * Vector3(1, 0, 1)).normalized()
	_suzul(_nokta + geri * 4.4 + Vector3.UP * 3.0, 9.0, dt, 6.0)
	_don(_nokta, 9.0, dt)


func _basla_saplama() -> void:
	_sayi = 0
	Ses.cal("savur", global_position, 3.0, 0.75)


func _saldir_saplama(_dt: float) -> bool:
	govde.egim = 1.0
	govde.silah = Vector3(0.0, -0.4, 1.6)
	var geri := ((global_position - _nokta) * Vector3(1, 0, 1)).normalized()
	var yer := _nokta + geri * 3.4 + Vector3.UP * 1.9
	velocity = (yer - global_position).limit_length(1.0) * 26.0
	if ani > 0.14 and _sayi == 0:
		_sayi = 1
		_yon = _nokta - global_position
		if Dovus.kahramana_vur(Hasar.yeni(hasar, "carpma", _yon * Vector3(1, 0, 1), 9.0), _nokta + Vector3.UP * 0.6, 2.2):
			_degdi = true
		Efekt.sac("polen", _nokta, 26, Vector3.UP, 5.0, 0.8, 1.6, 0.8)
		Efekt.sac("kivilcim", _nokta + Vector3.UP * 0.2, 18, Vector3.UP, 7.0, 0.8)
		Efekt.sars(0.55, _nokta)
		Ses.cal("saplan", _nokta, 4.0, 0.6)
		SokDalgasi.yay(_nokta, hasar * 0.5, 5.5 + evre, renk, "polen")
	return ani > 0.30


func _toparlan(dt: float, hedef: Vector3) -> void:
	super(dt, hedef)
	if saldiri == "saplama" and durum == Durum.TOPARLANIR:      # asasını çekiştirir
		govde.egim = 0.75 + 0.12 * sin(ani * 17.0)
		govde.silah = Vector3(0.0, -0.4, 1.2)
		govde.yatis = 0.10 * sin(ani * 11.0)
	elif durum == Durum.DOLANIR:
		govde.yatis = 0.0


## İğne yelpazesi: karnını kıvırır, önüne iğneler saçar.
func _hazirlan_igne(u: float, dt: float) -> void:
	var hedef := _hedef_nokta()
	govde.egim = lerpf(0.12, -0.6, smoothstep(0.0, 0.7, u))
	govde.karin = 1.3 * smoothstep(0.1, 0.8, u)
	var geri := ((global_position - hedef) * Vector3(1, 0, 1)).normalized()
	_suzul(hedef + geri * 7.0 + Vector3.UP * 0.9, 5.0, dt)
	_don(hedef, 6.0, dt)


func _saldir_igne(dt: float) -> bool:
	velocity = velocity.lerp(-ileri() * 1.5, 1.0 - exp(-6.0 * dt))
	_don(_hedef_nokta(), 4.0, dt)
	var kac := 2 if evre < 3 else 3
	if _sayi < kac and ani > 0.42 * _sayi:
		var cikis := global_position + ileri() * yaricap - Vector3.UP * 0.4
		var y := (_hedef_nokta() - cikis).normalized()
		var n := 5 if _sayi % 2 == 0 else 4
		_sayi += 1
		for i in n:
			(Mekan.ekle(Ok.new(), cikis) as Ok).igne_at(y.rotated(Vector3.UP, (i - (n - 1) * 0.5) * 0.24), hasar * 0.55, 12.0 + evre)
		govde.vuruldu(-ileri(), 0.4)
		Ses.cal("firlat", global_position, 1.0, 1.3)
	return _sayi >= kac and ani > 0.42 * kac + 0.15


## Muhafız çağırır.
func _hazirlan_cagir(u: float, dt: float) -> void:
	velocity = velocity.lerp(Vector3.UP * 0.8, 1.0 - exp(-4.0 * dt))
	govde.egim = lerpf(0.12, -0.5, u)
	govde.silah = Vector3(0.0, 1.4 * u, 0.3 * u)
	_don(_hedef_nokta(), 4.0, dt)


func _basla_cagir() -> void:
	_cagirma = CAGIRMA_ARASI
	Ses.cal("kukre", global_position, 1.0, 1.35)
	if evre == 1:
		_uret("muhafiz", global_position + Vector3.UP * 5.0 - ileri() * 2.0)
	else:
		for i in 2:
			_uret("igneci", global_position + Vector3.UP * 5.0 + ileri().cross(Vector3.UP) * (3.0 if i else -3.0))
	_soyle(["Muhafız! Buraya!", "Kovanım! Kraliçenizi koruyun!"][mini(evre - 1, 1)])


func _saldir_cagir(_dt: float) -> bool:
	velocity *= 0.9
	return ani > 0.3


# --- ikinci evre: çalınmış zırh ----------------------------------------------

func _evreye_gec() -> void:
	_ilerle()
	if evre == 2:
		super()
	else:
		_zirhsiz()


## Evrenin kalıcı yanı: rengi, zırhı ve oyuncunun yeniden denemede başlayacağı yer.
func _ilerle() -> void:
	evre = maxi(evre, 2)
	Oyun.isaretle("kralice:evre%d" % evre)
	if evre == 2:
		renk = MOR
		_oda_isigi.light_color = MOR
		giyili.assign(PARCALAR)
		_kusan()


## Parçalar çevresinden uçup gelir, bedenine oturur.
func _kusan() -> void:
	_soyle("En güçlü arılarımı yendin... Ama güçleri bende!")
	Ekran.ogret([["bopcu", "Zırhını en çabuk bopçu ve dalış kırar"]], 7.0)
	for i in PARCALAR.size():
		var ad: String = PARCALAR[i]
		await get_tree().create_timer(0.16).timeout
		if not is_inside_tree() or evre != 2:
			return
		_zirh_goster(ad, true)
		govde.ezilme = 0.4
		Efekt.sac(ZIRH[ad][2], global_position, 18, Vector3.UP, 5.0, 1.0, 1.2, 1.0)
		Ses.cal("metal", global_position, 2.0, 0.6 + 0.12 * i)


func _zayiflik(h: Hasar) -> float:
	return ZIRH_PAYI if not giyili.is_empty() and not h.agir and h.tur not in ["bopcu", "dalis", "guc"] else 1.0


func _vuruldu(h: Hasar) -> void:
	super(h)
	if not giyili.is_empty():
		Efekt.sac(ZIRH[giyili[0]][2], h.yer, 8, h.yon + Vector3.UP, 5.0, 0.7)
	var pay: float = (esikler[0] - esikler[1]) / PARCALAR.size()
	while evre == 2 and giyili.size() > 1 and can_payi() < esikler[1] + pay * (giyili.size() - 1):
		_kir(h.yon)


## Sıradaki zırh parçası kopar; onunla gelen saldırı da biter.
func _kir(yon: Vector3) -> void:
	var ad: String = giyili.pop_front()
	_firlat_parca("zirh_" + ad, yon * randf_range(3.0, 6.0) + Vector3(randf_range(-3, 3), randf_range(6, 9), randf_range(-3, 3)))
	Efekt.sac(ZIRH[ad][2], global_position, 30, Vector3.UP, 7.0, 0.9, 1.4, 1.0)
	Efekt.sac("yildiz", global_position, 14, Vector3.UP, 5.0, 1.0, 1.2, yaricap)
	Ses.cal("kalkan_acil", global_position, 3.0, 0.8)
	if ad == "kum":
		Ses.cal("cam", global_position, 2.0)
	Efekt.sars(0.4)
	Ekran.bildir("%s kırıldı!" % ZIRH[ad][0], ZIRH[ad][1])
	if durum != Durum.SALDIRIR:
		sersemlet(1.2)


func _hazirlan_hortum(u: float, dt: float) -> void:
	govde.egim = lerpf(0.12, -0.5, u)
	govde.takla.y = 13.0 * u
	velocity = velocity.lerp(Vector3.UP * 0.8, 1.0 - exp(-4.0 * dt))
	if randf() < 0.6:
		var a := randf() * TAU
		Efekt.sac("kum", global_position + Vector3(cos(a), -0.6, sin(a)) * 1.6, 1, Vector3(-sin(a), 0.7, cos(a)), 5.0, 0.2, 1.2)


func _basla_hortum() -> void:
	govde.takla = Vector3.ZERO
	Ses.cal("kukre", global_position, 0.0, 1.4)
	for i in 2:
		var a := rotation.y + (i - 0.5) * 1.5
		Hortum.cikar(global_position + Vector3(sin(a), 0, cos(a)) * 2.4, hasar * 0.4, 7.0).add_to_group("hortum")


func _saldir_hortum(_dt: float) -> bool:
	velocity *= 0.92
	return ani > 0.4


## Kor halkaları: Kömür Arısı'nınki gibi, üstünden atlanır.
func _hazirlan_halka(u: float, dt: float) -> void:
	velocity = velocity.lerp(Vector3.UP * 0.6, 1.0 - exp(-4.0 * dt))
	govde.yatis = 0.35 * sin(ani * 20.0) * u
	govde.bacak = 0.8 * u
	if randf() < u:
		Efekt.sac("kor", global_position, 1, Vector3.UP, 2.5, 0.8, 1.2, yaricap)


func _saldir_halka(dt: float) -> bool:
	rotation.y += dt * 9.0
	velocity = velocity.lerp(Vector3.ZERO, 1.0 - exp(-5.0 * dt))
	govde.yatis = 0.0
	if ani > 0.6 * _sayi and _sayi < 3:
		_sayi += 1
		SokDalgasi.yay(_yerde(), hasar * 0.5, 13.0, ZIRH.komur[1], "kor")
		Ses.cal("gumbur", global_position, 0.0, 1.2)
		Efekt.sars(0.4, global_position)
	return ani > 1.9


func _yerde() -> Vector3:
	return Vector3(global_position.x, Mekan.zemin_yuksekligi(global_position), global_position.z)


func _hazirlan_yuvarla(u: float, dt: float) -> void:
	govde.egim = lerpf(0.12, -0.4, u)
	govde.yatis = sin(ani * 26.0) * 0.12 * u
	velocity = velocity.lerp(Vector3.ZERO, 1.0 - exp(-4.0 * dt))
	_don(_hedef_nokta(), 5.0, dt)


func _saldir_yuvarla(_dt: float) -> bool:
	while _sayi < 3 and ani > 0.2 * _sayi:
		var y := (_hedef_nokta() - global_position) * Vector3(1, 0, 1)
		y = y.normalized().rotated(Vector3.UP, [0.0, 0.42, -0.42][_sayi])
		_sayi += 1
		var yer := global_position + y * (yaricap + 0.6)
		yer.y = Mekan.zemin_yuksekligi(yer) + 1.1
		Yuvarlanan.yuvarla(Mekan.model_ac("para"), yer, y, 1.15, 12.0, hasar * 0.6)
		Ses.cal("para_yagmuru", global_position, -2.0, 1.2)
	govde.yatis = 0.0
	return ani > 0.9


# --- üçüncü evre -------------------------------------------------------------

## Kalan zırh parçalanır; tavandaki kafes düşüp çatlar, abla kurtulur.
func _zirhsiz() -> void:
	while not giyili.is_empty():
		var ad: String = giyili.pop_front()
		_firlat_parca("zirh_" + ad, Vector3(randf_range(-6, 6), randf_range(6, 10), randf_range(-6, 6)))
	renk = Color(1.0, 0.36, 0.24)
	_oda_isigi.light_color = renk
	suzulme += 1.8
	uzaklik = 4.6
	govde.cirpma = 15.0
	Efekt.yavaslat(0.3, 0.5)
	Efekt.sac("yildiz", global_position, 40, Vector3.UP, 8.0, 1.0, 1.6, yaricap)
	Efekt.sac("tane", global_position, 40, Vector3.UP, 8.0, 1.0, 1.4, yaricap)
	Ses.cal("cam_dokul", global_position, 3.0)
	Ses.cal("kalkan_acil", global_position, 5.0, 0.6)
	Ekran.parla(renk, 0.3, 0.4)
	kukre()
	sersemlet(1.6)
	if is_instance_valid(kafes) and not kafes.dustu:
		_kafes_duser()


func _kafes_duser() -> void:
	await get_tree().create_timer(0.5).timeout
	if not is_instance_valid(kafes) or durum == Durum.YENILDI:
		return
	Sinema.basla(false)
	var yer := kafes.global_position
	var orta := (Dovus.arena_merkezi - yer) * Vector3(1, 0, 1)
	var dip := Vector3(yer.x, Mekan.zemin_yuksekligi(yer), yer.z)
	Sinema.kamera(dip + orta.normalized() * 7.2 + Vector3.UP * 2.0, kafes.govde(), 52.0)
	await kafes.dus()
	await Sinema.bekle(0.35)
	kafes.abla.dovus(self)
	await Sinema.bitir(0.25)
	Sinema.konus("prenses", "Kardeşim! Birlikte yapabiliriz!", 2.4)
	Ekran.bildir("Ablan kurtuldu, yanında dövüşüyor!", Tema.YESIL)


## Üçlü dalış: her birinden önce gözleri parlar, yeniden nişan alır.
func _hazirlan_uclu(u: float, dt: float) -> void:
	_hazirlan_dalis(u, dt)


func _basla_uclu() -> void:
	_dalis_no = 0
	_basla_dalis()


func _saldir_uclu(dt: float) -> bool:
	const ATILMA := 0.62
	const NISAN := 0.62
	var u := ani - _dalis_no * (ATILMA + NISAN)
	if u < ATILMA:
		govde.egim = 0.55
		govde.parlama = 0.7
		velocity = _yon * 18.0
		rotation.y = atan2(_yon.x, _yon.z)
		_vurmayi_dene(yaricap + 0.1, 8.0, 0.8)
		if Engine.get_physics_frames() % 2 == 0:
			_dalis_izi()
		return false
	if _dalis_no >= 2:
		return true
	# durur, döner, gözleri yeniden parlar
	var v := (u - ATILMA) / NISAN
	velocity = velocity.lerp(Vector3.UP * 0.8, 1.0 - exp(-9.0 * dt))
	govde.egim = lerpf(0.4, -0.6, v)
	govde.parlama = smoothstep(0.1, 0.6, v) * (0.75 + 0.25 * sin(ani * 30.0))
	if v < 0.8:
		_don(_hedef_nokta(), 12.0, dt)
	if v >= 1.0:
		_dalis_no += 1
		_degdi = false
		ani = _dalis_no * (ATILMA + NISAN)
		_basla_dalis()
	return false


func _dalis_izi() -> void:
	super()
	Efekt.sac("polen", global_position, 1, Vector3.UP, 1.5, 0.6, 1.2, yaricap * 0.6)
	if "komur" in giyili:
		Efekt.sac("kor", global_position, 2, Vector3.UP, 2.0, 0.6)


func _mermi_modeli() -> Node3D:
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.38
	s.height = 0.90
	m.mesh = s
	m.material_override = load("res://malzeme/bal_koyu.tres")
	return m


func _mermi_indi(yer: Vector3) -> void:
	Efekt.sac("bal", yer + Vector3.UP * 0.2, 14, Vector3.UP, 4.0, 0.9)
	var b: BalBirikintisi = Mekan.ekle(BalBirikintisi.new(), Vector3(yer.x, Mekan.zemin_yuksekligi(yer + Vector3.UP * 0.5) + 0.02, yer.z))
	b.kur(1.2, 4.5 if evre == 2 else 2.8)


func bot_nokta(k: Kahraman) -> Vector3:
	if saldiri == "saplama" and durum == Durum.HAZIRLANIR and _sayi > 0:
		var f := (k.global_position - _nokta) * Vector3(1, 0, 1)
		return _nokta + (f.normalized() if f.length() > 0.2 else Vector3.RIGHT) * 5.0
	for h: Node3D in get_tree().get_nodes_in_group("hortum"):
		var f := (k.global_position - h.global_position) * Vector3(1, 0, 1)
		if f.length() < 3.6:
			return k.global_position + f.normalized().rotated(Vector3.UP, 0.8) * 4.0
	return super(k)


# --- son ---------------------------------------------------------------------

func _yenil(h: Hasar) -> void:
	for d: Variant in _muhafizlar:
		if is_instance_valid(d) and d.durum != Durum.YENILDI:
			_cekilsin(d)
	_muhafizlar.clear()
	for s: Node in get_tree().get_nodes_in_group("hortum"):
		s.queue_free()
	super(h)


## Kraliçesi yenilen arı silahını indirir, uçup gider.
static func _cekilsin(d: Dusman) -> void:
	Dovus.ayril(d)
	d.collision_layer = 0
	d.set_physics_process(false)
	d.govde.parlama = 0.0
	var t := d.create_tween()
	t.tween_property(d, "global_position", d.global_position + Vector3(randf_range(-4, 4), 14.0, randf_range(-4, 4)), 2.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(d.queue_free)


## Tacı düşer, çalınmış güç içinden akar gider; geriye küçük, yorgun bir arı kalır. Sahneyi mekân sürdürür.
func _yikil(_h: Hasar) -> void:
	set_physics_process(false)
	Sinema.basla()
	var k := Dovus.kahraman
	var orta := Dovus.arena_merkezi if Dovus.arena_yaricapi > 0.0 else _yerde()
	var yer := _yerde()
	if (yer - orta).length() > 5.0:      # köşede yenildiyse ortaya çekilir
		yer = Vector3(orta.x, yer.y, orta.z) + (yer - orta).limit_length(4.0) * Vector3(1, 0, 1)
	var yan := ((k.global_position - yer) * Vector3(1, 0, 1)).normalized()
	yan = yan if yan.length() > 0.5 else Vector3.BACK
	var bas := global_position
	Sinema.kamera(yer + yan * 9.0 + yan.cross(Vector3.UP) * 3.0 + Vector3.UP * 1.6, bas, 46.0)
	Sinema.kamera(yer + yan * 5.0 + yan.cross(Vector3.UP) * 1.4 + Vector3.UP * 1.1, yer + Vector3.UP * 0.9, 40.0, 3.6)
	rotation.y = atan2(yan.x, yan.z)
	govde.takla = Vector3.ZERO
	govde.egim = 0.1
	govde.silah = Vector3.ZERO
	Ses.cal("kukre", bas, 4.0, 1.2)
	_firlat_parca("bas_tac", yan * 2.4 + Vector3.UP * 7.0)
	_firlat_parca("mizrak", yan.cross(Vector3.UP) * 3.0 + Vector3.UP * 4.0)
	var t := 0.0
	const SURE := 3.4
	while t < SURE and not Sinema.atla:
		var dt := get_process_delta_time()
		t += dt
		var u := smoothstep(0.05, 0.85, t / SURE)
		global_position = bas.lerp(yer + Vector3.UP * 0.62, u) + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * 0.05 * (1.0 - u)
		govde.position = Vector3.ZERO
		_kucul(u)
		govde.genlik = lerpf(0.55, 0.14, u)
		govde.cirpma = lerpf(12.0, 3.0, u)
		govde.bas = Vector3(0.45 * u, 0, 0)
		govde.guncelle(dt, Vector3.ZERO)
		govde.parlama = 1.0 - u
		_oda_isigi.light_energy = 6.0 * (1.0 - u)
		if randf() < 0.8:
			var y := Vector3(randf_range(-1, 1), randf_range(0.2, 1), randf_range(-1, 1)).normalized()
			Efekt.sac(["zerre", "yildiz", "polen"][randi() % 3], global_position + y * 0.5, 2, y, 5.0 * (1.2 - u), 0.5, 1.3, 0.5)
		await get_tree().process_frame
	_kucul(1.0)
	global_position = yer + Vector3.UP * 0.62
	govde.parlama = 0.0
	govde.genlik = 0.14
	govde.cirpma = 3.0
	govde.bas = Vector3(0.45, 0, 0)
	_oda_isigi.light_energy = 0.0
	if _ses:
		_ses.stop()
	Efekt.sac("polen", global_position, 30, Vector3.UP, 3.0, 1.0, 1.6, 0.6)
	Ses.cal("muzik_zafer")
	set_process(true)
	oldu.emit()
	yoruldu.emit()


## Gövdesi 2,7'den 1,05'e iner.
func _kucul(u: float) -> void:
	(govde.get_child(0) as Node3D).scale = Vector3.ONE * lerpf(bilgi.olcek, 1.05, u)


## Yenildikten sonra yalnızca soluk alır; dövüşürken bedeni fizik adımı günceller.
func _process(dt: float) -> void:
	if durum == Durum.YENILDI and not is_physics_processing():
		govde.guncelle(dt, Vector3.ZERO)
