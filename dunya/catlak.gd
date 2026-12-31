class_name CatlakDuvar
extends StaticBody3D
## Geçidi kapatan çatlak taşlar. Yalnızca bopçu yıkar; arkasında hep bir şey saklıdır.

signal yikildi

var olay := ""
var genis := 2.6
var yuksek := 3.6
var model := "kaya_1"

var _taslar: Array[MeshInstance3D] = []


func _ready() -> void:
	if olay != "" and Oyun.oldu(olay):
		queue_free()
		return
	add_to_group("patlar")
	set_meta("yaricap", genis)
	var r := RandomNumberGenerator.new()
	r.seed = hash(olay)
	var boy := genis * 0.62
	for i in 7:
		var m := Mekan.model_ac("komur_%d" % (i % 3 + 1) if model == "komur" else model)
		var g: MeshInstance3D = m.find_children("*", "MeshInstance3D", true, false)[0]
		m.scale = Vector3.ONE * boy * 2.2 / g.get_aabb().get_longest_axis_size()
		var sira := i / 3
		m.position = Vector3((i % 3 - 1) * genis * 0.72 + r.randf_range(-0.2, 0.2) + (genis * 0.3 if sira == 1 else 0.0), sira * yuksek * 0.36, r.randf_range(-0.3, 0.3))
		m.rotation = Vector3(r.randf() * 0.5, r.randf() * TAU, r.randf() * 0.5)
		add_child(m)
		_taslar.append(g)
	var s := CollisionShape3D.new()
	var k := BoxShape3D.new()
	k.size = Vector3(genis * 2.4, yuksek * 2.0, 1.6)
	s.shape = k
	s.position.y = yuksek * 0.5
	add_child(s)
	# çatlaklardan sızan ışık, yıkılabileceğini söyler
	var isik := OmniLight3D.new()
	isik.light_color = Color(1.0, 0.72, 0.35)
	isik.light_energy = 1.6
	isik.omni_range = 4.5
	isik.position = Vector3(0, yuksek * 0.45, 1.1)
	add_child(isik)


func _process(_dt: float) -> void:
	if Engine.get_process_frames() % 24 == 0:
		Efekt.sac("zerre", global_position + global_basis.z * 0.9 + Vector3.UP * randf() * yuksek, 1, global_basis.z, 0.7, 0.6, 1.0, 1.2)


func patladi(yer: Vector3) -> void:
	remove_from_group("patlar")
	for g in _taslar:      # her taş üç küçük parçaya ayrılır; bütün kalırsa dar geçitte sıkışıp yolu ve kamerayı kapatır
		var orta := g.mesh.get_aabb().get_center()
		var merkez := g.global_transform * orta
		var boy := g.mesh.get_aabb().get_longest_axis_size() * g.global_basis.get_scale().x
		g.scale *= 0.4
		for i in 3:
			g.rotation = Vector3(randf(), randf(), randf()) * TAU
			var p := merkez + Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * boy * 0.25
			g.global_position += p - g.global_transform * orta
			var e: Enkaz = Mekan.ekle(Enkaz.new(), p)
			e.kur(g, (p - yer).normalized() * randf_range(4.0, 9.0) + Vector3.UP * randf_range(2.0, 5.0), 3.6)
	Efekt.sac("duman", global_position + Vector3.UP * yuksek * 0.4, 26, Vector3.UP, 3.5, 0.95, 2.0, genis)
	Efekt.sars(0.7, global_position)
	Ses.cal("catla", global_position, 4.0)
	Ses.cal("gumbur", global_position, -3.0)
	if olay != "":
		Oyun.isaretle(olay)
	yikildi.emit()
	queue_free()
