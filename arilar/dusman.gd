class_name Dusman
extends CharacterBody3D
## Bütün düşmanların ortak yanı: can, hasar, sersemleme, yanma ve yenilince dağılma.
## Davranışı alt sınıflar verir (ari.gd, sovalye.gd, bosslar/...). Sayılar veri/arilar.json ve veri/bosslar.json'dadır.

signal oldu

enum Durum { BEKLER, DOLANIR, HAZIRLANIR, SALDIRIR, TOPARLANIR, SERSEM, YENILDI, SAHNE }

## Vuruşun sonucu
const YOK := 0
const VURDU := 1
const KESTI := 2

var tur := "normal"
var bilgi := {}
var can := 30.0
var en_cok_can := 30.0
var hasar := 8.0
var yaricap := 0.55
var uyanik := false
var agir := false                     ## küçük vuruşlar sersemletmez
var durum := Durum.BEKLER
var ani := 0.0                        ## bu durumda geçen süre
var yuva := Vector3.ZERO              ## beklerken durduğu yer
var kahraman: Kahraman
var govde: AriBedeni
var boy := 1.2                        ## yerden yüksekliği
var ganimetsiz := false               ## boss'un çağırdığı arılar eşya bırakmaz

var _itme := Vector3.ZERO
var _sersem := 0.0
var _yanma := 0.0
var _yanma_araligi := 0.0
var _yavas := 0.0
var _tutulu := 0.0
var _kor := 0.0
var _ates: OmniLight3D
var _bar: CanBari
var _son_tur := ""


## Türüne göre bir düşman üretir; sahneye eklemek çağırana kalır.
static func uret(ad: String) -> Dusman:
	var b: Dictionary = Veri.al("arilar").get(ad, {})
	var klasor := "arilar"
	if b.is_empty():
		b = Veri.al("bosslar")[ad]
		klasor = "bosslar"
	var d: Dusman = (load("res://%s/%s.gd" % [klasor, b.betik]) as GDScript).new()
	d.tur = ad
	d.bilgi = b
	return d


func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	yaricap = bilgi.yaricap
	en_cok_can = bilgi.can * Oyun.bolum_carpani() if not bilgi.has("unvan") else float(bilgi.can)
	can = en_cok_can
	hasar = bilgi.hasar * (Oyun.bolum_carpani() if not bilgi.has("unvan") else 1.0)
	yuva = global_position
	kahraman = Dovus.kahraman
	var sekil := CollisionShape3D.new()
	var kure := SphereShape3D.new()
	kure.radius = yaricap * 0.8
	sekil.shape = kure
	add_child(sekil)
	govde = AriBedeni.new()
	var model: Node3D = (load("res://model/%s.glb" % bilgi.model) as PackedScene).instantiate()
	model.scale = Vector3.ONE * bilgi.olcek
	for eski: String in bilgi.get("boya", {}):
		Mekan.malzeme_degis(model, eski, bilgi.boya[eski])
	govde.add_child(model)
	add_child(govde)
	for g: GeometryInstance3D in govde.find_children("*", "GeometryInstance3D", true, false):
		# kameranın dibine giren arı görüşü kapatmasın diye silikleşir
		g.visibility_range_begin = 1.5 + yaricap
		g.visibility_range_begin_margin = 1.0
		g.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	Dovus.kaydol(self)
	_kur()


## Alt sınıfların kendi hazırlığı.
func _kur() -> void:
	pass


func _exit_tree() -> void:
	Dovus.ayril(self)


# --- her fizik adımı -------------------------------------------------------

func _physics_process(dt: float) -> void:
	if not is_instance_valid(kahraman):
		kahraman = Dovus.kahraman
	ani += dt
	_etkiler(dt)
	if durum == Durum.YENILDI:
		return
	var hiz := dt * (0.45 if _yavas > 0.0 else 1.0)
	if _tutulu > 0.0:
		velocity = velocity.lerp(Vector3.ZERO, 1.0 - exp(-10.0 * dt))
	elif durum == Durum.SERSEM:
		_sersemle(dt)
	else:
		_davran(hiz)
	var kendi := velocity
	velocity = kendi * (0.5 if _yavas > 0.0 else 1.0) + _itme
	_itme = _itme.lerp(Vector3.ZERO, 1.0 - exp(-9.0 * dt))
	move_and_slide()
	velocity = kendi
	_arenada_kal()
	var taban := Mekan.zemin_yuksekligi(global_position) + _en_alcak()
	if global_position.y < taban:
		global_position.y = taban
		velocity.y = maxf(velocity.y, 0.0)
	govde.guncelle(dt, velocity)
	if Engine.get_physics_frames() % 12 == get_instance_id() % 12:
		var kamera := get_viewport().get_camera_3d()
		if kamera:
			govde.tuy_ayari(kamera.global_position)


