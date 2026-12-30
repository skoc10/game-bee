extends Ari
## Akıncı arı: ince ve hızlıdır. Uçan petin üstündeki kahramana dalar; yerde de çabuk çabuk sokar.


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
	if is_instance_valid(kahraman) and is_instance_valid(kahraman.binek) and durum == Durum.HAZIRLANIR:
		velocity += (kahraman.binek.get("hiz") as Vector3) * (1.0 - exp(-4.0 * dt)) * 0.9


func _saldir(dt: float) -> void:
	super(dt)
	if durum == Durum.SALDIRIR and is_instance_valid(kahraman) and is_instance_valid(kahraman.binek):
		velocity += kahraman.binek.get("hiz") as Vector3
