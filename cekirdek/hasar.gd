class_name Hasar
extends RefCounted
## Bir vuruşun bütün bilgisi.

var miktar: float
var tur: String          # kilic, mizrak, dalis, tekme, ok, bopcu, yanma, guc, isirik, sokma, carpma
var yon: Vector3         # itme yönü
var guc: float           # itme hızı
var yer: Vector3         # vuruşun değdiği nokta
var agir := false        # sersemletir
var etki := ""           # yakar, yavaslatir, kalkan_kirar, altin


static func yeni(m: float, t: String, y: Vector3, g := 3.0, nokta := Vector3.ZERO) -> Hasar:
	var h := Hasar.new()
	h.miktar = m
	h.tur = t
	h.yon = y.normalized() if y.length() > 0.01 else Vector3.UP
	h.guc = g
	h.yer = nokta
	return h
