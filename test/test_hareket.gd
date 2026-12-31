extends GutTest
## Kahraman gerçek sahnede yürür, zıplar ve alanın içinde kalır.

var sahne: Node3D
var kahraman: Kahraman


func before_all() -> void:
	sahne = (load("res://dunya/kum_meydani.tscn") as PackedScene).instantiate()
	KameraKolu.fareyi_yakala = false
	Oyun.yeni_oyun()
	Oyun.isaretle("acilis")
	add_child(sahne)
	kahraman = Dovus.kahraman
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
	assert_almost_eq(yer.y, Mekan.zemin_yuksekligi(yer), 0.08)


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


## Dört duvarın arasında kalan oyuncu çıkamaz; "Takıldım" onu geçtiği son açık yere koyar.
func test_sikisan_oyuncu_kurtulur() -> void:
	var m := Mekan.simdiki
	kahraman.global_position = m.zemine(Vector2(0, 50), 0.1)
	await wait_physics_frames(50)
	assert_true(kahraman.ferah(kahraman.global_position))
	var cukur := m.zemine(Vector2(6, 42), 0.1)
	var duvarlar: Array[StaticBody3D] = []
	for i in 4:
		var yan := Vector3.FORWARD.rotated(Vector3.UP, i * PI / 2.0)
		duvarlar.append(m.duvar(cukur + yan * 0.8, Vector3(2.0, 12.0, 0.4), i * 90.0))
	kahraman.global_position = cukur
	await wait_physics_frames(20)
	assert_false(kahraman.ferah(kahraman.global_position))
	assert_true(kahraman.kurtar())
	assert_gt(kahraman.global_position.distance_to(cukur), 3.0)
	assert_true(kahraman.ferah(kahraman.global_position))
	for d in duvarlar:
		d.free()


func test_yariktan_dusen_geri_doner() -> void:
	kahraman.global_position = Vector3(64.0, Mekan.zemin_yuksekligi(Vector3(64, 0, 20)) + 0.1, 20.0)
	await wait_physics_frames(50)
	var can := Oyun.can
	Input.action_press("saga")
	await wait_physics_frames(240)
	Input.action_release("saga")
	assert_lt(Oyun.can, can, "düşünce can azalır")
	assert_gt(kahraman.global_position.y, -9.0)
	kahraman.global_position = Mekan.simdiki.zemine(Vector2(0, 56), 0.1)


func test_kovan_ilk_bakista_solda() -> void:
	var kamera := sahne.find_child("Kamera", true, false) as Camera3D
	var yer := (sahne.find_child("Kovan", true, false) as Node3D).global_position
	assert_lt((kamera.get_parent_node_3d().global_transform.affine_inverse() * yer).x, 0.0)
