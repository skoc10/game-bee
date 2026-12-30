class_name Rota
extends RefCounted
## Noktalardan geçen yol; başından uzaklıkla ölçülür. Kayma, vagon ve uçuş bunun üstünde ilerler.
## Eğri blender/ic.py'deki yolu_ornekle ile aynıdır, böylece tünelin duvarı yolu birebir izler.

const ADIM := 16

var uzunluk := 0.0

var _yerler := PackedVector3Array()
var _s := PackedFloat32Array()


## liste: Vector3'ler ya da [x, y, z, ...] dizileri.
static func kur(liste: Array) -> Rota:
	var r := Rota.new()
	var p := PackedVector3Array()
	for n: Variant in liste:
		p.append(n if n is Vector3 else Vector3(n[0], n[1], n[2]))
	p.insert(0, p[0] * 2.0 - p[1])
	p.append(p[-1] * 2.0 - p[-2])
	for i in range(1, p.size() - 2):
		for j in ADIM:
			r._yerler.append(p[i].cubic_interpolate(p[i + 1], p[i - 1], p[i + 2], float(j) / ADIM))
	r._yerler.append(p[-2])
	r._s.append(0.0)
	for i in range(1, r._yerler.size()):
		r._s.append(r._s[-1] + r._yerler[i].distance_to(r._yerler[i - 1]))
	r.uzunluk = r._s[-1]
	return r


func yer(s: float) -> Vector3:
	if s <= 0.0:
		return _yerler[0] + (_yerler[1] - _yerler[0]).normalized() * s
	if s >= uzunluk:
		return _yerler[-1] + (_yerler[-1] - _yerler[-2]).normalized() * (s - uzunluk)
	var i := clampi(_s.bsearch(s) - 1, 0, _yerler.size() - 2)
	return _yerler[i].lerp(_yerler[i + 1], (s - _s[i]) / maxf(0.0001, _s[i + 1] - _s[i]))


func ileri(s: float) -> Vector3:
	return (yer(s + 0.8) - yer(s - 0.8)).normalized()


## Gidişin sağı, yatay.
func yan(s: float) -> Vector3:
	return ileri(s).cross(Vector3.UP).normalized()


## Gidişe bakan eksenler: -Z ileri, X sağ.
func cerceve(s: float) -> Basis:
	return Basis.looking_at(ileri(s))


## Yola göre verilen noktanın dünyadaki yeri: s ileri, x sağa, y yukarı.
func nokta(s: float, x: float, y: float) -> Vector3:
	return yer(s) + yan(s) * x + Vector3.UP * y


## Verilen noktaya en yakın yerin başa uzaklığı.
func en_yakin(p: Vector3) -> float:
	var en_iyi := INF
	var no := 0
	for i in _yerler.size():
		var u := _yerler[i].distance_squared_to(p)
		if u < en_iyi:
			en_iyi = u
			no = i
	return _s[no]
