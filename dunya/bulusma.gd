class_name Bulusma
extends Node3D
## Düşman öbeği. Kahraman yaklaşınca uyanır, dalgalar bitince olayı işaretler ve bir daha gelmez.

signal basladi
signal bitti

var olay := ""                       ## Oyun.olaylar'daki adı
var yaricap := 12.0                  ## kahraman bu kadar yaklaşınca başlar
var dalgalar := []                   ## [[[tür, x, z], ...], ...]; yerler merkeze göre
var kapali := false                  ## dövüş bitene dek alandan çıkılamaz
var sinir := true                    ## kapalıysa petek duvar görünsün; odalarda kapılar yeter
var kendiliginden := true            ## yanlışsa başlat() beklenir
var alan := 0.0                      ## kapalı alanın yarıçapı; 0 ise yaricap
var arilar: Array[Dusman] = []

var _dalga := -1
var _sinir: ArenaSiniri


func _ready() -> void:
	if olay != "" and Oyun.oldu(olay):
		queue_free()
		return
	if alan <= 0.0:
		alan = yaricap
	_dalgayi_koy(0)


func _physics_process(_dt: float) -> void:
	if _dalga >= 0 or not kendiliginden or Dovus.dur or not is_instance_valid(Dovus.kahraman):
		return
	var fark := Dovus.kahraman.global_position - global_position
	if Vector2(fark.x, fark.z).length() < yaricap and absf(fark.y) < 8.0:
		baslat()


func baslat() -> void:
	_dalga = 0
	if kapali:
		Dovus.arena_merkezi = global_position
		Dovus.arena_yaricapi = alan
		if sinir:
			_sinir = ArenaSiniri.new()
			_sinir.yaricap = alan
			add_child(_sinir)
	for a in arilar:
		if is_instance_valid(a):
			a.uyandir()
	basladi.emit()


func _dalgayi_koy(no: int) -> void:
	for k: Array in dalgalar[no]:
		var d := Dusman.uret(k[0])
		var yer := global_position + Vector3(k[1], 0.0, k[2])
		yer.y = Mekan.zemin_yuksekligi(yer) + (k[3] if k.size() > 3 else (1.25 if String(k[0]).begins_with("sovalye") else 1.9))
		if no > 0:
			yer.y += 6.0
		d.oldu.connect(_eksildi.bind(d))
		Mekan.ekle(d, yer)
		arilar.append(d)
		if no > 0:
			d.uyandir()


func _eksildi(d: Dusman) -> void:
	arilar.erase(d)
	if not arilar.is_empty():
		return
	if _dalga < 0:
		_dalga = 0
	if _dalga + 1 < dalgalar.size():
		_dalga += 1
		await get_tree().create_timer(0.9).timeout
		_dalgayi_koy(_dalga)
		return
	if olay != "":
		Oyun.isaretle(olay)
	if kapali:
		Dovus.arena_yaricapi = 0.0
		if is_instance_valid(_sinir):
			_sinir.kapan()
	bitti.emit()
