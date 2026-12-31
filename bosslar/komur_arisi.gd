extends Boss
## Kömür Arısı: üfleyip kibriti söndürür, karanlıkta yalnızca korları görünür. Saldırmadan önce korları parlar.
## Kibrit, düşürdüğü sıcak kömürlerden ya da sersemlediğinde kendi korlarından yeniden yakılır.

var _korlar: Array[GeometryInstance3D] = []
var _isi := 0.4
var _istem := Etkilesim.new()


func _hazirla() -> void:
	renk = Color(1.0, 0.42, 0.10)
	esikler = [0.66, 0.33]
	yukseklik = 1.7
	saldirilar = {
		"dalis": {"uyari": 0.9, "dinlen": 1.7, "pay": 1.1},
		"yagmur": {"uyari": 0.9, "dinlen": 1.3, "sayi": 3, "pay": 1.1},
		"ufle": {"uyari": 1.15, "dinlen": 1.3, "kosul": _kibrit_yaniyor, "pay": 1.7},
		"carpma": {"uyari": 1.25, "dinlen": 2.2, "evre": 2},
		"halka": {"uyari": 1.0, "dinlen": 1.8, "evre": 3, "pay": 1.4},
	}
	for g: GeometryInstance3D in govde.find_children("*", "GeometryInstance3D", true, false):
		_korlar.append(g)
	_oda_isigi.omni_range = 9.0
	_istem.metin = "Korlarından kibriti yak"
	_istem.mesafe = 3.4
	_istem.acik = false
	_istem.etkilesildi.connect(func(k: Kahraman) -> void:
		k.beden.oynat("topla")
		k.mesale_yak())
	add_child(_istem)


func _kibrit_yaniyor() -> bool:
	return is_instance_valid(kahraman) and is_instance_valid(kahraman.mesale)


func _physics_process(dt: float) -> void:
	super(dt)
	var hedef := 0.34 + 0.08 * sin(ani * 2.0)
	if durum == Durum.HAZIRLANIR:
		hedef = 0.6 + 0.6 * govde.parlama
	elif durum == Durum.SERSEM or durum == Durum.TOPARLANIR:
		hedef = 0.6
	_isi = lerpf(_isi, hedef, 1.0 - exp(-7.0 * dt))
	for g in _korlar:
		g.set_instance_shader_parameter("isi", _isi)
	if durum != Durum.SAHNE:
		_oda_isigi.light_energy = maxf(_oda_isigi.light_energy, 1.6 * _isi)
	_istem.acik = durum in [Durum.TOPARLANIR, Durum.SERSEM] and not _kibrit_yaniyor()
	if randf() < dt * 6.0:
		Efekt.sac("kor", global_position, 1, Vector3.UP, 1.4, 0.7, 1.0, yaricap)


# --- kibriti söndüren üfleme ----------------------------------------------

func _hazirlan_ufle(u: float, dt: float) -> void:
	var hedef := _hedef_nokta()
	govde.egim = lerpf(0.12, -0.55, u)
	govde.karin = 0.9 * u
	var geri := ((global_position - hedef) * Vector3(1, 0, 1)).normalized()
	_suzul(hedef + geri * 6.5 + Vector3.UP * 0.7, 4.0, dt)
	_don(hedef, 5.0, dt)
	# çevredeki külü içine çeker
	if randf() < 0.6:
		var y := Vector3(randf_range(-1, 1), randf_range(-0.2, 0.6), randf_range(-1, 1)).normalized()
		Efekt.sac("duman", global_position + ileri() * 2.0 + y * 3.0, 1, -y, 4.0, 0.1, 0.7)


func _basla_ufle() -> void:
	Ses.cal("dalis_ari", global_position, 5.0, 0.45)
	_yon = ileri()


