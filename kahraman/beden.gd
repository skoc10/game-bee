class_name Beden
extends Node3D
## İnsan karakterlerin görünen bedeni: durma, koşma, zıplama, süzülme ve hareketler.gd'deki eylemler.
##
## Modelin önü +Z'dir ve uzuvları düz sarkan duruşta gelir (blender/kahraman.py).
## Önce el ve ayakların gideceği noktalar hesaplanır, kollar ve bacaklar o noktalara uzanır.
## Kanat, atkı ya da bıçak parçası olmayan modellerle de çalışır.

signal ayak_basti(yer: Vector3, yon: float, guc: float)

const KOSMA_HIZI := 5.4        ## tam koşu sayılan hız
const BILEK := 0.100           ## ayak bileğinin tabandan yüksekliği
const AVUC := 0.045            ## avucun bilekten uzaklığı
const YANLAR := {"sol": 1.0, "sag": -1.0}

## Kol duruşları: elin omuza göre yeri, dirseğin yönü, bıçağın yönü. Sol kol içindir, sağda x ters döner.
const DUR := [Vector3(0.12, -0.33, 0.16), Vector3(0.7, -0.1, -1.0), Vector3(0.34, -0.44, 0.83)]
const SAVAS := [Vector3(0.13, -0.17, 0.28), Vector3(1.0, -0.3, -0.6), Vector3(0.10, 0.42, 0.90)]
const KOS := [Vector3(0.21, -0.26, -0.17), Vector3(0.9, 0.3, -0.4), Vector3(0.46, -0.14, -0.88)]
const UC := [Vector3(0.35, -0.04, -0.03), Vector3(0.3, -1.0, -0.3), Vector3(0.80, 0.32, -0.50)]
const SUZUL := [Vector3(0.38, 0.05, -0.06), Vector3(0.2, 0.1, -1.0), Vector3(0.72, 0.02, -0.69)]
const MESALE := [Vector3(0.15, -0.02, 0.30), Vector3(0.9, -0.6, -0.2), Vector3(0.10, 0.86, 0.50)]
const MIZRAK := [Vector3(0.10, -0.20, 0.10), Vector3(1.0, 0.0, -0.7), Vector3(0.06, 0.34, 0.94)]
## Kaşın ve göz kapağının duruşu: kaş yüksekliği, kaş eğimi, kapağın kapanması
const DUYGULAR := {"sakin": Vector3(0, 0, 0), "kizgin": Vector3(-0.010, 0.36, 0.30), "mutlu": Vector3(0.022, -0.30, 0.08), "korku": Vector3(0.016, -0.40, -0.25), "aci": Vector3(-0.004, -0.30, 1.0), "saskin": Vector3(0.020, 0.0, -0.30)}

var suzuluyor := false
var savasta := false           ## yakında düşman var: bıçaklar kalkık bekler
var mizrakli := false          ## sağ elde uzun silah var
var mesaleli := false          ## sol elde meşale var
var yon_kilidi := NAN          ## doluysa beden hareket yönü yerine buraya döner
var bak: Variant = null        ## başın döneceği nokta ya da düğüm
var burgu := 0.0               ## belden yukarısının dönüşü (radyan): binekteki okçu, oturduğu yerde hedefine döner
var duygu := "sakin"
var konusuyor := false          ## ağzı oynar
var titreme := 0.0             ## soğuk ya da korkuda
var esinti := Vector3.ZERO     ## üstüne esen rüzgâr (0..1 uzunlukta): ona karşı eğilir, atkısı savrulur

