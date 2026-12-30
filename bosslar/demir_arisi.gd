extends Boss
## Demir Arı: hurdalıktan toplanmış zırhı kılıcı keser. İki bopçu ya da raydaki vagon zırhını söker;
## bir süre çıplak ve hızlıdır, sonra tavandaki mıknatısın altına uçup hurdasını geri çeker. Vagon o anda da çarpar.

const ZIRHLAR := ["zirh_govde", "zirh_bas", "zirh_karin_1", "zirh_karin_2", "zirh_karin_3"]
const CIPLAK_SURE := 9.0
const VAGON_HASARI := 0.045           ## en çok canın payı
const BUZ := Color(0.45, 0.80, 1.0)
const PAS := Color(1.0, 0.56, 0.24)

var zirhli := true
var vagon: HurdaVagonu
var miknatis: Node3D                  ## tavandan sarkan mıknatıs; alanın ortasında durur

var _katman := 2                      # zırhı sökmek için gereken bopçu
var _ciplak := 0.0
var _soylendi := -99.0
var _hurdalar: Array[Node3D] = []
var _uultu: AudioStreamPlayer3D
var _miknatis_isigi: OmniLight3D
var _cagirdi := false
var _yardimcilar: Array[Dusman] = []


func _hazirla() -> void:
	renk = PAS
	esikler = [0.66, 0.33]
	uzaklik = 5.0
	saldirilar = {
		"dalis": {"uyari": 0.95, "dinlen": 1.5, "pay": 1.2},
		"savur": {"uyari": 0.85, "dinlen": 1.2, "yakin": 5.0},
		"yagmur": {"uyari": 0.85, "dinlen": 1.2, "sayi": 5},
		"carpma": {"uyari": 1.25, "dinlen": 1.9, "evre": 2},
		"cekim": {"uyari": 1.0, "dinlen": 2.2, "evre": 2, "kosul": func() -> bool: return zirhli},
		"miknatis": {"uyari": 2.6, "dinlen": 0.5, "pay": 50.0, "kosul": func() -> bool: return not zirhli and _ciplak > CIPLAK_SURE},
	}
	_uultu = Ses.dongu(self, "miknatis", -60.0, 14.0)
	_zirhi_goster(true)


func basla() -> void:
	super()
	if miknatis:
		_miknatis_isigi = Mekan.simdiki.isik(miknatis.global_position + Vector3.DOWN * 9.6, BUZ, 0.0, 15.0)
	Ekran.ogret([["etkiles", "Zırhını kırmak için vagonu it"], ["bopcu", "ya da iki bopçu at"]], 12.0)


func _davran(dt: float) -> void:
	if not zirhli and durum != Durum.SAHNE:
		_ciplak += dt
		if Engine.get_physics_frames() % 7 == 0:
			Efekt.sac("kivilcim", global_position, 1, Vector3.UP, 4.0, 1.0, 0.8, yaricap * 0.6)
	var cekiyor := durum == Durum.HAZIRLANIR and saldiri == "miknatis" or durum in [Durum.HAZIRLANIR, Durum.SALDIRIR] and saldiri == "cekim"
	_uultu.volume_db = lerpf(_uultu.volume_db, 2.0 if cekiyor else -60.0, 1.0 - exp(-7.0 * dt))
	if _miknatis_isigi:
		_miknatis_isigi.light_energy = lerpf(_miknatis_isigi.light_energy, (5.0 + 2.0 * sin(ani * 26.0)) if cekiyor else 0.0, 1.0 - exp(-6.0 * dt))
	if not cekiyor and not _hurdalar.is_empty():
		_hurdayi_birak()
	super(dt)


## Oyuncu vagonun başındayken boss rayın üstüne doğru süzülür; vagonu itmek boşa gitmez.
func _dolan(dt: float, hedef: Vector3) -> void:
	if zirhli and is_instance_valid(vagon) and vagon.etkilesebilir() and vagon.global_position.distance_to(hedef) < 5.5:
		var y := vagon.yon()
		_aci = lerp_angle(_aci, atan2(y.z, y.x), 1.0 - exp(-2.6 * dt))
		_taraf = 0.0
	elif _taraf == 0.0:
		_taraf = 1.0
	super(dt, hedef)


