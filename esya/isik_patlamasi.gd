class_name IsikPatlamasi
extends OmniLight3D
## Bir anlık ışık: patlama, flaş, güç kullanma.


func basla(renk: Color, enerji: float, menzil: float, sure: float) -> void:
	light_color = renk
	omni_range = menzil
	light_energy = enerji
	light_volumetric_fog_energy = 0.4
	var t := create_tween()
	t.tween_property(self, "light_energy", 0.0, sure).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(queue_free)
