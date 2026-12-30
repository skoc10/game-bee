class_name Mum
extends Etkilesim
## Kocaman bir çay mumu. Elde yanan kibritle ya da Kor Dalgası'yla yakılır, odayı aydınlatır;
## yandıktan sonra kibrit ondan tazelenir.

signal yandi

var olay := ""                       ## yakıldığı hatırlansın
var olcek := 1.0
var yanik := false
var enerji := 5.0

var _alev: Alev


func _ready() -> void:
	super()
	mesafe = 2.0 + 1.5 * olcek
	add_to_group("yanar")
	var m := Mekan.model_ac("cay_mumu")
	m.scale = Vector3.ONE * olcek
	add_child(m)
	Mekan.carpisma_ekle(m, "cay_mumu", "kabuk")
	_alev = Alev.yeni(1.5 * olcek, enerji, 16.0 * maxf(0.7, olcek), true)
	_alev.position.y = 0.98 * olcek
	_alev.visible = false
	add_child(_alev)
	if olay != "" and Oyun.oldu(olay):
		yak(false)


func etkilesim_metni() -> String:
	return "Kibriti tazele" if yanik else "Mumu yak"


func etkilesebilir() -> bool:
	var k := Dovus.kahraman
	if not acik or not is_instance_valid(k):
		return false
	var elinde := is_instance_valid(k.mesale)
	return (not elinde or Oyun.kibrit < 0.85) and Oyun.oldu("mesale") if yanik else elinde


func etkiles(k: Kahraman) -> void:
	k.beden.oynat("topla")
	if yanik:
		k.mesale_yak()
	else:
		yak()
	etkilesildi.emit(k)


func yakildi() -> void:
	if not yanik:
		yak()


func yak(sesli := true) -> void:
	yanik = true
	_alev.visible = true
	if olay != "":
		Oyun.isaretle(olay)
	if sesli:
		Ses.cal("kibrit", global_position)
		_alev.scale = Vector3.ONE * 0.1
		create_tween().tween_property(_alev, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Efekt.sac("zerre", global_position + Vector3.UP * 1.6 * olcek, 16, Vector3.UP, 2.0, 0.8)
		yandi.emit()


func sondur() -> void:
	if not yanik:
		return
	yanik = false
	_alev.visible = false
	Efekt.sac("duman", _alev.global_position, 5, Vector3.UP, 1.2, 0.4, 0.8, 0.1)
	Ses.cal("sonme", global_position)
