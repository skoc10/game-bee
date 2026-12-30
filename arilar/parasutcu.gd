class_name Parasutcu
extends Ari
## Paraşütçü arı: karahindiba tohumuna tutunup süzülür. Esinti çıkınca yükselir ve kancalı pıtrak yağdırır,
## esinti dinince alçalır. Vurulunca tohumu uçar gider, arı yere düşüp sersemler; ondan sonra kanatlarıyla dövüşür.

const TOHUM_BOYU := 1.15

var tohumlu := true

var _tohum: Node3D
var _salinim := randf() * TAU
var _yuksek := 0.0                    ## 0 alçakta, 1 yüksekte


func _kur() -> void:
	super()
	hazirlik = 0.8
	uzaklik = 6.0
	atilma = 12.0
	soluklanma = 1.2
	bekleme = Vector2(1.6, 3.0)
	_tohum = Mekan.model_ac("tohum")
	_tohum.scale = Vector3.ONE * TOHUM_BOYU
	_tohum.position = Vector3(0, 1.02, -0.08)
	add_child(_tohum)
	_yuksek = 0.6


func _physics_process(dt: float) -> void:
	super(dt)
	if not tohumlu:
		return
	_salinim += dt
	var es := Esinti.simdiki
	var esen := es.siddet if es else 0.0
	var yana := (global_basis.inverse() * (es.yon if es else Vector3.BACK)) * esen
	_tohum.rotation = _tohum.rotation.lerp(Vector3(0.16 * sin(_salinim * 1.7) + yana.z * 0.45, 0.0, 0.14 * sin(_salinim * 1.3) - yana.x * 0.45), 1.0 - exp(-4.0 * dt))
	govde.genlik = 0.22


## Yüksekte mi alçakta mı süzüleceğini esinti belirler; esintisiz yerde kendi soluğuyla iner çıkar.
func _dolan(dt: float, hedef: Vector3) -> void:
	if not tohumlu:
		super(dt, hedef)
		return
	_duruslari_sifirla()
	govde.bacak = -0.3
	var es := Esinti.simdiki
	var yukari := es.evre != Esinti.Evre.SAKIN if es and es.guc > 0.0 else sin(ani * 0.7 + _aci) > 0.2
	_yuksek = move_toward(_yuksek, 1.0 if yukari else 0.0, dt * (0.9 if yukari else 0.55))
	_aci += _taraf * dt * 0.35
	var yer := hedef + Vector3(cos(_aci), 0.0, sin(_aci)) * lerpf(3.4, uzaklik, _yuksek)
	yer.y = Mekan.zemin_yuksekligi(global_position) + lerpf(1.35, 5.2, _yuksek) + 0.25 * sin(_salinim * 1.2)
	_suzul(yer, 3.4, dt, 1.8)
	_don(hedef, 3.0, dt)
	_sira -= dt
	if _sira <= 0.0 and _yuksek > 0.8 and _uzaklik() < 13.0 and _saldirabilir() and Dovus.sira_al(self):
		gec(Durum.HAZIRLANIR)
		_uyar(global_position + Vector3.UP * 0.3 + ileri() * 0.5, 0.9)


func _hazirlan(dt: float, hedef: Vector3) -> void:
	if not tohumlu:
		super(dt, hedef)
		return
	var u := clampf(ani / (hazirlik * _uyari_carpani()), 0.0, 1.0)
	govde.parlama = smoothstep(0.0, 0.5, u) * (0.75 + 0.25 * sin(ani * 30.0))
	govde.bacak = 1.1 * u
	govde.egim = lerpf(0.16, 0.5, u)
	velocity = velocity.lerp(Vector3.ZERO, 1.0 - exp(-3.0 * dt))
	_don(hedef, 5.0, dt)
	if u >= 1.0:
		gec(Durum.SALDIRIR)
		_at(hedef)


## Kancalı pıtrağı kahramanın gittiği yere bırakır.
func _at(hedef: Vector3) -> void:
	var p := Mekan.model_ac("pitrak")
	p.scale = Vector3.ONE * 1.25
	if is_instance_valid(kahraman):
		hedef += kahraman.velocity * Vector3(1, 0, 1) * 0.45
	var m := Mermi.firlat(p, global_position - Vector3.UP * 0.5, hedef, 0.95, hasar, 1.35, Color(0.75, 1.0, 0.35))
	m._tepe = 0.4
	m.tur = "kum"
	Ses.cal("firlat", global_position, -1.0, 1.1)


func _saldir(dt: float) -> void:
	if not tohumlu:
		super(dt)
		return
	govde.bacak = -0.6
	velocity = velocity.lerp(Vector3.UP * 0.6, 1.0 - exp(-4.0 * dt))
	if ani > 0.35:
		gec(Durum.TOPARLANIR)


func _vuruldu(h: Hasar) -> void:
	super(h)
	if tohumlu:
		_tohumu_birak()


## İlk vuruşta tohum kopar, rüzgâra kapılıp gider; arı düşer.
func _tohumu_birak() -> void:
	tohumlu = false
	var t := _tohum
	var yer := t.global_transform
	remove_child(t)
	Mekan.simdiki.add_child(t)
	t.global_transform = yer
	var yon := (Esinti.simdiki.yon if Esinti.simdiki else Vector3.BACK) * 9.0 + Vector3(randf_range(-3, 3), 9.0, 0)
	var tw := t.create_tween().set_parallel()
	tw.tween_property(t, "global_position", yer.origin + yon, 3.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(t, "rotation", Vector3(0.8, 2.5, 0.6), 3.2)
	tw.tween_property(t, "scale", Vector3.ONE * 0.01, 0.8).set_delay(2.5)
	tw.chain().tween_callback(t.queue_free)
	Efekt.sac("tuy", yer.origin + Vector3.UP * 2.2, 14, Vector3.UP, 2.4, 0.9)


func _sersemlet_icin(h: Hasar) -> void:
	if global_position.y > Mekan.zemin_yuksekligi(global_position) + 1.0 and can > 0.0 and govde.takla == Vector3.ZERO and not tohumlu and _yuksek >= 0.0:
		_yuksek = -1.0      # düşüş bir kez olur
		sersemlet(1.7)
	else:
		super(h)


func _dagil(h: Hasar) -> void:
	_firlat_parca("bas_sapka", h.yon * 2.5 + Vector3.UP * 7.0)
	super(h)
