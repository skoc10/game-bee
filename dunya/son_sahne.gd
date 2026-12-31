class_name SonSahne
extends Node3D
## Oyunun kapanışı: abla ile Kraliçe son tohumu birlikte diker, yeşillik bütün meydana yayılır, jenerik akar.

const T := Bahce.TOHUM

var bahce: Bahce
var kamp: Kamp

var _m: Mekan
var _halk: Array[Node3D] = []


func _ready() -> void:
	_m = Mekan.simdiki
	oyna()


func _yer(x: float, z: float, ustu := 0.0) -> Vector3:
	return _m.zemine(T + Vector2(x, z), ustu)


## Herkes tohumun çevresine yarım halka dizilir.
func _diz() -> Dictionary:
	var k := _m.kahraman
	var orta := _yer(0, 0)
	bahce.yesert(0.0)
	k.konum(_yer(1.35, 2.3), orta)
	k.beden.duygu = "mutlu"
	for yan: String in ["sag", "sol"]:
		k.beden.tak(yan, null)
		k.beden.bicak_goster(yan, false)
	var a := _m.karakter("prenses", _yer(0.0, 1.55), 180.0)
	a.ilgi = 0.0
	a.beden.duygu = "mutlu"
	_halk.append(a)
	var b := DostAri.yeni("kralice", 1.05, 150.0, "kralice")
	b.ilgi = 0.0
	add_child(b)
	b.global_position = _yer(-1.55, 1.7, 0.95)
	_halk.append(b)
	var adlar := [["kameraman", 2.9, 4.1], ["kameraman_2", -2.4, 4.4]]
	for d: Array in adlar:
		var c := _m.karakter("kameraman", _yer(d[1], d[2]), 180.0, "", d[0])
		c.ilgi = 0.0
		c.beden.duygu = "mutlu"
		c.bakilan(orta)
		_halk.append(c)
	for i in 3:
		var p: Vector2 = [Vector2(5.4, 3.4), Vector2(-5.9, 3.8), Vector2(0.5, 4.8)][i]
		var c := CicekAdam.yeni("cicek_halki", 0.0, "cicek_halki_%d" % (i + 1))
		c.position = _yer(p.x, p.y, -0.05)
		add_child(c)
		c.duygu = "mutlu"
		c.yon = atan2(orta.x - c.position.x, orta.z - c.position.z)
		_halk.append(c)
	for d: Array in [["sovalye_ari", 0.95, -4.2, 5.6, 2.7], ["ari", 0.8, 1.7, 6.0, 3.1], ["tombul", 1.0, 4.9, 6.0, 2.9], ["ari", 0.8, -1.3, 6.6, 3.6], ["igneci", 0.8, -6.6, 5.4, 3.3]]:
		var c := DostAri.yeni(d[0], d[1], 180.0)
		c.ilgi = 0.0
		add_child(c)
		c.global_position = _yer(d[2], d[3], d[4])
		c.bakilan(orta)
		_halk.append(c)
	if kamp:
		kamp.demirci.bosta = ""
		kamp.demirci.beden.birak()
		kamp.demirci.global_position = _yer(4.0, 2.2)
		kamp.demirci.ilgi = 0.0
		kamp.demirci.bakilan(orta)
		kamp.cicek.global_position = _yer(-4.1, 2.4, -0.06)
	return {"abla": a, "kralice": b}


