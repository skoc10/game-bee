class_name Mesale
extends Node3D
## Sol elde yanan kibrit. Yandıkça kısalır; bitince söner ve bir közden yeniden yakılır.

const BOY := 0.115                    ## dev kibritin eldeki ölçeği
const GUC := 3.0                      ## ışığının gücü

var _cop: Node3D
var _alev: Alev


func ele_al(beden: Beden) -> void:
	_cop = Node3D.new()
	var k: Node3D = (load("res://model/kibrit.glb") as PackedScene).instantiate()
	k.rotation.y = -PI / 2.0          # başı ileri baksın
	k.scale = Vector3.ONE * BOY
	k.name = "Cop"
	_cop.add_child(k)
	_alev = Alev.yeni(0.46, GUC, 14.0, not Mekan.kumlu())
	_cop.add_child(_alev)
	beden.tak("sol", _cop)
	_kisalt()
	Ses.cal("kibrit")


func sondur() -> void:
	if is_instance_valid(_alev):
		Efekt.sac("duman", _alev.global_position, 4, Vector3.UP, 0.8, 0.5, 0.4)
	Ekran.gostergeler.mesale = -1.0
	Ses.cal("sonme", Vector3.INF, -6.0)
	queue_free()


func _physics_process(dt: float) -> void:
	Oyun.kibrit -= dt / Oyun.mesale_suresi()
	Ekran.gostergeler.mesale = maxf(0.0, Oyun.kibrit)
	_kisalt()
	if Engine.get_physics_frames() % 7 == 0 and is_instance_valid(_alev):
		Efekt.sac("kor", _alev.global_position + Vector3.UP * 0.15, 1, Vector3.UP, 0.9, 0.3, 0.7, 0.05)
	if Oyun.kibrit <= 0.0:
		Oyun.kibrit = 0.0
		Ekran.bildir("Kibrit bitti. Bir köz bul.", Tema.KIRMIZI)
		(get_parent() as Kahraman).mesaleyi_sondur()


func _kisalt() -> void:
	if not is_instance_valid(_cop):
		return
	var pay := lerpf(0.42, 1.0, clampf(Oyun.kibrit, 0.0, 1.0))
	var cop: Node3D = _cop.get_node("Cop")
	cop.scale = Vector3(BOY * pay, BOY, BOY)
	var bas := 3.95 * BOY * (2.0 * pay) - 0.20
	cop.position.z = bas - 3.95 * BOY * pay
	_alev.position = Vector3(0, 0, bas - 0.03)
	_alev.enerji_ver(GUC * smoothstep(0.0, 0.10, Oyun.kibrit))