## Kapalı dövüşte arı da çemberin dışına çıkamaz; yoksa kahraman ona yetişemez.
func _arenada_kal() -> void:
	if not uyanik or Dovus.arena_yaricapi <= 0.0:
		return
	var f := (global_position - Dovus.arena_merkezi) * Vector3(1, 0, 1)
	var sinir := Dovus.arena_yaricapi - yaricap * 0.6
	if f.length() > sinir and f.length() < Dovus.arena_yaricapi + 10.0:
		f = f.normalized() * sinir
		global_position = Vector3(Dovus.arena_merkezi.x + f.x, global_position.y, Dovus.arena_merkezi.z + f.z)


## Düşmanın aklı: alt sınıf, duruma göre velocity'yi ve duruşu verir.
func _davran(_dt: float) -> void:
	pass


func _en_alcak() -> float:
	return yaricap * 0.75


func gec(yeni: Durum) -> void:
	if durum == Durum.YENILDI:
		return
	durum = yeni
	ani = 0.0
	if yeni not in [Durum.HAZIRLANIR, Durum.SALDIRIR]:
		Dovus.sira_ver(self)


func uyandir() -> void:
	if not uyanik and durum != Durum.YENILDI:
		uyanik = true
		if durum == Durum.BEKLER:
			gec(Durum.DOLANIR)


# --- hareket yardımcıları --------------------------------------------------

## Verilen noktaya yaylanarak süzülür.
func _suzul(hedef: Vector3, en_cok: float, dt: float, cabuk := 5.0) -> void:
	var fark := hedef - global_position
	var istenen := fark * 2.6
	if istenen.length() > en_cok:
		istenen = istenen.normalized() * en_cok
	velocity = velocity.lerp(istenen + _ayrik(), 1.0 - exp(-cabuk * dt))


## Arılar üst üste binmesin diye birbirini iter.
func _ayrik() -> Vector3:
	var itme := Vector3.ZERO
	for d in Dovus.dusmanlar:
		if d == self:
			continue
		var fark := global_position - d.global_position
		var ara := yaricap + d.yaricap + 0.5
		if fark.length_squared() < ara * ara and fark.length_squared() > 0.001:
			itme += fark.normalized() * (ara - fark.length()) * 3.0
	return itme


## Altındaki zemin. Bir uçurumun üstündeyse kahramanın bastığı yer sayılır; yoksa arı boşluğa dalardı.
func _zemin() -> float:
	var y := Mekan.zemin_yuksekligi(global_position)
	if uyanik and is_instance_valid(kahraman) and y < kahraman.zemini().y - 2.5 and global_position.distance_to(kahraman.global_position) < 14.0:
		return kahraman.zemini().y
	return y


## Uçurumun kıyısındaki kahraman, boşluğun üstünde süzülen arıya yetişemez: altı boşsa durulacak yer ona yaklaştırılır.
func _karada(yer: Vector3, hedef: Vector3) -> Vector3:
	if not is_instance_valid(kahraman) or is_instance_valid(kahraman.binek):
		return yer
	var taban := kahraman.zemini().y - 2.5
	if Mekan.zemin_yuksekligi(yer) >= taban or Mekan.zemin_yuksekligi(hedef) < taban:
		return yer
	for pay: float in [0.7, 0.45, 0.28]:
		var y := hedef.lerp(yer, pay)
		if pay < 0.3 or Mekan.zemin_yuksekligi(y) >= taban:
			return Vector3(y.x, yer.y, y.z)
	return yer


