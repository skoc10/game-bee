extends Node
## Dövüşün hakemi: kimin vurulduğuna bakar, aynı anda saldıran arı sayısını sınırlar.

signal dusman_oldu(dusman: Dusman)

const EN_COK_SALDIRAN := 2

var kahraman: Kahraman
var dusmanlar: Array[Dusman] = []
var dur := false                     ## ara sahnede arılar saldırmaz
var arena_merkezi := Vector3.ZERO    ## dövüş alanı; yarıçap 0 ise alan serbesttir
var arena_yaricapi := 0.0

var _saldiranlar: Array[Dusman] = []


func kaydol(d: Dusman) -> void:
	dusmanlar.append(d)


func ayril(d: Dusman) -> void:
	dusmanlar.erase(d)
	_saldiranlar.erase(d)


func temizle() -> void:
	dusmanlar.clear()
	_saldiranlar.clear()
	arena_yaricapi = 0.0
	dur = false


## Arı saldırmadan önce sıra ister. Aynı anda en çok iki arı saldırır.
func sira_al(d: Dusman) -> bool:
	if dur or kahraman == null or not kahraman.vurulabilir():
		return false
	if d in _saldiranlar:
		return true
	if _saldiranlar.size() >= EN_COK_SALDIRAN:
		return false
	_saldiranlar.append(d)
	return true


func sira_ver(d: Dusman) -> void:
	_saldiranlar.erase(d)


## Kum Perdesi: arılar kahramanı gözden yitirir, saldırılar yarıda kalır.
func herkes_unutsun() -> void:
	for d in dusmanlar:
		if d.durum in [Dusman.Durum.HAZIRLANIR, Dusman.Durum.SALDIRIR] and not d.bilgi.has("unvan"):
			d.gec(Dusman.Durum.TOPARLANIR)


func savas_var() -> bool:
	for d in dusmanlar:
		if d.uyanik:
			return true
	return false


## Bakılan yöne en uygun düşman: yakın olan ve yönün üstünde duran öne geçer.
func hedef_sec(yer: Vector3, yon: Vector3, menzil: float) -> Dusman:
	var secilen: Dusman = null
	var en_iyi := INF
	for d in dusmanlar:
		if not d.vurulabilir():
			continue
		var fark := d.global_position - yer
		fark.y = 0.0
		var uzak := fark.length() - d.yaricap
		if uzak > menzil:
			continue
		var puan := uzak + 2.2 * (1.0 - fark.normalized().dot(yon))
		if puan < en_iyi:
			en_iyi = puan
			secilen = d
	return secilen


## Önündeki dilimin içindeki düşmanları bulur. aci derece, yukseklik iki yana paydır.
func dilimdekiler(yer: Vector3, yon: Vector3, menzil: float, aci: float, yukseklik := 1.9) -> Array[Dusman]:
	var bulunan: Array[Dusman] = []
	var sinir := cos(deg_to_rad(aci * 0.5))
	for d in dusmanlar:
		if not d.vurulabilir():
			continue
		var fark := d.global_position - yer
		var dik := absf(fark.y) - d.yaricap * 0.6
		fark.y = 0.0
		var uzak := fark.length()
		if uzak - d.yaricap > menzil or dik > yukseklik:
			continue
		if uzak > d.yaricap + 0.3 and aci < 359.0 and fark.normalized().dot(yon) < sinir:
			continue
		bulunan.append(d)
	return bulunan


func alandakiler(yer: Vector3, yaricap: float) -> Array[Dusman]:
	var bulunan: Array[Dusman] = []
	for d in dusmanlar:
		if d.vurulabilir() and d.global_position.distance_to(yer) - d.yaricap <= yaricap:
			bulunan.append(d)
	return bulunan


## Vurulunca işe yarayan dev eşyalar: düğme yuvarlanır, kibrit tutuşur. yon sıfırsa (patlama) eşya dışa itilir.
func esyalara_vur(yer: Vector3, yon: Vector3, menzil: float, aci := 360.0, haric := []) -> void:
	var sinir := cos(deg_to_rad(aci * 0.5))
	for e: VurulanEsya in get_tree().get_nodes_in_group("vurulur"):
		if e in haric or not e.hazir():
			continue
		var fark := e.vurus_yeri() - yer
		var dik := absf(fark.y)
		fark.y = 0.0
		if dik > 2.2 or fark.length() > menzil + e.yaricap:
			continue
		if aci < 359.0 and fark.length() > 0.6 and fark.normalized().dot(yon) < sinir:
			continue
		haric.append(e)
		e.vuruldu(yon if yon != Vector3.ZERO else fark.normalized())


## Kahraman verilen noktaya yeterince yakınsa hasar alır.
func kahramana_vur(h: Hasar, yer: Vector3, yaricap: float) -> bool:
	if kahraman == null or not kahraman.vurulabilir():
		return false
	var govde := kahraman.global_position + Vector3.UP * 0.75
	var fark := govde - yer
	if Vector2(fark.x, fark.z).length() > yaricap + 0.3 or absf(fark.y) > yaricap + 0.75:
		return false
	h.yer = govde
	return kahraman.hasar_al(h)
