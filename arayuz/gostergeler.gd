extends Control
## Oyun sırasında ekranda duran her şey: can, seviye, silahlar, görev, boss canı, bildirimler.
## Hepsi tek yerde çizilir; ölçüler 1920x1080 içindir.

var istem := ""                 ## "E" tuşunun şu an yapacağı iş
var istem_payi := 0.0           ## basılı tutulan işlerde ne kadarı bitti (0..1)
var boss: Dusman
var nisan := false
var nisan_dolu := 0.0
var kanat := 1.0                ## süzülme gücü 0..1
var pusula_yonu := NAN          ## hedefin kameraya göre yönü; NAN ise gizli
var pusula_yazisi := ""
var mesale := -1.0              ## kibritin kalan payı; -1 ise elde yok
var binek_can := -1             ## uçarken yusufçuğun kaç vuruşa daha dayanacağı; -1 ise gizli
var hedef: Dusman               ## binekte atılacak okun gideceği arı; çevresinde halka döner
var pilot := -1                 ## otomatik pilot: 1 açık, 0 kapalı, -1 ise gizli
var ogretilen := []             ## [[tuş adı, ne yaptığı], ...]: ekranın altında bir süre görünür

var _can := 1.0
var _can_izi := 1.0
var _boss := 1.0
var _boss_izi := 1.0
var boss_acilis := 0.0         ## boss'un can çubuğu: 0 kapalı, 1 açık
var _istem_acilis := 0.0
var _gorev_parlak := 0.0
var _yara := 0.0
var _zaman := 0.0
var _ogret_kalan := 0.0
var _ogret_acilis := 0.0
var _bildirimler := []          # her biri: [yazı, renk, kalan süre, ikon, adet, ad]
var _cizilen := []              # son çizimde görünen değerler; değişmedikçe yeniden çizilmez

@onready var _yazi := Tema.yazi()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Oyun.esya_geldi.connect(_esya)
	Oyun.gorev_degisti.connect(func() -> void: _gorev_parlak = 1.0)


func yaralan() -> void:
	_yara = 1.0


func bildir(metin: String, renk := Tema.KREM, resim: Texture2D = null) -> void:
	_bildirimler.append([metin, renk, 3.6, resim, 0, ""])


## Tuşları öğreten satır: ogret([["Boşluk", "Zıpla"], ["Shift", "Sıyrıl"]])
func ogret(satirlar: Array, sure := 8.0) -> void:
	ogretilen = satirlar
	_ogret_kalan = sure


func ogretiyor() -> bool:
	return _ogret_kalan > 0.0


func _esya(ad: String, sayi: int) -> void:
	var bilgi: Dictionary = Veri.al("esyalar").get(ad, {})
	if bilgi.is_empty() or sayi <= 0:
		return
	for b: Array in _bildirimler:
		if b[5] == ad:
			b[4] += sayi
			b[2] = 3.0
			b[0] = "+%d %s" % [b[4], bilgi.ad]
			return
	_bildirimler.append(["+%d %s" % [sayi, bilgi.ad], Veri.renk(bilgi.renk), 3.0, Tema.ikon(ad), sayi, ad])


func _process(dt: float) -> void:
	_zaman += dt
	var pay := clampf(Oyun.can / Oyun.en_cok_can(), 0.0, 1.0)
	_can = lerpf(_can, pay, 1.0 - exp(-14.0 * dt))
	_can_izi = maxf(_can, move_toward(_can_izi, _can, dt * 0.35))
	_yara = move_toward(_yara, 0.0, dt * 1.8)
	_gorev_parlak = move_toward(_gorev_parlak, 0.0, dt * 0.5)
	_istem_acilis = move_toward(_istem_acilis, 1.0 if istem != "" else 0.0, dt * 7.0)
	var boss_var := is_instance_valid(boss)
	boss_acilis = move_toward(boss_acilis, 1.0 if boss_var else 0.0, dt * 1.6)
	if boss_var:
		_boss = lerpf(_boss, clampf(boss.can_payi(), 0.0, 1.0), 1.0 - exp(-12.0 * dt))
		_boss_izi = maxf(_boss, move_toward(_boss_izi, _boss, dt * 0.18))
	_ogret_kalan = maxf(0.0, _ogret_kalan - dt)
	_ogret_acilis = move_toward(_ogret_acilis, 1.0 if _ogret_kalan > 0.0 else 0.0, dt * 3.0)
	for b: Array in _bildirimler:
		b[2] -= dt
	_bildirimler = _bildirimler.filter(func(b: Array) -> bool: return b[2] > 0.0)
	var canli := _yara > 0.0 or _can < 0.28 or (mesale >= 0.0 and not Cizici.sade) or is_instance_valid(hedef) or not _bildirimler.is_empty()
	var simdi := _gorunen()
	if canli or simdi != _cizilen:
		_cizilen = simdi
		queue_redraw()


