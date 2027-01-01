extends Node
## Geliştirme aracı: oyunu açar, verilen tuşlara basar, istenen anlarda kare kaydeder ya da hız ölçer.
## Görüntü pencere boyundan bağımsız olarak 1920x1080 (boyut=3456x2234 ile başka bir boyda) çizilir; fare yakalanmaz.
##
##   godot --path . --fixed-fps 60 res://arac/kare.tscn -- cikti=cikti/kos tus=ileri:1-3,zipla:2-2.2 kare=0.5,2.5
##   godot --path . res://arac/kare.tscn -- olcum=6 tus=ileri:1-7
##
## kare=a,b,c           bu saniyelerdeki görüntüleri <cikti>_1.png, _2.png diye kaydeder
## serit=ilk,aralik,n   n görüntüyü tek resimde yan yana dizer (sutun=4 en=480)
## kamera=x,y,z         kahramanın bedenine göre duran ikinci bir kamera (fov=34, bak=yükseklik ya da düğüm adı)
## olcum=saniye         bu süre boyunca kare hızını ölçüp yazar;  yavas=25  bundan uzun süren (ms) kareleri de tek tek yazar
## derleme=1            ekran kartı için derlenen işlem hatlarını sayıları değiştikçe yazar (ilk açılıştaki bekleyiş bunlardan)
## giris=Ad             mekânın hangi girişinden başlanacağı;  isinla=x,z  kahramanı oraya koyar
## hareket=ad:an,...    o anda kahramanın bedenine kahraman/hareketler.gd'deki hareketi yaptırır
## bot=1                kahramanı arac/bot.gd oynatır; izle=1 ise ara sahneleri atlamaz
## yap=an:ifade;...     o anda ifadeyi çalıştırır; k kahraman, m mekân, D Dovus, O Oyun, E Ekran:  yap=3:D.dusmanlar[0].set("can",50)
## pencere=canta        arayuz/ içindeki pencereyi açar
## gorev=ad             ilerlemeyi o göreve gelmiş gibi hazırlar
## oyun={"seviye":5}    ilerlemeyi değiştirir (cekirdek/oyun.gd'deki alanlar)

const BOYUT := Vector2i(1920, 1080)

var _arg := {}
var _oyun: Node
var _kamera: Camera3D
var _zaman := 0.0
var _derlenen: Array[int] = []
var _levha: Image                    # yarım kalan şerit; mekân değişirse olduğu kadarıyla kaydedilir
var _bekliyor := false


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var p := a.split("=", true, 1)
		_arg[p[0]] = p[1] if p.size() > 1 else ""
	var pencere := get_window()
	pencere.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	pencere.content_scale_size = Vector2i(int(_arg.boyut.get_slice("x", 0)), int(_arg.boyut.get_slice("x", 1))) if _arg.has("boyut") else BOYUT
	KameraKolu.fareyi_yakala = false
	Kayit.klasor = String(_arg.get("cikti", "user://kare")) + "_kayit/"   # oyuncunun kaydına dokunmaz
	if _arg.has("gorev"):
		Bot.hazirla(Oyun, _arg.gorev)
	Oyun.yukle_durum(JSON.parse_string(_arg.get("oyun", "{}")))
	Oyun.can = float(_arg.get("can", Oyun.en_cok_can()))
	Gecis.giris = _arg.get("giris", "Baslangic")
	_oyun = (load(_arg.get("sahne", "res://dunya/kum_meydani.tscn")) as PackedScene).instantiate()
	process_mode = Node.PROCESS_MODE_ALWAYS        # pencere açılıp oyun durunca da çeker
	_oyun.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_oyun)
	if _arg.has("bot"):
		var bot := Bot.new()
		if _arg.has("izle"):
			bot.arg = {"izle": "1", "sessiz": "1", "bit": "yok"}
		add_child(bot)
	var kol := _oyun.find_child("KameraKolu", true, false)
	if _arg.has("isinla"):
		var p := String(_arg["isinla"]).split_floats(",")
		var k: Kahraman = Dovus.kahraman
		k.global_position = Vector3(p[0], (p[2] if p.size() > 2 else Mekan.zemin_yuksekligi(Vector3(p[0], 0, p[1])) + 0.05), p[1])
		k.reset_physics_interpolation()
	if kol and _arg.has("yon"):
		kol.set("yon", deg_to_rad(float(_arg["yon"])))
	if kol and _arg.has("egim"):
		kol.set("egim", deg_to_rad(float(_arg["egim"])))
	if _arg.has("kamera"):
		_kamera = Camera3D.new()
		_kamera.fov = float(_arg.get("fov", "34"))
		_kamera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(_kamera)
		_kamera.make_current()
	if Sayfa.var_mi:               # tarayıcıda programı derlenmemiş cisim görünmez: oyun, hepsi hazır olana kadar durdurulur
		await get_tree().create_timer(0.5).timeout
		_bekliyor = true
		get_tree().paused = true
		await Cizici.hazirla(self)
		get_tree().paused = false
		_bekliyor = false
	if _arg.has("pencere"):
		await get_tree().create_timer(0.6).timeout
		Ekran.ac_pencere("res://arayuz/%s.gd" % _arg.pencere)
	if _arg.has("olcum"):
		await _olc(float(_arg["olcum"]))
	if _arg.has("kare"):
		var no := 0
		for an in String(_arg["kare"]).split_floats(","):
			no += 1
			var resim := await _cek(an)
			await _kaydet(resim, "%s_%d.png" % [_arg["cikti"], no])
	if _arg.has("serit"):
		await _serit(String(_arg["serit"]).split_floats(","))
	if OS.has_feature("web"):
		print("kare bitti")       # deneme sayfası bunu görünce sıradaki işe geçer
	get_tree().quit()


