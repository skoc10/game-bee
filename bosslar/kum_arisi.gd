extends Boss
## Kum Arısı: gücünü esintiden alır; eserken üstünü kum zırhı kaplar. Canının üçte biri her eksildiğinde kuma kaçar.
## O kumun altındayken vantilatörün fişi biraz daha çekilmeli. Fiş çıkınca onu ayakta tutan rüzgâr biter, dağılır.
## fis verilmezse (Karakol'daki nöbetinde) öteki boss'lar gibi dövüşür.

const ZIRH_PAYI := 0.4                ## kum zırhı varken yediği hasar
const GOMULU_HIZ := 6.4               ## kahramanı kumun altından izlerken
const PATLAMA_UYARISI := 0.85

enum Alt { DEGIL, IZLER, UYARIR, FIRLAR, DINLENIR }

var fis: Fis
var kacti_mi := false                 ## fişin çekilmesini beklerken kumun altında gezer

var _tumsek: Tumsek
var _alt := Alt.DEGIL
var _alt_ani := 0.0
var _yas := 0.0
var _anlatilan := 0                   # "Esinti" öğretisi en çok iki esintide görünür
var _anlatma_ani := -100.0


func _hazirla() -> void:
	renk = Color(1.0, 0.70, 0.36)
	esikler = [0.66, 0.33]
	saldirilar = {
		"dalis": {"uyari": 0.8, "dinlen": 1.35, "pay": 1.0},
		"kazi": {"uyari": 0.8, "dinlen": 1.7, "pay": 1.5},
		"yagmur": {"uyari": 0.8, "dinlen": 1.1, "sayi": 5},
		"savur": {"uyari": 0.7, "dinlen": 1.1, "yakin": 5.0, "pay": 1.2},
		"hortum": {"uyari": 0.95, "dinlen": 1.3, "evre": 2, "pay": 1.3, "kosul": func() -> bool: return get_tree().get_nodes_in_group("hortum").size() < 2},
	}
	_tumsek = Tumsek.new()
	Mekan.ekle(_tumsek, global_position)


func _exit_tree() -> void:
	super()
	if is_instance_valid(_tumsek):
		_tumsek.queue_free()


func _zirhli() -> bool:
	return Esinti.simdiki != null and Esinti.simdiki.siddet > 0.5 and Esinti.simdiki.guc > 0.0


func _zayiflik(_h: Hasar) -> float:
	return ZIRH_PAYI if _zirhli() else 1.0


func _vuruldu(h: Hasar) -> void:
	super(h)
	Efekt.sac("kum", h.yer, 5, h.yon + Vector3.UP * 0.5, 3.6, 0.7)
	Efekt.sac("tane", h.yer, 14, h.yon + Vector3.UP * 0.5, 5.0, 0.7)
	if _zirhli() and _anlatilan < 2 and _yas - _anlatma_ani > 9.0:
		_anlatilan += 1
		_anlatma_ani = _yas
		Ekran.ogret([["Esinti", "Ona kum zırhı giydiriyor, dinince vur"]], 3.0)


func _physics_process(dt: float) -> void:
	super(dt)
	_yas += dt
	if durum == Durum.YENILDI:
		return
	if _zirhli() and govde.visible and Engine.get_physics_frames() % 3 == 0:      # çevresinde dönen kum
		var a := ani * 9.0
		var ic := Vector3(cos(a), 0.25 * sin(a * 1.7), sin(a)) * yaricap * 1.15
		Efekt.sac("kum", global_position + ic, 1, ic.cross(Vector3.UP), 5.0, 0.25, 1.1)
	if _tumsek:
		_tumsek.global_position = Vector3(global_position.x, Mekan.zemin_yuksekligi(global_position + Vector3.UP * 2.0), global_position.z)


# --- kumun altı ------------------------------------------------------------

func _gomul() -> void:
	collision_layer = 0
	govde.visible = false
	_tumsek.kabarik = 1.0
	velocity = Vector3.ZERO
	Efekt.sac("kum", global_position - Vector3.UP * 0.6, 34, Vector3.UP, 6.0, 0.9, 1.8, 1.4)
	Efekt.sac("tane", global_position - Vector3.UP * 0.6, 40, Vector3.UP, 7.0, 0.7, 1.3, 1.2)
	Ses.cal("dalis", global_position, 2.0, 0.6)


