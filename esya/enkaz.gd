class_name Enkaz
extends RigidBody3D
## Yenilen arıdan kopup yere düşen takım parçası. Birkaç saniye sonra küçülüp kaybolur.

const OMUR := 7.0


## Parçanın görüntüsünü üstüne alır ve verilen hızla fırlar.
func kur(parca: MeshInstance3D, hiz: Vector3, omur := OMUR) -> void:
	collision_layer = 8
	collision_mask = 1
	mass = 1.5
	var g := MeshInstance3D.new()
	g.mesh = parca.mesh
	add_child(g)
	var kutu := parca.mesh.get_aabb()
	g.transform = Transform3D(parca.global_basis, Vector3.ZERO)
	g.position = -(g.basis * kutu.get_center())
	global_position = parca.global_transform * kutu.get_center()
	var sekil := CollisionShape3D.new()
	var kup := BoxShape3D.new()
	kup.size = (kutu.size * parca.global_basis.get_scale()).max(Vector3.ONE * 0.12)
	sekil.shape = kup
	sekil.basis = g.basis.orthonormalized()
	add_child(sekil)
	linear_velocity = hiz
	angular_velocity = Vector3(randf_range(-9, 9), randf_range(-6, 6), randf_range(-9, 9))
	body_entered.connect(_carpti)
	contact_monitor = true
	max_contacts_reported = 1
	var t := create_tween()
	t.tween_interval(omur)
	t.tween_property(g, "scale", g.scale * 0.01, 0.4)
	t.tween_callback(queue_free)


func _carpti(_o: Node) -> void:
	if linear_velocity.length() > 2.0:
		Ses.cal("metal", global_position, -6.0)
		Efekt.sac("kum", global_position, 4, Vector3.UP, 1.4, 0.8)
