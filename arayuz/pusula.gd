extends Control
## Aramalı pusula. Kahraman pusulayı kuma koyar, yazılan harfler kuma kazınır; Enter'a basınca yol belirir.
## Oyun durmaz, yalnızca arılar bekler. Eşleştirme ve yol dunya/pusula_izi.gd'dedir.

const EN := 2.5                       ## kumdaki yazı alanının boyutları (m)
const BOY := 0.62

var _girdi := LineEdit.new()
var _onizleme: Label
var _liste: HFlowContainer
var _tuval: SubViewport
var _tuval_yazisi: Label
var _kum: MeshInstance3D
var _kum_malzemesi: ShaderMaterial
var _pusula: Node3D
var _igne: Node3D
var _igne_yonu := 0.0
var _igne_hizi := 0.0
var _bulunan := {}
var _bitti := false
var _zaman := 0.0


func _ready() -> void:
	get_tree().set_deferred("paused", false)      # Ekran pencere açarken durdurur; burada dünya sürer
	var k := Dovus.kahraman
	if not is_instance_valid(k) or Dovus.savas_var() or k.durum != Kahraman.Durum.SERBEST or not k.is_on_floor():
		Ekran.bildir("Pusula için önce soluklan", Tema.KIRMIZI)
		Ekran.kapat_pencere.call_deferred()
		_bitti = true
		return
	Sinema.basla(false)
	_kuma_koy(k)
	_arayuzu_kur()
	_girdi.grab_focus.call_deferred()


## Pusula, yazı alanı ve kamera. Yazı kahramanın baktığı yönden okunur.
func _kuma_koy(k: Kahraman) -> void:
	var on := Odul._bos_yon(k)
	var yan := on.cross(Vector3.UP)
	k.yon = on
	k.beden.oynat("yaz")
	var g := k.global_position
	_pusula = Mekan.model_ac("pusula")
	_pusula.scale = Vector3.ONE * 0.44
	_pusula.rotation.y = atan2(on.x, on.z)
	Mekan.ekle(_pusula, _yere(g + on * 1.88))
	_igne = _pusula.find_child("igne", true, false)
	var kapak := _pusula.find_child("kapak", true, false) as Node3D
	if kapak:
		kapak.rotation.x = 1.4
		create_tween().tween_property(kapak, "rotation:x", -0.35, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tuval = SubViewport.new()
	_tuval.size = Vector2i(1024, 256)
	_tuval.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_tuval)
	var zemin := ColorRect.new()
	zemin.color = Color.BLACK
	zemin.size = Vector2(1024, 256)
	_tuval.add_child(zemin)
	_tuval_yazisi = Label.new()
	_tuval_yazisi.theme = Tema.al()
	_tuval_yazisi.size = Vector2(1024, 256)
	_tuval_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tuval_yazisi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tuval_yazisi.add_theme_font_size_override("font_size", 190)
	_tuval_yazisi.add_theme_color_override("font_color", Color.WHITE)
	_tuval.add_child(_tuval_yazisi)
	_kum = MeshInstance3D.new()
	_kum.mesh = _kum_orgusu(g + on * 1.18, yan, on)
	_kum_malzemesi = ShaderMaterial.new()
	_kum_malzemesi.shader = load("res://golgelendirici/kum_yazisi.gdshader")
	_kum_malzemesi.set_shader_parameter("yazi", _tuval.get_texture())
	_kum.material_override = _kum_malzemesi
	_kum.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Mekan.simdiki.add_child(_kum)
	Efekt.sac("kum", _pusula.global_position, 10, Vector3.UP, 1.6, 0.95, 0.8, 0.3)
	Ses.cal("pusula", _pusula.global_position)
	Sinema.kamera(g + on * 0.55 + Vector3.UP * 3.0, g + on * 1.08, 50.0, 0.7)


