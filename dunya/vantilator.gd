class_name Vantilator
extends Node3D
## Fırtınayı estiren unutulmuş vantilatör. guc azaldıkça pervanesi ve uğultusu yavaşlar, sıfırda durur.

const DONME := 15.0

var guc := 1.0
var hiz := DONME                      ## pervanenin o anki dönüşü (rad/sn)

var _pervane: Node3D
var _ses: AudioStreamPlayer3D


func _ready() -> void:
	var m := Mekan.model_ac("vantilator")
	add_child(m)
	Mekan.carpisma_ekle(m.get_node("govde") as Node3D if m.has_node("govde") else m, "vantilator")
	_pervane = m.find_child("pervane", true, false)
	_ses = Ses.dongu(self, "vantilator", 2.0, 26.0)
	_ses.position = Vector3(0, 17, 3)


func _process(dt: float) -> void:
	var esen := Esinti.simdiki.siddet if Esinti.simdiki else 0.0
	hiz = lerpf(hiz, DONME * guc * (0.72 + 0.45 * esen), 1.0 - exp(-0.9 * dt))
	_pervane.rotation.z -= hiz * dt
	_ses.pitch_scale = clampf(0.35 + 0.75 * hiz / DONME, 0.2, 1.3)
	_ses.volume_db = lerpf(-50.0, 2.0, clampf(sqrt(hiz / DONME), 0.0, 1.0)) if hiz > 0.05 else -80.0