func _don(nokta: Vector3, hiz: float, dt: float) -> void:
	var fark := nokta - global_position
	if Vector2(fark.x, fark.z).length() > 0.1:
		rotation.y = rotate_toward(rotation.y, atan2(fark.x, fark.z), hiz * dt)


func ileri() -> Vector3:
	return Vector3(sin(rotation.y), 0.0, cos(rotation.y))


## Kahramanın göğsü; kahraman yoksa ya da görünmüyorsa ilerisi.
func _hedef_nokta() -> Vector3:
	if not is_instance_valid(kahraman) or kahraman.gorunmez > 0.0 or _kor > 0.0:
		return yuva + Vector3(sin(ani), 0.0, cos(ani)) * 3.0
	return kahraman.global_position + Vector3.UP * 0.85


func _uzaklik() -> float:
	var f := _hedef_nokta() - global_position
	return Vector2(f.x, f.z).length()


func _uyari_carpani() -> float:
	return Oyun.denge().kolay.uyari if Ayarlar.kolay else 1.0


## Saldırıdan önceki işaret: gözler parlar, ince bir ses gelir.
func _uyar(yer: Vector3, incelik := 1.0) -> void:
	Efekt.sac("yildiz", yer, 1, Vector3.UP, 0.1, 0.0, 2.6, 0.0)
	Ses.cal("uyari", global_position, 0.0, incelik)


# --- hasar -----------------------------------------------------------------

func vurulabilir() -> bool:
	return durum not in [Durum.YENILDI, Durum.SAHNE]


func can_payi() -> float:
	return can / en_cok_can


## Vuruşun sonucunu döner: YOK, VURDU ya da KESTI (kalkan).
func hasar_al(h: Hasar) -> int:
	if not vurulabilir():
		return YOK
	uyandir()
	if _keser(h):
		_kesildi(h)
		return KESTI
	_son_tur = h.etki
	can -= h.miktar * _zayiflik(h)
	_vuruldu(h)
	match h.etki:
		"yakar":
			yak(3.0)
		"yavaslatir":
			_yavas = 2.2
			Efekt.sac("bal", h.yer, 8, Vector3.UP, 2.0, 0.8)
	if can <= 0.0:
		_yenil(h)
	elif h.agir or not agir:
		_itme = h.yon * h.guc * (0.35 if agir else 1.0)
		if not agir or h.agir:
			_sersemlet_icin(h)
	return VURDU


func _keser(_h: Hasar) -> bool:
	return false


func _kesildi(_h: Hasar) -> void:
	pass


func _zayiflik(_h: Hasar) -> float:
	return 1.0


func _vuruldu(h: Hasar) -> void:
	govde.vuruldu(h.yon, 1.4 if h.agir else 0.9)
	Efekt.sac("polen", h.yer, 7 if h.agir else 4, h.yon + Vector3.UP * 0.4, 3.4, 0.6)
	Efekt.sac("zerre", h.yer, 16 if h.agir else 9, h.yon + Vector3.UP * 0.5, 5.5, 0.6)
	Efekt.sac("tuy", h.yer, 5 if h.agir else 2, h.yon + Vector3.UP, 3.0, 0.7)
	Efekt.sac("kivilcim", h.yer, 9, h.yon + Vector3.UP * 0.3, 7.0, 0.7)
	if not bilgi.has("unvan"):
		if _bar == null:
			_bar = CanBari.new()
			add_child(_bar)
			_bar.position = Vector3.UP * (yaricap + 0.55)
		_bar.goster(can_payi())


func _sersemlet_icin(h: Hasar) -> void:
	sersemlet(0.85 if h.agir else 0.34)


func sersemlet(sure: float) -> void:
	if durum == Durum.YENILDI:
		return
	_sersem = sure
	gec(Durum.SERSEM)
	govde.parlama = 0.0
	if sure > 0.6:
		govde.takla = Vector3(-9.0, 0.0, 0.0)


func _sersemle(dt: float) -> void:
	velocity = velocity.lerp(Vector3.DOWN * (2.2 if _sersem > 0.6 else 0.3), 1.0 - exp(-5.0 * dt))
	if ani > 0.45:
		govde.takla = Vector3.ZERO
	if ani >= _sersem:
		govde.takla = Vector3.ZERO
		gec(Durum.DOLANIR)