var _p := {}                   # parça adı -> düğüm
var _atki: Array[Atki] = []
var _kanat_durusu := {}
var _model: Node3D
var _omur := 0.0
var _zaman := 0.0
var _faz := 0.0                # adım çevriminin neresinde: 0..1
var _kos := 0.0                # 0 duruyor, 1 tam koşuyor
var _havada := 0.0             # 0 yerde, 1 havada
var _dusme := 0.0              # havadayken 0 yükseliyor, 1 düşüyor
var _suzul := 0.0
var _hazir := 0.0              # dövüş duruşu
var _yatis := 0.0              # dönerken içe yatma
var _ivme := 0.0               # hızlanırken öne, dururken geriye eğilme
var _son_hiz := 0.0
var _yay := 0.0                # yere inince çöküp doğrulan yay
var _yay_hizi := 0.0
var _cirp := 0.0               # tek kanat vuruşu
var _kirpma := 2.0             # göz kırpmaya kalan süre
var _yuz := Vector3.ZERO
var _bakis := Vector2.ZERO

var _eylem := {}               # oynayan hareket; boşsa yok
var _eylem_adi := ""
var _eylem_ani := 0.0
var _eylem_hizi := 1.0
var _kol := {}                 # yan -> [el, dirsek, bıçak, bıçağın ağzı]: yumuşatılmış son duruş
var _govde := Vector3.ZERO
var _kafa := Vector3.ZERO
var _kalca := Vector3.ZERO
var _kalca_don := Vector3.ZERO
var _ayak_payi := 0.0          # ayaklar ne kadar eylemin ayak anahtarlarını izliyor
var _ayak_hedefi := {}
var _basili := {"sol": true, "sag": true}
var _takili := {}
var _saydam := 0.0
var _dayanma := Vector2.ZERO   # rüzgâra karşı eğilme: x öne, y yana


func _ready() -> void:
	_model = get_child(0)
	for dugum: Node3D in find_children("*", "Node3D", true, false):
		_p[String(dugum.name)] = dugum
	for ad: String in _p:
		if ad.begins_with("kanat_"):
			_kanat_durusu[ad] = (_p[ad] as Node3D).basis
	if _p.has("atki_uc1"):
		_atki = [Atki.new(_p["atki_uc1"], 0.86, 0.4), Atki.new(_p["atki_uc2"], 0.62, 2.6)]
	for yan: String in YANLAR:
		var s: float = YANLAR[yan]
		_kol[yan] = [DUR[0] * Vector3(s, 1, 1), DUR[1] * Vector3(s, 1, 1), DUR[2] * Vector3(s, 1, 1), Vector3.DOWN]
		_ayak_hedefi[yan] = [Vector3(s * 0.13, 0, 0), Vector3.ZERO]


# --- dışarıdan kullanılanlar -----------------------------------------------

## hareketler.gd'deki bir eylemi başlatır.
func oynat(ad: String, hiz := 1.0) -> void:
	_eylem = Hareketler.liste[ad]
	_eylem_adi = ad
	_eylem_ani = 0.0
	_eylem_hizi = hiz


func birak(ad := "") -> void:
	if ad == "" or ad == _eylem_adi:
		_eylem = {}
		_eylem_adi = ""


func oynuyor(ad := "") -> bool:
	return _eylem_adi != "" and (ad == "" or ad == _eylem_adi)


## Yere inerken dizlerin çökmesi için: hiz, yere çarpma hızıdır.
func yere_in(hiz: float) -> void:
	_yay_hizi -= clampf(hiz * 0.24, 0.0, 2.6)


func kanat_cirp() -> void:
	_cirp = 1.0


## Ele bir eşya verir ve o eldeki bıçağı gizler. null verilirse bıçak geri gelir.
func tak(yan: String, esya: Node3D) -> void:
	if _takili.has(yan) and is_instance_valid(_takili[yan]):
		_takili[yan].queue_free()
	_takili.erase(yan)
	if esya:
		(_p["el_" + yan] as Node3D).add_child(esya)
		esya.position = Vector3(0, -AVUC, 0)
		_takili[yan] = esya
	bicak_goster(yan, esya == null)


func takili(yan: String) -> Node3D:
	return _takili.get(yan)


func bicak_goster(yan: String, goster: bool) -> void:
	if _p.has("makas_" + yan):
		(_p["makas_" + yan] as Node3D).visible = goster