static func _yere(p: Vector3) -> Vector3:
	return Vector3(p.x, Mekan.zemin_yuksekligi(p + Vector3.UP * 0.8), p.z)


## Zeminin eğimine uyan yazı yüzeyi.
func _kum_orgusu(orta: Vector3, yan: Vector3, on: Vector3) -> ArrayMesh:
	var y := SurfaceTool.new()
	y.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 20
	var nz := 6
	for j in nz + 1:
		for i in nx + 1:
			var u := float(i) / nx
			var w := float(j) / nz
			y.set_uv(Vector2(u, w))
			y.add_vertex(_yere(orta + yan * (u - 0.5) * EN - on * (w - 0.5) * BOY) + Vector3.UP * 0.022)
	for j in nz:
		for i in nx:
			var a := j * (nx + 1) + i
			for q: int in [a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1]:
				y.add_index(q)
	y.generate_normals()
	y.generate_tangents()
	return y.commit()


func _arayuzu_kur() -> void:
	var kutu := PanelContainer.new()
	kutu.add_theme_stylebox_override("panel", Tema.kutu(Color(Tema.MOR, 0.80), 24, Color(Tema.BAL, 0.5), 3, 30, 18))
	kutu.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM)
	kutu.grow_horizontal = Control.GROW_DIRECTION_BOTH
	kutu.grow_vertical = Control.GROW_DIRECTION_BEGIN
	kutu.offset_bottom = -130          # sinema bandının üstünde
	kutu.custom_minimum_size.x = 980
	add_child(kutu)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	kutu.add_child(v)
	_onizleme = Label.new()
	_onizleme.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_onizleme.add_theme_font_size_override("font_size", 38)
	v.add_child(_onizleme)
	_liste = HFlowContainer.new()
	_liste.alignment = FlowContainer.ALIGNMENT_CENTER
	_liste.add_theme_constant_override("h_separation", 10)
	_liste.add_theme_constant_override("v_separation", 8)
	v.add_child(_liste)
	for kimlik: String in Veri.al("mekanlar"):
		if PusulaIzi.bilinen(kimlik):
			var d := Button.new()
			d.text = Veri.al("mekanlar")[kimlik].ad
			d.focus_mode = Control.FOCUS_NONE
			d.add_theme_font_size_override("font_size", 25)
			d.pressed.connect(func() -> void:
				_girdi.text = d.text
				_degisti(d.text)
				_ara())
			_liste.add_child(d)
	var alt := Label.new()
	alt.text = "Yaz, Enter'a bas     ·     Boş Enter: sıradaki görev     ·     Esc: kapat"
	alt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	alt.add_theme_font_size_override("font_size", 23)
	alt.add_theme_color_override("font_color", Tema.SOLUK)
	v.add_child(alt)
	_girdi.max_length = 16
	_girdi.position = Vector2(-2000, 0)
	_girdi.size = Vector2(400, 40)
	_girdi.text_changed.connect(_degisti)
	_girdi.text_submitted.connect(func(_m: String) -> void: _ara())
	add_child(_girdi)
	_degisti("")


func _input(olay: InputEvent) -> void:
	if _bitti:
		return
	if olay is InputEventKey and olay.pressed and olay.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_kapat()
	elif olay is InputEventMouseButton and olay.pressed:
		_girdi.grab_focus.call_deferred()


