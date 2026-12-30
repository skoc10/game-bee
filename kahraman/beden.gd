class_name Beden
extends Node3D
## Kahramanın görünen bedeni. Durma, koşma, zıplama ve yere inme hareketlerini kodla üretir.
##
## Modelin önü +Z'dir ve uzuvları düz sarkan duruşta gelir (blender/kahraman.py).
## Önce el ve ayakların gideceği noktalar hesaplanır, kollar ve bacaklar o noktalara uzanır.

const KOSMA_HIZI := 5.4        ## tam koşu sayılan hız
const BILEK := 0.100           ## ayak bileğinin tabandan yüksekliği
const YANLAR := {"sol": 1.0, "sag": -1.0}

## Kol duruşları: elin omuza göre yeri, dirseğin yönü, bıçağın yönü. Sol kol içindir, sağda x ters döner.
const DUR := [Vector3(0.12, -0.33, 0.16), Vector3(0.7, -0.1, -1.0), Vector3(0.34, -0.44, 0.83)]
const KOS := [Vector3(0.21, -0.26, -0.17), Vector3(0.9, 0.3, -0.4), Vector3(0.46, -0.14, -0.88)]
const UC := [Vector3(0.35, -0.04, -0.03), Vector3(0.3, -1.0, -0.3), Vector3(0.80, 0.32, -0.50)]

var _p := {}                   # parça adı -> düğüm
var _atki: Array[Atki] = []
var _kanat_durusu := {}

var _zaman := 0.0
var _faz := 0.0                # adım çevriminin neresinde: 0..1
var _kos := 0.0                # 0 duruyor, 1 tam koşuyor
var _havada := 0.0             # 0 yerde, 1 havada
var _dusme := 0.0              # havadayken 0 yükseliyor, 1 düşüyor
var _yatis := 0.0              # dönerken içe yatma
var _ivme := 0.0               # hızlanırken öne, dururken geriye eğilme
var _son_hiz := 0.0
var _yay := 0.0                # yere inince çöküp doğrulan yay
var _yay_hizi := 0.0


func _ready() -> void:
	for dugum: Node3D in find_children("*", "Node3D", true, false):
		_p[String(dugum.name)] = dugum
	for ad: String in _p:
		if ad.begins_with("kanat_"):
			_kanat_durusu[ad] = (_p[ad] as Node3D).basis
	_atki = [Atki.new(_p["atki_uc1"], 0.86, 0.4), Atki.new(_p["atki_uc2"], 0.62, 2.6)]


## Her fizik adımında kahraman.gd çağırır.
func guncelle(dt: float, hareket: Vector3, yerde: bool, zemin := Vector3.UP) -> void:
	var yatay := Vector3(hareket.x, 0.0, hareket.z)
	var hiz := yatay.length()
	_zaman += dt
	_kos = _yaklas(_kos, clampf(hiz / KOSMA_HIZI, 0.0, 1.1), 14.0, dt)
	_havada = _yaklas(_havada, 0.0 if yerde else 1.0, 22.0 if yerde else 13.0, dt)
	_dusme = _yaklas(_dusme, smoothstep(2.0, -5.0, hareket.y), 10.0, dt)
	_ivme = _yaklas(_ivme, clampf((hiz - _son_hiz) / dt * 0.010, -0.20, 0.16), 9.0, dt)
	_son_hiz = hiz
	_don(yatay, hiz, dt)
	var adim_boyu := lerpf(0.72, 2.15, minf(_kos, 1.0))
	if yerde:
		_faz = fposmod(_faz + hiz * dt / adim_boyu, 1.0)
	_yay_hizi += (-_yay * 240.0 - _yay_hizi * 17.0) * dt
	_yay = clampf(_yay + _yay_hizi * dt, -0.17, 0.05)
	_govdeyi_kur(adim_boyu)
	_bacaklari_kur(adim_boyu, global_basis.inverse() * zemin)
	_kollari_kur()
	_kanatlari_kur()
	for uc in _atki:
		uc.ilerlet(dt, global_transform)


## Yere inerken dizlerin çökmesi için: hiz, yere çarpma hızıdır.
func yere_in(hiz: float) -> void:
	_yay_hizi -= clampf(hiz * 0.24, 0.0, 2.6)


func _don(yatay: Vector3, hiz: float, dt: float) -> void:
	var acisal := 0.0
	if hiz > 0.3:
		var fark := wrapf(atan2(yatay.x, yatay.z) - rotation.y, -PI, PI)
		var don := fark * (1.0 - exp(-14.0 * dt))
		rotation.y += don
		acisal = don / dt
	_yatis = _yaklas(_yatis, clampf(-acisal * 0.030, -0.24, 0.24) * _kos, 8.0, dt)