## Kalemtıraş bıçakları: çizmelerin yanına bir kez takılır.
func ayak_bicagi_tak() -> void:
	if _takili.has("ayak"):
		return
	_takili["ayak"] = null
	for yan: String in YANLAR:
		var b: Node3D = (load("res://model/silah_ayak_bicagi.glb") as PackedScene).instantiate()
		(_p["ayak_" + yan] as Node3D).add_child(b)


func parca(ad: String) -> Node3D:
	return _p.get(ad)


## 0 görünür, 1 görünmez. Kamera çok yaklaşınca kullanılır.
func saydamlastir(x: float) -> void:
	if x == _saydam or (absf(x - _saydam) < 0.04 and x > 0.0 and x < 1.0):
		return
	_saydam = x
	for g: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		Cizici.saydamlik(g, x)


## Silahın dünyadaki yeri: elin tuttuğu nokta ve silahın uzandığı yön.
func silah_yeri(yan: String) -> Transform3D:
	var el: Transform3D = (_p["el_" + yan] as Node3D).global_transform
	return Transform3D(el.basis.orthonormalized(), el * Vector3(0, -AVUC, 0))


# --- her fizik adımı -------------------------------------------------------

func guncelle(dt: float, hareket: Vector3, yerde: bool, zemin := Vector3.UP) -> void:
	var yatay := Vector3(hareket.x, 0.0, hareket.z)
	var hiz := yatay.length()
	_zaman += dt
	_kos = _yaklas(_kos, clampf(hiz / KOSMA_HIZI, 0.0, 1.25), 14.0, dt)
	_havada = _yaklas(_havada, 0.0 if yerde else 1.0, 22.0 if yerde else 13.0, dt)
	_dusme = _yaklas(_dusme, smoothstep(2.0, -5.0, hareket.y), 10.0, dt)
	_suzul = _yaklas(_suzul, 1.0 if suzuluyor else 0.0, 9.0, dt)
	_hazir = _yaklas(_hazir, 1.0 if savasta else 0.0, 6.0, dt)
	_ivme = _yaklas(_ivme, clampf((hiz - _son_hiz) / dt * 0.010, -0.20, 0.16) if yerde else 0.0, 9.0, dt)
	_cirp = maxf(0.0, _cirp - dt * 3.2)
	_son_hiz = hiz
	_don(yatay, hiz, dt)
	var adim_boyu := lerpf(0.72, 2.15, minf(_kos, 1.0))
	if yerde:
		_faz = fposmod(_faz + hiz * dt / adim_boyu, 1.0)
	_yay_hizi += (-_yay * 240.0 - _yay_hizi * 17.0) * dt
	_yay = clampf(_yay + _yay_hizi * dt, -0.17, 0.05)
	_eylemi_ilerlet(dt)
	_govdeyi_kur(adim_boyu, dt)
	_bacaklari_kur(adim_boyu, global_basis.inverse() * zemin, yerde, dt)
	_kollari_kur(dt)
	_kanatlari_kur()
	_yayi_kur()
	_yuzu_kur(dt)
	for uc in _atki:
		uc.ilerlet(dt, global_transform, esinti * 16.0)


func _eylemi_ilerlet(dt: float) -> void:
	if _eylem.is_empty():
		return
	_eylem_ani += dt * _eylem_hizi
	if _eylem_ani >= _eylem.sure:
		if _eylem.get("dongu", false):
			_eylem_ani = fmod(_eylem_ani, _eylem.sure)
		elif _eylem.get("sonsuz", false):
			_eylem_ani = _eylem.sure
		else:
			birak()


## Eylemin bu kanaldaki değerleri; eylem bu kanala dokunmuyorsa boş döner.
func _oku(kanal: String) -> Array:
	return Hareketler.oku(_eylem[kanal], _eylem_ani) if _eylem.has(kanal) else []