func _process(dt: float) -> void:
	if _bekliyor:
		return
	_zaman += dt
	if _arg.has("derleme"):
		_derlemeyi_yaz()
	for t: String in String(_arg.get("tus", "")).split(",", false):
		var ad := t.get_slice(":", 0)
		var sure := t.get_slice(":", 1).split_floats("-")
		var basili := _zaman >= sure[0] and _zaman < sure[1]
		if basili != Input.is_action_pressed(ad):
			if basili:
				Input.action_press(ad)
			else:
				Input.action_release(ad)
	for y: String in String(_arg.get("yap", "")).split(";", false):
		var an := float(y.get_slice(":", 0))
		if _zaman >= an and _zaman - dt < an:
			var ifade := Expression.new()
			if ifade.parse(y.substr(y.find(":") + 1), ["k", "m", "D", "O", "E"]) == OK:
				ifade.execute([Dovus.kahraman, Mekan.simdiki, Dovus, Oyun, Ekran], self)
			if ifade.has_execute_failed() or ifade.get_error_text() != "":
				push_error("yap: %s: %s" % [y, ifade.get_error_text()])
	for h: String in String(_arg.get("hareket", "")).split(",", false):
		if _zaman >= float(h.get_slice(":", 1)) and _zaman - dt < float(h.get_slice(":", 1)):
			(_beden() as Beden).oynat(h.get_slice(":", 0))
	if _kamera:
		var yer := _beden().get_global_transform_interpolated()
		var k := String(_arg["kamera"]).split_floats(",")
		var bak: String = _arg.get("bak", "0.75")
		var hedef := yer.origin + Vector3.UP * float(bak) if bak.is_valid_float() else (_oyun.find_child(bak, true, false) as Node3D).get_global_transform_interpolated().origin
		_kamera.look_at_from_position(yer.origin + yer.basis * Vector3(k[0], k[1], k[2]), hedef)


func _derlemeyi_yaz() -> void:
	var d: Array[int] = []
	for tur in [RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_CANVAS, RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_MESH, RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SURFACE,
			RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW, RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SPECIALIZATION]:
		d.append(RenderingServer.get_rendering_info(tur))
	if d != _derlenen:
		print("  derleme %.2f sn  tuval %d  model %d  yüzey %d  çizim %d  özel %d" % [_zaman, d[0], d[1], d[2], d[3], d[4]])
		_derlenen = d


