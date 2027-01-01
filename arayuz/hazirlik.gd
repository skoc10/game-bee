extends Node3D
## Oyunun açıldığı yer. Oyun bu bilgisayarda ilk kez açılıyorsa ekran kartının çizim programlarını, ilerlemeyi göstererek
## derletir: bütün malzemeler ve modeller perdenin arkasında birer kare görünür. Bu yapılmazsa ilk açılış bir dakika
## siyah ekranda kalır, ilk dövüş de takılır. Sonraki açılışlarda yalnızca başlığı gösterip ana menüye geçer. Yeni
## malzeme ve modelleri klasörlerinden kendi bulur. Tarayıcıda perde ve ilerleme web sayfasındadır (arac/web/sayfa.html).

const MENU := "res://arayuz/acilis.tscn"
const DOSYA := "user://hazir.txt"
const GOZ := 20                      ## ilerlemeyi gösteren petek gözü sayısı
const GRUP := 12                     ## aynı karede gösterilen dosya sayısı; birer birer gösterince bir buçuk kat uzun sürüyor

var _oran := 0.0
var _gozler: Control


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("arac="):      # paketin içinden deneme: yayın şablonu komut satırında sahne adı kabul etmez
			_gec("res://arac/%s.tscn" % a.trim_prefix("arac="))
			return
	if Sayfa.var_mi:
		_gec(MENU)
		return
	if get_window().mode == Window.MODE_MAXIMIZED:      # komut satırından pencereli açılana dokunulmaz
		Ayarlar.ekrani_ayarla()
	if DisplayServer.get_name() != "headless":
		var hazir := FileAccess.file_exists(DOSYA) and FileAccess.get_file_as_string(DOSYA) == _kimlik()
		_perdeyi_kur(hazir)
		for i in 3:                     # yazılar ekrana gelsin; menü yüklenirken son görüntü olarak kalırlar
			await get_tree().process_frame
		if not hazir:
			await _hazirla()
	_gec(MENU)


func _gec(yol: String) -> void:
	get_tree().change_scene_to_file.call_deferred(yol)


## Derlenenler oyunun, motorun ve işletim sisteminin sürümüyle ekran kartına bağlıdır; Mac'te uygulama başka klasöre
## taşınınca da bir bölümü yeniden derlenebiliyor. Bunlardan biri değişince hazırlık yeniden yapılır. Uygulamanın tarihi,
## sürüm numarası artırılmadan çıkarılan yeni paketi de ayırır.
func _kimlik() -> String:
	var uygulama := OS.get_executable_path()
	return " | ".join([ProjectSettings.get_setting("application/config/version", "1"), Engine.get_version_info().string,
		OS.get_version(), RenderingServer.get_video_adapter_name(), uygulama, str(FileAccess.get_modified_time(uygulama))])


# --- hazırlık --------------------------------------------------------------

## Yarıda kapatılırsa dosya yazılmaz: sonraki açılış baştan başlar, derlenmiş olanları hızla geçer.
func _hazirla() -> void:
	Ses.ozel_muzik("menu")
	_isiklari_kur()
	var isler := _isler()
	var basi := Time.get_ticks_msec()
	for i in range(0, isler.size(), GRUP):
		var gosterilen := isler.slice(i, i + GRUP).map(_goster)
		await RenderingServer.frame_post_draw
		for n: Node3D in gosterilen:
			if n:
				n.queue_free()
		_oran = minf(1.0, float(i + GRUP) / isler.size())
		_gozler.queue_redraw()
	print("Hazırlık %.1f saniye sürdü." % ((Time.get_ticks_msec() - basi) / 1000.0))
	var d := FileAccess.open(DOSYA, FileAccess.WRITE)
	if d:
		d.store_string(_kimlik())


## Çizdirilecek dosyalar. Malzemelerle modeller iç içe sıralanır, çubuk düzgün ilerlesin.
func _isler() -> Array[String]:
	var listeler: Array[Array] = []
	for k: Array in [["res://malzeme/", "tres"], ["res://model/", "glb"], ["res://model/hazir/", "gltf"]]:
		listeler.append(Array(ResourceLoader.list_directory(k[0])).filter(func(d: String) -> bool: return d.get_extension() == k[1]).map(func(d: String) -> String: return k[0] + d))
	var hepsi: Array[String] = []
	var sira := {}
	for l in listeler:
		for i in l.size():
			sira[l[i]] = float(i) / l.size()
	hepsi.assign(sira.keys())
	hepsi.sort_custom(func(a: String, b: String) -> bool: return sira[a] < sira[b])
	return hepsi