func _don(yatay: Vector3, hiz: float, dt: float) -> void:
	var acisal := 0.0
	var hedef := yon_kilidi
	if is_nan(hedef) and hiz > 0.3:
		hedef = atan2(yatay.x, yatay.z)
	if not is_nan(hedef):
		var don := wrapf(hedef - rotation.y, -PI, PI) * (1.0 - exp(-(22.0 if not is_nan(yon_kilidi) else 14.0) * dt))
		rotation.y = wrapf(rotation.y + don, -PI, PI)
		acisal = don / dt
	_yatis = _yaklas(_yatis, clampf(-acisal * 0.030, -0.24, 0.24) * minf(_kos, 1.0) if is_nan(yon_kilidi) else 0.0, 8.0, dt)


func _govdeyi_kur(adim_boyu: float, dt: float) -> void:
	var kos := minf(_kos, 1.0) * (1.0 - _havada)
	var basma := _basma_orani(adim_boyu)
	var nefes := sin(_zaman * 1.9) * (1.0 - kos)
	var hiz := 60.0 if not _eylem.is_empty() else 16.0
	# eylemden gelen kalça kayması ve dönüşü
	var ek := _oku("kalca")
	_kalca = _yaklas3(_kalca, ek[0] if not ek.is_empty() else Vector3.ZERO, hiz, dt)
	ek = _oku("kalca_don")
	if ek.is_empty():
		_kalca_don = Vector3(wrapf(_kalca_don.x, -PI, PI), wrapf(_kalca_don.y, -PI, PI), _kalca_don.z)
	_kalca_don = _yaklas3(_kalca_don, ek[0] if not ek.is_empty() else Vector3.ZERO, 90.0 if not ek.is_empty() else 14.0, dt)
	ek = _oku("donus")
	_model.rotation.y = ek[0].y if not ek.is_empty() else 0.0
	# kalça: adımın ortasında alçalır, uçuşta yükselir
	var ziplama := -lerpf(0.010, 0.046, kos) * cos(4.0 * PI * (_faz - basma * 0.5)) * smoothstep(0.03, 0.2, _kos) * (1.0 - _havada)
	var kalca: Node3D = _p["kalca"]
	kalca.position = Vector3(0.018 * kos * cos(TAU * (_faz - basma * 0.5)), 0.57 - lerpf(0.030, 0.080, kos) - 0.035 * _hazir * (1.0 - kos) + ziplama + _yay + nefes * 0.004, 0.0) + _kalca
	kalca.basis = Basis.from_euler(_kalca_don) * Basis.from_euler(Vector3(0.06 * kos + 0.62 * _suzul, -0.16 * kos * cos(TAU * _faz), _yatis * 0.6 + 0.05 * kos * sin(TAU * _faz)))
	# etek bacaklar açıldıkça öne arkaya genişler
	if _p.has("etek"):
		(_p["etek"] as Node3D).scale = Vector3(1.0 + 0.05 * kos, 1.0, 1.0 + 0.20 * kos * absf(cos(TAU * _faz)) + 0.12 * _havada)
	# gövde: öne eğilir, kollarla birlikte burulur
	var hedef := Vector3(
		lerpf(-0.07 + nefes * 0.012 + 0.12 * _hazir, 0.20, kos) + _ivme + lerpf(-0.10, 0.16, _dusme) * _havada * (1.0 - _suzul) + 0.38 * _suzul - _yay * 1.6,
		0.30 * kos * cos(TAU * _faz) + 0.14 * (1.0 - kos) * (1.0 - _havada) + 0.16 * _hazir * (1.0 - kos),
		_yatis + titreme * 0.02 * sin(_zaman * 47.0))
	var karsi := global_basis.orthonormalized().inverse() * -esinti
	_dayanma = _dayanma.lerp(Vector2(karsi.z, -karsi.x) * (1.0 - 0.6 * _havada), 1.0 - exp(-5.0 * dt))
	hedef += Vector3(_dayanma.x * (0.42 + 0.05 * sin(_zaman * 9.0)), 0.0, _dayanma.y * 0.26)
	ek = _oku("govde")
	_govde = _yaklas3(_govde, ek[0] if not ek.is_empty() else hedef, 60.0 if not ek.is_empty() else 22.0, dt)
	(_p["govde"] as Node3D).basis = Basis(Vector3.UP, burgu) * Basis.from_euler(_govde)
	# baş ileri bakmayı sürdürür; dururken çevreye göz gezdirir ya da verilen noktaya döner
	var bosta := (1.0 - kos) * (1.0 - _havada) * (1.0 - _hazir)
	var bas_hedefi := Vector3(-_govde.x * 0.80 - 0.04 - 0.55 * _suzul + 0.05 * bosta * sin(_zaman * 0.53), -_govde.y - 0.10 * bosta + 0.30 * bosta * sin(_zaman * 0.37) * sin(_zaman * 0.81), -_govde.z * 0.8)
	var nokta := _bak_noktasi()
	if nokta != Vector3.INF:
		var yerel := (_p["govde"] as Node3D).global_transform.affine_inverse() * nokta - (_p["bas"] as Node3D).position
		if yerel.z > -0.4 * yerel.length():
			bas_hedefi = Vector3(clampf(-atan2(yerel.y - 0.17, Vector2(yerel.x, yerel.z).length()), -0.8, 0.6), clampf(atan2(yerel.x, yerel.z), -1.1, 1.1), 0.0)
	ek = _oku("bas")
	_kafa = _yaklas3(_kafa, ek[0] if not ek.is_empty() else bas_hedefi, 30.0 if not ek.is_empty() else 9.0, dt)
	(_p["bas"] as Node3D).basis = Basis.from_euler(_kafa)


