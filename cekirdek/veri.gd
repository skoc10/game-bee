class_name Veri
extends RefCounted
## Oyunun sayıları veri/ klasöründeki JSON dosyalarındadır. Örnek: Veri.al("silahlar")["mizrak"]["ad"]

static var _tablolar := {}


static func al(tablo: String) -> Dictionary:
	if not _tablolar.has(tablo):
		_tablolar[tablo] = _tamsayi((load("res://veri/%s.json" % tablo) as JSON).data)
	return _tablolar[tablo]


## JSON bütün sayıları ondalıklı okur; 3.0 gibi olanlar burada 3 olur.
static func _tamsayi(x: Variant) -> Variant:
	if x is float and x == floorf(x) and absf(x) < 1e15:
		return int(x)
	if x is Dictionary:
		for k: Variant in x:
			x[k] = _tamsayi(x[k])
	elif x is Array:
		for i in x.size():
			x[i] = _tamsayi(x[i])
	return x


static func renk(kod: String) -> Color:
	return Color.html(kod)
