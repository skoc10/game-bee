extends Ari
## İğneci arı: uzakta durur, karnını öne kıvırıp iğne fırlatır. Yaklaşılınca geri kaçar.

const HIZ := 13.0

var _atilan := 0


func _kur() -> void:
	super()
	hazirlik = 0.72
	uzaklik = 8.0
	soluklanma = 0.9
	bekleme = Vector2(1.6, 3.0)


func _hazirlan(dt: float, hedef: Vector3) -> void:
	var u := clampf(ani / (hazirlik * _uyari_carpani()), 0.0, 1.0)
	govde.parlama = smoothstep(0.0, 0.5, u) * (0.75 + 0.25 * sin(ani * 30.0))
	govde.egim = lerpf(0.16, -0.55, smoothstep(0.0, 0.6, u))
	govde.karin = 1.5 * smoothstep(0.1, 0.8, u)
	velocity = velocity.lerp(Vector3.ZERO, 1.0 - exp(-5.0 * dt))
	_don(hedef, 7.0, dt)
	if u >= 1.0:
		_atilan = 0
		gec(Durum.SALDIRIR)


## Peş peşe iki iğne; ikincisi kahramanın gittiği yere.
func _saldir(dt: float) -> void:
	velocity = velocity.lerp(-ileri() * 1.5, 1.0 - exp(-6.0 * dt))
	var hedef := _hedef_nokta()
	_don(hedef, 5.0, dt)
	if ani > 0.24 * _atilan and _atilan < 2:
		if is_instance_valid(kahraman) and _atilan == 1:
			hedef += kahraman.velocity * Vector3(1, 0, 1) * (hedef.distance_to(global_position) / HIZ) * 0.8
		_atilan += 1
		var cikis := global_position + ileri() * 0.45 - Vector3.UP * 0.1
		var igne: Ok = Mekan.ekle(Ok.new(), cikis)
		igne.igne_at((hedef - cikis).normalized(), hasar, HIZ)
		govde.vuruldu(-ileri(), 0.4)
		Ses.cal("firlat", global_position, -2.0, 1.5)
	if ani > 0.6:
		gec(Durum.TOPARLANIR)
