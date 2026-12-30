extends Label
## Oyunun başında tuşları gösterir, birkaç saniye sonra söner.


func _ready() -> void:
	var sonme := create_tween()
	sonme.tween_interval(10.0)
	sonme.tween_property(self, "modulate:a", 0.0, 1.5)
	sonme.tween_callback(queue_free)
