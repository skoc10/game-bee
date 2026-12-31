class_name SonKare
extends Control
## Oyunun sonundaki fotoğraf: beyaz çerçeveli, hafif eğik bir kart; altında el yazısıyla adları yazar.

const BOY := Vector2(620, 720)

var _y := Tema.yazi()


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	size = BOY
	pivot_offset = BOY * 0.5


func gir() -> void:
	var ekran := get_viewport_rect().size
	position = Vector2((ekran.x - BOY.x) * 0.5, -BOY.y)
	rotation = 0.22
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "position:y", (ekran.y - BOY.y) * 0.5, 0.8)
	t.tween_property(self, "rotation", -0.045, 0.8)
	Ses.cal("sec")


func cik() -> void:
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(self, "modulate:a", 0.0, 0.5)
	t.tween_property(self, "scale", Vector2.ONE * 1.12, 0.5)
	await t.finished
	queue_free()


func _draw() -> void:
	draw_style_box(Tema.kutu(Color(0, 0, 0, 0.35), 14), Rect2(Vector2(12, 18), BOY))
	draw_style_box(Tema.kutu(Color("fffaf0"), 10), Rect2(Vector2.ZERO, BOY))
	var foto := Rect2(34, 34, BOY.x - 68, BOY.x - 68)
	draw_rect(foto, Color("3a2140"))
	if Lisans.fotograf:
		draw_texture_rect(Lisans.fotograf, foto, false)
	draw_string(_y, Vector2(34, 648), "%s ve Prenses" % Oyun.ad, HORIZONTAL_ALIGNMENT_CENTER, BOY.x - 68, 46, Color("3a2140"))
	draw_string(_y, Vector2(34, 692), "Dev Kovan, taht odası", HORIZONTAL_ALIGNMENT_CENTER, BOY.x - 68, 26, Color("3a2140", 0.6))