func _cik() -> void:
	collision_layer = 4
	govde.visible = true
	govde.ezilme = 0.8
	_tumsek.kabarik = 0.0
	var yer := Vector3(global_position.x, _tumsek.global_position.y, global_position.z)
	Efekt.sac("kum", yer, 40, Vector3.UP, 9.0, 0.8, 2.0, 1.2)
	Efekt.sac("tane", yer, 60, Vector3.UP, 11.0, 0.5, 1.5, 1.0)
	Efekt.sars(0.7, yer)
	Ses.cal("gumbur", yer, 2.0, 1.2)


## Kumun altından kahramana yaklaşır; altına gelince yerini belli eder, sonra fırlar.
func _altta(dt: float) -> bool:
	_alt_ani += dt
	var yerde := Mekan.zemin_yuksekligi(global_position + Vector3.UP * 2.0)
	var hedef := _hedef_nokta()
	match _alt:
		Alt.IZLER:
			var f := (hedef - global_position) * Vector3(1, 0, 1)
			var hiz := GOMULU_HIZ + 0.5 * evre
			velocity = velocity.lerp(f.normalized() * hiz, 1.0 - exp(-3.4 * dt))
			velocity.y = (yerde + _en_alcak() - global_position.y) * 6.0
			if _alt_ani > 0.7 and f.length() < 1.3 or _alt_ani > 3.6:
				_alta_gec(Alt.UYARIR)
				_nokta = Vector3(global_position.x, yerde, global_position.z)
				Uyari.koy(_nokta, 2.5, PATLAMA_UYARISI * _uyari_carpani(), Color(1.0, 0.34, 0.10))
				Ses.cal("uyari", global_position, 2.0, 0.7)
		Alt.UYARIR:
			velocity = Vector3.ZERO
			_tumsek.kabarik = 1.0 + 0.5 * _alt_ani
			Efekt.sarsinti = maxf(Efekt.sarsinti, 0.2)
			if randf() < 0.5:
				Efekt.sac("tane", _nokta, 3, Vector3.UP, 5.0, 0.6, 1.2, 1.6)
			if _alt_ani >= PATLAMA_UYARISI * _uyari_carpani():
				_alta_gec(Alt.FIRLAR)
				_degdi = false
				_cik()
				_yon = Vector3.UP
				_vurmayi_dene(2.5, 9.0)
		Alt.FIRLAR:
			govde.egim = -1.2 if _alt_ani < 0.45 else 0.9
			govde.bacak = 0.9
			velocity = Vector3.UP * (13.0 - 26.0 * _alt_ani)
			if _alt_ani < 0.25:
				_vurmayi_dene(2.2, 9.0)
			return _alt_ani > (0.5 if not kacti_mi else 0.95)
	return false


func _alta_gec(yeni: Alt) -> void:
	_alt = yeni
	_alt_ani = 0.0


# --- kendi saldırıları -----------------------------------------------------

## Kazı: burgu gibi döner, kuma girer; izinden takip edilir.
func _hazirlan_kazi(u: float, dt: float) -> void:
	govde.egim = lerpf(0.12, 1.35, smoothstep(0.2, 0.9, u))
	govde.takla.y = 18.0 * u
	var yerde := Mekan.zemin_yuksekligi(global_position)
	_suzul(Vector3(global_position.x, yerde + yukseklik + 1.4 * sin(u * PI) - 1.6 * u, global_position.z), 6.0, dt, 5.0)
	if randf() < u:
		Efekt.sac("tane", Vector3(global_position.x, yerde, global_position.z), 3, Vector3.UP, 5.0, 0.7, 1.2, 0.8)


func _basla_kazi() -> void:
	govde.takla = Vector3.ZERO
	_gomul()
	_alta_gec(Alt.IZLER)


func _saldir_kazi(dt: float) -> bool:
	if _altta(dt):
		_alt = Alt.DEGIL
		return true
	return false


## Kum hortumları: kanatlarıyla kumu burgular, birkaç hortum salar.
func _hazirlan_hortum(u: float, dt: float) -> void:
	govde.egim = lerpf(0.12, -0.5, u)
	govde.takla.y = 14.0 * u
	velocity = velocity.lerp(Vector3.UP * 0.8, 1.0 - exp(-4.0 * dt))
	if randf() < 0.7:
		var a := randf() * TAU
		Efekt.sac("kum", global_position + Vector3(cos(a), -0.6, sin(a)) * 1.6, 1, Vector3(-sin(a), 0.7, cos(a)), 5.0, 0.2, 1.2)


