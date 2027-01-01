extends Node
## Oyuncunun tercihleri: ses, fare, zorluk, görüntü ve tuşlar. Oyun kaydından ayrı durur.

signal degisti

const DOSYA := "user://ayarlar.cfg"
const KALITE := ["Düşük", "Orta", "Yüksek"]
## Kalite basamağına göre 3B görüntünün çizildiği en çok piksel; gerisini MetalFX ya da FSR büyütür.
const PIKSEL := [640 * 360, 960 * 540, 1280 * 720]
## Tarayıcıda böyle bir büyütme yoktur; görüntü doğrudan bu boyda çizilir, yetişmezse Akicilik düşürür.
const PIKSEL_WEB := [960 * 540, 1280 * 720, 1920 * 1080]

var ses := 0.8
var muzik := 0.65
var hassasiyet := 1.0
var ters_y := false
var kolay := false
var kalite := 2
var tam_ekran := true
var sarsinti := true

var tus_surumu := 0                    ## tuşlar değiştikçe artar; adlarını gösterenler buna bakıp yenilenir
var akicilik: Akicilik                 ## yalnızca tarayıcıda

var _varsayilan_tuslar := {}


func _ready() -> void:
	for eylem in InputMap.get_actions():
		if ProjectSettings.has_setting("input/" + eylem) and not eylem.begins_with("ui_"):
			_varsayilan_tuslar[eylem] = InputMap.action_get_events(eylem)
	if Sayfa.var_mi:
		akicilik = Akicilik.new()
		add_child(akicilik)
	yukle()
	get_window().size_changed.connect(uygula)


func yukle() -> void:
	var c := ConfigFile.new()
	if c.load(DOSYA) == OK:
		for alan: String in ["ses", "muzik", "hassasiyet", "ters_y", "kolay", "kalite", "tam_ekran", "sarsinti"]:
			set(alan, c.get_value("tercih", alan, get(alan)))
		for eylem: String in _varsayilan_tuslar:
			if c.has_section_key("tus", eylem):
				tus_ata(eylem, _kod_coz(c.get_value("tus", eylem)), false)
	uygula()


func kaydet() -> void:
	var c := ConfigFile.new()
	for alan: String in ["ses", "muzik", "hassasiyet", "ters_y", "kolay", "kalite", "tam_ekran", "sarsinti"]:
		c.set_value("tercih", alan, get(alan))
	for eylem: String in _varsayilan_tuslar:
		c.set_value("tus", eylem, _kod(InputMap.action_get_events(eylem)[0]))
	c.save(DOSYA)
	uygula()


func uygula() -> void:
	for ad: String in ["Ses", "Muzik"]:
		var yol := AudioServer.get_bus_index(ad)
		if yol >= 0:
			AudioServer.set_bus_volume_linear(yol, ses if ad == "Ses" else muzik)
	var pencere := get_window()
	var boy := pencere.size if pencere.content_scale_mode != Window.CONTENT_SCALE_MODE_VIEWPORT else pencere.content_scale_size
	var piksel: float = PIKSEL[kalite] if akicilik == null else PIKSEL_WEB[kalite] * akicilik.pay()
	pencere.scaling_3d_scale = clampf(sqrt(piksel / maxf(boy.x * boy.y, 1.0)), 0.34, 1.0)
	RenderingServer.directional_shadow_atlas_set_size(4096 if kalite == 2 else 2048, not Cizici.sade)
	degisti.emit()


func ekrani_ayarla() -> void:
	if Sayfa.var_mi:
		Sayfa.tam_ekran(tam_ekran)
		return
	get_window().mode = Window.MODE_FULLSCREEN if tam_ekran else Window.MODE_MAXIMIZED


# --- tuşlar ----------------------------------------------------------------

## Eylemi yeni tuşa taşır. O tuşu kullanan başka eylem varsa ikisi yer değiştirir.
func tus_ata(eylem: String, olay: InputEvent, degistir := true) -> void:
	var eski: InputEvent = InputMap.action_get_events(eylem)[0]
	if degistir:
		for diger: String in _varsayilan_tuslar:
			if diger != eylem and _kod(InputMap.action_get_events(diger)[0]) == _kod(olay):
				InputMap.action_erase_events(diger)
				InputMap.action_add_event(diger, eski)
	InputMap.action_erase_events(eylem)
	InputMap.action_add_event(eylem, olay)
	tus_surumu += 1


func tuslari_sifirla() -> void:
	tus_surumu += 1
	for eylem: String in _varsayilan_tuslar:
		InputMap.action_erase_events(eylem)
		for olay: InputEvent in _varsayilan_tuslar[eylem]:
			InputMap.action_add_event(eylem, olay)


## Eylemin tuşunun ekranda yazılacak adı: "E", "Boşluk", "Sol tık".
func tus_adi(eylem: String) -> String:
	var olay: InputEvent = InputMap.action_get_events(eylem)[0]
	if olay is InputEventMouseButton:
		return {MOUSE_BUTTON_LEFT: "Sol tık", MOUSE_BUTTON_RIGHT: "Sağ tık", MOUSE_BUTTON_MIDDLE: "Orta tık"}.get(olay.button_index, "Fare %d" % olay.button_index)
	var kod: Key = olay.physical_keycode
	if DisplayServer.get_name() not in ["headless", "web"]:
		kod = DisplayServer.keyboard_get_keycode_from_physical(kod)
	return {KEY_SPACE: "Boşluk", KEY_ESCAPE: "Esc", KEY_ENTER: "Enter", KEY_UP: "Yukarı", KEY_DOWN: "Aşağı", KEY_LEFT: "Sol", KEY_RIGHT: "Sağ"}.get(kod, OS.get_keycode_string(kod))


func _kod(olay: InputEvent) -> String:
	return "fare:%d" % olay.button_index if olay is InputEventMouseButton else "tus:%d" % olay.physical_keycode


func _kod_coz(kod: String) -> InputEvent:
	if kod.begins_with("fare:"):
		var f := InputEventMouseButton.new()
		f.button_index = int(kod.get_slice(":", 1)) as MouseButton
		f.device = -1
		return f
	var t := InputEventKey.new()
	t.physical_keycode = int(kod.get_slice(":", 1)) as Key
	t.device = -1
	return t