func _bacaklari_kur(adim_boyu: float, zemin: Vector3, yerde: bool, dt: float) -> void:
	var kalca: Node3D = _p["kalca"]
	var adim := smoothstep(0.02, 0.16, _kos)
	var kos := minf(_kos, 1.0)
	var eylemli: bool = _eylem.has("ayak_sag") and not (_kos > 0.3 and _eylem.get("kok", "") != "kalca")
	_ayak_payi = _yaklas(_ayak_payi, 1.0 if eylemli else 0.0, 40.0 if eylemli else 16.0, dt)
	for yan: String in YANLAR:
		var s: float = YANLAR[yan]
		# dururken sol ayak biraz önde, ayaklar kumun eğimine basar
		var yer := Vector3(s * lerpf(0.130, 0.165, _hazir), 0.0, lerpf(0.055, 0.12, _hazir) * s)
		var egim := 0.0
		var q := fposmod(_faz + (0.0 if s > 0.0 else 0.5), 1.0)
		var k := _adim(q, adim_boyu)
		yer = yer.lerp(Vector3(s * lerpf(0.10, 0.060, kos), k.y, k.z), adim)
		egim = lerpf(egim, k.x, adim)
		yer.y -= (zemin.x * yer.x + zemin.z * yer.z) / maxf(zemin.y, 0.4)
		# ayağın kuma değdiği an
		var basiyor := yerde and (adim < 0.5 or q < _basma_orani(adim_boyu))
		if basiyor and not _basili[yan] and _kos > 0.15:
			ayak_basti.emit(global_transform * Vector3(yer.x, 0.0, yer.z), rotation.y, _kos)
		_basili[yan] = basiyor
		# havada bir diz önde toplanır, düşerken bacaklar yere uzanır, süzülürken geride kalır
		var ucus := Vector3(s * 0.095, 0.25, 0.15) if s > 0.0 else Vector3(s * 0.095, 0.13, -0.20)
		ucus = ucus.lerp(Vector3(s * 0.12, 0.05, 0.10 if s > 0.0 else -0.06), _dusme)
		ucus = ucus.lerp(kalca.position + kalca.basis * Vector3(s * 0.10, -0.50, -0.10 + 0.04 * sin(_zaman * 5.0 + s)) - Vector3(0, BILEK, 0), _suzul)
		yer = yer.lerp(ucus, _havada)
		egim = lerpf(egim, lerpf(lerpf(0.75, 0.30, _dusme), 1.25, _suzul), _havada)
		# topuk kalkınca ayak parmak ucunda, parmaklar kalkınca topukta döner
		var bilek := yer + Vector3(0.0, BILEK * cos(egim) + (0.11 * sin(egim) if egim > 0.0 else -0.07 * sin(egim)), 0.0)
		var taban := Basis(Quaternion(Vector3.UP, zemin.lerp(Vector3.UP, _havada).normalized())) * Basis.from_euler(Vector3(egim, s * 0.14, 0.0))
		if _ayak_payi > 0.01:
			if eylemli:
				var a := _oku("ayak_" + yan)
				_ayak_hedefi[yan] = a
			var ah: Array = _ayak_hedefi[yan]
			var a_yer: Vector3 = ah[0] + Vector3(0.0, BILEK, 0.0)
			var a_taban := Basis.from_euler(Vector3(ah[1].x, s * 0.14, 0.0))
			if _eylem.get("kok", "") == "kalca":
				a_yer = kalca.transform * (ah[0] as Vector3)
				a_taban = kalca.basis * a_taban
			bilek = bilek.lerp(a_yer, _ayak_payi)
			taban = Basis(taban.get_rotation_quaternion().slerp(a_taban.get_rotation_quaternion(), _ayak_payi))
		var ust: Node3D = _p["bacak_ust_" + yan]
		var alt: Node3D = _p["bacak_alt_" + yan]
		var ayak: Node3D = _p["ayak_" + yan]
		var b := _uzat(ust.position, kalca.transform.affine_inverse() * bilek, Vector3(s * 0.16, 0.0, 1.0), -alt.position.y, -ayak.position.y)
		ust.basis = b[0]
		alt.basis = b[0].inverse() * b[1]
		ayak.basis = (kalca.basis * b[1]).inverse() * taban


