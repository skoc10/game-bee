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


## Dar bir aralığa düşen oyuncu her yana yürümeyi deneyince menüye girmeden kurtulur; duvara yaslanan ise yerinde kalır.
func test_her_yonde_takilan_oyuncu_kendiliginden_kurtulur() -> void:
	var m := Mekan.simdiki
	kahraman.global_position = m.zemine(Vector2(0, 50), 0.1)
	await wait_physics_frames(50)
	var cukur := m.zemine(Vector2(6, 42), 0.1)
	var duvarlar: Array[StaticBody3D] = []
	for i in 4:
		var yan := Vector3.FORWARD.rotated(Vector3.UP, i * PI / 2.0)
		duvarlar.append(m.duvar(cukur + yan * 0.8, Vector3(2.0, 12.0, 0.4), i * 90.0))
	kahraman.global_position = cukur
	kahraman.kamera.yon = 0.0
	Input.action_press("ileri")
	await wait_physics_frames(420)
	assert_lt(kahraman.global_position.distance_to(cukur), 1.0, "tek yöne basarken yerinde kalır")
	for i in 3:
		kahraman.kamera.yon = (i + 1) * PI / 2.0
		await wait_physics_frames(40)
	Input.action_release("ileri")
	assert_gt(kahraman.global_position.distance_to(cukur), 3.0, "dört yönü de deneyince açık yere alınır")
	for d in duvarlar:
		d.free()


## Kahraman bir eşyaya yaslanmışken kamera hangi yöne dönerse dönsün o eşyanın içine girmez.
func test_yaslaninca_kamera_esyanin_icine_girmez() -> void:
	var m := Mekan.simdiki
	var yer := m.zemine(Vector2(0, 50), 0.1)
	var kutu: StaticBody3D = m.duvar(yer + Vector3(1.3, 0, 0), Vector3(2.0, 12.0, 6.0))      # yüzü 0,3 m sağda
	kahraman.global_position = yer
	await wait_physics_frames(40)
	var kol: SpringArm3D = kahraman.kamera.get_node("Kol")
	var goz: Camera3D = kol.get_node("Kamera")
	for i in 16:
		kahraman.kamera.yon = i * TAU / 16.0
		await wait_physics_frames(3)
		assert_lt(goz.global_position.x, yer.x + 0.3, "yön %d°" % roundi(rad_to_deg(kahraman.kamera.yon)))
	kahraman.kamera.yon = 0.0
	await wait_physics_frames(3)
	assert_almost_eq(kol.position.x, 0.0, 0.1, "omuz payı duvara yaslanınca kısalır")
	kutu.free()
	await wait_physics_frames(3)
	assert_almost_eq(kol.position.x, 0.3, 0.01)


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
