extends GutTest
## Bütün mekânlarda sandıkların önü, girişler ve poz yerleri: kahraman oraya sığmalı ve kendi başına oradan çıkabilmeli.
## Sandığın açılış sahnesi de görünmeli: duvara gömülü ya da yokuşta duran sandık olmaz.
## Poz yerinden makineyle iki Kameraman görünmeli, girişte uyanan oyuncunun kamerası duvara dayanmamalı.
## Damarların da en az bir yanından ulaşılabilir olması gerekir.

const MEKANLAR := ["kum_meydani", "magara", "karakol", "maden", "firtina_vadisi", "kovan_kapisi", "kovan_ici"]

var sahne: Node3D


func before_all() -> void:
	KameraKolu.fareyi_yakala = false
	Kayit.klasor = "user://test_yerler/"
	Dovus.dur = true


func after_all() -> void:
	Dovus.dur = false
	Kayit.sil()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_yerler"))
	Oyun.yeni_oyun()


func _ac(mekan: String, gorev := "") -> void:
	Oyun.yeni_oyun()
	if gorev == "":
		for g: Dictionary in Veri.al("gorevler").sira:
			if g.mekan == mekan:
				gorev = "kamp2" if mekan == "kum_meydani" else String(g.kimlik)
				break
	Bot.hazirla(Oyun, gorev)
	Gecis.giris = "Baslangic"
	sahne = (load(Veri.al("mekanlar")[mekan].sahne) as PackedScene).instantiate()
	add_child(sahne)
	await wait_physics_frames(12)


## Kahraman noktada durup yürüyerek, zıplayarak ya da çift zıplayarak bir yöne 2,5 metre gidebiliyor mu?
func _cikisi_var(yer: Vector3) -> bool:
	var k := Dovus.kahraman
	yer.y = Mekan.zemin_yuksekligi(yer + Vector3.UP * 0.6)
	var bas := Transform3D(Basis.IDENTITY, yer + Vector3.UP * 0.12)
	for boy: float in [0.12, 0.6, 1.3, 2.2, 2.7]:
		if k.test_move(bas, Vector3.UP * boy):
			return false
		var ust := bas.translated(Vector3.UP * boy)
		for i in 16:
			if not k.test_move(ust, Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 16.0) * 2.5):
				return true
	return false


## Poz yerinden bakınca makineyle iki Kameraman duvarın arkasında kalmamalı. Araya giren şeyi söyler.
func _makineyi_orten(m: FotografMakinesi) -> String:
	var hedefler: Array[Vector3] = [m.global_transform * Vector3(0.0, 1.1, m.uzaklik)]
	for a: Karakter in m._adamlar:
		hedefler.append(a.global_position + Vector3.UP * 0.9)
	for h in hedefler:
		var isin := PhysicsRayQueryParameters3D.create(m.global_position + Vector3.UP * 1.1, h, 1 | 16, [Dovus.kahraman.get_rid()])
		var c := m.get_world_3d().direct_space_state.intersect_ray(isin)
		if not c.is_empty() and not m.is_ancestor_of(c.collider):
			return str(sahne.get_path_to(c.collider))
	return ""


## Girişte uyanan oyuncunun kamerası arkada kaç metre yer bulur?
func _kamera_payi(g: Array) -> float:
	var s := PhysicsShapeQueryParameters3D.new()
	s.shape = SphereShape3D.new()
	(s.shape as SphereShape3D).radius = 0.2
	s.collision_mask = 1 | 16
	s.exclude = [Dovus.kahraman.get_rid()]
	s.transform.origin = Vector3(g[0].x, Mekan.zemin_yuksekligi(g[0] + Vector3.UP * 0.6) + 1.12, g[0].z)
	s.motion = Basis(Vector3.UP, deg_to_rad(g[1])) * Vector3(0.0, 0.34, 3.38)
	return sahne.get_world_3d().direct_space_state.cast_motion(s)[0] * 3.4


## Sandık açılırken ne ters gider? Boş dönerse sahne rahatça görünür.
func _sahnesi(s: Sandik) -> String:
	var on := s.global_basis.z.normalized()
	var yan := s.global_basis.x.normalized()
	var once := s.global_position + on * 1.25
	if absf(Mekan.zemin_yuksekligi(once + Vector3.UP * 0.8) - s.global_position.y) > 0.6:
		return "önü sandıkla aynı yükseklikte değil"
	var uzay := s.get_world_3d().direct_space_state
	var kutu := BoxShape3D.new()
	kutu.size = Vector3(1.9, 0.8, 0.9)      # arkaya yatmış kapak
	var kapak := PhysicsShapeQueryParameters3D.new()
	kapak.shape = kutu
	kapak.collision_mask = 1
	kapak.exclude = [(s.find_children("*", "StaticBody3D", true, false)[0] as StaticBody3D).get_rid()]
	kapak.transform = Transform3D(Basis(yan, Vector3.UP, on), s.global_position + Vector3.UP * 1.55 - on * 0.8)
	if not uzay.intersect_shape(kapak, 1).is_empty():
		return "açılan kapak bir şeyin içinde kalıyor"
	var kure := SphereShape3D.new()
	kure.radius = 0.22
	var bakis := PhysicsShapeQueryParameters3D.new()
	bakis.shape = kure
	bakis.collision_mask = 1
	bakis.exclude = kapak.exclude
	bakis.transform = Transform3D(Basis(), s.global_position + Vector3.UP * 0.9)
	for yerler: Array in [[on * 1.7 + yan * 1.9, on * 1.7 - yan * 1.9], [on * 1.2 - yan * 1.6, on * 1.2 + yan * 1.6]]:
		var acik := false
		for y: Vector3 in yerler:
			bakis.motion = once + y + Vector3.UP * 1.4 - bakis.transform.origin
			acik = acik or uzay.cast_motion(bakis)[0] >= 1.0
		if not acik:
			return "kamera iki yandan da göremiyor"
	return ""


