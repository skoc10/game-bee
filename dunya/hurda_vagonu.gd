class_name HurdaVagonu
extends Etkilesim
## Hurdalığın ortasından geçen raydaki ağır vagon. E ile itilir, karşı uca kadar gider, önüne çıkanı ezer.

const HIZ := 21.0
const DOLUM := 1.4                    ## durduktan sonra yeniden itilebilene dek
const YARICAP := 2.5

var bas := Vector3.ZERO               ## rayın iki ucu
var son := Vector3.ZERO

var _uc := 0                          # hangi uçta: 0 bas, 1 son
var _gidiyor := false
var _bekle := 0.0
var _hiz := 0.0
var _vurulanlar := []
var _model: Node3D
var _ses: AudioStreamPlayer3D
var _isik: OmniLight3D


func _ready() -> void:
	super()
	metin = "Vagonu it"
	mesafe = 2.9
	_model = Mekan.model_ac("vagon")
	_model.rotation.y = PI * 0.5
	add_child(_model)
	var yuk := Mekan.model_ac("hurda_2")      # içi hurda dolu
	yuk.scale = Vector3(0.17, 0.26, 0.34)
	yuk.position.y = 1.35
	_model.add_child(yuk)
	_ses = Ses.dongu(self, "ray", -60.0, 12.0)
	_isik = OmniLight3D.new()
	_isik.light_color = Color(1.0, 0.70, 0.30)
	_isik.omni_range = 5.0
	_isik.light_energy = 1.4
	_isik.position.y = 2.4
	add_child(_isik)
	position = bas


func etkilesebilir() -> bool:
	return super() and not _gidiyor and _bekle <= 0.0


## Gideceği yön.
func yon() -> Vector3:
	return ((son - bas) if _uc == 0 else (bas - son)).normalized()


func etkiles(k: Kahraman) -> void:
	k.don(global_position + yon() * 3.0)
	k.beden.oynat("tekme")
	Ses.cal("savur", Vector3.INF, -4.0, 0.8)
	etkilesildi.emit(k)
	await get_tree().create_timer(0.16).timeout
	if is_inside_tree():
		it()


func it() -> void:
	if _gidiyor:
		return
	_gidiyor = true
	_hiz = 6.0
	_vurulanlar.clear()
	Ses.cal("metal", global_position, 3.0, 0.7)
	Efekt.sac("kivilcim", global_position + Vector3.UP * 0.4, 20, Vector3.UP, 5.0, 0.8)


func _physics_process(dt: float) -> void:
	_bekle = maxf(0.0, _bekle - dt)
	_isik.light_energy = 1.4 + (0.6 * sin(Engine.get_physics_frames() * 0.09) if etkilesebilir() else -0.9)
	_ses.volume_db = lerpf(_ses.volume_db, 0.0 if _gidiyor else -60.0, 1.0 - exp(-9.0 * dt))
	if not _gidiyor:
		return
	_hiz = move_toward(_hiz, HIZ, 46.0 * dt)
	var y := yon()
	var hedef := son if _uc == 0 else bas
	global_position = global_position.move_toward(hedef, _hiz * dt)
	for ad: String in ["teker_on", "teker_arka"]:
		(_model.find_child(ad, true, false) as Node3D).rotation.x += _hiz * dt / 0.33 * (1.0 if _uc == 0 else -1.0)
	Efekt.sac("kivilcim", global_position + Vector3(0, 0.3, randf_range(-0.7, 0.7)) - y, 1, Vector3.UP - y, 5.0, 0.5)
	for d: Dusman in Dovus.dusmanlar.duplicate():
		var f := d.global_position - global_position
		if d in _vurulanlar or not d.vurulabilir() or Vector2(f.x, f.z).length() > YARICAP + d.yaricap * 0.6 or absf(f.y) > 4.6:
			continue
		_vurulanlar.append(d)
		Efekt.dondur(0.12)
		Efekt.sars(0.9)
		Ses.cal("metal", d.global_position, 6.0, 0.55)
		Ses.cal("gumbur", d.global_position, 2.0, 1.2)
		Efekt.sac("kivilcim", d.global_position, 60, Vector3.UP + y, 9.0, 0.8, 1.5)
		if d.has_method("vagon_carpti"):
			d.call("vagon_carpti", y)
		else:
			var h := Hasar.yeni(d.en_cok_can, "guc", y, 9.0, d.global_position)
			h.agir = true
			d.hasar_al(h)
	if global_position.distance_to(hedef) < 0.05:
		_gidiyor = false
		_uc = 1 - _uc
		_bekle = DOLUM
		Ses.cal("metal", global_position, 2.0, 0.8)
		Efekt.sars(0.4, global_position)
		Efekt.sac("kivilcim", global_position + Vector3.UP * 0.6, 24, Vector3.UP - y, 6.0, 0.9)
