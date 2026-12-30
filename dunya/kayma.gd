class_name Kayma
extends Surus
## Kömür yokuşundan gazoz kapağıyla kayma. Sağa sola kaçılır, zıplanır; önde ateş böceği yol gösterir.

const OLUK := 0.030                  ## tünel tabanının çukurluğu; veri/ic_mekanlar.json'daki ile aynı

var _isik := OmniLight3D.new()
var _bocek: Node3D
var _ses: AudioStreamPlayer3D
var _yerde := true


func kur(noktalar: Array) -> void:
	rota = Rota.kur(noktalar)
	genis = 4.3
	bitis = 9.0
	var r := RandomNumberGenerator.new()
	r.seed = 5
	var serit := [-3.2, 0.0, 3.2]
	var yer := 34.0
	var no := 0
	while yer < rota.uzunluk - 26.0:
		var bos := r.randi_range(0, 2)
		match no % 5:
			0, 2:
				for i in 3:
					if i != bos:
						_tas(yer + r.randf_range(-1.0, 1.0), serit[i], 1.15, r)
			1:
				_tas(yer, serit[r.randi_range(0, 2)], 1.5, r)
			3:
				for i in 7:
					_tas(yer, -4.2 + 1.4 * i, 0.42, r)
				bos = 1
			4:
				_kor_golu(yer, serit[(bos + 1) % 3])
				_kor_golu(yer + 2.0, serit[(bos + 2) % 3])
		if no % 2 == 0:
			for i in 5:
				para_koy(yer - 4.0 + i * 1.7, serit[bos], 0.0 if no % 5 != 3 else sin(PI * i / 4.0) * 1.4)
		yer += lerpf(17.0, 13.5, yer / rota.uzunluk)
		no += 1
	_duvarlari_suse(r)
	_isik.light_color = Color(0.86, 1.0, 0.56)
	_isik.omni_range = 20.0
	_isik.shadow_enabled = true
	_isik.light_energy = 0.0
	add_child(_isik)


## Duvarlarda bir bölüm parlayan mantar, bir bölüm kızgın kor: hız hissi verir, dönemeci önceden gösterir.
func _duvarlari_suse(r: RandomNumberGenerator) -> void:
	var m := Mekan.simdiki
	var d := 12.0
	var taraf := 1.0
	while d < rota.uzunluk - 14.0:
		var mantarli := int(d / 58.0) % 2 == 0
		var yan := rota.yan(d) * taraf
		var c := m.kabuga(rota.yer(d) + Vector3.UP * 2.6, (yan + Vector3.UP * r.randf_range(-0.05, 0.25)).normalized())
		if not c.is_empty():
			m.isik(c.position - yan * 1.6, Color(0.20, 0.95, 0.82) if mantarli else Color(1.0, 0.42, 0.12), 3.4, 11.0, false, self)
		for i in 3:
			var ad := ("mantar_%d" if mantarli else "komur_%d") % r.randi_range(1, 2)
			var n := m.duvara(ad, rota.yer(d + r.randf_range(-1.6, 1.6)) + Vector3.UP * r.randf_range(1.2, 3.4), yan + Vector3.UP * r.randf_range(-0.2, 0.3), r.randf_range(0.6, 1.5) if mantarli else r.randf_range(0.4, 0.8), 0.06 if mantarli else 0.3)
			if n and not mantarli:
				for g: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
					g.set_instance_shader_parameter("isi", 1.4)
		d += 10.5
		taraf = -taraf


func _tas(ps: float, px: float, r: float, rast: RandomNumberGenerator) -> void:
	var m := Mekan.model_ac("komur_%d" % rast.randi_range(1, 3))
	m.scale = Vector3.ONE * r * 1.05
	add_child(m)
	m.global_position = rota.nokta(ps, px, taban(px) - r * 0.15)
	m.rotation = Vector3(rast.randf() * 0.4, rast.randf() * TAU, 0.0)
	for g: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		g.set_instance_shader_parameter("isi", rast.randf_range(0.25, 0.9))
	engeller.append({"s": ps, "x": px, "y": 0.0, "r": r * 0.85, "h": r * 1.5, "dugum": m, "tur": "tas"})


func _kor_golu(ps: float, px: float) -> void:
	for i in 5:
		var m := Mekan.model_ac("komur_%d" % (i % 3 + 1))
		m.scale = Vector3(0.7, 0.16, 0.7)
		add_child(m)
		var dx: float = px + [0.0, 0.7, -0.7, 0.4, -0.5][i]
		m.global_position = rota.nokta(ps + [0.0, 0.6, 0.5, -0.8, -0.7][i], dx, taban(dx) - 0.02)
		for g: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
			g.set_instance_shader_parameter("isi", 2.6)
	Mekan.simdiki.isik(rota.nokta(ps, px, 1.0), Color(1.0, 0.4, 0.1), 2.0, 7.0, false, self)
	engeller.append({"s": ps, "x": px, "y": 0.0, "r": 1.25, "h": 0.35, "dugum": null, "tur": "kor"})