func test_oyuncu_sikismaz(mekan: String = use_parameters(MEKANLAR)) -> void:
	await _ac(mekan)
	var sayi := 0
	for n in get_tree().get_nodes_in_group("etkilesim"):
		if not sahne.is_ancestor_of(n):
			continue
		if n is Sandik:
			sayi += 1
			var s := n as Sandik
			assert_true(_cikisi_var(s.global_position + s.global_basis.z.normalized() * 1.25), "%s: %s sandığının önünde sıkışılıyor %s" % [mekan, s.olay, s.global_position.snapped(Vector3.ONE * 0.1)])
			assert_eq(_sahnesi(s), "", "%s: %s sandığının sahnesi görünmez %s" % [mekan, s.olay, s.global_position.snapped(Vector3.ONE * 0.1)])
		elif n is Yatak:
			var y := n as Yatak
			var ulasilir := false
			for i in 12:
				var p := y.global_position + Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 12.0) * 1.7
				ulasilir = ulasilir or absf(Mekan.zemin_yuksekligi(p + Vector3.UP * 0.6) - y.global_position.y) < 1.6 and _cikisi_var(p)
			assert_true(ulasilir, "%s: %s damarına ulaşılamıyor %s" % [mekan, y.olay, y.global_position.snapped(Vector3.ONE * 0.1)])
	for m: FotografMakinesi in get_tree().get_nodes_in_group("fotograf"):
		if sahne.is_ancestor_of(m):
			assert_true(_cikisi_var(m.global_position), "%s: %s poz yerinde sıkışılıyor" % [mekan, m.giris])
			assert_eq(_makineyi_orten(m), "", "%s: %s makinesi görünmüyor" % [mekan, m.giris])
	for ad: String in (sahne as Mekan).girisler:
		assert_true(_cikisi_var((sahne as Mekan).girisler[ad][0]), "%s: %s girişinde sıkışılıyor" % [mekan, ad])
		assert_gt(_kamera_payi((sahne as Mekan).girisler[ad]), 1.1, "%s: %s girişinde kamera kahramanın dibinde" % [mekan, ad])
	assert_gt(sayi, 0, mekan)
	for g: StaticBody3D in sahne.find_children("*", "StaticBody3D", true, false):
		if g.get_shape_owners().is_empty():
			fail_test("%s: %s engelinin şekli yok, içinden geçilir" % [mekan, sahne.get_path_to(g)])
	_kapat()


func _kapat() -> void:
	sahne.free()
	Dovus.temizle()
	Dovus.dur = true
	Efekt.temizle()


## Girişten başlayıp birer metrelik adımlarla yayılır: kahraman yürüyerek, zıplayarak ya da aşağı atlayarak kapıya varabiliyor mu?
func _variliyor(bas: Vector3, kapi: Etkilesim) -> bool:
	var k := Dovus.kahraman
	bas.y = Mekan.zemin_yuksekligi(bas + Vector3.UP * 0.6)
	var sira: Array[Vector3] = [bas]
	var gorulen := {}
	var i := 0
	while i < sira.size() and i < 6000:
		var p := sira[i]
		i += 1
		if (p + Vector3.UP * 0.8).distance_to(kapi.global_position) < kapi.mesafe - 0.2:
			return true
		var ust := Transform3D(Basis.IDENTITY, p + Vector3.UP * 0.1)
		var boy := 1.9
		while boy > 0.4 and k.test_move(ust, Vector3.UP * boy):
			boy *= 0.6
		ust = ust.translated(Vector3.UP * boy)
		for y in 8:
			var adim := Vector3.FORWARD.rotated(Vector3.UP, y * TAU / 8.0)
			var yeni := p + adim
			var kare := Vector3i((yeni * Vector3(1.0, 0.5, 1.0)).round())
			if gorulen.has(kare) or k.test_move(ust, adim):
				continue
			var zemin := Mekan.zemin_yuksekligi(ust.origin + adim)
			if zemin < p.y - 6.0 or zemin > ust.origin.y + 0.1:
				continue
			gorulen[kare] = true
			sira.append(Vector3(yeni.x, zemin, yeni.z))
	return false


func test_kapilara_variliyor(mekan: String = use_parameters(MEKANLAR)) -> void:
	await _ac(mekan, "kralice")
	var sayi := 0
	for n in get_tree().get_nodes_in_group("etkilesim"):
		if not sahne.is_ancestor_of(n) or not n.has_meta("kapi"):
			continue
		sayi += 1
		var kapi := n as Etkilesim
		var bas := Vector3.INF
		for ad: String in (sahne as Mekan).girisler:
			var g: Vector3 = (sahne as Mekan).girisler[ad][0]
			if g.distance_to(kapi.global_position) < bas.distance_to(kapi.global_position):
				bas = g
		assert_true(_variliyor(bas, kapi), "%s: '%s' kapısına varılamıyor %s" % [mekan, kapi.metin, kapi.global_position.snapped(Vector3.ONE * 0.1)])
	assert_gt(sayi, 0, mekan)
	_kapat()
