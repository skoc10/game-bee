class_name Kamp
extends Node3D
## Dikiş kutusunun önündeki kamp: Demirci'nin örsü ve Çiçek Adam'ın saksısı. İkisi de Para Arısı kaçınca yerleşir.
## Konuşmalar, tezgâh ve dükkân pencereleri, dövme sahnesi buradadır. Başka mekânlarda yerleri verilerek yeniden kurulur;
## Maden'in durağında yalnızca Demirci vardır.

const DEMIRCI := Vector2(10.0, 47.0)
const CICEK := Vector2(-9.4, 46.2)

var demirci_yeri: Variant = DEMIRCI   ## açıkta Vector2, içeride yüksekliğiyle Vector3
var cicek_yeri: Variant = CICEK       ## null ise Çiçek Adam gelmez
var selam := Callable()               ## doluysa Demirci'nin bu mekândaki ilk sözü
var demirci: Karakter
var cicek: CicekAdam

var _m: Mekan
var _ors: Node3D
var _ocak: Alev
var _vurus := -1


func _ready() -> void:
	_m = Mekan.simdiki
	_ors = _m.koy("ors", _yanina(demirci_yeri, -1.5, 0.3), Vector3(0, 80, 0), 0.62, -0.04, "ag", self)
	_m.koy("tezgah", _yanina(demirci_yeri, 2.4, 1.4), Vector3(0, -104, 0), 0.78, -0.05, "ag", self)
	_m.koy("cay_mumu", _yanina(demirci_yeri, 1.8, -2.4), Vector3(0, 20, 0), 0.8, -0.06, "ag", self)
	_ocak = Alev.yeni(0.75, 3.4, 9.0)
	_ocak.position = _m.zemine(_yanina(demirci_yeri, 1.8, -2.4), 0.78)
	add_child(_ocak)
	demirci = Karakter.yeni("demirci", -90.0, "cekic")
	demirci.position = _m.zemine(demirci_yeri)
	add_child(demirci)
	_istem(demirci.position + Vector3(-0.9, 0.7, 0), "Demirci'yle konuş", _demirciyle_konus)
	if cicek_yeri == null:
		return
	cicek = CicekAdam.yeni("cicek_adam", 90.0)
	cicek.position = _m.zemine(cicek_yeri, -0.06)
	add_child(cicek)
	_m.koy("tabela", _yanina(cicek_yeri, -1.5, -2.0), Vector3(0, 40, 0), 0.7, -0.1, "sus", self)
	_istem(cicek.position + Vector3(0.7, 0.7, 0), "Çiçek Adam'la konuş", _cicekle_konus)


func _yanina(yer: Variant, sag: float, geri: float) -> Variant:
	return yer + (Vector2(sag, geri) if yer is Vector2 else Vector3(sag, 0.0, geri))


func _istem(yer: Vector3, metin: String, is_: Callable) -> void:
	var e := _m.etkilesim(yer, metin, is_, 2.7)
	e.mesafe = 2.7


## Demirci işinin başındadır; yaklaşınca çekici bırakıp bakar.
func _process(_dt: float) -> void:
	var k := Dovus.kahraman
	if Sinema.acik or not is_instance_valid(k):
		return
	var uzak := k.global_position.distance_to(demirci.global_position)
	demirci.bosta = "cekic" if uzak > 5.0 else ""
	if uzak <= 5.0 and demirci.beden.oynuyor("cekic"):
		demirci.beden.birak()
	if demirci.bosta == "cekic" and uzak < 40.0:
		var n := int(floorf(demirci.beden._eylem_ani + 0.55))
		if n != _vurus and n == 1:
			_kivilcim(-6.0)
		_vurus = n


func _kivilcim(siddet: float) -> void:
	var yer := _ors.global_position + Vector3.UP * 0.78
	Ses.cal("cekic", yer, siddet, randf_range(0.94, 1.06))
	Efekt.sac("kivilcim", yer, 12, Vector3.UP, 4.0, 0.8, 0.8, 0.08)


## Dinleyenin omzunun üstünden konuşanı gösterir.
func _cek(konusan: Vector3, dinleyen: Vector3, boy := 1.05, sure := 0.0, fov := 40.0) -> void:
	var f := ((dinleyen - konusan) * Vector3(1, 0, 1)).normalized()
	Sinema.kamera(dinleyen + f * 0.75 + f.cross(Vector3.UP) * 1.25 + Vector3.UP * 1.4, konusan + Vector3.UP * boy, fov, sure)


## Kahramanı karşısındakinin önüne getirir.
func _karsisina(kisi: Vector3, yan: Vector3) -> void:
	var k := _m.kahraman
	await k.yuru(_m.zemine(kisi + yan))
	k.don(kisi)


# --- Demirci ----------------------------------------------------------------

func _demirciyle_konus() -> void:
	var k := _m.kahraman
	if not Oyun.gecti("kamp1"):
		await _tanisma()
	elif selam.is_valid():
		var soz := selam
		selam = Callable()
		await soz.call()
	else:
		k.don(demirci.global_position)
		Ses.mirilda("demirci", "Hoş geldin")
	await _tezgah()
	await _m.bolum_sonu()