func _basla_hortum() -> void:
	govde.takla = Vector3.ZERO
	Ses.cal("kukre", global_position, 0.0, 1.3)
	for i in evre:
		var a := rotation.y + (i - (evre - 1) * 0.5) * 1.3
		var h := Hortum.cikar(global_position + Vector3(sin(a), 0, cos(a)) * 2.4, hasar * 0.45, 7.0 + evre)
		h.add_to_group("hortum")


func _saldir_hortum(dt: float) -> bool:
	velocity = velocity.lerp(Vector3.ZERO, 1.0 - exp(-4.0 * dt))
	return ani > 0.5


func _mermi_modeli() -> Node3D:
	var m := Mekan.model_ac("kum_topu")
	m.scale = Vector3.ONE * randf_range(0.85, 1.15)
	return m


func _mermi_indi(yer: Vector3) -> void:
	Efekt.sac("tane", yer, 16, Vector3.UP, 5.0, 0.8, 1.2, 0.3)


# --- fişe kaçış ------------------------------------------------------------

func _evreye_gec() -> void:
	if fis == null or fis.kac >= 3:
		super()
		return
	can = maxf(can, en_cok_can * (esikler[evre - 2] - 0.001))      # eşik atlanmasın
	_kac()


## Kuma dalar; fiş çekilene dek kahramanı alttan kovalar, vurulamaz.
func _kac() -> void:
	if kacti_mi:
		return
	kacti_mi = true
	can = maxf(can, 1.0)
	saldiri = "kazi"
	gec(Durum.SAHNE)
	govde.takla = Vector3.ZERO
	Efekt.yavaslat(0.3, 0.6)
	Ses.cal("kukre", global_position, 4.0, 1.1)
	_gomul.call_deferred()
	_alta_gec(Alt.DINLENIR)
	fis.acik = true
	Ekran.baslik("Fişi çek!", "Kum Arısı kuma girdi. İzini gözle, vantilatörün fişine koş.", 2.6, true)


func _davran(dt: float) -> void:
	if not kacti_mi:
		super(dt)
		return
	_oda_isigi.light_energy = 0.0
	if _alt == Alt.DINLENIR:
		var f := (_hedef_nokta() - global_position) * Vector3(1, 0, 1)
		var yer := _hedef_nokta() - f.normalized().rotated(Vector3.UP, 0.7) * 7.0      # çevresinde dolanır
		velocity = velocity.lerp(((yer - global_position) * Vector3(1, 0, 1)).limit_length(4.5), 1.0 - exp(-2.0 * dt))
		velocity.y = (_tumsek.global_position.y + _en_alcak() - global_position.y) * 6.0
		_alt_ani += dt
		if _alt_ani > 1.9 and is_instance_valid(kahraman) and kahraman.vurulabilir():
			_alta_gec(Alt.IZLER)
	elif _altta(dt):
		_gomul()
		_alta_gec(Alt.DINLENIR)


## Fiş biraz daha çıkınca rüzgârı azalır, kumdan sersem fırlar. Üçüncüde biter.
func fis_cekildi(kac: int) -> void:
	kacti_mi = false
	_alt = Alt.DEGIL
	if not govde.visible:
		_cik()
	global_position.y = _tumsek.global_position.y + 2.4
	if kac >= 3:
		if Dovus.arena_yaricapi > 0.0:            # sonu alanın ortasında, kahramanın önünde oynanır
			var m := Dovus.arena_merkezi
			global_position = Vector3(m.x - 3.0, global_position.y, m.z + 3.0)
			kahraman.konum(Mekan.simdiki.zemine(Vector3(m.x + 1.6, 0.0, m.z + 7.4)), global_position)
		super._yenil(Hasar.yeni(0.0, "guc", Vector3.UP, 1.0, global_position))
		return
	Ekran.gostergeler.boss = self
	gec(Durum.DOLANIR)
	suzulme += 0.6
	sersemlet(3.4)
	Ekran.bildir("Rüzgârı kesildi, sersemledi. Şimdi vur!", Tema.YESIL)


func _yenil(h: Hasar) -> void:
	if fis == null or fis.kac >= 3:
		super(h)
		return
	can = 1.0
	_kac()


## Botun kaçacağı yer: kumun altından fırlayacağı noktanın dışı. Fişe koşmayı mekân yönetir.
func bot_nokta(k: Kahraman) -> Vector3:
	if _alt == Alt.UYARIR:
		var f := (k.global_position - _nokta) * Vector3(1, 0, 1)
		return _nokta + (f.normalized() if f.length() > 0.2 else Vector3.RIGHT) * 5.0
	for h: Node3D in get_tree().get_nodes_in_group("hortum"):
		var f := (k.global_position - h.global_position) * Vector3(1, 0, 1)
		if f.length() < 3.6 and not kacti_mi:
			return k.global_position + f.normalized().rotated(Vector3.UP, 0.8) * 4.0
	return super(k)


