extends Ari
## Tombul arı: ağır ağır yaklaşır, havalanıp kahramanın üstüne çakılır. Çakıldığı yerde bir süre sersem kalır.

var _yer := Vector3.ZERO
var _isaretli := false


func _kur() -> void:
	super()
	hazirlik = 1.05
	uzaklik = 3.8
	soluklanma = 1.9
	bekleme = Vector2(1.8, 3.4)
	agir = true
	govde.cirpma = 11.0


func _hazirlan(dt: float, hedef: Vector3) -> void:
	var u := clampf(ani / (hazirlik * _uyari_carpani()), 0.0, 1.0)
	govde.parlama = smoothstep(0.0, 0.5, u) * (0.75 + 0.25 * sin(ani * 30.0))
	govde.bacak = 0.9 * u
	govde.ezilme = 0.10 * u * absf(sin(ani * 14.0))
	if u < 0.7:
		_yer = Vector3(hedef.x, Mekan.zemin_yuksekligi(hedef), hedef.z)
		_isaretli = false
	elif not _isaretli:
		_isaretli = true
		Uyari.koy(_yer, 2.1, hazirlik * _uyari_carpani() * 0.3 + 0.24)
	_suzul(_yer + Vector3.UP * minf(4.6, Mekan.simdiki.tavan(_yer) - yaricap - 0.4), 8.0, dt, 6.0)
	_don(hedef, 5.0, dt)
	if u >= 1.0:
		gec(Durum.SALDIRIR)
		Ses.cal("dalis_ari", global_position, 0.0, 0.6)


func _saldir(_dt: float) -> void:
	velocity = (_yer - global_position).normalized() * 21.0 if ani < 0.4 else Vector3.DOWN * 21.0
	if global_position.y > Mekan.zemin_yuksekligi(global_position) + _en_alcak() + 0.3 and ani < 0.9:
		return
	velocity = Vector3.ZERO
	var fark := _hedef_nokta() - global_position
	Dovus.kahramana_vur(Hasar.yeni(hasar, "carpma", fark, 9.0), global_position, 1.9)
	Efekt.sac("kum" if Mekan.kumlu() else "duman", _yer, 16, Vector3.UP, 4.5, 0.95, 1.3, 0.8)
	Efekt.sars(0.45, _yer)
	Ses.cal("gumbur", _yer, -3.0, 1.3)
	govde.ezilme = 0.5
	gec(Durum.TOPARLANIR)