func _tanisma() -> void:
	var k := _m.kahraman
	var d := demirci.global_position
	demirci.bosta = ""
	demirci.beden.birak()
	Sinema.basla()
	_cek(d, _m.zemine(d + Vector3(-1.1, 0, -2.0)), 1.0, 0.8)
	await _karsisina(d, Vector3(-1.1, 0, -2.0))
	demirci.beden.oynat("el_salla")
	await Sinema.konus("demirci", "Para Arısı'nı kaçıran sen misin? Boyuna bakan inanmaz!")
	demirci.beden.oynat("anlat")
	await Sinema.konus("demirci", "Ben Demirci. Örsüm somun, ocağım çay mumu. İğneyle balmumu getir, sana bıçak döveyim.")
	_cek(k.global_position, d, 1.0)
	k.beden.duygu = "kizgin"
	await Sinema.konus("kahraman", "Ablam kovanda. Kraliçe'yi yenecek kadar güçlenmeliyim.")
	k.beden.duygu = "sakin"
	_cek(d, k.global_position, 1.0)
	await Sinema.konus("demirci", "Öyleyse Mağara'dan başla. Al şu kibriti, devrik mangalın közünde yakarsın.")
	demirci.beden.birak()
	await Odul.goster("kibrit", "Kibrit", "Mangalın közünde yakınca meşale olur", Color(1.0, 0.6, 0.3), 2.4)
	Oyun.gorev_bitir("kamp1")
	await Sinema.bitir(0.4)


## Maden'in durağındaki ilk karşılaşma.
func maden_selami() -> void:
	Oyun.isaretle("demirci_maden")
	var k := _m.kahraman
	var d := demirci.global_position
	demirci.bosta = ""
	demirci.beden.birak()
	Sinema.basla()
	_cek(d, _m.zemine(d + Vector3(-1.1, 0, -2.0)), 1.0, 0.8)
	await _karsisina(d, Vector3(-1.1, 0, -2.0))
	demirci.beden.oynat("el_salla")
	await Sinema.konus("demirci", "Sen de mi buradasın? Demirim bitti, örsü sırtladığım gibi aramaya indim.")
	demirci.beden.oynat("anlat")
	await Sinema.konus("demirci", "Hurdalıkta kocaman bir Demir Arı dolanıyor.")
	await Sinema.konus("demirci", "Oraya bu kılıçlarla gidilmez. Getir de bileyelim!")
	demirci.beden.birak()
	await Sinema.bitir(0.4)


func _tezgah() -> void:
	var p := Ekran.ac_pencere("res://arayuz/demirci.gd")
	await Ekran.pencere_kapandi
	var ad := String(p.get("uretilen")) if is_instance_valid(p) else ""
	if ad != "":
		await _dov(ad)


## Dövme: kızgın bıçak örsün üstünde, üç çekiç, sonra eşya kahramanın elinde.
func _dov(ad: String) -> void:
	var k := _m.kahraman
	var ust := _ors.global_position + Vector3.UP * 0.76
	Sinema.basla()
	demirci.bakilan(ust)
	k.konum(_m.zemine(ust + Vector3(-1.6, 0, 1.0)), ust)
	k.beden.bak = ust
	var is_ := Ganimet.model("makas" if ad == "artis" else ad)
	is_.scale = Vector3.ONE * Odul._sigdir(is_) * 1.2
	is_.position = ust
	is_.rotation = Vector3(0, 0.6, 0)
	add_child(is_)
	var kor := StandardMaterial3D.new()
	kor.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	kor.albedo_color = Color(1.0, 0.35, 0.05, 0.75)
	kor.emission_enabled = true
	kor.emission = Color(1.0, 0.38, 0.08)
	kor.emission_energy_multiplier = 3.0
	for g: GeometryInstance3D in is_.find_children("*", "GeometryInstance3D", true, false):
		g.material_overlay = kor
	Sinema.kamera(ust + Vector3(-1.5, 0.55, -1.5), ust + Vector3.UP * 0.15, 40.0)
	Sinema.kamera(ust + Vector3(-1.1, 0.40, -1.2), ust + Vector3.UP * 0.12, 38.0, 1.7)
	demirci.beden.oynat("cekic", 1.6)
	for i in 3:
		await Sinema.bekle(0.34 if i == 0 else 0.56)
		if Sinema.atla:
			break
		_kivilcim(0.0)
		Efekt.sars(0.22)
		kor.emission_energy_multiplier = 6.0
		create_tween().tween_property(kor, "emission_energy_multiplier", 2.6 - i * 0.8, 0.3)
	await Sinema.bekle(0.3)
	is_.queue_free()
	demirci.beden.birak()
	k.beden.bak = null
	var s: Dictionary = Veri.al("tarifler").get(ad, {})
	if ad == "artis":
		await Odul.goster("makas", "Kılıçlar +%d" % Oyun.kilic_artisi, "Bütün kılıçların hasarı arttı" if Oyun.kilic_artisi < 5 else "Bitiriş vuruşu dev makasa dönüştü!", Tema.BAL, 2.0)
	else:
		Oyun.silah_ver(ad)
		await Odul.goster(ad, s.ad, s.get("aciklama", Veri.al("silahlar").get(ad, {}).get("aciklama", "")), Veri.renk(Veri.al("silahlar").get(ad, {}).get("renk", "ffce6b")), 2.5)
	await Sinema.bitir(0.4)
	if ad == "ayak_bicagi":
		Ekran.ogret([["tekme", "Tekme: çok sert vurur, kalkanı açar"]], 8.0)
	elif ad == "mizrak":
		Ekran.ogret([["silah_3", "Mızrak"], ["silah_1", "İkiz Kılıç"]], 8.0)
	elif ad != "artis":
		Ekran.ogret([["silah_2", "Özel kılıçlar, bastıkça değişir"]], 8.0)


