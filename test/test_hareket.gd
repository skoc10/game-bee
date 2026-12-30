extends GutTest
## Kahraman gerçek sahnede yürür, zıplar ve alanın içinde kalır.

var sahne: Node3D
var kahraman: Kahraman


func before_all() -> void:
	sahne = (load("res://dunya/kum_meydani.tscn") as PackedScene).instantiate()
	(sahne.find_child("KameraKolu") as KameraKolu).fareyi_yakala = false
	add_child(sahne)
	kahraman = sahne.find_child("Kahraman")
	await wait_physics_frames(30)


func after_all() -> void:
	sahne.free()


func after_each() -> void:
	for tus: String in ["ileri", "zipla", "saga"]:
		Input.action_release(tus)
	await wait_physics_frames(20)


func test_ayaklari_kuma_basar() -> void:
	assert_true(kahraman.is_on_floor())
	var yer := kahraman.global_position
	assert_almost_eq(yer.y, Kum.yukseklik(yer.x, yer.z), 0.08)


func test_ileri_tusu_kameranin_baktigi_yone_kosturur() -> void:
	var once := kahraman.global_position
	Input.action_press("ileri")
	await wait_physics_frames(60)
	assert_almost_eq(kahraman.velocity.length(), kahraman.kosma_hizi, 0.8)
	assert_lt(kahraman.global_position.z, once.z - 3.5)


func test_ziplar_ve_geri_iner() -> void:
	var once := kahraman.global_position.y
	var tepe := once
	Input.action_press("zipla")
	for i in 80:
		await wait_physics_frames(1)
		tepe = maxf(tepe, kahraman.global_position.y)
	assert_between(tepe - once, 1.1, 1.8)
	assert_true(kahraman.is_on_floor())


func test_alanin_disina_cikamaz() -> void:
	kahraman.global_position = Vector3(Kum.OYUN_ALANI - 3.0, Kum.yukseklik(Kum.OYUN_ALANI - 3.0, 0.0) + 0.5, 0.0)
	Input.action_press("saga")
	await wait_physics_frames(120)
	assert_lt(kahraman.global_position.x, Kum.OYUN_ALANI + 0.1)
	assert_gt(kahraman.global_position.y, -10.0)


func test_kovan_ilk_bakista_solda() -> void:
	var kamera := sahne.find_child("Kamera") as Camera3D
	var yer := (sahne.find_child("Kovan") as Node3D).global_position
	assert_lt((kamera.get_parent_node_3d().global_transform.affine_inverse() * yer).x, 0.0)
