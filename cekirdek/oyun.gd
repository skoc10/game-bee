extends Node
## Oyuncunun ilerlemesi: can, seviye, çanta, silahlar, görev. Kayıt dosyasına bunlar yazılır.

signal degisti                               ## göstergeler yenilensin
signal seviye_atladi(yeni: int, kac: int)
signal esya_geldi(ad: String, adet: int)
signal gorev_degisti
signal silah_degisti

const SAKLANAN := ["ad", "seviye", "deneyim", "can", "para", "canta", "silahlar", "silah", "kilic_artisi", "petler", "pet",
	"gucler", "guc", "gelismeler", "olaylar", "gorev", "damga", "mekan", "giris", "sure"]

var ad := "Yolcu"
var seviye := 1
var deneyim := 0
var can := 100.0
var para := 0
var canta := {}                 # eşya ya da malzeme -> adet
var silahlar := ["ikiz"]
var silah := "ikiz"
var kilic_artisi := 0           # bütün kılıçların ortak geliştirmesi: 0..5
var petler := []
var pet := ""
var gucler := []
var guc := ""
var gelismeler := []            # altın sandıklardan çıkan kalıcı gelişmeler
var olaylar := {}               # bir kez olan her şey: açılan sandık, biten dövüş, gösterilen sahne
var gorev := 0                  # veri/gorevler.json sırasındaki yer
var damga := 0                  # lisanstaki Sv.: biten bölüm sayısı
var mekan := "kum_meydani"      # son fotoğrafın çekildiği yer
var giris := "Baslangic"
var sure := 0.0

var guc_dolum := 1.0            # 1 olunca özel güç hazır
var yakin_silah := "ikiz"       # ok bitince dönülen silah
var kibrit := 1.0               # meşalenin kalan payı
var yenilgi := {}               # boss ya da görev -> kaç kez yenildik; aynı boss her seferinde biraz zayıflar
var aranan := ""                # pusulada aranan yer (veri/mekanlar.json'daki adı); varınca boşalır


func _process(dt: float) -> void:
	sure += dt
	if guc_dolum < 1.0 and guc != "":
		guc_dolum = minf(1.0, guc_dolum + dt / guc_bekleme())
		if guc_dolum >= 1.0:
			degisti.emit()


# --- sayılar ---------------------------------------------------------------

func denge() -> Dictionary:
	return Veri.al("denge")


func en_cok_can() -> float:
	return denge().can.taban + denge().can.artis * (seviye - 1) + (25.0 if "can" in gelismeler else 0.0) + (40.0 if "can2" in gelismeler else 0.0)


## Verilen silahın bu andaki hasar çarpanı: seviye, kılıç geliştirmesi ve kalıcı gelişmeler.
func hasar_carpani(silah_adi := silah) -> float:
	var bilgi: Dictionary = Veri.al("silahlar").get(silah_adi, {})
	var c: float = (1.0 + denge().seviye_hasari * (seviye - 1)) * float(bilgi.get("carpan", 1.0))
	if bilgi.get("takim") == "kilic":
		c *= 1.0 + denge().kilic_hasari * kilic_artisi
	if "hasar" in gelismeler:
		c *= 1.1
	return c * (denge().kolay.verilen_hasar if Ayarlar.kolay else 1.0)


func bolum() -> int:
	return hedef().bolum


## Arıların can ve hasarı her bölümde artar.
func bolum_carpani() -> float:
	return 1.0 + denge().bolum_artisi * (bolum() - 1)


func deneyim_gerek() -> int:
	return denge().deneyim.taban + denge().deneyim.artis * (seviye - 1)


func suzulme_suresi() -> float:
	return denge().suzulme + (1.5 if "kanat" in gelismeler else 0.0)


func mesale_suresi() -> float:
	return denge().mesale + (60.0 if "kibrit" in gelismeler else 0.0)


func guc_bekleme() -> float:
	return Veri.al("gucler")[guc].bekleme - (8.0 if "guc" in gelismeler else 0.0)


# --- kazanma ve harcama ----------------------------------------------------

func deneyim_ver(miktar: int) -> void:
	if seviye >= denge().seviye_tavani:
		return
	deneyim += miktar
	var once := seviye
	while deneyim >= deneyim_gerek() and seviye < denge().seviye_tavani:
		deneyim -= deneyim_gerek()
		seviye += 1
	if seviye > once:
		can = en_cok_can()
		seviye_atladi.emit(seviye, seviye - once)
	degisti.emit()