func _degisti(metin: String) -> void:
	var eski := _tuval_yazisi.text
	_tuval_yazisi.text = metin
	var en := Tema.yazi().get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, 190).x
	_tuval_yazisi.add_theme_font_size_override("font_size", mini(190, int(190.0 * 960.0 / maxf(en, 960.0))))
	if metin.length() > eski.length():
		Ses.cal("yaz", Vector3.INF, -3.0, randf_range(0.9, 1.15))
		var pay := clampf(en / 1024.0, 0.0, 0.94) * 0.5
		var k := Dovus.kahraman
		var yer := k.global_position + k.yon * 1.18 + k.yon.cross(Vector3.UP) * pay * EN
		Efekt.sac("kum", _yere(yer), 5, Vector3.UP + k.yon, 1.5, 0.8, 0.55, 0.08)
	_bulunan = PusulaIzi.bul(metin)
	if metin.strip_edges() == "":
		_onizleme.text = "Nereye?"
		_onizleme.add_theme_color_override("font_color", Tema.KREM)
	elif _bulunan.is_empty():
		_onizleme.text = "Pusula böyle bir yer bilmiyor"
		_onizleme.add_theme_color_override("font_color", Tema.SOLUK)
	elif _bulunan.acik:
		_onizleme.text = _bulunan.ad
		_onizleme.add_theme_color_override("font_color", Tema.BAL)
	else:
		_onizleme.text = "%s: yolu henüz kapalı" % _bulunan.ad
		_onizleme.add_theme_color_override("font_color", Tema.KIRMIZI)


## İğne bulunan yere döner; bir şey bulunamadıysa boşta salınır.
func _process(dt: float) -> void:
	_zaman += dt
	if _bitti or not is_instance_valid(_igne):
		return
	var hedef := _zaman * 1.3
	if not _bulunan.is_empty() and _bulunan.acik:
		var yer := PusulaIzi.yeri(_bulunan.kimlik)
		if yer != Vector3.INF:
			var f := yer - _pusula.global_position
			hedef = atan2(f.x, f.z) - _pusula.rotation.y
	var fark := wrapf(hedef - _igne_yonu, -PI, PI)
	_igne_hizi += (fark * 46.0 - _igne_hizi * 4.2) * dt
	_igne_yonu += _igne_hizi * dt
	_igne.rotation.y = _igne_yonu


func _ara() -> void:
	if _bitti:
		return
	var kimlik: String = _bulunan.get("kimlik", "")
	if _girdi.text.strip_edges() == "":
		kimlik = PusulaIzi.GOREV
	elif kimlik == "" or not _bulunan.acik:
		Ses.cal("bos", Vector3.INF, -6.0)
		_igne_hizi += 26.0
		return
	Oyun.aranan = kimlik
	if kimlik == "karakol":
		Oyun.gorev_bitir("pusula")
	Ses.cal("pusula", Vector3.INF, 2.0)
	_bitti = true
	var k := Dovus.kahraman
	var yer := _yere(k.global_position + k.yon * 1.18)
	var hedef := PusulaIzi.yeri(kimlik)
	var yon := ((hedef - yer) * Vector3(1, 0, 1)).normalized() if hedef != Vector3.INF else k.yon
	var t := create_tween()
	t.tween_method(func(x: float) -> void: _kum_malzemesi.set_shader_parameter("solma", x), 0.0, 1.0, 0.9)
	for i in 5:
		Efekt.sac("polen", yer + k.yon.cross(Vector3.UP) * randf_range(-0.8, 0.8), 8, yon + Vector3.UP * 0.9, 3.6, 0.35, 1.0, 0.2)
		await get_tree().create_timer(0.09).timeout
	await t.finished
	_topla()


func _kapat() -> void:
	_bitti = true
	_topla()


## Pusulayı kumdan alır, kamerayı geri verir.
func _topla() -> void:
	if is_instance_valid(_pusula):
		Efekt.sac("kum", _pusula.global_position, 6, Vector3.UP, 1.4, 0.9, 0.7, 0.2)
		_pusula.queue_free()
	if is_instance_valid(_kum):
		_kum.queue_free()
	if is_instance_valid(Dovus.kahraman):
		Dovus.kahraman.beden.birak()
	Ekran.kapat_pencere()
	Sinema.bitir(0.5)


## Bot görevin istediği adı yazar.
func bot() -> void:
	if _bitti:
		return
	_girdi.text = "karakol" if Oyun.hedef().kimlik == "pusula" else ""
	_degisti(_girdi.text)
	_ara()