func oyna() -> void:
	Sinema.basla()
	Ses.ozel_muzik("son")
	var k := _m.kahraman
	var kisiler := _diz()
	var a: Karakter = kisiler.abla
	var b: DostAri = kisiler.kralice
	var orta := _yer(0, 0)
	if is_instance_valid(Pet.yaninda):       # sahnede ayak altında dolaşmasın
		Pet.yaninda.queue_free()
	Sinema.kamera(orta + Vector3(-19, 21, -20), orta + Vector3(0, 0, 6), 54.0)
	Sinema.kamera(orta + Vector3(0.9, 1.5, -5.4), orta + Vector3(0, 1.05, 2.4), 50.0, 5.2)
	await Sinema.bekle(4.4)
	await Sinema.konus("prenses", "Bu, son çiçeğin tohumu. Onu toprağa birlikte verelim.", 2.8)
	# Kraliçe tohumu bırakır
	var tohum := MeshInstance3D.new()
	var kure := SphereMesh.new()
	kure.radius = 0.06
	kure.height = 0.17
	tohum.mesh = kure
	var isilti := StandardMaterial3D.new()
	isilti.albedo_color = Color(0.85, 0.95, 0.35)
	isilti.emission_enabled = true
	isilti.emission = Color(0.65, 1.0, 0.25)
	isilti.emission_energy_multiplier = 1.1
	tohum.material_override = isilti
	add_child(tohum)
	tohum.global_position = b.global_position + Vector3(0.22, -0.30, -0.72)
	var isik := _m.isik(tohum.global_position, Color(0.75, 1.0, 0.4), 0.7, 3.0)
	Sinema.kamera(b.global_position + Vector3(0.9, 0.15, -1.9), b.global_position + Vector3(0.1, 0, 0), 38.0)
	Sinema.kamera(b.global_position + Vector3(0.7, 0.1, -1.6), b.global_position + Vector3(0.1, 0, 0), 36.0, 2.4)
	await Sinema.konus("kralice", "Hepimiz için.", 1.8)
	Sinema.kamera(orta + Vector3(2.0, 0.9, -1.5), orta + Vector3(0, 0.45, 0.6), 44.0)
	a.beden.oynat("uzat")
	var t := create_tween()
	t.tween_property(tohum, "global_position", orta + Vector3.UP * 0.9, 0.9).set_trans(Tween.TRANS_SINE)
	t.tween_property(tohum, "global_position", orta - Vector3.UP * 0.12, 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.parallel().tween_property(isik, "position", orta + Vector3.UP * 0.4, 0.7)
	await Sinema.bekle(1.65)
	a.beden.birak()
	Ses.cal("cicek", orta, 0.0, 0.8)
	Efekt.sac("yildiz", orta + Vector3.UP * 0.1, 26, Vector3.UP, 2.6, 0.9, 1.1, 0.3)
	Efekt.sac("kum", orta, 14, Vector3.UP, 2.0, 0.8, 0.8, 0.3)
	Sinema.kamera(orta + Vector3(2.6, 0.8, -4.4), orta + Vector3(0.2, 1.9, 0.3), 54.0, 2.4)
	t = create_tween()
	t.tween_method(bahce.filiz, 0.0, 1.0, 2.3)
	await Sinema.bekle(2.2)
	Ses.cal("odul", Vector3.INF, -4.0)
	# yeşillik yayılır
	var dalga := create_tween()
	dalga.tween_method(_yay, 0.4, Bahce.GENIS, 11.0).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	for h: Node3D in _halk:                  # arılar çiçeklere uçar
		if h is DostAri and h != b:
			var c := h as DostAri
			var hedef := _yer(c.global_position.x * 2.6 + randf_range(-4, 4), randf_range(-24, -10), randf_range(2.6, 4.6))
			c.bakilan(hedef)
			create_tween().tween_property(c, "global_position", hedef, randf_range(4.5, 7.0)).set_trans(Tween.TRANS_SINE).set_delay(randf() * 0.6)
	Sinema.kamera(orta + Vector3(-3.4, 2.7, 7.6), orta + Vector3(1.0, 0.7, -6.0), 58.0)
	Sinema.kamera(orta + Vector3(-1.0, 5.2, 11.0), orta + Vector3(-7.0, 1.0, -26.0), 60.0, 4.6)
	await Sinema.bekle(1.6)
	for h: Node3D in _halk:
		if h is CicekAdam:
			(h as CicekAdam).sevin()
	if kamp:
		kamp.cicek.sevin()
	await Sinema.konus("cicek_adam", "Köklerim! Köklerim dans ediyor!", 2.4)
	Sinema.kamera(orta + Vector3(10.0, 9.0, -4.0), orta + Vector3(-22.0, 1.0, -46.0), 60.0)
	Sinema.kamera(orta + Vector3(15.0, 22.0, 3.0), orta + Vector3(-28.0, 0.0, -58.0), 62.0, 6.4)
	await Sinema.bekle(6.0)
	dalga.kill()
	bahce.yesert(Bahce.GENIS)
	# iki kardeş
	k.konum(_yer(3.1, -0.9), _yer(1.8, -0.9))
	a.global_position = _yer(1.8, -0.9)
	a.bakilan(_yer(3.1, -0.9))
	var ara := _yer(2.45, -0.9)
	Sinema.kamera(ara + Vector3(0.4, 1.1, -2.9), ara + Vector3.UP * 0.95, 38.0)
	Sinema.kamera(ara + Vector3(0.1, 1.05, -2.3), ara + Vector3.UP * 0.98, 36.0, 5.6)
	await Sinema.konus("kahraman", "Eve döndük abla.", 1.8)
	await Sinema.konus("prenses", "Sayende, %s. Minik kanatlı kahramanım." % Oyun.ad, 2.8)
	k.beden.oynat("sevin")
	a.beden.oynat("sevin")
	Efekt.sac("yaprak", ara + Vector3.UP * 1.5, 30, Vector3.UP, 3.0, 1.0, 1.2, 1.0)
	for h: Node3D in _halk:
		if h is Karakter and h != a:
			(h as Karakter).beden.oynat("sevin")
	await Sinema.bekle(1.0)
	# jenerik
	var yazi := SonYazi.new()
	Ekran.add_child(yazi)
	Sinema.kamera(ara + Vector3(5.6, 2.7, -2.4), ara + Vector3(-1.6, 1.4, 1.0), 52.0)
	Sinema.kamera(orta + Vector3(26.0, 30.0, 40.0), orta + Vector3(-52.0, 10.0, -62.0), 58.0, 17.0)
	await yazi.bitti
	await Ekran.karart(0.9)
	_dagit()
	await Sinema.bitir(0.0)
	Oyun.isaretle("sahne:final")
	Oyun.giris = "Baslangic"
	k.silahi_tak()
	k.beden.duygu = "sakin"
	Pet.cagir(k)
	Ses.ozel_muzik("")
	Ekran.ac(0.9)
	Oyun.kaydet()
	await _m.bolum_sonu()
	Oyun.kaydet()
	Ekran.bildir("Serbest oyun: bütün bahçe açık", Tema.YESIL)
	Ekran.ogret([["pusula", "Karakol'a uç, nöbetçilerle güreş"]], 9.0)
	queue_free()


func _yay(r: float) -> void:
	bahce.yesert(r)
	if r < 60.0:
		var a := randf() * TAU
		var p := T + Vector2(cos(a), sin(a)) * r
		Efekt.sac("yaprak", _m.zemine(p, 0.3), 2, Vector3.UP, 3.0, 1.0, 1.1, 1.0)


## Kalabalık dağılır; abla ve Kraliçe kampta kalır.
func _dagit() -> void:
	for h in _halk:
		if is_instance_valid(h):
			h.queue_free()
	_halk.clear()
	if kamp:
		kamp.demirci.global_position = _m.zemine(Kamp.DEMIRCI)
		kamp.demirci.yon = deg_to_rad(-90.0)
		kamp.demirci.ilgi = 7.0
		kamp.cicek.global_position = _m.zemine(Kamp.CICEK, -0.06)
	bahce.kampa_yerles()
	_m.kahraman.konum(_yer(0.4, 5.6), _yer(0, 0))
