class_name Dikenci
extends CicekAdam
## Savaştaki çiçek: hoplaya hoplaya arının yanına gider, yaprağındaki dikeni batırır. Yenilmez, arılar ona saldırmaz.

const VURUS_ARASI := 1.7
const HASAR := 11.0

var savasta := false
var hucum := false                    ## ara sahnede de koşar, arılara bakmadan yuvasına gider
var yuva := Vector3.ZERO

var _adim := 0.0                      # sürmekte olan sıçramanın kalanı
var _yonu := Vector3.ZERO
var _vurus := randf_range(0.3, 1.2)
var _saplama := 0.0


static func ac(yer: Vector3, yon_derece: float, no: int) -> Dikenci:
	var d := Dikenci.new()
	d.kim = "cicek_halki"
	d.model = "cicek_halki_%d" % no
	d.yon = deg_to_rad(yon_derece)
	d.ilgi = 0.0
	d.yuva = yer
	d.position = yer
	return d


func _ready() -> void:
	super()
	add_to_group("dostlar")
	find_children("*", "StaticBody3D", true, false)[0].queue_free()      # kahramanın yolunu kesmesin
	duygu = "kizgin"


func _process(dt: float) -> void:
	super(dt)
	_saplama = maxf(0.0, _saplama - dt * 3.4)
	if _saplama > 0.0:
		var u := sin(PI * (1.0 - _saplama))
		var y: Node3D = parca("yaprak_sag")
		if y:
			y.rotation += Vector3(-1.25 * u, 0.0, 0.35 * u)
		(parca("govde") as Node3D).rotation.x += 0.34 * u
	if hucum or not Sinema.acik:
		_yuru(dt)


func _yuru(dt: float) -> void:
	_vurus -= dt
	if _adim > 0.0:
		_adim -= dt / 0.38
		global_position += _yonu * dt
		global_position.y = Mekan.zemin_yuksekligi(global_position) - 0.05 + 0.55 * sin(PI * clampf(_adim, 0.0, 1.0))
		rotation.y = lerp_angle(rotation.y, yon, 1.0 - exp(-12.0 * dt))
		return
	global_position.y = Mekan.zemin_yuksekligi(global_position) - 0.05
	var d: Dusman = Flasci.yakin_dusman(global_position, 26.0) if savasta and not hucum else null
	var hedef := d.global_position if d else yuva
	var f := (hedef - global_position) * Vector3(1, 0, 1)
	var dur := 1.5 + (d.yaricap if d else -0.9)
	if f.length() > dur:
		yon = atan2(f.x, f.z)
		_adim = 1.0
		_yonu = f.normalized() * minf(4.4, f.length() / 0.38) + Flasci.uzak_dur(self) * 1.6
		if randf() < 0.3:
			Efekt.sac("kum", global_position, 3, Vector3.UP, 1.4, 0.8, 0.8, 0.2)
	elif d:
		yon = atan2(f.x, f.z)
		rotation.y = lerp_angle(rotation.y, yon, 1.0 - exp(-12.0 * dt))
		if _vurus <= 0.0:
			_vurus = VURUS_ARASI * randf_range(0.85, 1.25)
			_sapla(d)


## Yalnızca görüntü: dikeni öne uzatır.
func saplat() -> void:
	_saplama = 1.0


func _sapla(d: Dusman) -> void:
	saplat()
	Ses.cal("saplan", global_position, -5.0, 1.35)
	await get_tree().create_timer(0.14).timeout
	if is_inside_tree() and is_instance_valid(d) and d.vurulabilir():
		d.hasar_al(Hasar.yeni(HASAR * Oyun.hasar_carpani(""), "diken", (d.global_position - global_position).normalized(), 1.6, d.global_position))
		Efekt.sac("yaprak", d.global_position, 4, Vector3.UP, 2.6, 0.7, 0.8, 0.2)