# --- zırh ------------------------------------------------------------------

func _zirhi_goster(acik: bool) -> void:
	for ad: String in ZIRHLAR:
		var p := govde.parca(ad)
		if p:
			p.visible = acik


func _keser(h: Hasar) -> bool:
	return zirhli and h.tur not in ["bopcu", "guc", "carpma"]


## Zırha değen kılıç az biraz iz bırakır; oyuncuya neyin işe yarayacağı söylenir.
func _kesildi(h: Hasar) -> void:
	govde.vuruldu(h.yon, 0.25)
	can = maxf(can - h.miktar * 0.10, en_cok_can * 0.02)
	var simdi := Time.get_ticks_msec() / 1000.0
	if simdi - _soylendi > 9.0:
		_soylendi = simdi
		Ekran.bildir("Zırha kılıç işlemez! Vagonu it ya da bopçu at.", Tema.KIRMIZI)


func _zayiflik(_h: Hasar) -> float:
	return 0.35 if zirhli else 1.2


func hasar_al(h: Hasar) -> int:
	var sonuc := super(h)
	if h.tur == "bopcu" and zirhli and vurulabilir():
		_katman -= 1
		_parca_dok(["zirh_bas", "zirh_karin_3"] if _katman > 0 else ZIRHLAR, h.yon)
		if _katman <= 0:
			_zirhi_sok(h.yon, 0.0)
		else:
			Ekran.bildir("Zırh çatladı! Bir bopçu daha!", Tema.YESIL)
	return sonuc


## Vagon çarptı: zırh tümden sökülür. Mıknatıslanırken çarparsa çok daha ağırdır.
func vagon_carpti(yon: Vector3) -> void:
	var cekerken := durum == Durum.HAZIRLANIR and saldiri == "miknatis"
	_zirhi_sok(yon, VAGON_HASARI * (1.7 if cekerken else 1.0))


func _zirhi_sok(yon: Vector3, pay: float) -> void:
	if not vurulabilir():
		return
	_parca_dok(ZIRHLAR, yon)
	zirhli = false
	_ciplak = 0.0
	renk = BUZ
	_oda_isigi.light_color = BUZ
	Efekt.yavaslat(0.25, 0.7)
	Efekt.sac("yildiz", global_position, 24, Vector3.UP, 6.0, 1.0, 1.4, yaricap)
	Ses.cal("kalkan_acil", global_position, 5.0, 0.7)
	Ekran.bildir("Zırhı söküldü! Şimdi vur!", Tema.YESIL)
	sersemlet(2.8)
	_itme = yon * 7.0
	if pay > 0.0:
		var h := Hasar.yeni(en_cok_can * pay / 1.2, "carpma", yon, 0.0, global_position)
		h.agir = true
		hasar_al(h)


## Sökülen parçalar yere düşer.
func _parca_dok(adlar: Array, yon: Vector3) -> void:
	for ad: String in adlar:
		_firlat_parca(ad, yon * randf_range(3.0, 7.0) + Vector3(randf_range(-4, 4), randf_range(6, 10), randf_range(-4, 4)))


func _sersemle(dt: float) -> void:
	super(dt)
	if not zirhli:
		govde.genlik = 0.2
		govde.egim = 0.35 + 0.08 * sin(ani * 13.0)


# --- mıknatıs --------------------------------------------------------------

func _orta() -> Vector3:
	var o := Dovus.arena_merkezi if Dovus.arena_yaricapi > 0.0 else yuva
	return Vector3(o.x, Mekan.zemin_yuksekligi(o + Vector3.UP), o.z)