# --- son -------------------------------------------------------------------

## Rüzgâr kesilince kum onu tutmaz: kalkmaya çalışır, avuç avuç dökülür, geriye buz gibi camları kalır.
func _yikil(h: Hasar) -> void:
	if fis == null:
		super(h)
		return
	set_physics_process(false)
	Sinema.basla()
	var k := Dovus.kahraman
	var yer := Vector3(global_position.x, Mekan.zemin_yuksekligi(global_position), global_position.z)
	var yan := ((k.global_position - yer) * Vector3(1, 0, 1)).normalized()
	Sinema.kamera(yer + yan * 8.4 + yan.cross(Vector3.UP) * 2.4 + Vector3.UP * 1.5, yer + Vector3.UP * 2.0, 48.0)
	Sinema.kamera(yer + yan * 6.8 + yan.cross(Vector3.UP) * 1.4 + Vector3.UP * 1.0, yer + Vector3.UP * 1.3, 42.0, 3.2)
	rotation.y = atan2(yan.x, yan.z)
	k.don(yer)
	Ses.cal("kukre", yer, 3.0, 0.8)
	var t := 0.0
	var bas_y := global_position.y
	while t < 3.2 and not Sinema.atla:
		var dt := get_process_delta_time()
		t += dt
		var u := t / 3.2
		global_position.y = lerpf(bas_y, yer.y + 0.7, smoothstep(0.1, 0.9, u)) + 0.25 * sin(t * 7.0) * (1.0 - u)
		govde.genlik = 0.6 * (1.0 - u)
		govde.egim = lerpf(-0.35, 0.6, u)
		govde.scale = Vector3(1.0 + 0.35 * u * u, 1.0 - 0.55 * u * u, 1.0 + 0.35 * u * u)
		govde.position = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * 0.04
		Efekt.sac("kum", global_position + Vector3(randf_range(-1, 1), randf_range(-0.6, 0.8), randf_range(-1, 1)) * yaricap, 2, Vector3.DOWN, 2.6, 0.4, 1.4)
		Efekt.sac("tane", global_position + Vector3(randf_range(-1, 1), randf_range(-0.6, 0.8), randf_range(-1, 1)) * yaricap, 5, Vector3.DOWN, 2.0, 0.4, 1.4)
		await get_tree().process_frame
	govde.visible = false
	_parcalan()
	Ekran.parla(Color(1.0, 0.92, 0.75), 0.5, 0.6)
	Ses.cal("muzik_zafer")
	for i in 10:
		Ganimet.birak("para", maxi(1, int(bilgi.para) / 10), yer + Vector3.UP, 1.3)
	await Sinema.bekle(1.4)
	if ganimet and bilgi.has("oz"):
		await _odul_ver()
	await Sinema.bitir(0.6)
	oldu.emit()
	queue_free()


## Kumdan bir öbek ve içinden saçılan camlar.
func _parcalan() -> void:
	var yer := Vector3(global_position.x, Mekan.zemin_yuksekligi(global_position), global_position.z)
	Efekt.sac("kum", yer + Vector3.UP * 0.6, 60, Vector3.UP, 6.0, 1.0, 2.2, 1.6)
	Efekt.sac("tane", yer + Vector3.UP * 0.6, 120, Vector3.UP, 7.0, 0.95, 1.6, 1.4)
	Efekt.sac("yildiz", yer + Vector3.UP, 24, Vector3.UP, 5.0, 1.0, 1.4, 1.2)
	Ses.cal("dalis", yer, 5.0, 0.55)
	Ses.cal("cam_dokul", yer, 2.0)
	Efekt.sars(0.8)
	for i in 14:
		var m := Mekan.model_ac("cam_kirik")
		add_child(m)
		m.scale = Vector3.ONE * randf_range(0.6, 1.3)
		m.position = Vector3(randf_range(-1, 1), randf_range(-0.2, 1.0), randf_range(-1, 1))
		var e: Enkaz = Mekan.ekle(Enkaz.new(), global_position)
		e.kur(m.find_children("*", "MeshInstance3D", true, false)[0], m.position.normalized() * randf_range(2, 6) + Vector3.UP * randf_range(3, 7))
		m.queue_free()
	var tumsek: Tumsek = Mekan.ekle(Tumsek.new(), yer)
	tumsek.kabarik = 0.8