## Koşan ayağın yeri. x: ayağın eğimi, y: yerden yüksekliği, z: öne uzaklığı.
func _adim(q: float, adim_boyu: float) -> Vector3:
	var kos := minf(_kos, 1.0)
	var basma := _basma_orani(adim_boyu)
	var yol := basma * adim_boyu
	if q < basma:
		var k := q / basma
		return Vector3(lerpf(-0.26, 0.0, smoothstep(0.0, 0.3, k)) + lerpf(0.35, 0.85, kos) * smoothstep(0.55, 1.0, k), 0.0, lerpf(yol * 0.5, -yol * 0.5, k))
	var k := (q - basma) / (1.0 - basma)
	var egim := lerpf(lerpf(0.35, 0.85, kos) + 0.55 * kos * sin(PI * minf(k * 1.6, 1.0)), -0.26, smoothstep(0.35, 0.95, k))
	return Vector3(egim, sin(PI * pow(k, 0.72)) * lerpf(0.06, 0.27, kos), lerpf(-yol * 0.5, yol * 0.5, smoothstep(0.05, 0.92, k)) - 0.12 * kos * sin(PI * minf(k * 1.7, 1.0)))


## Ayağın çevrimde yere bastığı sürenin oranı.
func _basma_orani(adim_boyu: float) -> float:
	return lerpf(0.38, 0.50, minf(_kos, 1.0)) / adim_boyu


