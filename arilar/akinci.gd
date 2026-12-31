class_name Akinci
extends Ari
## Akıncı arı: ince ve hızlıdır. Uçan petin üstündeki kahramana dalar; yerde de çabuk çabuk sokar.
## Havada daha zayıftır: kahramanın önünde uçar ki kolay vurulsun, birkaç dalıştan sonra da peşi bırakır.

const KUYRUK_SURESI := 3.5            ## bineğin kuyruğuna en çok bu kadar tutunur
const DALIS_HAKKI := 2                ## havada bundan çok dalmaz

var kuyrukta := false                 ## bineğin kuyruğuna konmuş; vurulunca, takla atılınca ya da süresi dolunca bırakır
var dalis := 0                        ## havada kaç kez daldığı


func _kur() -> void:
	super()
	hazirlik = 0.62
	atilma = 17.0
	soluklanma = 0.8
	uzaklik = 5.2
	bekleme = Vector2(1.0, 2.2)
	govde.cirpma = 24.0


## Uçuşta çıkan akıncı: canı ve hasarı azdır, dalmadan önce daha uzun uyarır, daha seyrek dalar.
func havalan() -> void:
	en_cok_can *= float(bilgi.havada.can)
	can = en_cok_can
	hasar *= float(bilgi.havada.hasar)
	hazirlik = 0.85
	bekleme = Vector2(1.8, 3.2)


## Dalış hakkını doldurdu, artık peşi bırakabilir.
func bikti() -> bool:
	return dalis >= DALIS_HAKKI and durum == Durum.DOLANIR and not kuyrukta


func _binek() -> Node3D:
	return kahraman.binek if is_instance_valid(kahraman) and is_instance_valid(kahraman.binek) else null


## Uçarken çevrede dönmek yerine kahramanın hızına uyup önünde, biraz yanda gider.
func _dolan(dt: float, hedef: Vector3) -> void:
	var binek := _binek()
	if binek == null:
		super(dt, hedef)
		return
	_duruslari_sifirla()
	var on := Vector3(sin(binek.rotation.y), 0, cos(binek.rotation.y))
	var yer := hedef + on.cross(Vector3.UP) * _taraf * (4.2 + 0.9 * sin(ani * 0.9)) + on * (8.5 + 1.5 * sin(ani)) + Vector3.UP * (0.7 + 0.9 * sin(ani * 1.7))
	var fark := yer - global_position
	velocity = velocity.lerp(binek.get("hiz") + fark * 2.4, 1.0 - exp(-5.0 * dt))
	_don(hedef, 6.0, dt)
	_sira -= dt
	if _sira <= 0.0 and fark.length() < 5.0 and _saldirabilir() and not _baskasi_daliyor() and Dovus.sira_al(self):
		gec(Durum.HAZIRLANIR)
		_uyar(global_position + Vector3.UP * 0.3 + ileri() * 0.5, 1.2)


## Havada aynı anda tek bir akıncı dalar.
func _baskasi_daliyor() -> bool:
	return Dovus.dusmanlar.any(func(d: Dusman) -> bool: return d != self and d.durum in [Durum.HAZIRLANIR, Durum.SALDIRIR])


func _hazirlan(dt: float, hedef: Vector3) -> void:
	super(dt, hedef)
	var binek := _binek()
	if binek == null:
		return
	if durum == Durum.HAZIRLANIR:
		velocity += (binek.get("hiz") as Vector3) * (1.0 - exp(-4.0 * dt)) * 0.9
	elif durum == Durum.SALDIRIR:      # ikisi birlikte uçtuğu için ileri hızın önüne nişan alınmaz
		_yon = (hedef - Vector3.UP * 0.15 - global_position).normalized()
		dalis += 1


func _saldir(dt: float) -> void:
	super(dt)
	if durum == Durum.SALDIRIR and _binek():
		velocity += _binek().get("hiz") as Vector3


func _davran(dt: float) -> void:
	if kuyrukta and _binek():
		_kuyrukta_dur(dt)
	else:
		kuyrukta = false
		super(dt)


## Kuyruğa tutunur, sallanır ve dümeni bozar; sokmadan bırakır.
func _kuyrukta_dur(dt: float) -> void:
	var b := _binek()
	var yer := b.global_transform * Vector3(0.12 * sin(ani * 9.0), 0.42, -1.55)
	velocity = (b.get("hiz") as Vector3) + (yer - global_position) * 11.0
	rotation.y = lerp_angle(rotation.y, b.rotation.y + 0.35 * sin(ani * 7.0), 1.0 - exp(-10.0 * dt))
	govde.genlik = 0.25
	govde.egim = 0.35 + 0.12 * sin(ani * 11.0)
	govde.bacak = 0.8
	if ani > KUYRUK_SURESI:
		kuyrukta = false
		gec(Durum.TOPARLANIR)


func kuyruga_kon() -> void:
	kuyrukta = true
	dalis += 1
	gec(Durum.DOLANIR)


## Binek takla atınca kuyruktan savrulur.
func silkelen(yon: Vector3) -> void:
	if not kuyrukta:
		return
	kuyrukta = false
	sersemlet(0.85)
	_itme = yon * 8.0 + Vector3.UP * 4.0
	Efekt.sac("tuy", global_position, 10, yon + Vector3.UP, 4.0, 0.9)
	Ses.cal("vurus", global_position, -4.0, 1.2)


func _vuruldu(h: Hasar) -> void:
	if kuyrukta:
		kuyrukta = false
		_itme = h.yon * 8.0 + Vector3.UP * 4.0
	super(h)
