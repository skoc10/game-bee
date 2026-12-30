class_name Lisans
extends Control
## Kahramanın lisans kartı: fotoğraf, ad, Lv, Sv. ve bölüm damgaları.

const BOY := Vector2(860, 520)
const BOLUMLER := ["Kum Meydanı", "Mağara", "Karakol", "Maden", "Fırtına Vadisi", "Dev Kovan"]

static var fotograf: Texture2D        ## son çekilen fotoğraf; kaydın yanında durur

var damgalanacak := 0                 ## bu damga damgala() çağrılınca vurulur

var _damga_ani := 0.0
var _y := Tema.yazi()


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	size = BOY
	pivot_offset = BOY * 0.5
	if fotograf == null and FileAccess.file_exists(dosya()):
		var r := Image.load_from_file(dosya())
		if r:
			fotograf = ImageTexture.create_from_image(r)


static func dosya() -> String:
	return Kayit.klasor.path_join("lisans.png")


func gir() -> void:
	var ekran := get_viewport_rect().size
	position = Vector2((ekran.x - BOY.x) * 0.5, ekran.y)
	rotation = -0.10
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "position:y", (ekran.y - BOY.y) * 0.5, 0.7)
	t.tween_property(self, "rotation", -0.02, 0.7)


func cik() -> void:
	var t := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_property(self, "position:y", get_viewport_rect().size.y + 40.0, 0.45)
	await t.finished
	queue_free()


func damgala() -> void:
	_damga_ani = 0.001
	create_tween().tween_property(self, "_damga_ani", 1.0, 0.28).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func _process(_dt: float) -> void:
	queue_redraw()


func _draw() -> void:
	var koyu := Color("3a2140")
	draw_style_box(Tema.kutu(Color(0, 0, 0, 0.35), 34), Rect2(10, 16, BOY.x, BOY.y))
	draw_style_box(Tema.kutu(Color("fff1d2"), 30, Tema.BAL, 8), Rect2(Vector2.ZERO, BOY))
	draw_style_box(Tema.kutu(Tema.BAL, 22), Rect2(18, 18, BOY.x - 36, 74))
	draw_string(_y, Vector2(44, 70), "ARI SAVAŞÇISI LİSANSI", HORIZONTAL_ALIGNMENT_LEFT, -1, 42, koyu)
	var foto := Rect2(40, 118, 268, 268)
	draw_style_box(Tema.kutu(Color("d9c39c"), 14, koyu, 5), foto)
	if fotograf:
		draw_texture_rect(fotograf, foto.grow(-8), false)
	draw_string(_y, Vector2(340, 160), "Ad", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(koyu, 0.6))
	draw_string(_y, Vector2(340, 208), Oyun.ad, HORIZONTAL_ALIGNMENT_LEFT, 480, 50, koyu)
	for i in 2:
		var x := 340.0 + i * 235.0
		draw_style_box(Tema.kutu(koyu, 18), Rect2(x, 234, 215, 92))
		draw_string(_y, Vector2(x + 20, 296), "Lv" if i == 0 else "Sv.", HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Tema.BAL)
		draw_string(_y, Vector2(x + 95, 301), str(Oyun.seviye if i == 0 else Oyun.damga), HORIZONTAL_ALIGNMENT_LEFT, -1, 56, Tema.KREM)
	draw_string(_y, Vector2(340, 372), "Silah: %s" % Veri.al("silahlar")[Oyun.silah].ad, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(koyu, 0.75))
	for i in 6:
		var p := Vector2(96 + i * 134.0, 450)
		draw_arc(p, 38, 0, TAU, 40, Color(koyu, 0.25), 3.0, true)
		draw_string(_y, p + Vector2(-7, 12), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(koyu, 0.25))
		var vurulu := Oyun.damga > i and i + 1 != damgalanacak
		if vurulu or (i + 1 == damgalanacak and _damga_ani > 0.0):
			_damga(p, i, 1.0 if vurulu else _damga_ani)


func _damga(p: Vector2, no: int, u: float) -> void:
	draw_set_transform(p, -0.22 + no * 0.09, Vector2.ONE * lerpf(2.6, 1.0, u))
	var renk := Color(Color("c8322b"), 0.25 + 0.7 * u)
	draw_arc(Vector2.ZERO, 42, 0, TAU, 48, renk, 6.0, true)
	draw_arc(Vector2.ZERO, 33, 0, TAU, 48, renk, 2.5, true)
	var ad: String = BOLUMLER[no]
	var en := _y.get_string_size(ad, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	draw_string(_y, Vector2(-en * 0.5, 5), ad, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, renk)
	draw_set_transform(Vector2.ZERO)