## Kahramanın bedeni; ana menüde kahraman yoksa sahnedeki ilk beden.
func _beden() -> Node3D:
	return Dovus.kahraman.beden if is_instance_valid(Dovus.kahraman) else _oyun.find_child("Beden", true, false)


func _cek(an: float) -> Image:
	while _zaman < an:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()


func _serit(s: PackedFloat64Array) -> void:
	var sutun := int(_arg.get("sutun", "4"))
	var en := int(_arg.get("en", "480"))
	if en <= 640:      # küçük karelerde az nokta çizilir, çekim hızlanır
		get_viewport().scaling_3d_scale = 0.4
	var kucuk := Vector2i(en, en * BOYUT.y / BOYUT.x)
	if _arg.has("kirp"):    # ortadan bu oranda dikey bir dilim alır
		kucuk.x = int(kucuk.x * float(_arg["kirp"]))
	var adet := int(s[2])
	_levha = Image.create(kucuk.x * sutun, kucuk.y * ceili(float(adet) / sutun), false, Image.FORMAT_RGB8)
	for i in adet:
		var resim := await _cek(s[0] + s[1] * i)
		resim.convert(Image.FORMAT_RGB8)
		if _arg.has("kirp"):
			var w := int(resim.get_width() * float(_arg["kirp"]))
			resim = resim.get_region(Rect2i((resim.get_width() - w) / 2, 0, w, resim.get_height()))
		resim.resize(kucuk.x, kucuk.y, Image.INTERPOLATE_LANCZOS)
		_levha.blit_rect(resim, Rect2i(Vector2i.ZERO, kucuk), Vector2i(i % sutun, i / sutun) * kucuk)
	await _seridi_yaz()


func _seridi_yaz() -> void:
	if _levha:
		var levha := _levha
		_levha = null
		await _kaydet(levha, "%s.png" % _arg["cikti"])


## Tarayıcıda diske yazılamaz: görüntü, sayfayı sunan deneme sunucusuna gönderilir.
func _kaydet(resim: Image, yol: String) -> void:
	if not OS.has_feature("web"):
		resim.save_png(yol)
		return
	var istek := HTTPRequest.new()
	add_child(istek)
	istek.request_raw("%s/kaydet?ad=%s" % [JavaScriptBridge.eval("location.origin"), yol.get_file().uri_encode()], [], HTTPClient.METHOD_POST, resim.save_png_to_buffer())
	await istek.request_completed


## yap= içinde kullanılır: arıyı ya da boss'u hemen yener.
func yen(d: Dusman) -> void:
	d._yenil(Hasar.yeni(1.0, "kilic", Vector3.FORWARD))


func _exit_tree() -> void:
	_seridi_yaz()
	get_tree().quit()


func _olc(sure: float) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	while _zaman < 1.5:    # ışık ve gölge otursun
		await get_tree().process_frame
	var kareler := PackedFloat64Array()
	var onceki := Time.get_ticks_usec()
	while _zaman < 1.5 + sure:
		await get_tree().process_frame
		var simdi := Time.get_ticks_usec()
		kareler.append((simdi - onceki) / 1000.0)
		onceki = simdi
		if _arg.has("yavas") and kareler[-1] > float(_arg.yavas):
			print("  %.2f sn  %.1f ms  betik %.1f ms  fizik %.1f ms  düğüm %d  düşman %d" % [_zaman, kareler[-1], Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
				Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Dovus.dusmanlar.size()])
	var toplam := 0.0
	for k in kareler:
		toplam += k
	kareler.sort()
	print("ÖLÇÜM  saniyede %.0f kare  ortalama %.1f ms  en yavaş %%1: %.1f ms  çizim %d  üçgen %d" % [
		1000.0 * kareler.size() / toplam, toplam / kareler.size(), kareler[int(kareler.size() * 0.99)],
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