# --- Çiçek Adam --------------------------------------------------------------

func _cicekle_konus() -> void:
	if Oyun.hedef().kimlik == "kamp2":
		await _yusufcuk_haberi()
	elif not Oyun.oldu("tanisma_cicek"):
		await _cicek_tanisma()
	else:
		_m.kahraman.don(cicek.global_position)
		cicek.sevin()
		if Oyun.oldu("vaha") and not Oyun.oldu("cicek_vaha"):
			await _vaha_sevinci()
		else:
			Ses.mirilda("cicek_adam", "Buyur bakalım")
	var p := Ekran.ac_pencere("res://arayuz/dukkan.gd")
	await Ekran.pencere_kapandi
	if is_instance_valid(p) and p.get("alinan") == "yay":
		cicek.sevin()
		await Odul.goster("yay", "Yay", "Sağ tıkla nişan al, sol tıkla at. Yirmi ok hediye.", Tema.YESIL, 2.5)
		Ekran.ogret([["silah_4", "Yay"], ["nisan", "Nişan al"], ["vurus", "Ok at"]], 9.0)
	await _m.bolum_sonu()


func _cicek_tanisma() -> void:
	Oyun.isaretle("tanisma_cicek")
	var c := cicek.global_position
	Sinema.basla()
	_cek(c, _m.zemine(c + Vector3(2.0, 0, 0.4)), 1.1, 0.8)
	await _karsisina(c, Vector3(2.0, 0, 0.4))
	cicek.sevin()
	cicek.duygu = "mutlu"
	await Sinema.konus("cicek_adam", "Bir misafir! Kökleri olmayan bir misafir! Ne güzel, yürüyerek geliyorlar.")
	await Sinema.konus("cicek_adam", "Bopçu, ok, nektar... Paran varsa hepsi senindir. Prenses bizi hep sulardı, onu geri getir.")
	cicek.duygu = "saskin"
	await Sinema.konus("cicek_adam", "O gideli arılar vahanın suyunu da kesti. Meydanın batısında, sulama kabının orada.")
	cicek.duygu = "sakin"
	await Sinema.bitir(0.5)


## Vaha uyandıktan sonraki ilk karşılaşma.
func _vaha_sevinci() -> void:
	Oyun.isaretle("cicek_vaha")
	var c := cicek.global_position
	Sinema.basla()
	_cek(c, _m.zemine(c + Vector3(2.0, 0, 0.4)), 1.1, 0.8)
	await _karsisina(c, Vector3(2.0, 0, 0.4))
	cicek.sevin()
	cicek.duygu = "mutlu"
	await Sinema.konus("cicek_adam", "Köklerimde hissettim! Su geri geldi! Sen yaptın, değil mi?")
	await Sinema.konus("cicek_adam", "Bundan sonra sana her şey yüzde yirmi ucuz. Bu bir çiçek sözüdür.")
	cicek.duygu = "sakin"
	await Sinema.bitir(0.5)


func _yusufcuk_haberi() -> void:
	Oyun.isaretle("tanisma_cicek")
	var k := _m.kahraman
	var c := cicek.global_position
	Sinema.basla()
	_cek(c, _m.zemine(c + Vector3(2.0, 0, 0.4)), 1.1, 0.8)
	await _karsisina(c, Vector3(2.0, 0, 0.4))
	cicek.duygu = "saskin"
	await Sinema.konus("cicek_adam", "Mağaradan sağ mı çıktın? Yaprakların, pardon, saçların kömür olmuş!")
	_cek(k.global_position, c, 1.0)
	await Sinema.konus("kahraman", "Para Arısı Yarık'ın karşısına kaçtı. Oraya nasıl geçerim?")
	_cek(c, k.global_position, 1.1)
	cicek.duygu = "sakin"
	await Sinema.konus("cicek_adam", "Uçarak! Yarık'ın kıyısında bir yusufçuk ağa takıldı. Kurtarırsan seni sırtında taşır.")
	cicek.duygu = "mutlu"
	await Sinema.konus("cicek_adam", "Yolda akıncılar gezer. Uzağa yetişen bir silahın olsun, bende güzel bir yay var.")
	cicek.duygu = "sakin"
	Oyun.gorev_bitir("kamp2")
	await Sinema.bitir(0.5)