## Ekranda görünen ve kendi kendine oynamayan her şey.
func _gorunen() -> Array:
	var k := Dovus.kahraman
	var var_mi := is_instance_valid(k)
	return [size, snappedf(_can, 0.001), snappedf(_can_izi, 0.001), ceili(Oyun.can), Oyun.en_cok_can(), Oyun.seviye, Oyun.deneyim, Oyun.adet("bopcu"),
		Oyun.adet("nektar"), Oyun.adet("ok"), Oyun.silahlar.hash(), Oyun.silah, Oyun.guc, snappedf(Oyun.guc_dolum, 0.005), Oyun.para, Oyun.hedef().metin,
		k.durum if var_mi else -1, snappedf(k._tekme_bekle, 0.01) if var_mi else 0.0, _gorev_parlak, istem, istem_payi, _istem_acilis, ogretilen,
		_ogret_acilis, is_instance_valid(boss), boss_acilis, snappedf(_boss, 0.001), snappedf(_boss_izi, 0.001), nisan, nisan_dolu, kanat, pusula_yonu if not is_nan(pusula_yonu) else 99.0,
		pusula_yazisi, binek_can, pilot, Ayarlar.tus_surumu, int(_zaman * 12.0) if mesale >= 0.0 else -1]


func _draw() -> void:
	var w := size.x
	var h := size.y
	if _yara > 0.0 or _can < 0.28:
		_kenar(Color(0.85, 0.08, 0.05, maxf(_yara * 0.55, (0.28 - _can) * (1.1 + 0.4 * sin(_zaman * 6.0)))))
	_canlar(Vector2(48, h - 150))
	_silahlar(Vector2(w - 60, h - 78))
	_para(Vector2(w - 56, 54))
	_gorev(Vector2(48, 50))
	_bildirim(Vector2(w - 56, 124))
	if _istem_acilis > 0.0:
		_istemi(Vector2(w * 0.5, h * 0.76))
	if _ogret_acilis > 0.0:
		_ogreti(Vector2(w * 0.5, h * lerpf(0.86, 0.79, boss_acilis)))
	if boss_acilis > 0.0:
		_bossu(Vector2(w * 0.5, h - 84))
	if is_instance_valid(hedef) and hedef.vurulabilir():
		_hedefi()
	if nisan:
		_nisani(Vector2(w, h) * 0.5)
	if kanat < 0.999:
		_halka(Vector2(w * 0.5 + 92, h * 0.55), 21.0, kanat, Tema.YESIL, 6.0)
	if not is_nan(pusula_yonu):
		_pusula(Vector2(w * 0.5, 66))
	if mesale >= 0.0:
		_kibrit(Vector2(48, h - 196))
	if binek_can >= 0:
		_binegi(Vector2(48, h - 216))
	if pilot >= 0:
		_pilotu(Vector2(48, h - 262))


