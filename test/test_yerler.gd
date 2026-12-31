extends GutTest
## Bütün mekânlarda sandıkların önü, girişler ve poz yerleri: kahraman oraya sığmalı ve kendi başına oradan çıkabilmeli.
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


func _ac(mekan: String) -> void:
	Oyun.yeni_oyun()
	var gorev := ""
	for g: Dictionary in Veri.al("gorevler").sira:
		if g.mekan == mekan:
			gorev = g.kimlik
			break
	Bot.hazirla(Oyun, "kamp2" if mekan == "kum_meydani" else gorev)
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
	for ad: String in (sahne as Mekan).girisler:
		assert_true(_cikisi_var((sahne as Mekan).girisler[ad][0]), "%s: %s girişinde sıkışılıyor" % [mekan, ad])
	assert_gt(sayi, 0, mekan)
	sahne.free()
	Dovus.temizle()
	Dovus.dur = true
	Efekt.temizle()