func _govdeyi_kur(adim_boyu: float) -> void:
	var kos := minf(_kos, 1.0) * (1.0 - _havada)
	var basma := _basma_orani(adim_boyu)
	var nefes := sin(_zaman * 1.9) * (1.0 - kos)
	# kalça: adımın ortasında alçalır, uçuşta yükselir
	var ziplama := -lerpf(0.010, 0.046, kos) * cos(4.0 * PI * (_faz - basma * 0.5)) * smoothstep(0.03, 0.2, _kos) * (1.0 - _havada)
	var kalca: Node3D = _p["kalca"]
	kalca.position = Vector3(0.018 * kos * cos(TAU * (_faz - basma * 0.5)), 0.57 - lerpf(0.030, 0.080, kos) + ziplama + _yay + nefes * 0.004, 0.0)
	kalca.basis = Basis.from_euler(Vector3(0.06 * kos, -0.16 * kos * cos(TAU * _faz), _yatis * 0.6 + 0.05 * kos * sin(TAU * _faz)))
	# etek bacaklar açıldıkça öne arkaya genişler
	(_p["etek"] as Node3D).scale = Vector3(1.0 + 0.05 * kos, 1.0, 1.0 + 0.20 * kos * absf(cos(TAU * _faz)) + 0.12 * _havada)
	# gövde: öne eğilir, kollarla birlikte burulur
	var egim := lerpf(-0.07 + nefes * 0.012, 0.20, kos) + _ivme + lerpf(-0.10, 0.16, _dusme) * _havada - _yay * 1.6
	var burulma := 0.30 * kos * cos(TAU * _faz) + 0.14 * (1.0 - kos) * (1.0 - _havada)
	(_p["govde"] as Node3D).basis = Basis.from_euler(Vector3(egim, burulma, _yatis))
	# baş ileri bakmayı sürdürür; dururken çevreye göz gezdirir
	var bakis := (1.0 - kos) * (1.0 - _havada)
	(_p["bas"] as Node3D).basis = Basis.from_euler(Vector3(-egim * 0.80 - 0.04 + 0.05 * bakis * sin(_zaman * 0.53), -burulma - 0.10 * bakis + 0.30 * bakis * sin(_zaman * 0.37) * sin(_zaman * 0.81), -_yatis * 0.8))


func _bacaklari_kur(adim_boyu: float, zemin: Vector3) -> void:
	var kalca: Node3D = _p["kalca"]
	var adim := smoothstep(0.02, 0.16, _kos)
	var kos := minf(_kos, 1.0)
	for yan: String in YANLAR:
		var s: float = YANLAR[yan]
		# dururken sol ayak biraz önde, ayaklar kumun eğimine basar
		var yer := Vector3(s * 0.130, 0.0, 0.055 * s)
		var egim := 0.0
		var k := _adim(fposmod(_faz + (0.0 if s > 0.0 else 0.5), 1.0), adim_boyu)
		yer = yer.lerp(Vector3(s * lerpf(0.10, 0.060, kos), k.y, k.z), adim)
		egim = lerpf(egim, k.x, adim)
		yer.y -= (zemin.x * yer.x + zemin.z * yer.z) / maxf(zemin.y, 0.4)
		# havada bir diz önde toplanır, düşerken bacaklar yere uzanır
		var ucus := Vector3(s * 0.095, 0.25, 0.15) if s > 0.0 else Vector3(s * 0.095, 0.13, -0.20)
		ucus = ucus.lerp(Vector3(s * 0.12, 0.05, 0.10 if s > 0.0 else -0.06), _dusme)
		yer = yer.lerp(ucus, _havada)
		egim = lerpf(egim, lerpf(0.75, 0.30, _dusme), _havada)
		# topuk kalkınca ayak parmak ucunda, parmaklar kalkınca topukta döner
		var bilek := yer + Vector3(0.0, BILEK * cos(egim) + (0.11 * sin(egim) if egim > 0.0 else -0.07 * sin(egim)), 0.0)
		var ust: Node3D = _p["bacak_ust_" + yan]
		var alt: Node3D = _p["bacak_alt_" + yan]
		var ayak: Node3D = _p["ayak_" + yan]
		var b := _uzat(ust.position, kalca.transform.affine_inverse() * bilek, Vector3(s * 0.16, 0.0, 1.0), -alt.position.y, -ayak.position.y)
		ust.basis = b[0]
		alt.basis = b[0].inverse() * b[1]
		var taban := Basis(Quaternion(Vector3.UP, zemin.lerp(Vector3.UP, _havada).normalized())) * Basis.from_euler(Vector3(egim, s * 0.14, 0.0))
		ayak.basis = (kalca.basis * b[1]).inverse() * taban


