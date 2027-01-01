class_name AyarlarPaneli
extends VBoxContainer
## Ses, görüntü, zorluk ve tuş ayarları. Hem ana menüde hem duraklatma penceresinde durur.

signal geri

const TUS_ADLARI := {"ileri": "İleri", "geri": "Geri", "sola": "Sol", "saga": "Sağ", "zipla": "Zıpla, süzül", "siyril": "Sıyrıl",
	"vurus": "Vur", "nisan": "Nişan al", "etkiles": "Topla, konuş", "silah_1": "İkiz kılıç", "silah_2": "Özel kılıç", "silah_3": "Mızrak",
	"silah_4": "Yay", "ozel_guc": "Özel güç", "bopcu": "Bopçu fırlat", "tekme": "Tekme", "nektar": "Nektar iç", "mesale": "Meşale",
	"pet": "Pet değiştir", "pusula": "Pusula", "canta": "Çanta", "duraklat": "Duraklat"}

var _dinlenen := ""                  # yeni tuşu beklenen eylem
var _dugmeler := {}


func _ready() -> void:
	var iki := HBoxContainer.new()
	iki.add_theme_constant_override("separation", 56)
	add_child(iki)
	var sol := VBoxContainer.new()
	sol.custom_minimum_size.x = 560
	iki.add_child(sol)
	_kaydirak(sol, "Ses", "ses", 0.0, 1.0)
	_kaydirak(sol, "Müzik", "muzik", 0.0, 1.0)
	_kaydirak(sol, "Fare hızı", "hassasiyet", 0.3, 2.5)
	_secenek(sol, "Fareyi dikeyde ters çevir", "ters_y")
	_secenek(sol, "Kolay mod: daha az hasar al, daha çok ver", "kolay")
	_secenek(sol, "Kamera sarsıntısı", "sarsinti")
	_secenek(sol, "Tam ekran", "tam_ekran")
	var satir := _satir(sol, "Görüntü kalitesi")
	var grup := ButtonGroup.new()
	for i in 3:
		var d := Button.new()
		d.text = Ayarlar.KALITE[i]
		d.toggle_mode = true
		d.button_group = grup
		d.button_pressed = Ayarlar.kalite == i
		d.pressed.connect(func() -> void:
			Ayarlar.kalite = i
			if Ayarlar.akicilik:
				Ayarlar.akicilik.sifirla()
			_degisti())
		satir.add_child(d)
	var sag := VBoxContainer.new()
	iki.add_child(sag)
	var kaydir := ScrollContainer.new()
	kaydir.custom_minimum_size = Vector2(500, 560)
	kaydir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sag.add_child(kaydir)
	var liste := VBoxContainer.new()
	liste.size_flags_horizontal = SIZE_EXPAND_FILL
	liste.add_theme_constant_override("separation", 6)
	kaydir.add_child(liste)
	for eylem: String in TUS_ADLARI:
		var t := _satir(liste, TUS_ADLARI[eylem])
		var d := Button.new()
		d.custom_minimum_size.x = 170
		d.pressed.connect(func() -> void:
			_dinlenen = eylem
			d.text = "bir tuşa bas")
		t.add_child(d)
		_dugmeler[eylem] = d
	_tuslari_yaz()
	var alt := HBoxContainer.new()
	add_child(alt)
	var g := Button.new()
	g.text = "Geri"
	g.pressed.connect(func() -> void:
		Ses.cal("sec", Vector3.INF, -4.0)
		geri.emit())
	alt.add_child(g)
	var s := Button.new()
	s.text = "Tuşları sıfırla"
	s.pressed.connect(func() -> void:
		Ayarlar.tuslari_sifirla()
		_tuslari_yaz()
		_degisti())
	alt.add_child(s)


func _satir(ust: Node, ad: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	ust.add_child(h)
	var l := Label.new()
	l.text = ad
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.add_child(l)
	return h


func _kaydirak(ust: Node, ad: String, alan: String, en_az: float, en_cok: float) -> void:
	var h := _satir(ust, ad)
	var k := HSlider.new()
	k.min_value = en_az
	k.max_value = en_cok
	k.step = 0.05
	k.value = Ayarlar.get(alan)
	k.custom_minimum_size = Vector2(300, 40)
	k.size_flags_vertical = SIZE_SHRINK_CENTER
	k.value_changed.connect(func(d: float) -> void:
		Ayarlar.set(alan, d)
		Ayarlar.uygula()
		if alan == "ses":
			Ses.cal("para", Vector3.INF, -4.0))
	k.drag_ended.connect(func(_d: bool) -> void: _degisti())
	h.add_child(k)


func _secenek(ust: Node, ad: String, alan: String) -> void:
	var h := _satir(ust, ad)
	var d := Button.new()
	d.custom_minimum_size.x = 130
	d.toggle_mode = true
	d.button_pressed = Ayarlar.get(alan)
	d.text = "Açık" if d.button_pressed else "Kapalı"
	d.toggled.connect(func(acik: bool) -> void:
		Ayarlar.set(alan, acik)
		d.text = "Açık" if acik else "Kapalı"
		if alan == "tam_ekran":
			Ayarlar.ekrani_ayarla()
		_degisti())
	h.add_child(d)


func _degisti() -> void:
	Ses.cal("tik", Vector3.INF, -6.0)
	Ayarlar.kaydet()


func _tuslari_yaz() -> void:
	for eylem: String in _dugmeler:
		(_dugmeler[eylem] as Button).text = Ayarlar.tus_adi(eylem)


## Yeni tuş beklenirken basılan ilk tuş ya da fare düğmesi eyleme atanır; Esc vazgeçirir.
func _input(olay: InputEvent) -> void:
	if _dinlenen == "" or not olay.is_pressed() or not (olay is InputEventKey or olay is InputEventMouseButton):
		return
	if olay is InputEventMouseButton and olay.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		return
	get_viewport().set_input_as_handled()
	var eylem := _dinlenen
	_dinlenen = ""
	if not (olay is InputEventKey and olay.physical_keycode == KEY_ESCAPE and eylem != "duraklat"):
		var yeni: InputEvent
		if olay is InputEventKey:
			yeni = InputEventKey.new()
			yeni.physical_keycode = olay.physical_keycode
		else:
			yeni = InputEventMouseButton.new()
			yeni.button_index = olay.button_index
		yeni.device = -1
		Ayarlar.tus_ata(eylem, yeni)
		_degisti()
	_tuslari_yaz()
