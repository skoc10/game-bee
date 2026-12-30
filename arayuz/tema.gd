class_name Tema
extends RefCounted
## Arayüzün ortak görünüşü: renkler, yazı tipi ve kutular.

const BAL := Color("ffb734")
const KREM := Color("fff4dc")
const MOR := Color("1c0e29")
const YESIL := Color("45dba6")
const KIRMIZI := Color("ff5a4f")
const SOLUK := Color("bfa9c9")

static var _tema: Theme
static var _ikonlar := {}              # çizilirken bellekte kalsınlar


static func al() -> Theme:
	if _tema:
		return _tema
	_tema = Theme.new()
	_tema.default_font = yazi()
	_tema.default_font_size = 28
	_tema.set_color("font_color", "Label", KREM)
	_tema.set_color("default_color", "RichTextLabel", KREM)
	for hal: Array in [["normal", MOR.lightened(0.10), 0.86], ["hover", MOR.lightened(0.22), 0.95], ["pressed", BAL.darkened(0.25), 1.0], ["disabled", MOR, 0.5]]:
		_tema.set_stylebox(hal[0], "Button", kutu(Color(hal[1], hal[2]), 14, BAL if hal[0] == "hover" else Color(BAL, 0.28), 3 if hal[0] == "hover" else 2, 22, 11))
	_tema.set_stylebox("focus", "Button", kutu(Color(0, 0, 0, 0), 14, BAL, 3, 22, 11))
	_tema.set_color("font_color", "Button", KREM)
	_tema.set_color("font_hover_color", "Button", Color.WHITE)
	_tema.set_color("font_focus_color", "Button", Color.WHITE)
	_tema.set_color("font_disabled_color", "Button", Color(SOLUK, 0.55))
	_tema.set_stylebox("panel", "PanelContainer", kutu(Color(MOR, 0.93), 26, Color(BAL, 0.55), 3, 34, 28))
	_tema.set_stylebox("normal", "LineEdit", kutu(Color(0.09, 0.04, 0.13, 0.95), 14, Color(BAL, 0.5), 2, 20, 12))
	_tema.set_stylebox("focus", "LineEdit", kutu(Color(0, 0, 0, 0), 14, BAL, 3, 20, 12))
	_tema.set_color("font_color", "LineEdit", KREM)
	_tema.set_stylebox("slider", "HSlider", kutu(Color(0.09, 0.04, 0.13), 7, Color(BAL, 0.3), 1, 0, 6))
	_tema.set_stylebox("grabber_area", "HSlider", kutu(BAL.darkened(0.1), 7, BAL, 0, 0, 6))
	_tema.set_stylebox("grabber_area_highlight", "HSlider", kutu(BAL, 7, BAL, 0, 0, 6))
	_tema.set_constant("separation", "VBoxContainer", 14)
	_tema.set_constant("separation", "HBoxContainer", 16)
	return _tema


static func yazi() -> Font:
	return load("res://arayuz/yazi.tres") if ResourceLoader.exists("res://arayuz/yazi.tres") else ThemeDB.fallback_font


static func kutu(renk: Color, kose := 16, kenar := Color.TRANSPARENT, kalinlik := 0, yatay := 0, dikey := 0) -> StyleBoxFlat:
	var k := StyleBoxFlat.new()
	k.bg_color = renk
	k.set_corner_radius_all(kose)
	k.border_color = kenar
	k.set_border_width_all(kalinlik)
	k.content_margin_left = yatay
	k.content_margin_right = yatay
	k.content_margin_top = dikey
	k.content_margin_bottom = dikey
	k.anti_aliasing_size = 1.2
	return k


## Eşya ve silahların küçük resmi. arac/ikon.gd modellerden üretir.
static func ikon(ad: String) -> Texture2D:
	if not _ikonlar.has(ad):
		var yol := "res://arayuz/ikon/%s.png" % ad
		_ikonlar[ad] = load(yol) if ResourceLoader.exists(yol) else null
	return _ikonlar[ad]
