extends Boss
## Para Arısı: vuruldukça para döker. Dökülen para 8 saniye içinde toplanmazsa ona döner ve onu iyileştirir.
## Kum Meydanı'nda yarı canı kalınca kaçar; son dövüş Karakol'dadır.

const PAY := 45.0                    ## her bu kadar hasarda bir para düşer
const GERI := 24.0                   ## dönen her paranın iyileştirmesi; ilk karşılaşmada yarısı kadardır

var _borc := 0.0


func _hazirla() -> void:
	renk = Color(1.0, 0.78, 0.28)
	esikler = [0.75] if bilgi.has("kacis") else [0.66, 0.33]
	saldirilar = {
		"dalis": {"uyari": 0.85, "dinlen": 1.5, "pay": 1.2},
		"yagmur": {"uyari": 0.8, "dinlen": 1.2, "sayi": 5},
		"yuvarla": {"uyari": 0.75, "dinlen": 1.1, "evre": 2 if bilgi.has("kacis") else 1, "pay": 1.3},
		"carpma": {"uyari": 1.25, "dinlen": 2.0, "evre": 2},
	}


func _vuruldu(h: Hasar) -> void:
	super(h)
	Efekt.sac("kivilcim", h.yer, 10, h.yon + Vector3.UP, 6.0, 0.7)
	_borc += h.miktar
	while _borc >= PAY:
		_borc -= PAY
		var g := Ganimet.birak("para", 1, h.yer, 1.0)
		g.sahip = self
		g.donus_suresi = 8.0
	if bilgi.has("kacis") and can_payi() <= bilgi.kacis:
		can = en_cok_can * float(bilgi.kacis)
		gec(Durum.SAHNE)
		uyanik = false
		Ekran.gostergeler.boss = null
		kacti.emit()


## Toplanmayan para geri emilir.
func para_dondu(g: Ganimet) -> void:
	if durum == Durum.YENILDI or durum == Durum.SAHNE:
		return
	iyiles(GERI * (0.5 if bilgi.has("kacis") else 1.0) * g.adet)
	Efekt.sac("yildiz", global_position, 4, Vector3.UP, 2.0, 1.0, 1.0, yaricap)
	Ses.cal("para", global_position, -2.0, 0.7)


# --- yuvarlanan dev paralar ------------------------------------------------

func _hazirlan_yuvarla(u: float, dt: float) -> void:
	govde.egim = lerpf(0.12, -0.4, u)
	govde.yatis = sin(ani * 26.0) * 0.12 * u
	velocity = velocity.lerp(Vector3.ZERO, 1.0 - exp(-4.0 * dt))
	_don(_hedef_nokta(), 5.0, dt)


func _saldir_yuvarla(_dt: float) -> bool:
	var kac := 1 if evre == 1 else 3
	while _sayi < kac and ani > 0.22 * _sayi:
		var y := (_hedef_nokta() - global_position) * Vector3(1, 0, 1)
		y = y.normalized().rotated(Vector3.UP, [0.0, 0.42, -0.42][_sayi])
		_sayi += 1
		var para := Mekan.model_ac("para")
		var yer := global_position + y * (yaricap + 0.6)
		yer.y = Mekan.zemin_yuksekligi(yer) + 1.1
		Yuvarlanan.yuvarla(para, yer, y, 1.15, 10.0 + evre, hasar * 0.8)
		Ses.cal("para_yagmuru", global_position, -2.0, 1.2)
	return ani > 0.22 * kac + 0.3


func _mermi_modeli() -> Node3D:
	var m := Mekan.model_ac("para")
	m.scale = Vector3.ONE * 0.36
	return m


## Yağan para bir süre kuma saplı kalır.
func _mermi_indi(yer: Vector3) -> void:
	var m := Mekan.model_ac("para")
	m.scale = Vector3.ONE * 0.36
	m.rotation = Vector3(randf_range(0.8, 1.5), randf() * TAU, 0.0)
	Mekan.ekle(m, yer + Vector3.UP * 0.16)
	Ses.cal("para", yer)
	var t := m.create_tween()
	t.tween_interval(3.0)
	t.tween_property(m, "position:y", yer.y - 0.8, 0.8)
	t.tween_callback(m.queue_free)


func _parcalan() -> void:
	for i in 14:
		var m := Mekan.model_ac("para")
		var p: MeshInstance3D = m.find_children("*", "MeshInstance3D", true, false)[0]
		add_child(m)
		m.scale = Vector3.ONE * randf_range(0.25, 0.5)
		m.position = Vector3(randf_range(-1, 1), randf_range(-0.6, 1.0), randf_range(-1, 1))
		m.rotation = Vector3(randf(), randf(), randf()) * TAU
		(Mekan.ekle(Enkaz.new(), global_position) as Enkaz).kur(p, m.position.normalized() * randf_range(3, 7) + Vector3.UP * randf_range(3, 8))
		m.queue_free()
	Ses.cal("para_yagmuru", global_position, 4.0)
