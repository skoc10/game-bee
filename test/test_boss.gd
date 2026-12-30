extends GutTest
## Boss kuralları: para dökme ve geri emme, kaçış, evreler, sersemlememe.

var sahne: Node3D
var boss: Boss


func before_all() -> void:
	KameraKolu.fareyi_yakala = false
	Oyun.yeni_oyun()
	Oyun.isaretle("acilis")
	Bot.hazirla(Oyun, "para1")
	sahne = (load("res://dunya/kum_meydani.tscn") as PackedScene).instantiate()
	add_child(sahne)
	await wait_physics_frames(10)


func after_all() -> void:
	sahne.free()
	Ekran.gostergeler.boss = null
	Oyun.yeni_oyun()


func before_each() -> void:
	Dovus.kahraman.global_position = Mekan.simdiki.zemine(Vector2(0, 50), 0.2)
	boss = Mekan.ekle(Dusman.uret("para_arisi"), Mekan.simdiki.zemine(Vector2(0, 40), 3.0))
	boss.basla()


func after_each() -> void:
	for g: Node in get_tree().get_nodes_in_group("ganimet"):
		g.queue_free()
	if is_instance_valid(boss):
		boss.queue_free()
	await wait_physics_frames(3)


func _vur(miktar: float) -> void:
	boss.hasar_al(Hasar.yeni(miktar, "kilic", Vector3.FORWARD, 3.0, boss.global_position))


func test_vuruldukca_para_doker() -> void:
	_vur(200.0)
	assert_eq(get_tree().get_nodes_in_group("ganimet").size(), 4)


func test_toplanmayan_para_boss_u_iyilestirir() -> void:
	_vur(100.0)
	var can := boss.can
	for g: Ganimet in get_tree().get_nodes_in_group("ganimet"):
		g.donus_suresi = 0.1
	await wait_seconds(3.0)
	assert_almost_eq(boss.can, can + 48.0, 1.0)


func test_yari_canda_kacar() -> void:
	watch_signals(boss)
	_vur(boss.en_cok_can * 0.7)
	assert_signal_emitted(boss, "kacti")
	assert_almost_eq(boss.can_payi(), 0.5, 0.01)
	assert_eq(boss.durum, Dusman.Durum.SAHNE)


func test_kilicla_sersemlemez_bopcuyla_sersemler() -> void:
	_vur(20.0)
	assert_ne(boss.durum, Dusman.Durum.SERSEM)
	Bopcu.patlat(boss.global_position, 3.0, 40.0, 5.0)
	assert_eq(boss.durum, Dusman.Durum.SERSEM)


func test_can_azalinca_evre_degisir() -> void:
	watch_signals(boss)
	_vur(boss.en_cok_can * 0.3)
	assert_eq(boss.evre, 2)
	assert_signal_emitted_with_parameters(boss, "evre_degisti", [2])
