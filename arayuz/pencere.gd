class_name Pencere
extends Control
## Açılan pencerelerin ortak yanı: bulanık arka plan, çerçeve, başlık, Esc ile kapanma.
## Ekran.ac_pencere() açar; alt sınıf _ready içinde kur() çağırıp govde'yi doldurur.

var veri: Variant
var govde := VBoxContainer.new()     ## içerik buraya eklenir

var _cerceve := PanelContainer.new()
var _arka := ColorRect.new()


func kur(baslik := "", genislik := 560.0, sag_ust: Control = null) -> void:
	_arka.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var m := ShaderMaterial.new()
	m.shader = load("res://golgelendirici/bulanik.gdshader")
	_arka.material = m
	add_child(_arka)
	var orta := CenterContainer.new()
	orta.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(orta)
	_cerceve.custom_minimum_size.x = genislik
	orta.add_child(_cerceve)
	_cerceve.add_child(govde)
	if baslik != "":
		var ust := HBoxContainer.new()
		govde.add_child(ust)
		yazi(baslik, 48, Tema.BAL, ust).size_flags_horizontal = SIZE_EXPAND_FILL
		if sag_ust:
			ust.add_child(sag_ust)
	_cerceve.modulate.a = 0.0
	var t := create_tween().set_parallel()
	t.tween_property(_cerceve, "modulate:a", 1.0, 0.16)
	t.tween_method(func(x: float) -> void: m.set_shader_parameter("miktar", x), 0.0, 1.0, 0.2)


func _input(olay: InputEvent) -> void:
	if olay.is_action_pressed("duraklat") and not olay.is_echo():
		get_viewport().set_input_as_handled()
		geri_tusu()


## Esc'ye basılınca. İç içe sayfası olan pencere önce ona döner.
func geri_tusu() -> void:
	kapat()


func kapat() -> void:
	if Ekran.pencere == self:
		Ekran.kapat_pencere()


## Botun bu pencerede yapacağı iş; çoğu pencere hemen kapanır.
func bot() -> void:
	kapat()


# --- yapı taşları ----------------------------------------------------------

func yazi(metin: String, boy := 28, renk := Tema.KREM, ust: Node = null, sar := false) -> Label:
	var l := Label.new()
	l.text = metin
	l.add_theme_font_size_override("font_size", boy)
	l.add_theme_color_override("font_color", renk)
	if sar:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	(ust if ust else govde).add_child(l)
	return l


func dugme(metin: String, is_: Callable, ust: Node = null, ses := "sec") -> Button:
	var d := Button.new()
	d.text = metin
	d.pressed.connect(func() -> void:
		Ses.cal(ses, Vector3.INF, -4.0)
		is_.call())
	d.mouse_entered.connect(func() -> void: Ses.cal("tik", Vector3.INF, -14.0))
	(ust if ust else govde).add_child(d)
	return d


## Resimli kare düğme: eşya, silah, pet. sayi boş değilse köşede yazar.
func kare(ikon: Texture2D, sayi: String, secili: bool, is_: Callable, ust: Node, boy := 96.0) -> Button:
	var d := dugme("", is_, ust)
	d.custom_minimum_size = Vector2(boy, boy)
	d.icon = ikon
	d.expand_icon = true
	d.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for hal: String in ["normal", "hover", "pressed", "focus"]:
		d.add_theme_stylebox_override(hal, Tema.kutu(Color(0, 0, 0, 0) if hal == "focus" else Tema.MOR.lightened({"normal": 0.08, "hover": 0.22, "pressed": 0.3}[hal]), 16,
			Tema.BAL if secili or hal != "normal" else Color(Tema.BAL, 0.22), 4 if secili else 2, 8, 8))
	if sayi != "":
		var l := yazi(sayi, 26, Tema.KREM, d)
		l.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT)
		l.offset_left = -60
		l.offset_top = -36
		l.offset_right = -9
		l.offset_bottom = -2
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		l.add_theme_constant_override("outline_size", 9)
		l.add_theme_color_override("font_outline_color", Tema.MOR)
		l.mouse_filter = MOUSE_FILTER_IGNORE
	return d


func resim(ikon: Texture2D, boy: float, ust: Node) -> TextureRect:
	var r := TextureRect.new()
	r.texture = ikon
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(boy, boy)
	r.mouse_filter = MOUSE_FILTER_IGNORE
	ust.add_child(r)
	return r


## Para göstergesi; başlığın yanına konur.
static func para_etiketi() -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	var r := TextureRect.new()
	r.texture = Tema.ikon("para")
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(46, 46)
	h.add_child(r)
	var l := Label.new()
	l.name = "Sayi"
	l.add_theme_font_size_override("font_size", 38)
	l.text = str(Oyun.para)
	h.add_child(l)
	var yaz := func() -> void: l.text = str(Oyun.para)
	Oyun.degisti.connect(yaz)
	l.tree_exited.connect(func() -> void: Oyun.degisti.disconnect(yaz), CONNECT_ONE_SHOT)
	return h


static func bosalt(k: Node) -> void:
	for c in k.get_children():
		k.remove_child(c)
		c.queue_free()