func _saldir_ufle(dt: float) -> bool:
	govde.egim = 0.35
	velocity = velocity.lerp(-ileri() * 1.5, 1.0 - exp(-6.0 * dt))
	_don(_hedef_nokta(), 0.9, dt)
	var agiz := global_position + ileri() * yaricap
	for i in 2:
		Efekt.sac("duman", agiz, 1, ileri() + Vector3.DOWN * 0.08, 13.0, 0.22, 1.3)
	for m in get_tree().get_nodes_in_group("yanar"):       # yoluna çıkan mumlar da söner
		if m is Mum and (m as Mum).yanik:
			var ara := ((m as Mum).global_position - global_position) * Vector3(1, 0, 1)
			if ara.length() < 13.0 and ara.normalized().dot(ileri()) > 0.80:
				(m as Mum).sondur()
	if is_instance_valid(kahraman):
		var fark := (kahraman.global_position - global_position) * Vector3(1, 0, 1)
		if fark.length() < 11.0 and fark.normalized().dot(ileri()) > 0.80 and kahraman.durum != Kahraman.Durum.SIYRILMA:
			kahraman.ruzgar = ileri() * 22.0
			if _kibrit_yaniyor() and ani > 0.12:
				kahraman.mesaleyi_sondur(true)
				Ekran.bildir("Kibritin söndü! Bir kor bul.", Tema.KIRMIZI)
	return ani > 0.95


# --- dönerken saçılan korlar ------------------------------------------------

func _hazirlan_halka(u: float, dt: float) -> void:
	velocity = velocity.lerp(Vector3.UP * 0.6, 1.0 - exp(-4.0 * dt))
	govde.yatis = 0.35 * sin(ani * 20.0) * u
	govde.bacak = 0.8 * u


func _saldir_halka(dt: float) -> bool:
	rotation.y += dt * 9.0
	velocity = velocity.lerp(Vector3.ZERO, 1.0 - exp(-5.0 * dt))
	if ani > 0.55 * _sayi and _sayi < 3:
		_sayi += 1
		var taban := Vector3(global_position.x, Mekan.zemin_yuksekligi(global_position), global_position.z)
		SokDalgasi.yay(taban, hasar * 0.6, 13.0, renk, "kor")
		Ses.cal("gumbur", global_position, 0.0, 1.2)
		Efekt.sars(0.4, global_position)
	govde.yatis = 0.0
	return ani > 1.8


# --- sıcak kömür yağmuru -----------------------------------------------------

func _mermi_modeli() -> Node3D:
	var m := Mekan.model_ac("komur_%d" % randi_range(1, 3))
	m.scale = Vector3.ONE * 0.42
	for g: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		g.set_instance_shader_parameter("isi", 2.6)
	var isik := OmniLight3D.new()
	isik.light_color = renk
	isik.omni_range = 6.0
	isik.light_energy = 2.2
	m.add_child(isik)
	return m


## Düşen kömür bir süre kızgın kalır: kibrit ondan yakılır.
func _mermi_indi(yer: Vector3) -> void:
	Ses.cal("catla", yer, -2.0)
	Efekt.sac("kor", yer + Vector3.UP * 0.2, 18, Vector3.UP, 4.5, 0.8)
	var k := Koz.new()
	k.olcek = 0.40
	k.omur = 13.0
	Mekan.ekle(k, yer)


func _carpma_izi(yer: Vector3) -> void:
	Efekt.sac("kor", yer, 50, Vector3.UP, 7.0, 0.9, 1.4, 1.0)


func _dalis_izi() -> void:
	super()
	Efekt.sac("kor", global_position, 1, Vector3.UP, 2.0, 0.6)


## Botun aradığı köz: kibrit sönmüşse en yakın sıcak kömür.
func bot_nokta(k: Kahraman) -> Vector3:
	var once := super(k)
	if once != Vector3.INF or _kibrit_yaniyor() or durum in [Durum.HAZIRLANIR, Durum.SALDIRIR]:
		return once
	var en_iyi := 7.0
	for e: Node in get_tree().get_nodes_in_group("etkilesim"):
		if e is Koz and (e as Koz).global_position.distance_to(k.global_position) < en_iyi:
			en_iyi = (e as Koz).global_position.distance_to(k.global_position)
			once = (e as Koz).global_position
	return once


func _parcalan() -> void:
	for i in 16:
		var m := Mekan.model_ac("komur_%d" % (i % 3 + 1))
		add_child(m)
		m.scale = Vector3.ONE * randf_range(0.2, 0.45)
		m.position = Vector3(randf_range(-1, 1), randf_range(-0.6, 1.0), randf_range(-1, 1))
		var e: Enkaz = Mekan.ekle(Enkaz.new(), global_position)
		e.kur(m.find_children("*", "MeshInstance3D", true, false)[0], m.position.normalized() * randf_range(3, 8) + Vector3.UP * randf_range(3, 8))
		m.queue_free()
	Efekt.sac("kor", global_position, 90, Vector3.UP, 9.0, 0.95, 1.6, 1.2)
	Ses.cal("catla", global_position, 4.0)