func ekle(esya: String, sayi := 1) -> void:
	if esya == "para":
		para += sayi
	else:
		canta[esya] = adet(esya) + sayi
	esya_geldi.emit(esya, sayi)
	degisti.emit()


func adet(esya: String) -> int:
	return para if esya == "para" else int(canta.get(esya, 0))


func harca(esya: String, sayi := 1) -> bool:
	if adet(esya) < sayi:
		return false
	if esya == "para":
		para -= sayi
	else:
		canta[esya] = adet(esya) - sayi
	degisti.emit()
	return true


func iyiles(miktar: float) -> void:
	can = minf(en_cok_can(), can + miktar)
	degisti.emit()


func silah_ver(yeni: String) -> void:
	if yeni not in silahlar:
		silahlar.append(yeni)
		silah_degisti.emit()
	silah_sec(yeni)


func silah_sec(yeni: String) -> void:
	if yeni in silahlar and yeni != silah and Veri.al("silahlar").has(yeni):
		if silah != "yay":
			yakin_silah = silah
		silah = yeni
		silah_degisti.emit()
		degisti.emit()


## 1-4 tuşları: 1 ikiz kılıç, 2 özel kılıçlar (basıldıkça sıradaki), 3 mızrak, 4 yay.
func yuva_sec(yuva: int) -> void:
	var uygun := silahlar.filter(func(s: String) -> bool: return Veri.al("silahlar").has(s) and Veri.al("silahlar")[s].yuva == yuva)
	if not uygun.is_empty():
		silah_sec(uygun[(uygun.find(silah) + 1) % uygun.size()])


func guc_ver(yeni: String) -> void:
	if yeni not in gucler:
		gucler.append(yeni)
	guc = yeni
	guc_dolum = 1.0
	degisti.emit()


func pet_ver(yeni: String) -> void:
	if yeni not in petler:
		petler.append(yeni)
	pet = yeni
	degisti.emit()


# --- olaylar ve görev ------------------------------------------------------

func oldu(olay: String) -> bool:
	return olaylar.has(olay)


func isaretle(olay: String) -> void:
	olaylar[olay] = true


func hedef() -> Dictionary:
	var sira: Array = Veri.al("gorevler").sira
	return sira[mini(gorev, sira.size() - 1)]


## Görevi bitirir. Sırası gelmemiş bir iş önceden yapıldıysa sırası gelince kendiliğinden geçilir.
func gorev_bitir(kimlik: String) -> void:
	isaretle("gorev:" + kimlik)
	var once := gorev
	var son: int = Veri.al("gorevler").sira.size() - 1
	var puan := 0
	while gorev < son and oldu("gorev:" + hedef().kimlik):
		puan += int(hedef().deneyim)
		gorev += 1
	if gorev != once:
		deneyim_ver(puan)
		gorev_degisti.emit()
		degisti.emit()


func gecti(kimlik: String) -> bool:
	return oldu("gorev:" + kimlik)


## Görevin sıradaki yeri; bot, testler ve ana menü kullanır.
func gorev_no(kimlik: String) -> int:
	var sira: Array = Veri.al("gorevler").sira
	for i in sira.size():
		if sira[i].kimlik == kimlik:
			return i
	return -1


# --- kayıt -----------------------------------------------------------------

func yeni_oyun() -> void:
	var bos: Node = (get_script() as GDScript).new()
	yukle_durum(bos.durum())
	yenilgi.clear()
	bos.free()


func durum() -> Dictionary:
	var d := {}
	for alan: String in SAKLANAN:
		d[alan] = get(alan)
	return d.duplicate(true)


func yukle_durum(d: Dictionary) -> void:
	d = d.duplicate(true)
	for alan: String in SAKLANAN:
		if d.has(alan):
			set(alan, d[alan])
	guc_dolum = 1.0
	yakin_silah = silah if silah != "yay" else "ikiz"
	aranan = ""
	can = clampf(can, 1.0, en_cok_can())
	silah_degisti.emit()
	gorev_degisti.emit()
	degisti.emit()


func kaydet() -> bool:
	return Kayit.yaz(durum())