## Mıknatısın altına uçar; çevredeki hurda havalanıp ona doğru döner.
func _hazirlan_miknatis(u: float, dt: float) -> void:
	_suzul(_orta() + Vector3.UP * 2.7, 9.0, dt, 5.0)
	_don(_hedef_nokta(), 2.0, dt)
	govde.egim = -0.5 * u
	govde.bacak = 0.9 * u
	if _hurdalar.is_empty():
		Ekran.bildir("Zırhını geri çekiyor! Vagonu it!", Tema.KIRMIZI)
		for i in 16:
			var m := Ganimet.model("demir") if i % 3 else Mekan.model_ac(["raptiye", "atac", "konserve"][i % 9 / 3])
			var aci := i * TAU / 16.0
			var yer := _orta() + Vector3(cos(aci), 0.0, sin(aci)) * randf_range(8.0, 13.0)
			m.scale = Vector3.ONE * (1.6 if i % 3 else (0.4 if i % 9 / 3 == 2 else 0.8))
			Mekan.ekle(m, Mekan.simdiki.zemine(yer, 0.2))
			_hurdalar.append(m)
	for i in _hurdalar.size():
		var m := _hurdalar[i]
		var v := smoothstep(0.12, 1.0, u)
		var aci := i * TAU / 16.0 + v * 7.0
		var r := lerpf(10.5, 1.3, v)
		var yer := Vector3(global_position.x + cos(aci) * r, lerpf(_orta().y + 0.3, global_position.y - 0.7 + 1.4 * (i % 5) / 4.0, minf(1.0, v * 1.6)), global_position.z + sin(aci) * r)
		m.global_position = m.global_position.lerp(yer, 1.0 - exp(-7.0 * dt))
		m.rotation += Vector3(3.0, 5.0, 2.0) * dt * (0.4 + v)


func _saldir_miknatis(_dt: float) -> bool:
	for m in _hurdalar:
		m.queue_free()
	_hurdalar.clear()
	zirhli = true
	_katman = 2
	renk = PAS
	_oda_isigi.light_color = PAS
	_zirhi_goster(true)
	govde.ezilme = 0.6
	Ses.cal("metal", global_position, 6.0, 0.5)
	Ses.cal("kalkan", global_position, 4.0, 0.6)
	Efekt.sac("kivilcim", global_position, 50, Vector3.UP, 7.0, 1.0, 1.3, 1.0)
	Efekt.sars(0.5)
	SokDalgasi.yay(_orta(), hasar * 0.5, 8.0, BUZ, "kivilcim")
	return true


## Yarıda kalınca hurda yere dökülür.
func _hurdayi_birak() -> void:
	for m in _hurdalar:
		for g: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
			var e: Enkaz = Mekan.ekle(Enkaz.new(), g.global_position)
			e.kur(g, Vector3(randf_range(-4, 4), randf_range(1, 5), randf_range(-4, 4)))
			break
		m.queue_free()
	_hurdalar.clear()


## Çekim: mıknatıs kahramanı ortaya çeker, sonunda boşalıp halka yayar. Uzağa koşulur, halkanın üstünden atlanır.
func _hazirlan_cekim(u: float, dt: float) -> void:
	_suzul(_orta() + Vector3.UP * 2.4, 9.0, dt, 5.0)
	_don(_hedef_nokta(), 3.0, dt)
	govde.egim = -0.4 * u
	govde.bacak = -0.6 * u


func _basla_cekim() -> void:
	Ses.cal("uyari", global_position, 2.0, 0.7)
	Uyari.koy(_orta(), 4.6, 2.3, BUZ)


func _saldir_cekim(dt: float) -> bool:
	_suzul(_orta() + Vector3.UP * (2.4 - 0.9 * smoothstep(1.9, 2.3, ani)), 6.0, dt)
	govde.parlama = 0.6 + 0.4 * sin(ani * 30.0)
	if is_instance_valid(kahraman) and ani < 2.3:
		var f := (_orta() - kahraman.global_position) * Vector3(1, 0, 1)
		if f.length() > 1.6:
			kahraman.ruzgar = f.normalized() * 30.0
		if Engine.get_physics_frames() % 3 == 0:
			var a := randf() * TAU
			Efekt.sac("kivilcim", _orta() + Vector3(cos(a), 0.05, sin(a)) * randf_range(6, 12), 1, -Vector3(cos(a), -0.1, sin(a)), 9.0, 0.1, 0.8)
	if ani < 2.3:
		return false
	_yon = _hedef_nokta() - global_position
	_vurmayi_dene(4.2, 11.0)
	Efekt.sac("kivilcim", global_position, 70, Vector3.UP, 9.0, 1.0, 1.5, 1.0)
	Efekt.sars(0.8)
	Ses.cal("patla", global_position, 0.0, 1.5)
	Ekran.parla(BUZ, 0.35, 0.4)
	SokDalgasi.yay(_orta(), hasar * 0.55, 13.0, BUZ, "kivilcim")
	return true


