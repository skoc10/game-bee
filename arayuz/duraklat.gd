extends Pencere
## Duraklatma penceresi: devam, ayarlar, ana menü, çıkış.

var _ayarlar: AyarlarPaneli
var _dugmeler := VBoxContainer.new()
var _soru := VBoxContainer.new()


func _ready() -> void:
	kur("Duraklatıldı", 520.0)
	govde.add_child(_dugmeler)
	govde.add_child(_soru)
	_soru.visible = false
	dugme("Devam et", kapat, _dugmeler).grab_focus()
	dugme("Çanta", func() -> void:
		kapat()
		Ekran.ac_pencere("res://arayuz/canta.gd"), _dugmeler)
	dugme("Ayarlar", _ayar_ac, _dugmeler)
	dugme("Takıldım", _kurtar, _dugmeler)
	dugme("Ana menü", _sor.bind("Ana menüye dön", func() -> void:
		kapat()
		Gecis.menuye()), _dugmeler)
	if not Sayfa.var_mi:
		dugme("Oyundan çık", _sor.bind("Oyundan çık", func() -> void: get_tree().quit()), _dugmeler)
	yazi("Görev: %s" % Oyun.hedef().metin, 26, Tema.SOLUK, null, true)


## Bir yere sıkışan oyuncuyu biraz geriye, açık bir yere koyar.
func _kurtar() -> void:
	kapat()
	var k := Dovus.kahraman
	if is_instance_valid(k) and k.kurtar():
		Ekran.parla(Color.BLACK, 1.0, 0.7)
	else:
		Ekran.bildir("Şu an buradan taşınamazsın.", Tema.KIRMIZI)


## Kaydedilmemiş ilerleme kaybolacağı için bir kez sorar.
func _sor(metin: String, is_: Callable) -> void:
	bosalt(_soru)
	_dugmeler.visible = false
	_soru.visible = true
	yazi("Son fotoğraftan sonra yaptıkların kaydedilmedi.", 28, Tema.KREM, _soru, true)
	dugme(metin, is_, _soru)
	dugme("Vazgeç", _don, _soru).grab_focus()


func _don() -> void:
	_soru.visible = false
	_dugmeler.visible = true


func _ayar_ac() -> void:
	_dugmeler.visible = false
	_ayarlar = AyarlarPaneli.new()
	govde.add_child(_ayarlar)
	_ayarlar.geri.connect(_ayar_kapat)


func _ayar_kapat() -> void:
	_ayarlar.queue_free()
	_ayarlar = null
	_cerceve.reset_size()
	_dugmeler.visible = true


func geri_tusu() -> void:
	if _ayarlar:
		_ayar_kapat()
	elif _soru.visible:
		_don()
	else:
		kapat()
