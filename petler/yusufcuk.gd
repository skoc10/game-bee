class_name Yusufcuk
extends Pet
## Rüzgâr, yusufçuk. Yanındayken omuz hizasında süzülür; Yarık'ta sırtına binilir (dunya/yarik.gd uçurur).

signal yere_indi

var can := 3                          ## uçarken üç vuruşta yere iner
var suren := false                    ## sırtında kahraman var

var _kanatlar := []


func _kur() -> void:
	if _model:
		_kanatlar = _model.find_children("kanat_*", "Node3D", true, false)
	Ses.dongu(self, "vizilti", -14.0, 3.0).pitch_scale = 1.7


func _yasa(dt: float) -> void:
	if not suren:
		var yan := kahraman.yon.cross(Vector3.UP)
		_suzul(kahraman.global_position - yan * 1.9 - kahraman.yon * 0.6 + Vector3.UP * (1.5 + 0.18 * sin(_zaman * 1.2)), 9.0, dt)
	kanat_cirp()


func kanat_cirp() -> void:
	for k: Node3D in _kanatlar:
		var on := String(k.name).contains("_on_")
		k.rotation.z = (0.05 + 0.42 * sin(_zaman * 78.0 + (0.0 if on else 2.0))) * (1.0 if String(k.name).ends_with("sol") else -1.0)


## Akıncı vurunca ya da mermi değince.
func vuruldu() -> void:
	if not suren or can <= 0:
		return
	can -= 1
	Efekt.sars(0.6)
	Efekt.sac("zerre", global_position, 20, Vector3.UP, 4.0, 0.9)
	Ses.cal("pet_yara", global_position)
	if can <= 0:
		yere_indi.emit()
