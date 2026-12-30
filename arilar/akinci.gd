class_name Akinci
extends Ari
## Akıncı arı: ince ve hızlıdır. Uçan petin üstündeki kahramana dalar; yerde de çabuk çabuk sokar.

const KUYRUK_SURESI := 9.0

var kuyrukta := false                 ## bineğin kuyruğuna konmuş; vurulana dek inmez


func _kur() -> void:
	super()
	hazirlik = 0.62
	atilma = 17.0
	soluklanma = 0.8
	uzaklik = 5.2
	bekleme = Vector2(1.0, 2.2)
	govde.cirpma = 24.0


## Uçarken çevrede dönmek yerine kahramanın hızına uyup yanında gider.
func _dolan(dt: float, hedef: Vector3) -> void:
	var binek := kahraman.binek if is_instance_valid(kahraman) else null
	if not is_instance_valid(binek):
		super(dt, hedef)
		return
	_duruslari_sifirla()
	var on := Vector3(sin(binek.rotation.y), 0, cos(binek.rotation.y))
	var yer := hedef + on.cross(Vector3.UP) * _taraf * 6.0 + on * (2.5 + 2.0 * sin(ani)) + Vector3.UP * (1.0 + sin(ani * 1.7))
	var fark := yer - global_position
	velocity = velocity.lerp(kahraman.binek.get("hiz") + fark * 2.4, 1.0 - exp(-5.0 * dt))
	_don(hedef, 6.0, dt)
	_sira -= dt
	if _sira <= 0.0 and fark.length() < 5.0 and _saldirabilir() and Dovus.sira_al(self):
		gec(Durum.HAZIRLANIR)
		_uyar(global_position + Vector3.UP * 0.3 + ileri() * 0.5, 1.2)


func _hazirlan(dt: float, hedef: Vector3) -> void:
	super(dt, hedef)
	if not is_instance_valid(kahraman) or not is_instance_valid(kahraman.binek):
		return
	if durum == Durum.HAZIRLANIR:
		velocity += (kahraman.binek.get("hiz") as Vector3) * (1.0 - exp(-4.0 * dt)) * 0.9
	elif durum == Durum.SALDIRIR:      # ikisi birlikte uçtuğu için ileri hızın önüne nişan alınmaz
		_yon = (hedef - Vector3.UP * 0.15 - global_position).normalized()


func _saldir(dt: float) -> void:
	super(dt)
	if durum == Durum.SALDIRIR and is_instance_valid(kahraman) and is_instance_valid(kahraman.binek):
		velocity += kahraman.binek.get("hiz") as Vector3


func _davran(dt: float) -> void:
	if kuyrukta and is_instance_valid(kahraman) and is_instance_valid(kahraman.binek):
		_kuyrukta_dur(dt)
	else:
		kuyrukta = false
		super(dt)


## Kuyruğa tutunur, sallanır; inmezse sonunda bineği sokar.
func _kuyrukta_dur(dt: float) -> void:
	var b := kahraman.binek
	var yer := b.global_transform * Vector3(0.12 * sin(ani * 9.0), 0.42, -1.55)
	velocity = (b.get("hiz") as Vector3) + (yer - global_position) * 11.0
	rotation.y = lerp_angle(rotation.y, b.rotation.y + 0.35 * sin(ani * 7.0), 1.0 - exp(-10.0 * dt))
	govde.genlik = 0.25
	govde.egim = 0.35 + 0.12 * sin(ani * 11.0)
	govde.bacak = 0.8
	govde.parlama = smoothstep(KUYRUK_SURESI - 1.6, KUYRUK_SURESI, ani)
	if ani > KUYRUK_SURESI:
		kuyrukta = false
		Dovus.kahramana_vur(Hasar.yeni(hasar, "sokma", b.global_basis.z, 0.0), global_position, 3.0)
		gec(Durum.TOPARLANIR)


func kuyruga_kon() -> void:
	kuyrukta = true
	gec(Durum.DOLANIR)


func _vuruldu(h: Hasar) -> void:
	if kuyrukta:
		kuyrukta = false
		_itme = h.yon * 8.0 + Vector3.UP * 4.0
	super(h)