# --- hurda yağmuru ve izler ------------------------------------------------

func _mermi_modeli() -> Node3D:
	match randi() % 4:
		0:
			var k := Mekan.model_ac("konserve")
			k.scale = Vector3.ONE * 0.26
			return k
		1:
			var r := Mekan.model_ac("raptiye")
			r.scale = Vector3.ONE * 0.9
			return r
	var g := Ganimet.model("demir")
	g.scale *= 2.2
	return g


func _mermi_indi(yer: Vector3) -> void:
	Ses.cal("metal", yer, -2.0, randf_range(0.8, 1.2))
	Efekt.sac("kivilcim", yer + Vector3.UP * 0.3, 14, Vector3.UP, 6.0, 0.8)


func _dalis_izi() -> void:
	super()
	Efekt.sac("kivilcim", Vector3(global_position.x, Mekan.zemin_yuksekligi(global_position) + 0.1, global_position.z), 3, Vector3.UP - _yon, 5.0, 0.6)


func _evreye_gec() -> void:
	super()
	if evre == 3 and not _cagirdi:      # son evrede iki madenci çağırır
		_cagirdi = true
		Ekran.bildir("Madencileri çağırdı!", Tema.KIRMIZI)
		for i in 2:
			var d := Dusman.uret("madenci")
			d.ganimetsiz = true
			Mekan.ekle(d, _orta() + Vector3(0.0, 6.0, 9.0 * (1.0 if i else -1.0)))
			d.uyandir()
			_yardimcilar.append(d)


func _yenil(h: Hasar) -> void:
	_hurdayi_birak()
	for i in _yardimcilar.size():
		if is_instance_valid(_yardimcilar[i]) and _yardimcilar[i].vurulabilir():
			_yardimcilar[i].hasar_al(Hasar.yeni(9999.0, "guc", Vector3.UP, 1.0, _yardimcilar[i].global_position))
	_yardimcilar.clear()
	_uultu.stop()
	if _miknatis_isigi:
		_miknatis_isigi.queue_free()
		_miknatis_isigi = null
	super(h)


func _parcalan() -> void:
	_parca_dok(ZIRHLAR, Vector3.UP)
	for i in 18:
		var m := Ganimet.model("demir")
		Mekan.ekle(m, global_position + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)))
		m.scale *= randf_range(1.4, 2.6)
		var g: MeshInstance3D = m if m is MeshInstance3D else m.find_children("*", "MeshInstance3D", true, false)[0]
		var e: Enkaz = Mekan.ekle(Enkaz.new(), global_position)
		e.kur(g, Vector3(randf_range(-7, 7), randf_range(4, 11), randf_range(-7, 7)))
		m.queue_free()


# --- bot -------------------------------------------------------------------

## Bot zırhlıyken vagona koşar, mıknatıslanırken iter.
func bot_nokta(k: Kahraman) -> Vector3:
	var n := super(k)
	if n != Vector3.INF:
		return n
	if durum == Durum.SALDIRIR and saldiri == "cekim":
		return k.global_position + ((k.global_position - _orta()) * Vector3(1, 0, 1)).normalized() * 6.0
	if (zirhli or durum == Durum.HAZIRLANIR and saldiri == "miknatis") and is_instance_valid(vagon) and durum not in [Durum.HAZIRLANIR, Durum.SALDIRIR] or durum == Durum.HAZIRLANIR and saldiri == "miknatis":
		return vagon.global_position - vagon.yon() * 0.6
	return Vector3.INF
