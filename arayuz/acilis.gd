extends Node3D
## Ana menü: arkada Kum Meydanı, önde kovana bakan kahraman. Oyun buradan açılır.

const YER := Vector2(9.0, 32.0)
const KOVAN := Vector3(-135, 34, -60)

var _kamera := Camera3D.new()
var _beden := Beden.new()
var _yuzey := Control.new()
var _sayfa: Control
var _zaman := 0.0
var _on := Vector3.FORWARD


func _ready() -> void:
	Mekan.menu = true
	add_child((load("res://dunya/kum_meydani.tscn") as PackedScene).instantiate())
	Mekan.menu = false
	var yer := Mekan.simdiki.zemine(YER)
	_on = ((KOVAN - yer) * Vector3(1, 0, 1)).normalized()
	_beden.add_child(Mekan.model_ac("kahraman"))
	add_child(_beden)
	_beden.position = yer
	_beden.rotation.y = atan2(_on.x, _on.z)
	_kamera.fov = 46.0
	_kamera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_kamera.far = 500.0
	var mercek := CameraAttributesPractical.new()
	mercek.dof_blur_far_enabled = false
	_kamera.attributes = mercek
	add_child(_kamera)
	_kamera.make_current()
	_kamerayi_koy()
	Ekran.fare(false)
	Ses.ozel_muzik("menu")
	Ses.ortam("ruzgar", -15.0)
	if Kayit.var_mi():
		Oyun.yukle_durum(Kayit.oku())
	var kat := CanvasLayer.new()
	add_child(kat)
	_yuzey.theme = Tema.al()
	_yuzey.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	kat.add_child(_yuzey)
	_ana()
	_yuzey.modulate.a = 0.0
	if Sayfa.var_mi and not Gecis.gecerken:      # sayfa ilk kez açılıyor; menüye dönüşte perdeyi Gecis açar
		await Cizici.hazirla(self)
		Sayfa.acildi()
	create_tween().tween_property(_yuzey, "modulate:a", 1.0, 1.2).set_delay(0.3)


func _process(dt: float) -> void:
	_zaman += dt
	_kamerayi_koy()


func _physics_process(dt: float) -> void:
	_beden.guncelle(dt, Vector3.ZERO, true)
	if Engine.get_physics_frames() % 5 == 0:
		var y := _beden.position + Vector3(randf_range(-7, 7), 0, randf_range(-7, 5))
		Efekt.sac("tane", Vector3(y.x, Mekan.zemin_yuksekligi(y) + 0.05, y.z), 1, Vector3(1, 0.35, 0.3), 2.6, 0.25, 0.7)


func _kamerayi_koy() -> void:
	var yan := _on.cross(Vector3.UP)
	var salin := sin(_zaman * 0.13)
	var yer := _beden.position - _on * (4.3 + 0.3 * salin) - yan * (1.25 + 0.35 * salin) + Vector3.UP * (1.1 + 0.12 * sin(_zaman * 0.21))
	_kamera.look_at_from_position(yer, _beden.position + _on * 9.0 - yan * 2.0 + Vector3.UP * 2.5)


# --- sayfalar --------------------------------------------------------------

func _sayfa_ac() -> VBoxContainer:
	if _sayfa:
		_sayfa.queue_free()
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	v.offset_left = 130
	v.offset_right = 640
	v.offset_top = 120
	v.offset_bottom = -90
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	_yuzey.add_child(v)
	_sayfa = v
	return v


func _yazi(ust: Node, metin: String, boy: int, renk: Color) -> Label:
	var l := Label.new()
	l.text = metin
	l.add_theme_font_size_override("font_size", boy)
	l.add_theme_color_override("font_color", renk)
	l.add_theme_color_override("font_outline_color", Color(Tema.MOR, 0.9))
	l.add_theme_constant_override("outline_size", maxi(8, boy / 7))
	ust.add_child(l)
	return l


func _dugme(ust: Node, metin: String, is_: Callable) -> Button:
	var d := Button.new()
	d.text = metin
	d.alignment = HORIZONTAL_ALIGNMENT_LEFT
	d.add_theme_font_size_override("font_size", 36)
	d.custom_minimum_size.x = 380
	d.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	d.pressed.connect(func() -> void:
		Ses.cal("sec")
		is_.call())
	d.mouse_entered.connect(func() -> void: Ses.cal("tik", Vector3.INF, -12.0))
	ust.add_child(d)
	return d


func _ana() -> void:
	var v := _sayfa_ac()
	_yazi(v, "ARI OYUNU", 118, Tema.BAL)
	_yazi(v, "Minik bir insan, dev bir kovan.", 32, Tema.KREM)
	var bosluk := Control.new()
	bosluk.custom_minimum_size.y = 24
	v.add_child(bosluk)
	var kayit := Kayit.var_mi()
	if kayit:
		_dugme(v, "Devam et", _devam).grab_focus()
	var y := _dugme(v, "Yeni oyun", _yeni)
	if not kayit:
		y.grab_focus()
	_dugme(v, "Ayarlar", _ayarlar)
	if not Sayfa.var_mi:
		_dugme(v, "Çıkış", func() -> void: get_tree().quit())
	if kayit:
		var kart := Lisans.new()
		v.add_child(kart)
		kart.top_level = true
		kart.scale = Vector2.ONE * 0.5
		kart.rotation = 0.05
		kart.position = Vector2(_yuzey.get_viewport_rect().size.x - Lisans.BOY.x * 0.75 - 90.0, -20.0)      # ortasından küçülür


func _devam() -> void:
	_basla(Oyun.mekan, Oyun.giris)


func _yeni() -> void:
	var v := _sayfa_ac()
	_yazi(v, "Adın ne?", 64, Tema.BAL)
	var ad := LineEdit.new()
	ad.placeholder_text = "Yolcu"
	ad.max_length = 14
	ad.add_theme_font_size_override("font_size", 40)
	v.add_child(ad)
	ad.grab_focus()
	if Kayit.var_mi():
		var u := _yazi(v, "İlk fotoğrafı çektirince eski kaydının üstüne yazılır.", 26, Tema.KREM)
		u.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var git := func() -> void:
		Oyun.yeni_oyun()
		if ad.text.strip_edges() != "":
			Oyun.ad = ad.text.strip_edges()
		Lisans.fotograf = null
		_basla("kum_meydani", "Baslangic")
	ad.text_submitted.connect(func(_m: String) -> void: git.call())
	_dugme(v, "Başla", git)
	_dugme(v, "Geri", func() -> void:
		if Kayit.var_mi():
			Oyun.yukle_durum(Kayit.oku())
		_ana())


func _ayarlar() -> void:
	var v := _sayfa_ac()
	v.offset_right = 1500
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(p)
	var a := AyarlarPaneli.new()
	p.add_child(a)
	a.geri.connect(_ana)


func _basla(mekan: String, giris: String) -> void:
	for d: Button in _yuzey.find_children("*", "Button", true, false):
		d.disabled = true
	Gecis.git(mekan, giris, 1.0)
