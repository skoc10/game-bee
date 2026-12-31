class_name SonYazi
extends Control
## Oyunun sonunda gökyüzüne yazılanlar: oyunun adı, emeği geçenler ve oyuncunun yolculuğu.

signal bitti

const SAYFA := 4.4                    ## bir sayfanın ekranda kaldığı süre
const GECIS := 0.7

var _sayfalar := []
var _ani := 0.0
var _y := Tema.yazi()


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var dk := int(Oyun.sure / 60.0)
	_sayfalar = [
		[["Arı Oyunu", 150, Tema.KREM], ["Son", 64, Tema.BAL]],
		[["Yapım", 34, Tema.BAL], ["Motor: Godot", 44, Tema.KREM], ["Karakterler, arılar ve mekânlar bu oyun için Blender'da yapıldı", 36, Tema.KREM],
			["Hazır model ve dokular: Poly Haven (CC0)", 36, Tema.KREM], ["Yazı tipi: Baloo 2 (SIL OFL 1.1)", 36, Tema.KREM], ["Müzik ve sesler bu oyun için üretildi", 36, Tema.KREM]],
		[[Oyun.ad, 84, Tema.BAL], ["Seviye %d" % Oyun.seviye, 48, Tema.KREM], ["Yolculuk: %d saat %d dakika" % [dk / 60, dk % 60] if dk >= 60 else "Yolculuk: %d dakika" % dk, 48, Tema.KREM]],
		[["Oynadığın için teşekkürler!", 84, Tema.KREM], ["Bahçe artık senin.", 44, Tema.YESIL]]]


func _process(dt: float) -> void:
	_ani += dt
	if Sinema.atla or _ani >= SAYFA * _sayfalar.size():
		set_process(false)
		bitti.emit()
		create_tween().tween_property(self, "modulate:a", 0.0, 0.4)
		get_tree().create_timer(0.5).timeout.connect(queue_free)
	queue_redraw()


func _draw() -> void:
	var no := int(_ani / SAYFA)
	if no >= _sayfalar.size():
		return
	var t := _ani - no * SAYFA
	var a := smoothstep(0.0, GECIS, t) * (1.0 - smoothstep(SAYFA - GECIS, SAYFA, t))
	var satirlar: Array = _sayfalar[no]
	var boy := 0.0
	for s: Array in satirlar:
		boy += float(s[1]) * 1.32
	var y := size.y * 0.40 - boy * 0.5 + 12.0 * (1.0 - smoothstep(0.0, SAYFA, t))
	for s: Array in satirlar:
		y += float(s[1])
		for kalin: int in [14, 0]:
			if kalin > 0:
				draw_string_outline(_y, Vector2(0, y), s[0], HORIZONTAL_ALIGNMENT_CENTER, size.x, s[1], kalin, Color(0.10, 0.04, 0.14, a * 0.8))
			else:
				draw_string(_y, Vector2(0, y), s[0], HORIZONTAL_ALIGNMENT_CENTER, size.x, s[1], Color(s[2], a))
		y += float(s[1]) * 0.32
