extends CanvasLayer
## Oyunun arayüzü: göstergeler, başlıklar, kararma ve açılan pencereler (menü, çanta, demirci...).

signal pencere_kapandi

var gostergeler: Control
var pencere: Control                 ## açık olan pencere; varken oyun durur

var _perde: ColorRect
var _parlama: ColorRect
var _baslik: VBoxContainer
var _baslik_ust: Label
var _baslik_alt: Label


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	gostergeler = preload("res://arayuz/gostergeler.gd").new()
	gostergeler.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(gostergeler)
	_baslik = VBoxContainer.new()
	_baslik.alignment = BoxContainer.ALIGNMENT_CENTER
	_baslik.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_baslik.offset_bottom = -560
	_baslik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_baslik.modulate.a = 0.0
	_baslik_ust = _etiket(92, Tema.KREM)
	_baslik_alt = _etiket(36, Tema.BAL)
	_baslik.add_child(_baslik_ust)
	_baslik.add_child(_baslik_alt)
	add_child(_baslik)
	var ust := CanvasLayer.new()       # kararma her şeyin üstünde durur
	ust.layer = 40
	add_child(ust)
	_perde = _ortu(Color(0.02, 0.01, 0.03, 0.0), ust)
	_parlama = _ortu(Color(1, 1, 1, 0), ust)
	Sayfa.fare_gidince(_fare_gitti)


func _process(_dt: float) -> void:
	gostergeler.visible = not Sinema.acik and pencere == null and is_instance_valid(Dovus.kahraman) and not get_tree().paused


func _unhandled_input(olay: InputEvent) -> void:
	if pencere != null or Sinema.acik or Gecis.gecerken or not is_instance_valid(Dovus.kahraman):
		return
	if olay.is_action_pressed("duraklat"):
		ac_pencere("res://arayuz/duraklat.gd")
	elif olay.is_action_pressed("canta"):
		ac_pencere("res://arayuz/canta.gd")
	else:
		return
	get_viewport().set_input_as_handled()


## Oynarken fare kameranındır; pencerelerde ve menüde imleç görünür.
func fare(oyunda: bool) -> void:
	if Sayfa.var_mi:
		Sayfa.fare(oyunda)
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if oyunda else Input.MOUSE_MODE_VISIBLE


## Tarayıcıda Esc oyuna ulaşmadan fareyi serbest bırakır. Oyuncu duraklatmak istemiştir.
func _fare_gitti() -> void:
	if pencere == null and not Sinema.acik and not Gecis.gecerken and is_instance_valid(Dovus.kahraman):
		ac_pencere("res://arayuz/duraklat.gd")


# --- pencereler ------------------------------------------------------------

## Pencereyi açar, oyunu durdurur ve fareyi serbest bırakır.
func ac_pencere(yol: String, veri: Variant = null) -> Control:
	if pencere != null:
		return pencere
	pencere = (load(yol) as GDScript).new()
	pencere.theme = Tema.al()
	pencere.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if veri != null:
		pencere.set("veri", veri)
	add_child(pencere)
	get_tree().paused = true
	fare(false)
	Ses.cal("menu_ac")
	return pencere


func kapat_pencere() -> void:
	if pencere == null:
		return
	pencere.queue_free()
	pencere = null
	get_tree().paused = false
	if is_instance_valid(Dovus.kahraman):
		Dovus.kahraman.fareyi_al()
	Ses.cal("menu_kapat")
	pencere_kapandi.emit()


# --- kısa gösteriler -------------------------------------------------------

## altta: yazı ekranın alt üçte birinde durur (kahraman bir şey gösterirken).
func baslik(ust: String, alt := "", sure := 2.6, altta := false) -> void:
	while Cizici.sade and Gecis.gecerken:      # tarayıcıda perde geç açılabilir, yazı onun arkasında akıp gitmesin
		await get_tree().process_frame
	_baslik.offset_top = 560.0 if altta else 0.0
	_baslik.offset_bottom = -40.0 if altta else -560.0
	_baslik_ust.text = ust
	_baslik_alt.text = alt
	_baslik.scale = Vector2.ONE * 1.06
	_baslik.pivot_offset = get_viewport().get_visible_rect().size * 0.5
	var t := create_tween().set_parallel().set_ignore_time_scale()
	t.tween_property(_baslik, "modulate:a", 1.0, 0.5)
	t.tween_property(_baslik, "scale", Vector2.ONE, sure + 0.9).set_trans(Tween.TRANS_SINE)
	t.tween_property(_baslik, "modulate:a", 0.0, 0.7).set_delay(sure)


func bildir(metin: String, renk := Tema.KREM, resim: Texture2D = null) -> void:
	gostergeler.bildir(metin, renk, resim)


## Tuşları öğreten satır. Her öge [eylem ya da hazır yazı, ne yaptığı]; eylemin tuşu ayarlardan okunur.
func ogret(satirlar: Array, sure := 8.0) -> void:
	gostergeler.ogret(satirlar.map(func(o: Array) -> Array: return [Ayarlar.tus_adi(o[0]) if InputMap.has_action(o[0]) else o[0], o[1]]), sure)


func karart(sure := 0.6) -> void:
	await _soldur(_perde, 1.0, sure)


func ac(sure := 0.8) -> void:
	await _soldur(_perde, 0.0, sure)


func parla(renk := Color.WHITE, guc := 0.8, sure := 0.5) -> void:
	_parlama.color = Color(renk, guc)
	_soldur(_parlama, 0.0, sure)


func _soldur(o: ColorRect, a: float, sure: float) -> void:
	var t := create_tween().set_ignore_time_scale()
	t.tween_property(o, "color:a", a, sure)
	await t.finished


func _ortu(renk: Color, ust: Node) -> ColorRect:
	var o := ColorRect.new()
	o.color = renk
	o.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	o.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ust.add_child(o)
	return o


func _etiket(boy: int, renk: Color) -> Label:
	var e := Label.new()
	e.theme = Tema.al()
	e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	e.add_theme_font_size_override("font_size", boy)
	e.add_theme_color_override("font_color", renk)
	e.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.08, 0.85))
	e.add_theme_constant_override("outline_size", boy / 5)
	return e
