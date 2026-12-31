extends Mekan
## Yarık: Kum Meydanı ile Karakol arasındaki derin kanyon. Yusufçuğun sırtında geçilir (dunya/ucus.gd).

var _ucus: Ucus


func _init() -> void:
	kimlik = "yarik"
	varis_kaydi = false


func _kur() -> void:
	kum = true
	ortam("res://dunya/ortam.tres")
	gunes(Vector3(-0.62, 0.50, 0.46), Color(1.0, 0.735, 0.46), 3.1, 130.0)
	ic_kur("yarik", false)
	alt = -72.0
	giris("Baslangic", Vector3(0, 16, 46), 0.0)


func _basla() -> void:
	Ses.mekan_muzigi("ucus", "ucus")
	Ses.ortam("ruzgar", -9.0)
	Oyun.pet = "yusufcuk"
	Pet.cagir(kahraman)
	_ucus = Ucus.new()
	add_child(_ucus)
	_ucus.kur()
	_ucus.bitti.connect(_vardik)
	_ucus.basla(kahraman, Pet.yaninda)
	Ekran.ogret([["%s %s" % [Ayarlar.tus_adi("sola"), Ayarlar.tus_adi("saga")], "Yana"], ["%s %s" % [Ayarlar.tus_adi("ileri"), Ayarlar.tus_adi("geri")], "Yukarı, aşağı"], ["siyril", "Takla"], ["vurus", "Vur"], ["etkiles", "Otomatik pilot"]], 9.0)


func _vardik() -> void:
	Oyun.gorev_bitir("ucus1")
	Gecis.git("karakol", "Inis", 0.35)


func bot_yap(b: Bot, k: Kahraman, _dt: float) -> bool:
	if _ucus and k.durum == Kahraman.Durum.BINEK:
		_ucus.bot(b)
		return true
	return false