func _kollari_kur(dt: float) -> void:
	var kos := smoothstep(0.10, 0.75, _kos)
	var salla := cos(TAU * _faz) * smoothstep(0.03, 0.4, _kos) * (1.0 - _havada)
	for yan: String in YANLAR:
		var s: float = YANLAR[yan]
		var ayna := Vector3(s, 1.0, 1.0)
		var hedef := _oku(yan)
		var eylemli := not hedef.is_empty()
		if not eylemli:
			hedef = []
			for i in 3:
				var v: Vector3 = (DUR[i] as Vector3).lerp(SAVAS[i], _hazir)
				if mizrakli and yan == "sag":
					v = v.lerp(MIZRAK[i], 0.85)
				hedef.append(v.lerp(KOS[i], kos).lerp(UC[i], _havada).lerp(SUZUL[i], _suzul) * ayna)
			hedef[0] += Vector3(0.0, 0.035 * absf(salla), -s * 0.11 * salla) + Vector3(0.0, sin(_zaman * 1.9 + s) * 0.006, 0.0)
			hedef[2].y += -s * 0.20 * salla
		if mesaleli and yan == "sol" and _eylem.get("kok", "") != "kalca":
			hedef = [MESALE[0] + Vector3(0, 0.02 * absf(salla), 0.03 * salla), MESALE[1], MESALE[2]]
			eylemli = false
		var k: Array = _kol[yan]
		var hiz := 58.0 if eylemli else 17.0
		k[0] = _yaklas3(k[0], hedef[0], hiz, dt)
		k[1] = _yaklas3(k[1], (hedef[1] as Vector3).normalized(), hiz, dt)
		k[2] = _yon_yaklas(k[2], (hedef[2] as Vector3).normalized(), hiz, dt)
		var ust: Node3D = _p["kol_ust_" + yan]
		var alt: Node3D = _p["kol_alt_" + yan]
		var el: Node3D = _p["el_" + yan]
		var b := _uzat(ust.position, ust.position + k[0], k[1], -alt.position.y, -el.position.y)
		ust.basis = b[0]
		alt.basis = b[0].inverse() * b[1]
		# elin +Z'si bıçağın ucuna, -Y'si bıçağın ağzına bakar: savuruşta gidiş yönü, yoksa parmaklar
		var bicak: Vector3 = k[2]
		var eksen: Variant = _eylem.get("eksen_" + yan)
		var agiz: Vector3 = (eksen as Vector3).cross(bicak) if eksen != null else -b[1].y * 0.7 + Vector3.DOWN * 0.5
		agiz = agiz - bicak * agiz.dot(bicak)
		if agiz.length() > 0.08:
			k[3] = _yon_yaklas(k[3], agiz.normalized(), 40.0, dt)
		var y: Vector3 = -(k[3] - bicak * bicak.dot(k[3])).normalized()
		el.basis = b[1].inverse() * Basis(y.cross(bicak), y, bicak)


func _kanatlari_kur() -> void:
	if _kanat_durusu.is_empty():
		return
	# yerde geriye katlanır, zıplayınca açılıp çırpar, süzülürken gerili durur
	var acik: float = maxf(maxf(clampf(_havada, 0.0, 1.0), _cirp), _eylem.get("kanat", 0.0))
	var cirpma := sin(_zaman * 58.0) * 0.42 * acik * (1.0 - _suzul * 0.85) + sin(_zaman * 31.0) * 0.10 * maxf(0.0, sin(_zaman * 0.9) - 0.82) * 5.0
	cirpma += sin(_cirp * PI) * 0.9 * signf(_cirp - 0.5)
	for ad: String in _kanat_durusu:
		var s := 1.0 if ad.ends_with("sol") else -1.0
		var on := ad.contains("_on_")
		var katla := (1.0 - acik) * (0.92 if on else 0.72)
		(_p[ad] as Node3D).basis = Basis(Vector3.UP, s * katla) * Basis(Vector3.BACK, s * (cirpma - (1.0 - acik) * (0.30 if on else 0.05))) * (_kanat_durusu[ad] as Basis)


## Konuşurken ağız açılıp kapanır.
func _agzi_kur(dt: float) -> void:
	if not _p.has("agiz"):
		return
	var acik := (0.55 + 0.45 * sin(_zaman * 19.0) * sin(_zaman * 7.3)) if konusuyor else 0.0
	var a: Node3D = _p["agiz"]
	a.scale = a.scale.lerp(Vector3(1.0 - 0.25 * acik, 1.0 + 3.2 * acik, 1.0 + 0.4 * acik), 1.0 - exp(-24.0 * dt))


