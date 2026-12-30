extends Pencere
## Demirci tezgâhı: solda tarifler, sağda seçilen silahın malzemeleri ve Üret düğmesi.
## Kapanınca uretilen doluysa mekân dövme sahnesini oynatır.

var uretilen := ""                   ## tarif adı ya da "artis"

var _liste := VBoxContainer.new()
var _detay := VBoxContainer.new()
var _secili := "artis"


func _ready() -> void:
	kur("Demirci'nin tezgâhı", 1240.0, para_etiketi())
	var iki := HBoxContainer.new()
	iki.add_theme_constant_override("separation", 44)
	govde.add_child(iki)
	iki.add_child(_liste)
	_liste.custom_minimum_size.x = 480
	_liste.add_theme_constant_override("separation", 8)
	iki.add_child(_detay)
	_detay.custom_minimum_size = Vector2(620, 560)
	_detay.alignment = BoxContainer.ALIGNMENT_CENTER
	for ad: String in Veri.al("tarifler"):
		if _neden(ad) == "":
			_secili = ad
			break
	_doldur()
	dugme("Kapat", kapat).grab_focus()


## Üretilememe nedeni; boşsa üretilebilir.
static func _neden(ad: String) -> String:
	if ad == "artis":
		var fiyatlar: Array = Oyun.denge().kilic_fiyati
		if Oyun.kilic_artisi >= fiyatlar.size():
			return "Kılıçların en güçlü hâlinde"
		return "" if Oyun.para >= fiyatlar[Oyun.kilic_artisi] else "Para yetmiyor"
	var t: Dictionary = Veri.al("tarifler")[ad]
	if ad in Oyun.silahlar:
		return "Bunu zaten yaptın"
	if t.bolum > Oyun.bolum():
		return "Bölüm %d'de açılır" % t.bolum
	for m: String in t.malzeme:
		if Oyun.adet(m) < t.malzeme[m]:
			return "Malzeme eksik"
	return "" if Oyun.para >= t.para else "Para yetmiyor"


func _ikon(ad: String) -> Texture2D:
	return Tema.ikon("ikiz" if ad == "artis" else Veri.al("silahlar").get(ad, {}).get("ikon", ad))


func _doldur() -> void:
	bosalt(_liste)
	for ad: String in ["artis"] + Veri.al("tarifler").keys():
		var neden := _neden(ad)
		var d := dugme("", func() -> void:
			_secili = ad
			_doldur(), _liste, "tik")
		d.custom_minimum_size.y = 72
		if ad == _secili:
			d.add_theme_stylebox_override("normal", Tema.kutu(Tema.MOR.lightened(0.2), 14, Tema.BAL, 3, 22, 11))
		var h := HBoxContainer.new()
		h.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		h.offset_left = 12
		h.offset_right = -16
		h.mouse_filter = MOUSE_FILTER_IGNORE
		d.add_child(h)
		resim(_ikon(ad), 60, h).modulate.a = 1.0 if neden == "" or ad in Oyun.silahlar else 0.45
		var ust := "Kılıçları bile" if ad == "artis" else String(Veri.al("tarifler")[ad].ad)
		var l := yazi(ust, 28, Tema.KREM if neden == "" else Tema.SOLUK, h)
		l.size_flags_horizontal = SIZE_EXPAND_FILL
		l.size_flags_vertical = SIZE_SHRINK_CENTER
		var s := yazi("var" if ad in Oyun.silahlar else ("hazır" if neden == "" else ""), 23, Tema.YESIL, h)
		s.size_flags_vertical = SIZE_SHRINK_CENTER
	_detayi_yaz()


func _detayi_yaz() -> void:
	bosalt(_detay)
	var neden := _neden(_secili)
	resim(_ikon(_secili), 210, _detay)
	var ad := ""
	var aciklama := ""
	var para := 0
	var malzeme := {}
	if _secili == "artis":
		var n := Oyun.kilic_artisi
		ad = "Kılıçlar +%d" % mini(n + 1, 5)
		aciklama = "Bütün kılıçların hasarı yüzde %d artar." % int(Oyun.denge().kilic_hasari * 100) if n < 4 else "Makasın iki yarısı birleşir, bitiriş vuruşu dev makasa dönüşür."
		para = Oyun.denge().kilic_fiyati[mini(n, 4)] if n < 5 else 0
	else:
		var t: Dictionary = Veri.al("tarifler")[_secili]
		ad = t.ad
		aciklama = t.get("aciklama", Veri.al("silahlar").get(_secili, {}).get("aciklama", ""))
		para = t.para
		malzeme = t.malzeme
	yazi(ad, 42, Tema.BAL, _detay).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	yazi(aciklama, 27, Tema.KREM, _detay, true).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 30)
	_detay.add_child(h)
	for m: String in ["para"] + malzeme.keys():
		var gerek: int = para if m == "para" else malzeme[m]
		if gerek <= 0:
			continue
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 0)
		h.add_child(v)
		resim(Tema.ikon(m), 70, v)
		yazi("%d / %d" % [Oyun.adet(m), gerek], 26, Tema.YESIL if Oyun.adet(m) >= gerek else Tema.KIRMIZI, v).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		yazi(Veri.al("esyalar")[m].ad, 20, Tema.SOLUK, v).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var d := dugme("Üret" if neden == "" else neden, _uret, _detay, "cekic")
	d.disabled = neden != ""
	d.size_flags_horizontal = SIZE_SHRINK_CENTER
	d.custom_minimum_size.x = 300


func _uret() -> void:
	if _neden(_secili) != "":
		return
	if _secili == "artis":
		Oyun.harca("para", Oyun.denge().kilic_fiyati[Oyun.kilic_artisi])
		Oyun.kilic_artisi += 1
	else:
		var t: Dictionary = Veri.al("tarifler")[_secili]
		Oyun.harca("para", t.para)
		for m: String in t.malzeme:
			Oyun.harca(m, t.malzeme[m])
	uretilen = _secili
	kapat()


## Bot üretebildiği ilk silahı yaptırır.
func bot() -> void:
	for ad: String in Veri.al("tarifler").keys() + ["artis"]:
		if _neden(ad) == "":
			_secili = ad
			_uret()
			return
	kapat()