func basla(k: Kahraman, b: Node3D) -> void:
	super(k, b)
	hiz = 5.0
	k.kamera.egim = -0.30
	k.kamera.binek_uzakligi = 5.4
	create_tween().tween_property(Mekan.simdiki.hava, "ambient_light_energy", 0.75, 1.0)
	_ses = Ses.dongu(b, "kayma", -4.0, 14.0)
	_bocek = Mekan.model_ac("pet_ates")
	add_child(_bocek)
	if is_instance_valid(Pet.yaninda):
		Pet.yaninda.visible = false
	Ekran.ogret([["sola", "Sola"], ["saga", "Sağa"], ["zipla", "Zıpla"]], 7.0)


func taban(px: float) -> float:
	return OLUK * px * px


func ilerle(dt: float, yana: float) -> void:
	var istenen := lerpf(14.0, 18.0, clampf(s / rota.uzunluk, 0.0, 1.0))
	hiz = move_toward(hiz, istenen, (7.0 if hiz < istenen else 14.0) * dt)
	hiz_x = move_toward(hiz_x, yana * 8.5 - x * 0.35, 34.0 * dt * (1.0 if _yerde else 0.5))
	if _yerde and kahraman._tuket("zipla"):
		hiz_y = 7.6
		_yerde = false
		Ses.cal("zipla", Vector3.INF, -5.0)
	if not _yerde:
		hiz_y -= 21.0 * dt
		y += hiz_y * dt
		if y <= 0.0:
			y = 0.0
			_yerde = true
			Efekt.sars(0.25)
			Ses.cal("inis", Vector3.INF, -4.0)
			Efekt.sac("kivilcim", binek.global_position, 14, Vector3.UP - rota.ileri(s), 5.0, 0.8)
	if _yerde:
		if randf() < 0.8:
			Efekt.sac("kivilcim", binek.global_position + rota.yan(s) * randf_range(-0.8, 0.8), 1, -rota.ileri(s) + Vector3.UP * 0.4, 5.0, 0.5)
		if Engine.get_physics_frames() % 3 == 0:
			Efekt.sac("duman", binek.global_position - rota.ileri(s) * 0.8, 1, Vector3.UP, 1.6, 0.6, 1.1, 0.5)
	Efekt.sarsinti = maxf(Efekt.sarsinti, 0.16)
	if _ses:
		_ses.volume_db = -4.0 if _yerde else -30.0
		_ses.pitch_scale = 0.7 + hiz * 0.025


func yerlestir(dt: float) -> void:
	super(dt)
	var on := rota.nokta(s + 8.0, sin(s * 0.09) * 1.6, 2.6 + 0.3 * sin(s * 0.3))
	if is_instance_valid(_bocek):
		_bocek.global_position = on
		_bocek.global_basis = rota.cerceve(s + 8.0) * Basis(Vector3.UP, PI) * Basis.from_scale(Vector3.ONE * 1.5)
		for kan: Node3D in _bocek.find_children("kanat_*", "Node3D", true, false):
			kan.rotation.z = (0.2 + 0.7 * sin(s * 14.0)) * (1.0 if String(kan.name).ends_with("sol") else -1.0)
	_isik.global_position = on
	_isik.light_energy = move_toward(_isik.light_energy, 5.5, dt * 6.0)


func oturak() -> Vector3:
	return Vector3.UP * 0.16


func carpti(e: Dictionary) -> void:
	hiz *= 0.45
	if e.tur == "tas":
		var g: Node3D = e.dugum
		hiz_x = signf(x - e.x + 0.01) * 5.0
		Ses.cal("catla", g.global_position, 2.0)
		Efekt.sac("tane", g.global_position + Vector3.UP * 0.5, 24, Vector3.UP, 5.0, 0.9, 1.4)
		if e.r < 0.6:
			g.queue_free()
			engeller.erase(e)
	else:
		Efekt.sac("kor", binek.global_position, 30, Vector3.UP, 6.0, 0.8, 1.3)
		Ses.cal("sonme", Vector3.INF, -2.0)
	kahraman.hasar_al(Hasar.yeni(8.0 * Oyun.bolum_carpani(), "carpma", rota.ileri(s), 0.0, binek.global_position))