## Gerilen yayın ipi: toka uçlarından sağ ele uzanır, ok bırakılınca düzelir.
func _yayi_kur() -> void:
	var yay := takili("sol")
	if yay == null or not is_instance_valid(yay):
		return
	var ust: Node3D = yay.find_child("ip_ust", true, false)
	var alt: Node3D = yay.find_child("ip_alt", true, false)
	if ust == null or alt == null:
		return
	var orta := (ust.global_position + alt.global_position) * 0.5
	var gergin: bool = _eylem_adi == "yay_nisan" or (_eylem_adi == "yay" and _eylem_ani > 0.10 and _eylem_ani < 0.42)
	var nokta := silah_yeri("sag").origin if gergin else orta
	if not gergin or nokta.distance_to(orta) > 0.9:
		nokta = orta
	for ip: Node3D in [ust, alt]:
		var fark := nokta - ip.global_position
		var dik := fark.normalized()
		var yan := dik.cross(global_basis.x).normalized() if absf(dik.dot(global_basis.x.normalized())) < 0.95 else dik.cross(Vector3.UP).normalized()
		ip.global_basis = Basis((-dik).cross(yan).normalized(), -dik * fark.length(), yan)


func _yuzu_kur(dt: float) -> void:
	_agzi_kur(dt)
	if not _p.has("kapak_sol"):
		return
	_kirpma -= dt
	if _kirpma < -0.13:
		_kirpma = randf_range(1.6, 4.5)
	_yuz = _yaklas3(_yuz, DUYGULAR[duygu], 12.0, dt)
	var kapali := maxf(_yuz.z, sin(clampf(-_kirpma / 0.13, 0.0, 1.0) * PI))
	for yan: String in YANLAR:
		var s: float = YANLAR[yan]
		(_p["kapak_" + yan] as Node3D).rotation.x = kapali * 1.30
		if _p.has("kas_" + yan):
			var kas: Node3D = _p["kas_" + yan]
			if not kas.has_meta("yer"):
				kas.set_meta("yer", kas.position)
			kas.position = kas.get_meta("yer") + Vector3(0, _yuz.x, 0)
			kas.rotation.z = s * _yuz.y


func _bak_noktasi() -> Vector3:
	if bak is Vector3:
		return bak
	if bak is Node3D and is_instance_valid(bak):
		return (bak as Node3D).global_position
	return Vector3.INF


## İki parçalı uzvu hedefe uzatır. Üst ve alt parçanın, uzvun bağlı olduğu düğüme göre dönüşünü verir.
## kutup, dizin ya da dirseğin büküleceği yöndür. Uzuvlar -Y boyunca uzanır.
static func _uzat(kok: Vector3, hedef: Vector3, kutup: Vector3, ust_boy: float, alt_boy: float) -> Array[Basis]:
	var fark := hedef - kok
	var d := clampf(fark.length(), absf(ust_boy - alt_boy) + 0.02, ust_boy + alt_boy - 0.002)
	var yon := fark.normalized()
	var bukum := kutup - yon * kutup.dot(yon)
	bukum = bukum.normalized() if bukum.length() > 0.001 else yon.cross(Vector3.RIGHT).normalized()
	var a := acos(clampf((ust_boy * ust_boy + d * d - alt_boy * alt_boy) / (2.0 * ust_boy * d), -1.0, 1.0))
	var ust := yon * cos(a) + bukum * sin(a)
	var alt := (yon * d - ust * ust_boy).normalized()
	var x := bukum.cross(yon).normalized()
	return [Basis(x, -ust, x.cross(-ust)), Basis(x, -alt, x.cross(-alt))]


static func _yaklas(a: float, b: float, hiz: float, dt: float) -> float:
	return lerpf(a, b, 1.0 - exp(-hiz * dt))


static func _yaklas3(a: Vector3, b: Vector3, hiz: float, dt: float) -> Vector3:
	return a.lerp(b, 1.0 - exp(-hiz * dt))


static func _yon_yaklas(a: Vector3, b: Vector3, hiz: float, dt: float) -> Vector3:
	if a.dot(b) > 0.99999:
		return b
	if a.dot(b) < -0.999:
		b = (b + Vector3(0.05, 0.05, 0.0)).normalized()
	return a.slerp(b, 1.0 - exp(-hiz * dt)).normalized()
