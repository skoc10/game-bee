class_name Yatak
extends Etkilesim
## Duvardaki malzeme damarı: kömür, demir ya da bal kristali. Kılıçla kırılır, malzemesi çantaya girer, bir daha çıkmaz.

var olay := ""
var malzeme := "komur"
var adet := 3
var model := "komur_2"
var olcek := 0.55

var _taslar: Array[MeshInstance3D] = []


func _ready() -> void:
	if olay != "" and Oyun.oldu(olay):
		queue_free()
		return
	super()
	var bilgi: Dictionary = Veri.al("esyalar")[malzeme]
	metin = "%s kır" % bilgi.ad
	mesafe = 2.2
	var r := RandomNumberGenerator.new()
	r.seed = hash(olay)
	for i in 4:
		var m := Mekan.model_ac(model if i < 2 else "esya_" + malzeme)
		var g: MeshInstance3D = m.find_children("*", "MeshInstance3D", true, false)[0]
		var boy: float = olcek * [1.0, 0.7, 0.9, 0.75][i]
		m.scale = Vector3.ONE * (boy * 1.8 / g.get_aabb().get_longest_axis_size() if i >= 2 else boy)
		m.position = [Vector3(0, -0.1, 0), Vector3(0.75, -0.1, 0.3), Vector3(-0.55, 0.35, 0.55), Vector3(0.35, 0.75, 0.35)][i] * olcek * 1.5
		m.rotation = Vector3(r.randf() * 0.5, r.randf() * TAU, r.randf() * 0.5)
		add_child(m)
		_taslar.append(g)
	# kamera kristallerin içine girmesin; kahramana engel değildir
	var govde := StaticBody3D.new()
	govde.collision_layer = Mekan.KAMERA_KATMANI
	govde.collision_mask = 0
	var kure := SphereShape3D.new()
	kure.radius = olcek * 2.2
	var sekil := CollisionShape3D.new()
	sekil.shape = kure
	sekil.position.y = olcek * 0.9
	govde.add_child(sekil)
	add_child(govde)
	var isik := OmniLight3D.new()
	isik.light_color = Veri.renk(bilgi.renk)
	isik.light_energy = 0.7
	isik.omni_range = 3.2
	isik.position = Vector3(0, 0.9, 0.7)
	add_child(isik)


func _process(_dt: float) -> void:
	if acik and Engine.get_process_frames() % 60 == get_instance_id() % 60:
		Efekt.sac("zerre", global_position + Vector3.UP * 0.6, 1, Vector3.UP, 0.8, 0.7, 0.9, olcek)


func etkiles(k: Kahraman) -> void:
	acik = false
	k.don(global_position)
	k.beden.oynat("vurus_3", 1.2)
	Ses.cal("savur", Vector3.INF, -5.0, 0.85)
	await get_tree().create_timer(0.24).timeout
	if not is_inside_tree():
		return
	for g in _taslar:
		var e: Enkaz = Mekan.ekle(Enkaz.new(), g.global_position)
		e.kur(g, Vector3(randf_range(-2.5, 2.5), randf_range(2.0, 4.5), randf_range(-2.5, 2.5)))
	Ses.cal("catla", global_position)
	Efekt.sac("kivilcim", global_position + Vector3.UP * 0.4, 18, Vector3.UP, 5.0, 0.8)
	Efekt.sac("toz", global_position + Vector3.UP * 0.3, 10, Vector3.UP, 2.2, 0.9)
	Efekt.sars(0.2)
	Oyun.ekle(malzeme, adet)
	if olay != "":
		Oyun.isaretle(olay)
	etkilesildi.emit(k)
	queue_free()
