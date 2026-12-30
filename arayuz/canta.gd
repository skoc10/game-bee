extends Pencere
## Çanta: solda lisans, sağda silahlar, eşyalar, petler, güçler. Seçilenin ne işe yaradığı altta yazar.

var _raflar := VBoxContainer.new()
var _bilgi := HBoxContainer.new()
var _secili := []                    # [tür, ad]


func _ready() -> void:
	kur("Çanta", 1500.0, para_etiketi())
	var iki := HBoxContainer.new()
	iki.add_theme_constant_override("separation", 40)
	govde.add_child(iki)
	var sol := VBoxContainer.new()
	iki.add_child(sol)
	var yuva := Control.new()
	yuva.custom_minimum_size = Lisans.BOY * 0.68
	sol.add_child(yuva)
	var kart := Lisans.new()
	yuva.add_child(kart)
	kart.pivot_offset = Vector2.ZERO
	kart.scale = Vector2.ONE * 0.68
	yazi("Can %d / %d" % [ceili(Oyun.can), Oyun.en_cok_can()], 30, Tema.KREM, sol)
	yazi("Sonraki seviyeye %d deneyim" % (Oyun.deneyim_gerek() - Oyun.deneyim), 26, Tema.SOLUK, sol)
	var kazanilan := Oyun.gelismeler.map(func(g: String) -> String: return Veri.al("sandiklar").altin[g].ad)
	yazi("Altın sandıklar %d / %d%s" % [kazanilan.size(), Veri.al("sandiklar").altin.size(), "" if kazanilan.is_empty() else ": " + ", ".join(kazanilan)], 24, Tema.SOLUK, sol, true).custom_minimum_size.x = Lisans.BOY.x * 0.68
	var sag := VBoxContainer.new()
	sag.size_flags_horizontal = SIZE_EXPAND_FILL
	iki.add_child(sag)
	sag.add_child(_raflar)
	sag.add_child(_bilgi)
	_bilgi.custom_minimum_size.y = 118
	_doldur()
	dugme("Kapat", kapat).grab_focus()


func _doldur() -> void:
	bosalt(_raflar)
	var silahlar: Dictionary = Veri.al("silahlar")
	_raf("Silahlar", Oyun.silahlar.map(func(s: String) -> Array:
		return ["silah", s, Tema.ikon(silahlar[s].get("ikon", s) if silahlar.has(s) else s), "+%d" % Oyun.kilic_artisi if silahlar.get(s, {}).get("takim") == "kilic" and Oyun.kilic_artisi > 0 else "", Oyun.silah == s]))
	var esyalar := []
	for ad: String in Veri.al("esyalar"):
		if ad != "para" and Oyun.adet(ad) > 0:
			esyalar.append(["esya", ad, Tema.ikon(ad), str(Oyun.adet(ad)), false])
	_raf("Eşyalar", esyalar)
	_raf("Petler", Oyun.petler.map(func(p: String) -> Array: return ["pet", p, Tema.ikon("pet_" + p), "", Oyun.pet == p]))
	_raf("Güçler", Oyun.gucler.map(func(g: String) -> Array: return ["guc", g, Tema.ikon(Veri.al("gucler")[g].ikon), "", Oyun.guc == g]))
	_bilgiyi_yaz()


func _raf(ad: String, liste: Array) -> void:
	if liste.is_empty():
		return
	yazi(ad, 26, Tema.BAL, _raflar)
	var h := HFlowContainer.new()
	h.add_theme_constant_override("h_separation", 10)
	h.add_theme_constant_override("v_separation", 10)
	_raflar.add_child(h)
	for o: Array in liste:
		kare(o[2], o[3], o[4], func() -> void:
			_secili = [o[0], o[1]]
			_bilgiyi_yaz(), h, 88.0)


func _bilgiyi_yaz() -> void:
	bosalt(_bilgi)
	if _secili.is_empty():
		yazi("Bir şeye tıkla, ne işe yaradığını gör.", 26, Tema.SOLUK, _bilgi)
		return
	var tur: String = _secili[0]
	var ad: String = _secili[1]
	var b: Dictionary = {}
	match tur:
		"silah": b = Veri.al("silahlar").get(ad, Veri.al("tarifler").get(ad, {}))
		"esya": b = Veri.al("esyalar")[ad]
		"pet": b = Veri.al("petler")[ad]
		"guc": b = Veri.al("gucler")[ad]
	var v := VBoxContainer.new()
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	_bilgi.add_child(v)
	yazi(b.ad if tur != "pet" else "%s, %s" % [b.lakap, b.ad], 34, Tema.KREM, v)
	yazi(b.get("aciklama", "Demirci bununla silah yapar."), 25, Tema.SOLUK, v, true)
	if ad == "nektar":
		var d := dugme("İç", func() -> void:
			Dovus.kahraman.nektar_ic()
			_doldur(), _bilgi, "bal")
		d.disabled = Oyun.can >= Oyun.en_cok_can() or Oyun.adet("nektar") < 1
	elif tur == "silah" and ad != "ayak_bicagi" and Oyun.silah != ad:
		dugme("Kuşan", _yap.bind(func() -> void: Oyun.silah_sec(ad)), _bilgi)
	elif tur == "guc" and Oyun.guc != ad:
		dugme("Seç", _yap.bind(func() -> void: Oyun.guc_ver(ad)), _bilgi)
	elif tur == "pet" and Oyun.pet != ad:
		dugme("Çağır", _yap.bind(func() -> void:
			Oyun.pet = ad
			Pet.cagir(Dovus.kahraman)), _bilgi)


func _yap(is_: Callable) -> void:
	is_.call()
	_doldur()


func _input(olay: InputEvent) -> void:
	super(olay)
	if olay.is_action_pressed("canta"):
		get_viewport().set_input_as_handled()
		kapat()
