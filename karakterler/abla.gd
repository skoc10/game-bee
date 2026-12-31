class_name Abla
extends Karakter
## Kahramanın ablası, bahçenin prensesi. Kafesteyken bekler; kurtulunca kahramanın yanında dövüşür:
## tohum fırlatır, yaralanan kardeşini iyileştirir, Kraliçe'yi sarmaşıkla tutar.

enum Hal { KAFESTE, SERBEST, DOVUS }

const TOHUM_ARASI := 3.4
const SARMASIK_ARASI := 13.0
const SIFA_ARASI := 9.0

var hal := Hal.KAFESTE
var dusman: Boss                      ## dövüştüğü

var _tohum := 1.0
var _sarmasik := 5.0
var _sifa := 2.0
var _ziplama := 0.0                   # havadaki süresi
var _bas := Vector3.ZERO
var _son := Vector3.ZERO


func _init() -> void:
	kim = "prenses"
	model = "prenses"
	kati = false
	ilgi = 40.0


func _ready() -> void:
	super()
	beden.duygu = "aci"


func dovus(b: Boss) -> void:
	hal = Hal.DOVUS
	dusman = b
	ilgi = 0.0
	beden.duygu = "kizgin"
	beden.birak()


func rahatla() -> void:
	hal = Hal.SERBEST
	dusman = null
	hiz = Vector3.ZERO
	ilgi = 14.0
	beden.duygu = "mutlu"
	beden.birak()


func _physics_process(dt: float) -> void:
	if hal != Hal.DOVUS or Sinema.acik or not is_instance_valid(dusman) or not is_instance_valid(Dovus.kahraman):
		super(dt)
		return
	_tohum -= dt
	_sarmasik -= dt
	_sifa -= dt
	_yurut(dt)
	var hareketli := beden.oynuyor()
	if not hareketli and _sarmasik <= 0.0 and dusman.vurulabilir() and dusman.durum == Dusman.Durum.DOLANIR:
		_sarmasik = SARMASIK_ARASI
		_sar()
	elif not hareketli and _sifa <= 0.0 and Oyun.can < Oyun.en_cok_can() * 0.55:
		_sifa = SIFA_ARASI
		_iyilestir()
	elif not hareketli and _tohum <= 0.0 and dusman.vurulabilir():
		_tohum = TOHUM_ARASI
		_tohum_at()


## Kahramanın yanında, Kraliçe'den uzak tarafta durur; geride kalırsa kanat açıp atlar.
func _yurut(dt: float) -> void:
	var k := Dovus.kahraman
	var geri := ((k.global_position - dusman.global_position) * Vector3(1, 0, 1)).normalized()
	var yer := k.global_position + geri * 1.6 + geri.cross(Vector3.UP) * 2.6
	if Dovus.arena_yaricapi > 0.0:
		yer = Dovus.arena_merkezi + ((yer - Dovus.arena_merkezi) * Vector3(1, 0, 1)).limit_length(Dovus.arena_yaricapi - 1.0)
	yer.y = k.zemini().y
	if _ziplama > 0.0:
		_ziplama = maxf(0.0, _ziplama - dt)
		var u := 1.0 - _ziplama / 0.8
		global_position = _bas.lerp(_son, u) + Vector3.UP * 2.4 * sin(PI * u)
		beden.suzuluyor = _ziplama > 0.0
		beden.guncelle(dt, (_son - _bas) / 0.8, false)
		return
	var fark := (yer - global_position) * Vector3(1, 0, 1)
	if fark.length() > 7.0:
		_ziplama = 0.8
		_bas = global_position
		_son = yer
		Ses.cal("kanat", global_position, -4.0, 1.3)
		return
	hiz = fark.normalized() * minf(5.8, fark.length() * 3.0) if fark.length() > 0.7 else Vector3.ZERO
	global_position += hiz * dt
	global_position.y = lerpf(global_position.y, yer.y, 1.0 - exp(-12.0 * dt))
	var bakis := dusman.global_position - global_position
	var yon_ := atan2(hiz.x, hiz.z) if hiz.length() > 1.5 and not beden.oynuyor() else atan2(bakis.x, bakis.z)
	beden.yon_kilidi = lerp_angle(beden.rotation.y, yon_, 1.0 - exp(-9.0 * dt))
	beden.bak = dusman
	beden.guncelle(dt, hiz, true)


## Üç taç yaprağı fırlatır.
func _tohum_at() -> void:
	beden.oynat("firlat", 1.2)
	Ses.cal("cicek", global_position, 0.0, 1.2)
	await get_tree().create_timer(0.28).timeout
	for i in 3:
		if not is_instance_valid(dusman):
			return
		var t := Tohum.new()
		t.hedef = dusman
		t.sapma = Vector3(randf_range(-2.4, 2.4), randf_range(1.0, 2.6), randf_range(-2.4, 2.4))
		Mekan.ekle(t, global_position + Vector3.UP * 1.3)
		await get_tree().create_timer(0.09).timeout


## Kardeşine çiçek açtırıp canını tazeler.
func _iyilestir() -> void:
	beden.oynat("guc", 1.1)
	var k := Dovus.kahraman
	await get_tree().create_timer(0.35).timeout
	if not is_instance_valid(k):
		return
	Oyun.iyiles(Oyun.en_cok_can() * 0.16)
	Efekt.sac("yaprak", k.global_position + Vector3.UP * 0.6, 26, Vector3.UP, 3.5, 0.9, 1.2, 0.6)
	Efekt.sac("yildiz", k.global_position + Vector3.UP * 0.9, 10, Vector3.UP, 2.0, 0.9, 1.0, 0.5)
	Ses.cal("cicek", k.global_position, 2.0)
	Ekran.bildir("Ablan yaranı sardı", Tema.YESIL)


## Yerden fırlayan sarmaşıklar Kraliçe'yi kısa bir süre tutar.
func _sar() -> void:
	beden.oynat("guc")
	await get_tree().create_timer(0.4).timeout
	if not is_instance_valid(dusman) or not dusman.vurulabilir():
		return
	Sarmasik.tut(dusman, 2.6)
	Ekran.bildir("Ablan Kraliçe'yi tuttu. Şimdi vur!", Tema.YESIL)


## Kraliçe'ye doğru kıvrılarak uçan taç yaprağı.
class Tohum extends Node3D:
	var hedef: Boss
	var sapma := Vector3.ZERO
	var _yas := 0.0
	var _bas := Vector3.ZERO

	func _ready() -> void:
		_bas = position
		var g := MeshInstance3D.new()
		var m := PrismMesh.new()
		m.size = Vector3(0.26, 0.42, 0.06)
		g.mesh = m
		g.material_override = load("res://malzeme/petal_pembe.tres")
		add_child(g)

	func _physics_process(dt: float) -> void:
		_yas += dt / 0.55
		if not is_instance_valid(hedef):
			queue_free()
			return
		var u := minf(1.0, _yas)
		global_position = _bas.lerp(hedef.global_position, u) + sapma * 4.0 * u * (1.0 - u) * 0.5
		rotation += Vector3(9, 13, 5) * dt
		if Engine.get_physics_frames() % 3 == 0:
			Efekt.sac("yaprak", global_position, 1, Vector3.UP, 0.4, 0.4, 0.7, 0.02)
		if u >= 1.0:
			hedef.hasar_al(Hasar.yeni(11.0 * Oyun.hasar_carpani(""), "abla", hedef.global_position - _bas, 1.0, hedef.global_position))
			Efekt.sac("yaprak", global_position, 8, Vector3.UP, 3.0, 0.8, 0.9, 0.3)
			queue_free()
