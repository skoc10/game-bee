class_name BossAlani
extends Node3D
## Boss dövüşünün geçtiği kapalı alan: kahraman girince giriş sahnesi oynar, dövüş başlar, bitince açılır.

signal basladi(boss: Boss)
signal bitti

var olay := ""                       ## Oyun.olaylar'daki adı
var tur := "para_arisi"              ## veri/bosslar.json'daki adı
var yaricap := 16.0
var tetik := 0.0                     ## kahraman bu kadar yaklaşınca başlar; 0 ise yarıçapın üçte ikisi
var kendiliginden := true
var sahne := Callable()              ## func(boss, ilk) giriş sahnesi; boşsa kısa bir tanıtım
var carpan := 1.0
var ganimet := true
var muzik := "boss"
var boss: Boss

var _basladi := false
var _sinir: ArenaSiniri


func _ready() -> void:
	if olay != "" and Oyun.oldu(olay):
		queue_free()
	if tetik <= 0.0:
		tetik = yaricap * 0.66


func _physics_process(_dt: float) -> void:
	if _basladi or not kendiliginden or Dovus.dur or not is_instance_valid(Dovus.kahraman) or not Dovus.kahraman.vurulabilir():
		return
	var f := Dovus.kahraman.global_position - global_position
	if Vector2(f.x, f.z).length() < tetik and absf(f.y) < 6.0:
		baslat()


func baslat() -> void:
	_basladi = true
	boss = Dusman.uret(tur) as Boss
	boss.carpan = carpan
	boss.ganimet = ganimet
	var yer := global_position
	yer.y = Mekan.zemin_yuksekligi(yer + Vector3.UP) + 2.2
	Mekan.ekle(boss, yer)
	boss.oldu.connect(bitir)
	Dovus.arena_merkezi = global_position
	Dovus.arena_yaricapi = yaricap
	_sinir = ArenaSiniri.new()
	_sinir.yaricap = yaricap
	add_child(_sinir)
	var ilk := not Oyun.oldu("giris:" + olay)
	Oyun.isaretle("giris:" + olay)
	Ses.ozel_muzik(muzik)
	Sinema.basla()
	if sahne.is_valid():
		await sahne.call(boss, ilk)
	else:
		await tanit(boss, ilk)
	await Sinema.bitir(0.5)
	boss.basla()
	basladi.emit(boss)


## Boss kükrer, adı ekrana yazılır.
static func tanit(b: Boss, ilk: bool) -> void:
	var k := Dovus.kahraman
	var yan := ((k.global_position - b.global_position) * Vector3(1, 0, 1)).normalized()
	b.rotation.y = atan2(yan.x, yan.z)
	k.don(b.global_position)
	Sinema.kamera(b.global_position + yan * 7.0 + yan.cross(Vector3.UP) * 2.5 + Vector3.UP * -0.4, b, 50.0)
	Sinema.kamera(b.global_position + yan * 4.4 + yan.cross(Vector3.UP) * 1.0 + Vector3.UP * -0.7, b, 44.0, 2.2 if ilk else 1.0)
	await Sinema.bekle(0.35)
	b.kukre()
	Ekran.baslik(b.bilgi.ad, b.bilgi.unvan, 2.0 if ilk else 1.0)
	await Sinema.bekle(2.2 if ilk else 0.9)


func bitir() -> void:
	if olay != "":
		Oyun.isaretle(olay)
	Dovus.arena_yaricapi = 0.0
	Ses.ozel_muzik("")
	if is_instance_valid(_sinir):
		_sinir.kapan()
	bitti.emit()
	set_physics_process(false)
