class_name PusulaIzi
extends Node3D
## Pusulada aranan yere giden yol: uçuşan polen, ekranın üstünde ok ve uzaklık.
## Her mekânda bir tane durur; aranan yer başka mekândaysa oraya açılan kapıyı gösterir. Varınca kapanır.

const VARIS := 4.5
const GOREV := "gorev"               ## pusulaya boş basılınca aranan: sıradaki görevin yeri

var _bekle := 0.0
var _gorev := ""                     # görev aranırken hangi görev olduğu; bitince iz kapanır


func _process(dt: float) -> void:
	var g := Ekran.gostergeler
	var k := Dovus.kahraman
	if Oyun.aranan == "" or not is_instance_valid(k) or Mekan.simdiki == null:
		g.pusula_yonu = NAN
		return
	var gorevde := Oyun.aranan == GOREV
	var b: Dictionary = {"ad": "Görev", "yer": {"mekan": Oyun.hedef().mekan}} if gorevde else Veri.al("mekanlar")[Oyun.aranan]
	if gorevde and _gorev not in ["", Oyun.hedef().kimlik]:
		Oyun.aranan = ""
		_gorev = ""
		return
	_gorev = Oyun.hedef().kimlik if gorevde else ""
	var burada: bool = b.has("sahne") and Mekan.simdiki.kimlik == Oyun.aranan and b.get("yer", {}).get("mekan", "") != Mekan.simdiki.kimlik
	var hedef := yeri(Oyun.aranan)
	if burada:
		_vardi(b.ad)
		return
	if hedef == Vector3.INF or k.durum == Kahraman.Durum.BINEK:
		g.pusula_yonu = NAN
		return
	var fark := (hedef - k.global_position) * Vector3(1, 0, 1)
	var uzak := fark.length()
	var bu_mekanda: bool = b.get("yer", {}).get("mekan", "") == Mekan.simdiki.kimlik and not (b.has("sahne") and b.sahne != Veri.al("mekanlar")[Mekan.simdiki.kimlik].sahne)
	if uzak < VARIS and bu_mekanda:
		_vardi(b.ad)
		return
	var kam := get_viewport().get_camera_3d()
	if kam:
		var on := -kam.global_basis.z
		g.pusula_yonu = wrapf(atan2(on.x, on.z) - atan2(fark.x, fark.z), -PI, PI)
		g.pusula_yazisi = "%s  %d m" % [b.ad, roundi(uzak)]
	_bekle -= dt
	if _bekle <= 0.0 and uzak > 2.0 and not Sinema.acik:
		_bekle = 0.10
		_polen(k.global_position, hedef)


## Aranan yerin bu mekândaki noktası ya da oraya açılan kapı.
static func yeri(aranan: String) -> Vector3:
	var m := Mekan.simdiki
	var k := Dovus.kahraman
	if aranan == GOREV:
		return m.isaretler.get(m.hedef_isareti(), Vector3.INF)
	if aranan == "kameraman":
		var en_iyi := Vector3.INF
		for f: Node3D in m.get_tree().get_nodes_in_group("fotograf"):
			if en_iyi == Vector3.INF or f.global_position.distance_to(k.global_position) < en_iyi.distance_to(k.global_position):
				en_iyi = f.global_position
		if en_iyi != Vector3.INF:
			return en_iyi
	return m.isaretler.get(m.isarete(aranan), Vector3.INF)


## Kahramanın önünden hedefe doğru, yere yakın süzülen polen. İç mekânda yolu izler.
func _polen(bas: Vector3, hedef: Vector3) -> void:
	var m := Mekan.simdiki
	var ara := hedef
	if Oyun.aranan != "kameraman":
		ara = m.siradaki_nokta(bas, m.hedef_isareti() if Oyun.aranan == GOREV else m.isarete(Oyun.aranan))
	if ara == Vector3.INF:
		ara = hedef
	var yon := (ara - bas) * Vector3(1, 0, 1)
	var boy := minf(yon.length(), 9.0)
	yon = yon.normalized()
	for i in 2:
		var p := bas + yon * randf_range(1.0, maxf(1.2, boy))
		p.y = Mekan.zemin_yuksekligi(p + Vector3.UP * 1.4) + 0.5 + 0.25 * sin(p.x + p.z)
		Efekt.sac("polen", p + yon.cross(Vector3.UP) * randf_range(-0.25, 0.25), 1, yon + Vector3.UP * 0.12, 3.0, 0.12, 0.8, 0.1)


func _vardi(ad: String) -> void:
	Oyun.aranan = ""
	_gorev = ""
	Ekran.gostergeler.pusula_yonu = NAN
	Ekran.bildir("%s: vardın" % ad, Tema.YESIL, Tema.ikon("pusula"))
	Ses.cal("pusula", Vector3.INF, -4.0, 1.2)


## Yazılan söze en çok uyan yer: {kimlik, ad, puan, acik}; hiçbiri uymuyorsa boş.
static func bul(metin: String) -> Dictionary:
	var s := sade(metin)
	if s.length() < 2:
		return {}
	var en_iyi := {}
	for kimlik: String in Veri.al("mekanlar"):
		var b: Dictionary = Veri.al("mekanlar")[kimlik]
		if b.get("gizli", false):
			continue
		var adlar: Array = [b.ad]
		adlar.append_array(b.get("aranan", []))
		for i in adlar.size():
			var a := sade(adlar[i])
			var puan := s.similarity(a)
			if a == s:
				puan = 2.0
			elif a.begins_with(s) or s.begins_with(a) and a.length() > 2:
				puan = maxf(puan, 1.2 + 0.01 * s.length())
			elif s.length() > 2 and (a.contains(s) or s.contains(a) and a.length() > 3):
				puan = maxf(puan, 1.0)
			puan -= 0.05 if i > 0 else 0.0      # asıl ad, eş addan önce gelir
			if puan >= 0.45 and puan > float(en_iyi.get("puan", 0.0)):
				en_iyi = {"kimlik": kimlik, "ad": b.ad, "puan": puan, "acik": bilinen(kimlik)}
	return en_iyi


## "Çiçek Adam" ile "cicek adam" aynı sayılsın diye: küçük harf, Türkçe harfler sadeleşir, boşluk ve işaretler atılır.
static func sade(metin: String) -> String:
	var s := metin.replace("I", "ı").replace("İ", "i").to_lower()
	for c: Array in [["ı", "i"], ["ğ", "g"], ["ü", "u"], ["ş", "s"], ["ö", "o"], ["ç", "c"], ["â", "a"], ["î", "i"], ["û", "u"]]:
		s = s.replace(c[0], c[1])
	var sonuc := ""
	for h in s:
		if (h >= "a" and h <= "z") or (h >= "0" and h <= "9"):
			sonuc += h
	return sonuc


## Yerin yolu açıldı mı: açan görev bittiyse açıktır.
static func bilinen(kimlik: String) -> bool:
	var b: Dictionary = Veri.al("mekanlar")[kimlik]
	return not b.get("gizli", false) and (b.get("acan", "") == "" or Oyun.gecti(b.acan))
