class_name VurulanEsya
extends Node3D
## Kılıçla, okla ya da bopçuyla vurulunca işe yarayan dev eşya. Dövüş sürerken arada bir parlar;
## yanına ilk gelişte ne işe yaradığı ekranın altında yazar.

var yaricap := 1.0                   ## vuruş bu kadar yakınına gelirse değer
var ad := ""                         ## öğüt bir kez çıksın diye
var ogut := ""

var _parilti := randf()


func _enter_tree() -> void:
	add_to_group("vurulur")


## Vurulmaya hazır mı?
func hazir() -> bool:
	return true


func vurus_yeri() -> Vector3:
	return global_position


## yon: vuruşun yönü.
func vuruldu(_yon: Vector3) -> void:
	pass


func _process(dt: float) -> void:
	_parilti -= dt
	if _parilti > 0.0 or not hazir() or not Dovus.savas_var():
		return
	_parilti = 1.2
	var yer := vurus_yeri()
	Efekt.sac("yildiz", yer + Vector3.UP * yaricap * 0.9, 1, Vector3.UP, 0.3, 0.0, 1.6, 0.0)
	var k := Dovus.kahraman
	if is_instance_valid(k) and k.global_position.distance_to(yer) < 5.5 and not Oyun.oldu("ogut:" + ad) and not Ekran.gostergeler.ogretiyor():
		Oyun.isaretle("ogut:" + ad)
		Ekran.ogret([["vurus", ogut]], 5.0)
