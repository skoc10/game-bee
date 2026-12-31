extends Pencere
## Çiçek Adam'ın tezgâhı. Vaha temizlenince bütün fiyatlar iner.

var alinan := ""                     ## tek seferlik eşya alındıysa kapanınca gösterilir

var _raflar := VBoxContainer.new()


func _ready() -> void:
	kur("Çiçek Adam'ın tezgâhı", 1040.0, para_etiketi())
	yazi("Su geri geldi, taç yapraklarım dirildi. Sana indirim yaptım!" if Oyun.oldu("vaha") else "Bopçular taze patladı. Yavaş tut, sallama!", 27, Tema.SOLUK, null, true)
	govde.add_child(_raflar)
	_doldur()
	dugme("Kapat", kapat).grab_focus()


static func fiyat(ad: String) -> int:
	return roundi(Veri.al("dukkan")[ad].fiyat * (1.0 - (Oyun.denge().vaha_indirimi if Oyun.oldu("vaha") else 0.0)))


static func neden(ad: String) -> String:
	var u: Dictionary = Veri.al("dukkan")[ad]
	if u.get("tek", false) and ad in Oyun.silahlar:
		return "Sende var"
	if u.get("bolum", 1) > Oyun.bolum():
		return "Bölüm %d'de gelir" % u.bolum
	return "" if Oyun.para >= fiyat(ad) else "Para yetmiyor"


func _doldur() -> void:
	bosalt(_raflar)
	for ad: String in Veri.al("dukkan"):
		var u: Dictionary = Veri.al("dukkan")[ad]
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 22)
		_raflar.add_child(h)
		resim(Tema.ikon(ad), 92, h)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 0)
		v.size_flags_horizontal = SIZE_EXPAND_FILL
		h.add_child(v)
		yazi("%s" % u.ad + ("" if u.get("tek", false) else "   (sende %d)" % Oyun.adet(ad)), 32, Tema.KREM, v)
		yazi(Veri.al("esyalar").get(ad, Veri.al("silahlar").get(ad, {})).get("aciklama", ""), 23, Tema.SOLUK, v, true)
		var n := neden(ad)
		var d := dugme("%d para" % fiyat(ad) if n in ["", "Para yetmiyor"] else n, _al.bind(ad), h, "para")
		d.disabled = n != ""
		d.custom_minimum_size.x = 210
		d.size_flags_vertical = SIZE_SHRINK_CENTER


func _al(ad: String) -> void:
	if neden(ad) != "":
		return
	var u: Dictionary = Veri.al("dukkan")[ad]
	Oyun.harca("para", fiyat(ad))
	if u.get("tek", false):
		Oyun.silah_ver(ad)
		Oyun.ekle("ok", 20)
		alinan = ad
		kapat()
	else:
		Oyun.ekle(ad, u.adet)
		_doldur()


## Botun alacağı sıradaki şey: önce yay, sonra eksik nektar ve bopçu. Boşsa alacağı yoktur.
static func eksik() -> String:
	if neden("yay") == "":
		return "yay"
	for ad: String in ["nektar", "bopcu"]:
		if Oyun.adet(ad) < {"nektar": 5, "bopcu": 4}[ad] and neden(ad) == "":
			return ad
	return ""


func bot() -> void:
	var ad := eksik()
	if ad == "":
		kapat()
	else:
		_al(ad)