func _canlar(p: Vector2) -> void:
	var genis := 330.0 + minf(Oyun.seviye, 20) * 6.0
	_altigen(p + Vector2(44, 48), 50.0, Color(Tema.MOR, 0.88), Tema.BAL, 4.0)
	draw_arc(p + Vector2(44, 48), 39.0, -PI * 0.5, -PI * 0.5 + TAU * float(Oyun.deneyim) / Oyun.deneyim_gerek(), 40, Tema.YESIL, 6.0, true)
	_yaz(p + Vector2(44, 61), str(Oyun.seviye), 38, Tema.KREM, HORIZONTAL_ALIGNMENT_CENTER)
	var c := Rect2(p + Vector2(104, 30), Vector2(genis, 36))
	draw_style_box(Tema.kutu(Color(Tema.MOR, 0.82), 18, Color(Tema.BAL, 0.6), 3), c.grow(5))
	if _can_izi > 0.01:
		draw_style_box(Tema.kutu(Color(1.0, 0.92, 0.8, 0.7), 15), Rect2(c.position, Vector2(maxf(30.0, genis * _can_izi), 36)))
	if _can > 0.01:
		var renk := Tema.BAL.lerp(Tema.KIRMIZI, smoothstep(0.45, 0.15, _can))
		draw_style_box(Tema.kutu(renk, 15), Rect2(c.position, Vector2(maxf(30.0, genis * _can), 36)))
		draw_style_box(Tema.kutu(Color(1, 1, 1, 0.28), 6), Rect2(c.position + Vector2(9, 6), Vector2(maxf(12.0, genis * _can - 18.0), 8)))
	_yaz(c.position + Vector2(genis * 0.5, 27), "%d / %d" % [ceili(Oyun.can), Oyun.en_cok_can()], 23, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	var x := p.x + 108.0
	var binekte := is_instance_valid(Dovus.kahraman) and Dovus.kahraman.durum == Kahraman.Durum.BINEK      # orada ok harcanmaz
	for ad: String in ["bopcu", "nektar", "ok"]:
		if (Oyun.adet(ad) > 0 or binekte and ad == "ok") and (ad != "ok" or "yay" in Oyun.silahlar):
			var kac := "∞" if binekte and ad == "ok" else str(Oyun.adet(ad))
			var resim := Tema.ikon(ad)
			if resim:
				draw_texture_rect(resim, Rect2(x, p.y + 80, 42, 42), false)
			_yaz(Vector2(x + (48.0 if resim else 0.0), p.y + 112), kac if resim else Veri.al("esyalar")[ad].ad + " " + kac, 27, Tema.KREM)
			x += 104.0 if resim else 150.0


func _silahlar(p: Vector2) -> void:
	var x := p.x
	if Oyun.guc != "":
		var dolu := Oyun.guc_dolum
		var g: Dictionary = Veri.al("gucler")[Oyun.guc]
		_altigen(Vector2(x, p.y), 46.0, Color(Tema.MOR, 0.85), Veri.renk(g.renk) if dolu >= 1.0 else Color(Tema.SOLUK, 0.5), 4.0)
		var resim := Tema.ikon(g.ikon)
		if resim:
			draw_texture_rect(resim, Rect2(x - 30, p.y - 30, 60, 60), false, Color(1, 1, 1, 1.0 if dolu >= 1.0 else 0.4))
		if dolu < 1.0:
			_halka(Vector2(x, p.y), 38.0, dolu, Veri.renk(g.renk), 7.0)
		_tus(Vector2(x, p.y + 52), Ayarlar.tus_adi("ozel_guc"), 20)
		x -= 122.0
	for yuva in [4, 3, 2, 1]:
		var ad := ""
		for s: String in Oyun.silahlar:
			if Veri.al("silahlar").has(s) and Veri.al("silahlar")[s].yuva == yuva and (ad == "" or s == Oyun.silah):
				ad = s
		if ad == "":
			continue
		var secili := ad == Oyun.silah
		_altigen(Vector2(x, p.y), 42.0 if secili else 34.0, Color(Tema.MOR, 0.9 if secili else 0.65), Tema.BAL if secili else Color(Tema.BAL, 0.35), 4.0 if secili else 2.5)
		var resim := Tema.ikon(Veri.al("silahlar")[ad].get("ikon", ad))
		var r := 34.0 if secili else 26.0
		if resim:
			draw_texture_rect(resim, Rect2(x - r, p.y - r, r * 2.0, r * 2.0), false, Color(1, 1, 1, 1.0 if secili else 0.7))
		_tus(Vector2(x, p.y + (47 if secili else 39)), str(yuva), 18)
		x -= 86.0
	var k := Dovus.kahraman
	if "ayak_bicagi" in Oyun.silahlar and is_instance_valid(k) and k.durum != Kahraman.Durum.BINEK:
		var dolu := 1.0 - k._tekme_bekle / float(Veri.al("vuruslar").tekme.bekleme)
		_altigen(Vector2(x, p.y), 34.0, Color(Tema.MOR, 0.65), Color(Tema.BAL, 0.9 if dolu >= 1.0 else 0.25), 2.5)
		var resim := Tema.ikon("ayak_bicagi")
		if resim:
			draw_texture_rect(resim, Rect2(x - 26, p.y - 26, 52, 52), false, Color(1, 1, 1, 0.95 if dolu >= 1.0 else 0.35))
		if dolu < 1.0:
			_halka(Vector2(x, p.y), 27.0, dolu, Tema.BAL, 6.0)
		_tus(Vector2(x, p.y + 39), Ayarlar.tus_adi("tekme"), 18)


func _para(p: Vector2) -> void:
	var metin := str(Oyun.para)
	var en := _yazi.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
	var resim := Tema.ikon("para")
	draw_style_box(Tema.kutu(Color(Tema.MOR, 0.6), 25), Rect2(p.x - en - 78, p.y - 25, en + 92, 50))
	if resim:
		draw_texture_rect(resim, Rect2(p.x - 48, p.y - 24, 48, 48), false)
	else:
		draw_circle(p + Vector2(-24, 0), 17, Tema.BAL, true, -1.0, true)
	_yaz(Vector2(p.x - 58, p.y + 12), metin, 34, Tema.KREM, HORIZONTAL_ALIGNMENT_RIGHT)


func _gorev(p: Vector2) -> void:
	var hedef := Oyun.hedef()
	var metin: String = hedef.metin
	var en := _yazi.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x
	var kayma := (1.0 - smoothstep(0.0, 0.25, 1.0 - _gorev_parlak)) * -40.0 if _gorev_parlak > 0.0 else 0.0
	draw_style_box(Tema.kutu(Color(Tema.MOR.lerp(Tema.BAL.darkened(0.3), _gorev_parlak * 0.7), 0.62), 25), Rect2(p.x + kayma, p.y - 22, en + 78, 50))
	_altigen(p + Vector2(29 + kayma, 3), 14.0, Tema.BAL, Color.WHITE, 0.0)
	_yaz(p + Vector2(56 + kayma, 13), metin, 27, Tema.KREM)


func _istemi(p: Vector2) -> void:
	var metin := istem
	var tus := Ayarlar.tus_adi("etkiles")
	var en := _yazi.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
	var a := smoothstep(0.0, 1.0, _istem_acilis)
	draw_set_transform(p, 0.0, Vector2.ONE * lerpf(0.8, 1.0, a))
	draw_style_box(Tema.kutu(Color(Tema.MOR, 0.80 * a), 30, Color(Tema.BAL, 0.6 * a), 2), Rect2(-en * 0.5 - 52, -30, en + 104, 60))
	if istem_payi > 0.01:
		draw_style_box(Tema.kutu(Color(Tema.BAL, 0.85 * a), 26), Rect2(-en * 0.5 - 48, -26, maxf(52.0, (en + 96) * minf(istem_payi, 1.0)), 52))
	draw_style_box(Tema.kutu(Color(Tema.KREM, a), 10), Rect2(-en * 0.5 - 40, -21, 42, 42))
	_yaz(Vector2(-en * 0.5 - 19, 12), tus, 30, Color(Tema.MOR, a), HORIZONTAL_ALIGNMENT_CENTER, false)
	_yaz(Vector2(-en * 0.5 + 18, 11), metin, 30, Color(Tema.KREM, a))
	draw_set_transform(Vector2.ZERO)


func _ogreti(p: Vector2) -> void:
	var boy := 0.0
	var enler := []
	for o: Array in ogretilen:
		var t := maxf(42.0, _yazi.get_string_size(o[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x + 22.0)
		var m := _yazi.get_string_size(o[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x
		enler.append([t, m])
		boy += t + m + 52.0
	var a := smoothstep(0.0, 1.0, _ogret_acilis)
	draw_style_box(Tema.kutu(Color(Tema.MOR, 0.72 * a), 28), Rect2(p.x - boy * 0.5 - 8.0, p.y - 31.0, boy + 4.0, 62.0))
	var x := p.x - boy * 0.5 + 12.0
	for i in ogretilen.size():
		draw_style_box(Tema.kutu(Color(Tema.KREM, a), 10), Rect2(x, p.y - 20.0, enler[i][0], 40.0))
		_yaz(Vector2(x + enler[i][0] * 0.5, p.y + 10.0), ogretilen[i][0], 27, Color(Tema.MOR, a), HORIZONTAL_ALIGNMENT_CENTER, false)
		_yaz(Vector2(x + enler[i][0] + 12.0, p.y + 10.0), ogretilen[i][1], 28, Color(Tema.KREM, a))
		x += enler[i][0] + enler[i][1] + 52.0


func _bossu(p: Vector2) -> void:
	var genis := 680.0 * smoothstep(0.0, 1.0, boss_acilis)
	var c := Rect2(p.x - genis * 0.5, p.y, genis, 24)
	draw_style_box(Tema.kutu(Color(Tema.MOR, 0.85), 14, Color(Tema.BAL, 0.7), 3), c.grow(6))
	if _boss_izi > 0.005:
		draw_style_box(Tema.kutu(Color(1, 0.95, 0.85, 0.75), 10), Rect2(c.position, Vector2(maxf(20.0, genis * _boss_izi), 24)))
	if _boss > 0.005:
		draw_style_box(Tema.kutu(Tema.KIRMIZI, 10), Rect2(c.position, Vector2(maxf(20.0, genis * _boss), 24)))
		draw_style_box(Tema.kutu(Color(1, 1, 1, 0.25), 4), Rect2(c.position + Vector2(6, 4), Vector2(maxf(8.0, genis * _boss - 12.0), 6)))
	if is_instance_valid(boss) and boss_acilis > 0.7:
		_yaz(Vector2(p.x, p.y - 20), boss.bilgi.ad, 40, Tema.KREM, HORIZONTAL_ALIGNMENT_CENTER)


func _bildirim(p: Vector2) -> void:
	var y := p.y
	for b: Array in _bildirimler.slice(-7):
		var a: float = smoothstep(0.0, 0.5, b[2])
		var en := _yazi.get_string_size(b[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x
		draw_style_box(Tema.kutu(Color(Tema.MOR, 0.6 * a), 22), Rect2(p.x - en - (64 if b[3] else 26), y - 20, en + (78 if b[3] else 40), 44))
		if b[3]:
			draw_texture_rect(b[3], Rect2(p.x - 42, y - 19, 42, 42), false, Color(1, 1, 1, a))
		_yaz(Vector2(p.x - (50 if b[3] else 6), y + 12), b[0], 27, Color(b[1], a), HORIZONTAL_ALIGNMENT_RIGHT)
		y += 52.0


func _nisani(p: Vector2) -> void:
	var r := lerpf(26.0, 11.0, nisan_dolu)
	draw_circle(p, 3.5, Tema.KREM, true, -1.0, true)
	for i in 4:
		var y := Vector2.from_angle(PI * 0.25 + i * PI * 0.5)
		draw_line(p + y * r, p + y * (r + 13.0), Tema.BAL if nisan_dolu >= 1.0 else Tema.KREM, 4.0, true)


## Okun gideceği arının çevresinde dönen halka; arı dalmaya hazırlanınca kızarır.
func _hedefi() -> void:
	var k := get_viewport().get_camera_3d()
	var yer := hedef.get_global_transform_interpolated().origin
	if k == null or k.is_position_behind(yer):
		return
	var p := k.unproject_position(yer)
	var r := clampf(p.distance_to(k.unproject_position(yer + k.global_basis.y * hedef.yaricap * 1.7)), 26.0, 110.0)
	var renk := Tema.KIRMIZI if hedef.durum in [Dusman.Durum.HAZIRLANIR, Dusman.Durum.SALDIRIR] else Tema.BAL
	for i in 4:
		var a := _zaman * 1.5 + i * PI * 0.5
		draw_arc(p, r, a, a + 0.95, 12, Color(Tema.MOR, 0.75), 11.0, true)
		draw_arc(p, r, a + 0.03, a + 0.92, 12, renk, 6.0, true)


func _pusula(p: Vector2) -> void:
	draw_set_transform(p, pusula_yonu)
	draw_colored_polygon(PackedVector2Array([Vector2(0, -34), Vector2(20, 18), Vector2(0, 7), Vector2(-20, 18)]), Tema.BAL)
	draw_polyline(PackedVector2Array([Vector2(0, -34), Vector2(20, 18), Vector2(0, 7), Vector2(-20, 18), Vector2(0, -34)]), Tema.MOR, 3.0, true)
	draw_set_transform(Vector2.ZERO)
	_yaz(p + Vector2(0, 58), pusula_yazisi, 26, Tema.KREM, HORIZONTAL_ALIGNMENT_CENTER)


## Yusufçuğun kalan gücü: üç küçük kanat.
func _binegi(p: Vector2) -> void:
	var resim := Tema.ikon("pet_yusufcuk")
	for i in 3:
		var dolu := i < binek_can
		var r := Rect2(p + Vector2(i * 56.0, 0.0), Vector2(50, 50))
		_altigen(r.get_center(), 27.0, Color(Tema.MOR, 0.78 if dolu else 0.4), Tema.YESIL if dolu else Color(Tema.KREM, 0.25), 3.0)
		if resim:
			draw_texture_rect(resim, r.grow(-6.0), false, Color.WHITE if dolu else Color(0.2, 0.15, 0.25, 0.7))


## Otomatik pilotun tuşu ve durumu.
func _pilotu(p: Vector2) -> void:
	var metin := "Otomatik pilot açık" if pilot == 1 else "Otomatik pilot"
	var en := _yazi.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x
	draw_style_box(Tema.kutu(Color(Tema.YESIL.darkened(0.62) if pilot == 1 else Tema.MOR, 0.82), 23, Color(Tema.YESIL if pilot == 1 else Tema.BAL, 0.75), 2), Rect2(p.x, p.y - 23, en + 78, 46))
	_tus(p + Vector2(30, 0), Ayarlar.tus_adi("etkiles"), 24)
	_yaz(p + Vector2(56, 9), metin, 25, Tema.KREM)


func _kibrit(p: Vector2) -> void:
	draw_style_box(Tema.kutu(Color(Tema.MOR, 0.7), 8), Rect2(p, Vector2(220, 14)))
	draw_style_box(Tema.kutu(Color("e9b878"), 6), Rect2(p + Vector2(2, 2), Vector2(maxf(8.0, 216.0 * mesale), 10)))
	draw_circle(p + Vector2(maxf(10.0, 218.0 * mesale), 7), 9.0 + sin(_zaman * 17.0) * 1.6, Color("ff8a2e"), true, -1.0, true)


func _tus(p: Vector2, ad: String, boy: int) -> void:
	var en := maxf(_yazi.get_string_size(ad, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x + 12.0, boy + 8.0)
	draw_style_box(Tema.kutu(Tema.KREM, 7), Rect2(p.x - en * 0.5, p.y - boy * 0.62, en, boy * 1.24))
	_yaz(p + Vector2(0, boy * 0.36), ad, boy, Tema.MOR, HORIZONTAL_ALIGNMENT_CENTER, false)


func _altigen(p: Vector2, r: float, dolgu: Color, kenar: Color, kalin: float) -> void:
	var k := PackedVector2Array()
	for i in 7:
		k.append(p + Vector2.from_angle(PI / 6.0 + i * PI / 3.0) * r)
	draw_colored_polygon(k.slice(0, 6), dolgu)
	if kalin > 0.0:
		draw_polyline(k, kenar, kalin, true)


func _halka(p: Vector2, r: float, pay: float, renk: Color, kalin: float) -> void:
	draw_arc(p, r, 0.0, TAU, 40, Color(Tema.MOR, 0.6), kalin, true)
	draw_arc(p, r, -PI * 0.5, -PI * 0.5 + TAU * pay, 40, renk, kalin, true)


func _yaz(p: Vector2, metin: String, boy: int, renk: Color, hiza := HORIZONTAL_ALIGNMENT_LEFT, kenarli := true) -> void:
	var en := _yazi.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x
	if hiza == HORIZONTAL_ALIGNMENT_CENTER:
		p.x -= en * 0.5
	elif hiza == HORIZONTAL_ALIGNMENT_RIGHT:
		p.x -= en
	if kenarli:
		draw_string_outline(_yazi, p, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, maxi(4, boy / 4), Color(0.05, 0.02, 0.08, 0.85 * renk.a))
	draw_string(_yazi, p, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, renk)


func _kenar(renk: Color) -> void:
	var saydam := Color(renk, 0.0)
	var w := size.x
	var h := size.y
	var k := 210.0
	for q: Array in [[Vector2(0, 0), Vector2(w, 0), Vector2(w, k), Vector2(0, k)], [Vector2(0, h), Vector2(w, h), Vector2(w, h - k), Vector2(0, h - k)],
			[Vector2(0, 0), Vector2(0, h), Vector2(k, h), Vector2(k, 0)], [Vector2(w, 0), Vector2(w, h), Vector2(w - k, h), Vector2(w - k, 0)]]:
		draw_polygon(PackedVector2Array(q), PackedColorArray([renk, renk, saydam, saydam]))