## Oyundaki ışığın aynısı: çizim programları ışığın, sisin ve gölgenin türüne göre değişir.
func _isiklari_kur() -> void:
	var w := WorldEnvironment.new()
	w.environment = load("res://dunya/ortam.tres")
	add_child(w)
	var g := DirectionalLight3D.new()
	g.shadow_enabled = true
	g.light_angular_distance = 0.7
	g.rotation_degrees = Vector3(-40, 30, 0)
	add_child(g)
	for l: Light3D in [OmniLight3D.new(), SpotLight3D.new()]:
		l.shadow_enabled = true
		l.position = Vector3(1.5, 1.5, 2.0)
		add_child(l)
	var kamera := Camera3D.new()
	kamera.position.z = 6.0
	add_child(kamera)
	kamera.make_current()
	var k: Node3D = (load("res://model/kahraman.glb") as PackedScene).instantiate()      # teni ışığı geçirir; hep görünsün ki o geçiş de derlensin
	k.position = Vector3(-2.0, -1.0, 0.0)
	add_child(k)


## Malzemeyi bir kürede, modeli olduğu gibi sahneye koyar.
func _goster(yol: String) -> Node3D:
	var kaynak: Resource = load(yol)
	var n: Node3D
	if kaynak is PackedScene:
		n = (kaynak as PackedScene).instantiate()
	elif kaynak is Material and not (kaynak is ShaderMaterial and (kaynak as ShaderMaterial).shader.get_mode() != Shader.MODE_SPATIAL):
		var kure := MeshInstance3D.new()
		kure.mesh = SphereMesh.new()
		kure.material_override = kaynak
		n = kure
	else:
		return null
	add_child(n)
	var kutu := AABB()
	for g: Node in [n] + n.find_children("*", "VisualInstance3D", true, false):
		if g is VisualInstance3D:
			var b := (g as VisualInstance3D).global_transform * (g as VisualInstance3D).get_aabb()
			kutu = b if kutu.size == Vector3.ZERO else kutu.merge(b)
	var olcek := 2.6 / maxf(kutu.size.length(), 0.01)
	n.scale *= olcek
	n.position -= kutu.get_center() * olcek
	return n


# --- görünen ekran ---------------------------------------------------------

func _perdeyi_kur(hazir: bool) -> void:
	var kat := CanvasLayer.new()
	add_child(kat)
	var gecis := Gradient.new()
	gecis.colors = [Color("1a0c27"), Color("3a1f55"), Color("1f5a52")]
	gecis.offsets = [0.0, 0.62, 1.0]
	var zemin := TextureRect.new()
	var d := GradientTexture2D.new()
	d.gradient = gecis
	d.fill_to = Vector2(0, 1)
	zemin.texture = d
	zemin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	kat.add_child(zemin)
	var h := HBoxContainer.new()
	h.theme = Tema.al()
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 90)
	kat.add_child(h)
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = 860
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(v)
	_yazi(v, "ARI OYUNU", 118, Tema.BAL)
	if hazir:
		_yazi(v, "Yükleniyor…", 44, Tema.KREM)
	else:
		_yazi(v, "İlk açılışa özel hazırlık", 44, Tema.KREM)
		_yazi(v, "Görüntüler bu bilgisayara göre hazırlanıyor. Birkaç dakika sürebilir, sonraki açılışlarda beklemezsin.", 28, Tema.SOLUK)
		_gozler = Control.new()
		_gozler.custom_minimum_size = Vector2(860, 110)
		_gozler.draw.connect(_gozleri_ciz)
		v.add_child(_gozler)
	var resim := TextureRect.new()
	resim.texture = load("res://arayuz/ikon/uygulama.png")
	resim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	resim.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	resim.custom_minimum_size = Vector2(460, 460)
	h.add_child(resim)


func _yazi(ust: Node, metin: String, boy: int, renk: Color) -> void:
	var l := Label.new()
	l.text = metin
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", boy)
	l.add_theme_color_override("font_color", renk)
	l.add_theme_color_override("font_outline_color", Color(Tema.MOR, 0.9))
	l.add_theme_constant_override("outline_size", maxi(6, boy / 8))
	ust.add_child(l)


## İki sıra petek gözü; ilerledikçe balla dolar.
func _gozleri_ciz() -> void:
	const YARICAP := 24.0
	for i in GOZ:
		var p := Vector2(YARICAP + i * YARICAP * 1.72, 40.0 + (YARICAP * 1.5 if i % 2 == 1 else 0.0))
		var kose := PackedVector2Array()
		for k in 6:
			kose.append(p + Vector2.from_angle(k * TAU / 6.0) * YARICAP)
		var dolu := clampf(_oran * GOZ - i, 0.0, 1.0)
		_gozler.draw_colored_polygon(kose, Color(Tema.MOR, 0.85).lerp(Tema.BAL, dolu))
		kose.append(kose[0])
		_gozler.draw_polyline(kose, Color(Tema.BAL, 0.35 + 0.65 * dolu), 3.0, true)