func yak(sure: float) -> void:
	_yanma = maxf(_yanma, sure)
	if _ates == null:
		_ates = OmniLight3D.new()
		_ates.light_color = Color(1.0, 0.5, 0.15)
		_ates.omni_range = 3.5
		add_child(_ates)


func yavaslat(sure: float) -> void:
	_yavas = maxf(_yavas, sure)


## Isıran pet yakalayınca ya da bala yapışınca kımıldayamaz.
func tut(sure: float) -> void:
	_tutulu = maxf(_tutulu, sure)
	if durum in [Durum.HAZIRLANIR, Durum.SALDIRIR]:
		govde.parlama = 0.0
		gec(Durum.DOLANIR)


## Flaş patlayınca kahramanı göremez.
func kor_et(sure: float) -> void:
	_kor = maxf(_kor, sure)
	if durum in [Durum.HAZIRLANIR, Durum.SALDIRIR]:
		gec(Durum.TOPARLANIR)


func _etkiler(dt: float) -> void:
	_yavas = maxf(0.0, _yavas - dt)
	_tutulu = maxf(0.0, _tutulu - dt)
	_kor = maxf(0.0, _kor - dt)
	if _ates:
		_ates.light_energy = 2.2 + sin(ani * 23.0) * 0.6 if _yanma > 0.0 else 0.0
	if _yanma > 0.0 and durum != Durum.YENILDI:
		_yanma -= dt
		_yanma_araligi -= dt
		Efekt.sac("kor", global_position, 1, Vector3.UP, 1.5, 0.6, 1.0, yaricap)
		if _yanma_araligi <= 0.0:
			_yanma_araligi = 0.5
			can -= 3.0 * Oyun.hasar_carpani("")
			if can <= 0.0 and vurulabilir():
				_yenil(Hasar.yeni(0.0, "yanma", Vector3.UP, 1.0, global_position))


# --- yenilme ---------------------------------------------------------------

func _yenil(h: Hasar) -> void:
	durum = Durum.YENILDI
	ani = 0.0
	collision_layer = 0
	Dovus.ayril(self)
	Oyun.deneyim_ver(int(bilgi.deneyim))
	_dagil(h)
	if not ganimetsiz:
		_ganimet_birak()
	oldu.emit()
	Dovus.dusman_oldu.emit(self)


## Kan yok: arı polen bulutuna dönüşür, takımı yere düşer.
func _dagil(h: Hasar) -> void:
	Efekt.sac("polen", global_position, 26, h.yon * 0.5 + Vector3.UP, 3.2, 0.85, 1.6, yaricap)
	Efekt.sac("zerre", global_position, 46, Vector3.UP + h.yon, 5.0, 0.9, 1.2, yaricap)
	Efekt.sac("tuy", global_position, 16, Vector3.UP + h.yon, 4.0, 0.9, 1.0, yaricap)
	Ses.cal("polen", global_position, 2.0)
	var t := create_tween()
	t.tween_property(govde, "scale", Vector3(1.35, 1.35, 1.35), 0.05)
	t.tween_property(govde, "scale", Vector3.ONE * 0.01, 0.09)
	t.tween_callback(queue_free)


func _ganimet_birak() -> void:
	var kat := 2 if _son_tur == "altin" else 1
	var bolum_payi: float = 1.0 + Oyun.denge().bolum_para_artisi * (Oyun.bolum() - 1)
	Ganimet.birak("para", maxi(1, roundi(bilgi.para * bolum_payi)) * kat, global_position)
	for ad: String in bilgi.get("dusen", {}):
		var pay: float = bilgi.dusen[ad]
		var sayi := int(pay) + (1 if randf() < pay - int(pay) else 0)
		if sayi > 0:
			Ganimet.birak(ad, sayi, global_position)


## Bedenden ayrılıp yuvarlanan parça: miğfer, kalkan, mızrak.
func _firlat_parca(ad: String, hiz: Vector3) -> void:
	var p := govde.parca(ad)
	if p == null or not p.visible or not p is MeshInstance3D:
		return
	var e: Enkaz = Mekan.ekle(Enkaz.new(), p.global_position)
	e.kur(p as MeshInstance3D, hiz)
	p.visible = false
