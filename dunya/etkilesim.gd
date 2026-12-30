class_name Etkilesim
extends Node3D
## Yanına gelince E ile kullanılan her şey: kapı, sandık, fotoğraf makinesi, konuşulan karakter.

signal etkilesildi(kahraman: Kahraman)

var metin := "Kullan"
var mesafe := 2.2
var acik := true


func _ready() -> void:
	add_to_group("etkilesim")


func etkilesim_metni() -> String:
	return metin


func etkilesebilir() -> bool:
	return acik and is_visible_in_tree()


func etkiles(kahraman: Kahraman) -> void:
	etkilesildi.emit(kahraman)