## Koşan ayağın yeri. x: ayağın eğimi, y: yerden yüksekliği, z: öne uzaklığı.
func _adim(q: float, adim_boyu: float) -> Vector3:
	var kos := minf(_kos, 1.0)
	var yol := _basma_orani(adim_boyu) * adim_boyu
	var basma := _basma_orani(adim_boyu)
	if q < basma:
		var k := q / basma
		return Vector3(lerpf(-0.26, 0.0, smoothstep(0.0, 0.3, k)) + lerpf(0.35, 0.85, kos) * smoothstep(0.55, 1.0, k), 0.0, lerpf(yol * 0.5, -yol * 0.5, k))
	var k := (q - basma) / (1.0 - basma)
	var egim := lerpf(lerpf(0.35, 0.85, kos) + 0.55 * kos * sin(PI * minf(k * 1.6, 1.0)), -0.26, smoothstep(0.35, 0.95, k))
	return Vector3(egim, sin(PI * pow(k, 0.72)) * lerpf(0.06, 0.27, kos), lerpf(-yol * 0.5, yol * 0.5, smoothstep(0.05, 0.92, k)) - 0.12 * kos * sin(PI * minf(k * 1.7, 1.0)))


## Ayağın çevrimde yere bastığı sürenin oranı.
func _basma_orani(adim_boyu: float) -> float:
	return lerpf(0.38, 0.50, minf(_kos, 1.0)) / adim_boyu


func _kollari_kur() -> void:
	var kos := smoothstep(0.10, 0.75, _kos)
	var salla := cos(TAU * _faz) * smoothstep(0.03, 0.4, _kos) * (1.0 - _havada)
	for yan: String in YANLAR:
		var s: float = YANLAR[yan]
		var v: Array[Vector3] = []
		for i in 3:
			v.append((DUR[i] as Vector3).lerp(KOS[i], kos).lerp(UC[i], _havada) * Vector3(s, 1.0, 1.0))
		v[0] += Vector3(0.0, 0.035 * absf(salla), -s * 0.11 * salla) + Vector3(0.0, sin(_zaman * 1.9 + s) * 0.006, 0.0)
		v[2].y += -s * 0.20 * salla
		var ust: Node3D = _p["kol_ust_" + yan]
		var alt: Node3D = _p["kol_alt_" + yan]
		var el: Node3D = _p["el_" + yan]
		var b := _uzat(ust.position, ust.position + v[0], v[1], -alt.position.y, -el.position.y)
		ust.basis = b[0]
		alt.basis = b[0].inverse() * b[1]
		# elin -Y'si parmaklara, +Z'si bıçağın ucuna bakar
		var bicak := v[2].normalized()
		var parmak := -b[1].y
		var y := -(parmak - bicak * parmak.dot(bicak)).normalized()
		el.basis = b[1].inverse() * Basis(y.cross(bicak), y, bicak)


func _kanatlari_kur() -> void:
	# yerde geriye katlanır, zıplayınca açılıp çırpar
	var acik := clampf(_havada, 0.0, 1.0)
	var cirpma := sin(_zaman * 58.0) * 0.42 * acik + sin(_zaman * 31.0) * 0.10 * maxf(0.0, sin(_zaman * 0.9) - 0.82) * 5.0
	for ad: String in _kanat_durusu:
		var s := 1.0 if ad.ends_with("sol") else -1.0
		var on := ad.contains("_on_")
		var katla := (1.0 - acik) * (0.92 if on else 0.72)
		(_p[ad] as Node3D).basis = Basis(Vector3.UP, s * katla) * Basis(Vector3.BACK, s * (cirpma - (1.0 - acik) * (0.30 if on else 0.05))) * (_kanat_durusu[ad] as Basis)


## İki parçalı uzvu hedefe uzatır. Üst ve alt parçanın, uzvun bağlı olduğu düğüme göre dönüşünü verir.
## kutup, dizin ya da dirseğin büküleceği yöndür. Uzuvlar -Y boyunca uzanır.
static func _uzat(kok: Vector3, hedef: Vector3, kutup: Vector3, ust_boy: float, alt_boy: float) -> Array[Basis]:
	var fark := hedef - kok
	var d := clampf(fark.length(), absf(ust_boy - alt_boy) + 0.02, ust_boy + alt_boy - 0.002)
	var yon := fark.normalized()
	var bukum := (kutup - yon * kutup.dot(yon)).normalized()
	var a := acos(clampf((ust_boy * ust_boy + d * d - alt_boy * alt_boy) / (2.0 * ust_boy * d), -1.0, 1.0))
	var ust := yon * cos(a) + bukum * sin(a)
	var alt := (yon * d - ust * ust_boy).normalized()
	var x := bukum.cross(yon).normalized()
	return [Basis(x, -ust, x.cross(-ust)), Basis(x, -alt, x.cross(-alt))]


static func _yaklas(a: float, b: float, hiz: float, dt: float) -> float:
	return lerpf(a, b, 1.0 - exp(-hiz * dt))
